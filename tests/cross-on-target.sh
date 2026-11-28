#!/bin/sh
# platform: macOS-only -- runs Linux-cross-built deterministic test programs on Mavericks
set -eu
ROOT=${1:-}
[ -n "$ROOT" ] || { echo "cross-on-target: staged test directory required -- skipping"; exit 77; }
ROOT="$(cd "$ROOT" && pwd -P)"
for name in prospero_test prospero_fonttest prospero-desktop-test ariel_test ariel_fuzzcheck; do
  [ -x "$ROOT/bin/$name" ] || { echo "cross-on-target: missing $name" >&2; exit 1; }
done
"$ROOT/bin/prospero_test"
"$ROOT/bin/prospero_fonttest"
"$ROOT/bin/prospero-desktop-test"
(
  cd "$ROOT/ariel-tests"
  set -- grapheme.txt emoji.txt
  for f in ./*.test ./vterm/*.test ./rec/*.vt; do
    [ -f "$f" ] && set -- "$@" "$f"
  done
  "$ROOT/bin/ariel_test" "$@"
)
[ $? -eq 0 ] || exit 1
for f in "$ROOT"/ariel-tests/fuzz/*; do
  [ -f "$f" ] || continue
  "$ROOT/bin/ariel_fuzzcheck" < "$f"
done
echo "PASS: Linux-cross-built deterministic tests run on Mavericks"
