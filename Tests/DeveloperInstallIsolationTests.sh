#!/bin/zsh
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Vorssaint

set -euo pipefail
cd "$(dirname "$0")/.."
install_test_dir=$(mktemp -d)
trap 'command rm -rf "$install_test_dir"' EXIT

# Run the real installation block against disposable bundles. No process is
# stopped and no app under /Applications is read, removed or installed.
sed -n '/^if (( INSTALL )); then$/,$p' build.sh \
    | sed 's|/Applications|$install_test_dir/Applications|g' > "$install_test_dir/install.zsh"
[[ -s "$install_test_dir/install.zsh" ]]
mkdir -p "$install_test_dir/Applications" "$install_test_dir/stage"
print new > "$install_test_dir/stage/content"
INSTALL=1
STAGE="$install_test_dir/stage"
stopped=()
signed=()
stop_process() { stopped+=("$1"); }
sign_installed_bundle() { signed+=("$1"); }

others=(Vorss 'Vorssaint Utils' Vorssaint 'Vorssaint (Developer)')
for DEV in 1 0; do
    stopped=()
    signed=()
    for name in "${others[@]}" Bastion 'Bastion (Developer)'; do
        mkdir -p "$install_test_dir/Applications/$name.app"
        print original > "$install_test_dir/Applications/$name.app/content"
    done
    if (( DEV )); then
        APP_NAME='Bastion (Developer)'
        EXECUTABLE=BastionDeveloper
        other_variant=Bastion
    else
        APP_NAME=Bastion
        EXECUTABLE=Bastion
        other_variant='Bastion (Developer)'
    fi
    source "$install_test_dir/install.zsh"
    [[ "$(cat "$install_test_dir/Applications/$APP_NAME.app/content")" == new ]]
    [[ "${signed[*]}" == "$install_test_dir/Applications/$APP_NAME.app" ]]
    # Only this build's own process is stopped.
    [[ "${stopped[*]}" == "$EXECUTABLE" ]]
    # Hardened fork: installing never removes or changes any other app,
    # including the official Vorssaint builds and the other Bastion variant.
    for name in "${others[@]}" "$other_variant"; do
        [[ "$(cat "$install_test_dir/Applications/$name.app/content")" == original ]]
    done
done
print 'DEVELOPER INSTALL ISOLATION TESTS OK'
