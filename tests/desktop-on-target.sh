#!/bin/sh
# platform: macOS-only -- Prospero's desktop helper on Mavericks, in a login session
#   usage: desktop-on-target.sh HELPER
#          The desktop tool's helper sees the screen and starts applications on 10.9,
#          which predates the ScreenCaptureKit and NSWorkspaceOpenConfiguration it uses;
#          given Accessibility, it raises windows and its input reaches them. Each input
#          is checked by its effect (copied back, or seen), not by the helper's reply.
#          It types into a TextEdit of its own, so it skips that if TextEdit is running.
set -eu
H=${1:-}
[ -n "$H" ] || { echo "desktop-on-target: prospero-desktop path required -- skipping"; exit 77; }
[ -x "$H" ] || { echo "FAIL: no prospero-desktop at $H"; exit 1; }
t="$(mktemp -d "${TMPDIR:-/tmp}/prospero-desktop.XXXXXX")"; trap 'rm -rf "$t"' EXIT INT TERM

png_size() {
  sig="$(od -An -tx1 -N8 "$1" | tr -d ' \n')"
  [ "$sig" = 89504e470d0a1a0a ] || return 1
  od -An -tu1 -j16 -N8 "$1" | awk '{ printf "%d %d\n", (($1*256+$2)*256+$3)*256+$4, (($5*256+$6)*256+$7)*256+$8 }'
}

"$H" shot screen > "$t/screen.png" 2> "$t/err" || { cat "$t/err"; echo "FAIL: shot screen"; exit 1; }
size="$(png_size "$t/screen.png")" || { echo "FAIL: shot screen wrote no PNG"; exit 1; }
set -- $size
[ "$1" -gt 0 ] && [ "$2" -gt 0 ] || { echo "FAIL: shot screen is ${1}x$2"; exit 1; }
echo "PASS: shot screen is a ${1}x$2 PNG"

"$H" shot -s 100 0 screen 0 0 50 40 > "$t/part.png" 2> "$t/err" || { cat "$t/err"; echo "FAIL: shot of a rectangle"; exit 1; }
size="$(png_size "$t/part.png")" || { echo "FAIL: shot of a rectangle wrote no PNG"; exit 1; }
set -- $size
[ "$1" -gt 0 ] && [ "$1" -le 100 ] && [ "$2" -gt 0 ] && [ "$2" -le 100 ] \
  || { echo "FAIL: shot of a rectangle fitted to 100 is ${1}x$2"; exit 1; }
echo "PASS: shot of a rectangle, fitted to 100, is a ${1}x$2 PNG"

pid="$("$H" run /Applications/Calculator.app 2> "$t/err")" || { cat "$t/err"; echo "FAIL: run Calculator.app"; exit 1; }
case "$pid" in ''|*[!0-9]*) echo "FAIL: run Calculator.app printed '$pid', not a pid"; exit 1 ;; esac
kill -0 "$pid" 2>/dev/null || { echo "FAIL: Calculator (pid $pid) is not running"; exit 1; }
trap 'kill "$pid" 2>/dev/null; rm -rf "$t"' EXIT INT TERM
echo "PASS: run started Calculator.app as pid $pid"

# raise: what is frontmost is the second column of 'list active'
front() { "$H" list active 2>/dev/null | awk -F'\t' '$5 != "Dock" { print $2; exit }'; }
if ! "$H" access | grep -q '^accessibility.granted'; then
  echo "SKIP: raise and input -- the helper lacks Accessibility"; exit 0
elif ! "$H" wait -t 10 "pid=$pid" > /dev/null; then
  echo "FAIL: Calculator (pid $pid) showed no window"; exit 1
else
  "$H" raise class=Finder > /dev/null 2>&1 || :
  "$H" raise "pid=$pid" 2> "$t/err" || { cat "$t/err"; echo "FAIL: raise Calculator"; exit 1; }
  [ "$(front)" = "$pid" ] || { echo "FAIL: after raise, pid $(front) is frontmost, not $pid"; exit 1; }
  echo "PASS: raise brought Calculator to the front"
fi

# --serve, as Prospero runs it: frames of a little-endian u32 length and
# NUL-ended arguments; a reply is a u32 length, a status byte, then text
frame() {
  body="$(printf '%s\\000' "$@")"
  n="$(printf "$body" | wc -c | tr -d ' ')"
  printf "\\$(printf %03o $((n & 255)))\\$(printf %03o $((n >> 8 & 255)))\\000\\000$body"
}
{ frame hello; frame list "pid=$pid"; } | "$H" --serve > "$t/serve" 2> "$t/err" \
  || { cat "$t/err"; echo "FAIL: --serve"; exit 1; }
[ "$(od -An -tu1 -j4 -N1 "$t/serve" | tr -d ' ')" = 0 ] \
  && grep -q 'prospero-desktop 1 macos points' "$t/serve" && grep -q Calculator "$t/serve" \
  || { od -c "$t/serve" | head; echo "FAIL: --serve hello and list"; exit 1; }
