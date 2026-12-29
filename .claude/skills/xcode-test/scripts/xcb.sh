#!/usr/bin/env bash
#
# Build or test AIPlayground and print only the lines that carry the result.
# The full xcodebuild log is saved to a temp file whose path is printed first.
#
#   bash xcb.sh build
#   bash xcb.sh test
#   bash xcb.sh test -only-testing:AIPlaygroundTests/MealPrepFlowTests
#   bash xcb.sh test -only-testing:'AIPlaygroundTests/MealPrepFlowTests/startsWithoutAPlan()'
#
# DESTINATION overrides the simulator (default: iPhone 18 Pro on iOS 27.3,
# the deployment target).
# Exits with xcodebuild's own status.

set -euo pipefail

usage() {
    echo "usage: bash xcb.sh <build|test> [extra xcodebuild args...]" >&2
    exit 64
}

[[ $# -ge 1 ]] || usage
action="$1"
shift
case "$action" in
    build|test|build-for-testing|test-without-building) ;;
    *) usage ;;
esac

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(git -C "$script_dir" rev-parse --show-toplevel)"
destination="${DESTINATION:-platform=iOS Simulator,name=iPhone 18 Pro,OS=27.3}"
log="${TMPDIR:-/tmp}"
log="${log%/}/aiplayground-xcb-$(date +%Y%m%d-%H%M%S)-$$.log"

echo "xcodebuild $action $* (destination: $destination)"
echo "full log: $log"

cd "$repo_root"
set +e
xcodebuild "$action" \
    -project AIPlayground.xcodeproj \
    -scheme AIPlayground \
    -destination "$destination" \
    "$@" >"$log" 2>&1
status=$?
set -e

# Keep only result lines. Compiler and XCTest errors are deduplicated
# (xcodebuild repeats them) and capped so a broken build stays readable.
awk '
    /^\*\* .* \*\*$/                                { print; next }
    /^[✔✘] Test run with/                           { print "Swift Testing: " $0; next }
    /^✘/                                            { if (failures++ < 60) print; next }
    /^Test Case .* failed/                          { if (failures++ < 60) print; next }
    /^Test Suite .(All|Selected) tests. (passed|failed)/ { xctest_all = 1; next }
    xctest_all && /Executed [0-9]+ tests?/ {
        xctest_all = 0
        if ($0 !~ /Executed 0 tests/) { sub(/^[ \t]+/, ""); print "XCTest: " $0 }
        next
    }
    /unexpected exit, crash, or test timeout/       { print; next }
    /^[ \t]*\|/                                     { next }   # source excerpt under a diagnostic
    /(^|[^A-Za-z])error: / {
        if (!seen[$0]++ && errors++ < 40) print
        next
    }
    END {
        if (errors > 40)   print "... " errors - 40 " more error lines in the full log"
        if (failures > 60) print "... " failures - 60 " more failure lines in the full log"
    }
' "$log"

echo "exit status: $status"
exit "$status"
