#!/bin/zsh
# Bastion quick loop: rebuild "Bastion (Developer)", install it and restart it.
# Your regular Bastion is never touched; quit it while you try the developer
# copy so the two islands don't overlap.
#
#   Tools/dev.sh           rebuild once and relaunch
#   Tools/dev.sh --watch   rebuild and relaunch every time a source file changes
set -u
cd "${0:A:h}/.."

DEV_ID="local.bastion.utils.dev"
LOG="build/dev-loop.log"
mkdir -p build

rebuild() {
    local start=$EPOCHREALTIME
    print -n "▸ Rebuilding Bastion (Developer)… "
    if ./build.sh --dev --install > "$LOG" 2>&1; then
        osascript -e "tell application id \"$DEV_ID\" to quit" >/dev/null 2>&1
        # Wait for it to leave before opening the new build.
        for _ in {1..50}; do pgrep -qf 'MacOS/BastionDeveloper' || break; sleep 0.1; done
        open -b "$DEV_ID"
        printf "done in %.0fs, relaunched\n" $(( EPOCHREALTIME - start ))
    else
        print "FAILED (full log: $LOG)"
        grep -E 'error:' "$LOG" | head -15
    fi
}

zmodload zsh/datetime
rebuild
[[ "${1:-}" == "--watch" ]] || exit 0

print "Watching Sources/ and Resources/ — save a file to rebuild, Ctrl-C to stop."
stamp="build/.dev-loop-stamp"
touch "$stamp"
while true; do
    sleep 1
    if [[ -n "$(find Sources Resources -newer "$stamp" -type f -print -quit 2>/dev/null)" ]]; then
        sleep 0.5   # let a multi-file save finish
        touch "$stamp"
        rebuild
    fi
done
