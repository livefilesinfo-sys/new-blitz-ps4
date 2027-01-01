#!/usr/bin/env bash
# Gets the newest add-ons and rosters the official way: New Blitz's own Linux app runs for a moment without a window, with
# a settings folder of its own, and downloads them as it does on any computer. build_ps4.sh runs this.
#   get_addons.sh <work folder>      the add-ons end up in <work folder>/addons/home/.config/Blitz2026Recompiled
set -euo pipefail
A="$(readlink -m "$1")/addons"; mkdir -p "$A/home"
APP=NewBlitz-v1.1.8-Linux-x64.tar.gz
SUM=b4276de986b828e0c004a1988d98df97baab8ba72224a46d7cce4d98feffb8bf
if [ ! -f "$A/.app-$SUM" ]; then
    rm -rf "$A/app"; mkdir -p "$A/app"
    curl -fsSL --retry 3 -o "$A/$APP" "https://github.com/blitzrecomp/newblitz/releases/download/v1.1.8/$APP" || { echo "   New Blitz's app couldn't be downloaded"; exit 4; }
    echo "$SUM  $A/$APP" | sha256sum -c --quiet || { rm -f "$A/$APP"; exit 4; }
    tar xzf "$A/$APP" -C "$A/app" --exclude='*/devices' --exclude='._*' 2>/dev/null
    rm -f "$A/$APP"; touch "$A/.app-$SUM"
fi
LOG="$A/home/.config/Blitz2026Recompiled/blitz.log"
# Only the add-ons are kept between runs, so the app always starts as it does the first time, with updates on.
rm -f "$A"/home/.config/Blitz2026Recompiled/*.json "$LOG"

launch() {  # launch <what to wait for>: starts the app, waits up to 4 minutes for that line in its log, closes it
    rm -f "$LOG"
    (cd "$A/app/New Blitz"
     exec env -u WAYLAND_DISPLAY -u DISPLAY HOME="$A/home" XDG_CONFIG_HOME="$A/home/.config" XDG_RUNTIME_DIR="$A/home" \
         SDL_VIDEODRIVER=x11 SDL_AUDIODRIVER=dummy VK_DRIVER_FILES="$(echo /usr/share/vulkan/icd.d/lvp_icd*.json)" setsid xvfb-run -a "./New Blitz") > "$A/run.log" 2>&1 &
    local pid=$! end=$((SECONDS + 240)) ok=1
    while [ $SECONDS -lt $end ]; do
        if grep -aqE "$1" "$LOG" 2>/dev/null; then ok=0; break; fi
        kill -0 $pid 2>/dev/null || { sleep 1; grep -aqE "$1" "$LOG" 2>/dev/null && ok=0; break; }
        sleep 1
    done
    sleep 2; kill -- -$pid 2>/dev/null || true; sleep 1; kill -9 -- -$pid 2>/dev/null || true
    wait $pid 2>/dev/null || true
    return $ok
}
SYNC='\[paks\] sync \(automatic\): '
# The first run brings the add-ons. Weekly rosters only start once the 2026 Season is in, so they come with the second.
for try in 1 2 3; do
    launch "$SYNC" || { [ $try = 3 ] && { echo "   New Blitz's app didn't finish checking:"; tail -5 "$A/run.log"; exit 4; }; continue; }
    grep -aE "$SYNC" "$LOG" | tail -1 | sed -E 's/.*\(automatic\): /   New Blitz: /'
    grep -aqE "${SYNC}.*(Couldn|failed|can.t be reached)" "$LOG" || break
    [ $try = 3 ] && exit 4
    sleep 5
done
launch '\[rosters\] [0-9]+ file\(s\) downloaded|\[rosters\] .*(HTTP|failed|off: using)' || true
grep -aE '\[rosters\] [0-9]+ file' "$LOG" | tail -1 | sed 's/^\[rosters\]/   Rosters:/' || true
