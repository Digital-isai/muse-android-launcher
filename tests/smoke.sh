#!/usr/bin/env bash
# Drives the real APK on a running emulator. Usage: smoke.sh <apk> <api level>
set -u
APK=$1; API=$2
PKG=io.github.muselauncher
OUT=shots; mkdir -p "$OUT"
FAILED=0
pass() { echo "PASS  $1"; echo "- PASS: $1" >> "$OUT/api$API.md"; }
fail() { echo "FAIL  $1"; echo "- **FAIL**: $1" >> "$OUT/api$API.md"; FAILED=1; }
shot() { adb exec-out screencap -p > "$OUT/api$API-$1.png"; }
dump() { adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb exec-out cat /sdcard/ui.xml 2>/dev/null; }
sees() { for _ in 1 2 3 4 5; do dump | grep -qF "$1" && return 0; sleep 2; done; return 1; }
check() { if sees "$2"; then pass "$1"; else fail "$1"; dump | head -c 1500; echo; fi; }
top() { adb shell dumpsys activity activities | grep -E 'ResumedActivity' | head -1; }
share() { adb shell am start -W -n $PKG/.MainActivity -a android.intent.action.SEND -t text/plain --es android.intent.extra.TEXT "$1" >/dev/null; sleep 2; }
tap_open() {
  read -r X Y < <(dump | python3 -c '
import re,sys
m=re.search(r"open_button[^>]*bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]",sys.stdin.read())
a=list(map(int,m.groups())) if m else [0]*4
print((a[0]+a[2])//2,(a[1]+a[3])//2)')
  adb shell input tap "$X" "$Y"
}

adb install -r "$APK" || exit 1
adb shell settings put system accelerometer_rotation 0
adb logcat -b crash -c

adb shell am start -W -n $PKG/.MainActivity >/dev/null; sleep 3
check "Opens to the home screen" "What should Muse do?"
shot 1-home

adb shell cmd uimode night yes >/dev/null 2>&1; sleep 3
check "Works in dark mode" "Open Muse"
shot 2-dark
adb shell cmd uimode night no >/dev/null 2>&1; sleep 2

share "shared_first"
check "Receives shared text" "shared_first"
share "shared_second"
check "A second share replaces the first" "shared_second"

adb shell settings put system user_rotation 1; sleep 3
check "Keeps the text when rotated" "shared_second"
shot 3-landscape
adb shell settings put system user_rotation 0; sleep 3

share "$(head -c 60000 /dev/zero | tr '\0' 'a')"
check "Survives very long shared text" "aaaaaaaaaa"

# Skip Chrome's first-run screens so the page itself is tested.
adb shell 'echo "chrome --disable-fre --no-first-run --no-default-browser-check" > /data/local/tmp/chrome-command-line'
adb shell am set-debug-app --persistent com.android.chrome
adb shell pm disable-user org.chromium.webview_shell >/dev/null 2>&1
adb shell am force-stop com.android.chrome
adb shell am force-stop $PKG
share "plan_my_trip"; tap_open; sleep 15
T=$(top); echo "Foreground: $T"
if grep -q "com.android.chrome" <<< "$T"; then pass "Open Muse opens Chrome"; else fail "Open Muse opens Chrome"; fi
check "Chrome is on muse.ai" "muse.ai"
LOADED=no
for i in $(seq 1 15); do
  if dump | grep -qE 'gets it done|Log in'; then LOADED=yes; break; fi
  sleep 8
done
echo "Muse page loaded: $LOADED after $i tries"
if [ $LOADED = yes ]; then pass "The Muse sign-in page loads"; else fail "The Muse sign-in page loads"; dump | head -c 3000; echo; fi
shot 4-browser

for B in com.android.chrome org.chromium.webview_shell com.android.browser; do adb shell pm disable-user $B >/dev/null 2>&1; done
adb shell am force-stop $PKG
adb shell am start -W -n $PKG/.MainActivity >/dev/null; sleep 2; tap_open; sleep 1; shot 5-no-browser; sleep 3
T=$(top); echo "Foreground without browser: $T"
if grep -q "$PKG" <<< "$T"; then pass "Shows a message instead of crashing with no browser"; else fail "Shows a message instead of crashing with no browser"; fi

if adb logcat -b crash -d | grep -q "$PKG"; then fail "No crashes logged"; adb logcat -b crash -d | tail -60; else pass "No crashes logged"; fi
exit $FAILED
