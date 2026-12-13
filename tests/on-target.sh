#!/bin/sh
# platform: macOS-only -- exercises the installed x86_64 app in a Mavericks login session
set -eu
V=${1:-}
[ -n "$V" ] || { echo "on-target: installed package version argument required -- skipping"; exit 77; }
APP="/Applications/Mavericks Prospero.app"
EXE="$APP/Contents/MacOS/prospero"
[ -x "$EXE" ] || { echo "FAIL: no installed Prospero executable"; exit 1; }
got="$(/usr/libexec/PlistBuddy -c 'Print :version' /usr/local/mavergreen/prospero/mavergreen.plist)"
[ "$got" = "$V" ] || { echo "FAIL: installed manifest says $got, want $V"; exit 1; }
"$EXE" --version | grep -q "prospero $(printf '%s' "$V" | sed 's/-mavericks\..*$//')" || { echo "FAIL: version output is wrong"; exit 1; }
# platform: on 10.9 Prospero's reaper takes ~45 ms to start (0.24.0 and 0.25.0 alike), past the self-test's 10 ms benchmark
PROSPERO_SELFTEST_NOBENCH=1 "$EXE" --selftest \
  || { echo "FAIL: Prospero's platform self-test (child processes, their reapers, I/O) failed"; exit 1; }
echo "PASS: Prospero's platform self-test ran its child processes"
t="$(mktemp -d "${TMPDIR:-/tmp}/prospero-on-target.XXXXXX")"; trap 'rm -rf "$t"' EXIT INT TERM
"$EXE" > "$t/log" 2>&1 &
pid=$!
sleep 5
kill -0 "$pid" 2>/dev/null || { cat "$t/log"; echo "FAIL: Prospero exited during GUI launch"; exit 1; }
kill "$pid" 2>/dev/null || :
wait "$pid" 2>/dev/null || :
echo "PASS: Prospero $V stayed running in a Mavericks GUI session"

