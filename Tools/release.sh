#!/bin/zsh
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 Vorssaint

# Publishes a Bastion update that every installed copy picks up on its own
# (it checks hourly, and when the panel opens).
#
#   ./Tools/release.sh 3.4.7 "What changed, in a line or two"
#
# Bumps the version, builds and signs the app and the DMG, commits, tags,
# pushes to the bastion remote and creates the GitHub release with the DMG.
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${1:-}"
NOTES="${2:-Bug fixes and improvements.}"
REMOTE="${BASTION_REMOTE:-bastion}"
REPO="fzzm05/bastion"
if [[ ! "$VERSION" =~ '^[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9.]+)?$' ]]; then
    echo "Usage: $0 <version, e.g. 3.4.7> [release notes]" >&2
    exit 1
fi
if gh release view "v$VERSION" --repo "$REPO" >/dev/null 2>&1; then
    echo "✗ Release v$VERSION already exists; pick a higher version." >&2
    exit 1
fi

echo "▸ Setting version $VERSION…"
BUILD="$(/usr/libexec/PlistBuddy -c 'Print CFBundleVersion' Resources/Info.plist)"
BUILD=$((BUILD + 1))
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" \
    -c "Set :CFBundleVersion $BUILD" Resources/Info.plist

./build.sh
./Tools/make-dmg.sh
DMG="dist/Bastion-$VERSION.dmg"
[[ -f "$DMG" ]] || { echo "✗ $DMG was not produced" >&2; exit 1; }

echo "▸ Committing and tagging v$VERSION…"
git add -A
git commit -m "Release Bastion $VERSION" >/dev/null
git tag "v$VERSION"
git push "$REMOTE" HEAD:main "v$VERSION"

echo "▸ Publishing the GitHub release…"
gh release create "v$VERSION" "$DMG" --repo "$REPO" --title "Bastion $VERSION" --notes "$NOTES"

# The bundle staged for the DMG would show up as a second Bastion in Spotlight.
rm -rf build/stage/Bastion.app
echo "✓ Released v$VERSION — installed copies will offer it within the hour."
