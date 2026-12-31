#!/usr/bin/env bash
#
# Build AIPlayground for the simulator, install it, launch it and optionally
# take a screenshot, at the default or a chosen Dynamic Type size and appearance.
#
#   bash run-app.sh
#   bash run-app.sh --screenshot /path/lander.png
#   bash run-app.sh --screenshot /path/lander-ax5.png --content-size accessibility-extra-extra-extra-large
#   bash run-app.sh --screenshot /path/lander-dark.png --appearance dark
#   bash run-app.sh --screenshot /path/x.png -- -SomeLaunchArgument YES
#
# DEVICE overrides the simulator name (default: iPhone 18 Pro).
# IOS_VERSION overrides its runtime (default: 27.3, the deployment target).
# SETTLE overrides the seconds to wait after launch before the screenshot (default: 3).
# With --appearance or --screenshot the app gets `-appearance system`, so it
# ignores a choice saved in its Settings; pass your own -appearance after -- to
# override that.
# The content size, the appearance and the status bar override are restored
# when the script exits.

set -euo pipefail

usage() {
    echo "usage: bash run-app.sh [--screenshot <png>] [--content-size <size>] [--appearance light|dark] [-- <launch args...>]" >&2
    exit 64
}

screenshot=""
content_size=""
appearance=""
launch_args=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --screenshot)   [[ $# -ge 2 ]] || usage; screenshot="$2"; shift 2 ;;
        --content-size) [[ $# -ge 2 ]] || usage; content_size="$2"; shift 2 ;;
        --appearance)   [[ $# -ge 2 ]] || usage; appearance="$2"; shift 2 ;;
        --)             shift; launch_args=("$@"); break ;;
        *)              usage ;;
    esac
done
case "$appearance" in
    ""|light|dark) ;;
    *) usage ;;
esac

# A light/dark choice saved in the app's Settings overrides the simulator's
# appearance. "system" makes the app ignore it, so a screenshot shows what was
# asked for. An -appearance the caller passes to the app wins.
if [[ -n "$appearance" || -n "$screenshot" ]]; then
    case " ${launch_args[*]-} " in
        *" -appearance "*) ;;
        *) launch_args+=(-appearance system) ;;
    esac
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(git -C "$script_dir" rev-parse --show-toplevel)"
device="${DEVICE:-iPhone 18 Pro}"
ios_version="${IOS_VERSION:-27.3}"
settle="${SETTLE:-3}"
tmp="${TMPDIR:-/tmp}"
tmp="${tmp%/}"
derived_data="$tmp/aiplayground-dd"
log="$tmp/aiplayground-run-$(date +%Y%m%d-%H%M%S)-$$.log"

# Pick the simulator with this name on this runtime: a booted one, else the
# first. Same-named simulators on older runtimes can't run the app. The name
# is compared as plain text, because iPad names contain parentheses.
device_lines="$(xcrun simctl list devices available |
    awk -v runtime="-- iOS ${ios_version} --" -v prefix="${device} (" '
        /^-- / { on = ($0 == runtime); next }
        on { line = $0; sub(/^ +/, "", line); if (index(line, prefix) == 1) print }')"
[[ -n "$device_lines" ]] || {
    echo "no available simulator named '$device' on iOS $ios_version" >&2
    exit 1
}
udid="$(grep '(Booted)' <<<"$device_lines" | head -1 | grep -oE '[0-9A-F-]{36}' || true)"
if [[ -z "$udid" ]]; then
    udid="$(head -1 <<<"$device_lines" | grep -oE '[0-9A-F-]{36}')"
    echo "booting $device on iOS $ios_version ($udid)"
    xcrun simctl boot "$udid"
fi
xcrun simctl bootstatus "$udid" >/dev/null
open -a Simulator --args -CurrentDeviceUDID "$udid" >/dev/null 2>&1 || true

echo "building for $device ($udid), log: $log"
cd "$repo_root"
if ! xcodebuild build \
        -project AIPlayground.xcodeproj \
        -scheme AIPlayground \
        -destination "platform=iOS Simulator,id=$udid" \
        -derivedDataPath "$derived_data" >"$log" 2>&1; then
    grep -E '(^|[^A-Za-z])error: ' "$log" | grep -vE '^[[:space:]]*\|' | awk '!seen[$0]++' | head -40
    echo "** BUILD FAILED ** (full log: $log)"
    exit 65
fi

app="$derived_data/Build/Products/Debug-iphonesimulator/AIPlayground.app"
bundle_id="$(plutil -extract CFBundleIdentifier raw "$app/Info.plist")"

previous_size="$(xcrun simctl ui "$udid" content_size)"
previous_appearance="$(xcrun simctl ui "$udid" appearance)"
restore() {
    if [[ -n "$content_size" ]]; then
        xcrun simctl ui "$udid" content_size "$previous_size" || true
        echo "content size restored to $previous_size"
    fi
    if [[ -n "$appearance" ]]; then
        xcrun simctl ui "$udid" appearance "$previous_appearance" || true
        echo "appearance restored to $previous_appearance"
    fi
    if [[ -n "$screenshot" ]]; then
        xcrun simctl status_bar "$udid" clear || true
    fi
}
trap restore EXIT

# Appearance first, then content size, then a pause, so both are applied before
# the app launches. Together they were once seen to launch in the old appearance.
if [[ -n "$appearance" ]]; then
    xcrun simctl ui "$udid" appearance "$appearance"
fi
if [[ -n "$content_size" ]]; then
    xcrun simctl ui "$udid" content_size "$content_size"
fi
if [[ -n "$appearance" || -n "$content_size" ]]; then
    sleep 2
fi
if [[ -n "$screenshot" ]]; then
    # Figma frames show 9:41 and a full battery; match them for comparison.
    xcrun simctl status_bar "$udid" override --time 9:41 --batteryState charged --batteryLevel 100 \
        --cellularBars 4 --wifiBars 3
fi

xcrun simctl install "$udid" "$app"
xcrun simctl launch --terminate-running-process "$udid" "$bundle_id" ${launch_args[@]+"${launch_args[@]}"} >/dev/null
echo "launched $bundle_id (content size: $(xcrun simctl ui "$udid" content_size), appearance: $(xcrun simctl ui "$udid" appearance))"

if [[ -n "$screenshot" ]]; then
    mkdir -p "$(dirname "$screenshot")"
    sleep "$settle"
    xcrun simctl io "$udid" screenshot --type=png "$screenshot" >/dev/null 2>&1
    echo "screenshot: $screenshot"
fi