echo "PASS: --serve answers hello and list"

"$H" wait -idle -t 10 "pid=$pid" > /dev/null || { echo "FAIL: wait -idle Calculator"; exit 1; }
copied() { pbcopy < /dev/null; "$H" key "$1" cmd+c > /dev/null; sleep 1; pbpaste; }
"$H" key "pid=$pid" escape 2 + 3 = > /dev/null || { echo "FAIL: key to Calculator"; exit 1; }
got="$(copied "pid=$pid")"
[ "$got" = 5 ] || { echo "FAIL: Calculator, keyed 2+3=, shows '$got'"; exit 1; }
echo "PASS: wait -idle, and key: Calculator, keyed 2+3=, shows 5"

if pgrep -x TextEdit > /dev/null; then
  echo "SKIP: TextEdit input -- TextEdit is running; quit it first"; exit 0
fi
te="$("$H" run /Applications/TextEdit.app -NSShowAppCentricOpenPanelInsteadOfUntitledFile NO \
  -ApplePersistenceIgnoreState YES 2> "$t/err")" || { cat "$t/err"; echo "FAIL: run TextEdit"; exit 1; }
trap 'kill "$pid" "$te" 2>/dev/null; rm -rf "$t"' EXIT INT TERM
"$H" wait -t 20 "pid=$te" > "$t/win" || { echo "FAIL: TextEdit showed no window"; exit 1; }
W="hwnd=$(cut -f1 "$t/win" | head -1)"
sleep 1

"$H" move "$W" 100 100 600 400 > /dev/null || { echo "FAIL: move"; exit 1; }
[ "$("$H" list "$W" | cut -f3,4)" = "$(printf '100,100\t600x400')" ] \
  || { "$H" list "$W"; echo "FAIL: move did not put TextEdit at 100,100, 600x400"; exit 1; }
echo "PASS: move"

"$H" type "$W" "Hello from Prospero" > /dev/null && "$H" key "$W" cmd+a > /dev/null \
  || { echo "FAIL: type"; exit 1; }
got="$(copied "$W")"
[ "$got" = "Hello from Prospero" ] || { echo "FAIL: typed text copies back as '$got'"; exit 1; }
echo "PASS: type: the document holds what was typed"

# The ruler and toolbar put the first line at y 87; "from" spans x 36-56
"$H" click "$W" 300 300 > /dev/null && "$H" dclick "$W" 45 87 > /dev/null \
  || { echo "FAIL: click, dclick"; exit 1; }
got="$(copied "$W")"
[ "$got" = from ] || { echo "FAIL: dclick on 'from' selected '$got'"; exit 1; }
echo "PASS: click, dclick: a double click selects the word"

"$H" rclick "$W" 300 200 > /dev/null || { echo "FAIL: rclick"; exit 1; }
sleep 1
"$H" list -a "pid=$te" 2>/dev/null | awk -F'\t' -v x=400 -v y=300 \
  '{ split($3, o, ","); if (o[1] >= x - 8 && o[1] <= x + 8 && o[2] >= y - 8 && o[2] <= y + 8) f = 1 } END { exit !f }' \
  || { "$H" list -a "pid=$te"; echo "FAIL: rclick opened no menu at the point"; exit 1; }
"$H" key "$W" escape > /dev/null
echo "PASS: rclick: a context menu opens at the point"

"$H" key "$W" cmd+down > /dev/null
seq 1 80 | "$H" type "$W" - > /dev/null || { echo "FAIL: type from standard input"; exit 1; }
"$H" shot "$W" 0 80 100 50 | cksum > "$t/top0"
"$H" wheel "$W" 300 250 5 > /dev/null || { echo "FAIL: wheel"; exit 1; }
sleep 1
"$H" shot "$W" 0 80 100 50 | cksum > "$t/top1"
! cmp -s "$t/top0" "$t/top1" || { echo "FAIL: wheel did not scroll the document"; exit 1; }
echo "PASS: type from standard input, wheel: the document scrolls"

"$H" hover "$W" 50 10 > /dev/null && "$H" drag "$W" 300 10 500 110 > /dev/null \
  || { echo "FAIL: hover, drag"; exit 1; }
sleep 1
[ "$("$H" list "$W" | cut -f3)" = 300,200 ] \
  || { "$H" list "$W"; echo "FAIL: drag by the title bar did not move TextEdit to 300,200"; exit 1; }
echo "PASS: hover, drag: the window follows its title bar"

"$H" close "$W" > /dev/null || { echo "FAIL: close"; exit 1; }
sleep 1
"$H" key "$W" cmd+backspace > /dev/null   # the save sheet's Delete
"$H" wait -gone -t 10 "$W" > /dev/null || { echo "FAIL: close left TextEdit's document open"; exit 1; }
echo "PASS: close, wait -gone: the document closed, unsaved"
