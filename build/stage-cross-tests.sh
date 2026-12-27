#!/bin/sh
# platform: host-agnostic
#   usage: stage-cross-tests.sh BUILD-DIR OUT-DIR
#          Stages the cross-built deterministic tests and their Ariel fixtures for a Mavericks VM.
set -eu
BUILD=${1:?usage: stage-cross-tests.sh BUILD-DIR OUT-DIR}
OUT=${2:?usage: stage-cross-tests.sh BUILD-DIR OUT-DIR}
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MAVERICKS_ROOT=$ROOT; export MAVERICKS_ROOT
. "$ROOT/build/lib.sh"
SRC="$(prospero_source_dir)"
rm -rf "$OUT"
mkdir -p "$OUT/bin"
for rel in prospero_test prospero_fonttest prospero-desktop-test prospero_edgetest _deps/ariel-build/ariel_test _deps/ariel-build/ariel_fuzzcheck; do
  [ -x "$BUILD/$rel" ] || { echo "stage-cross-tests: missing $BUILD/$rel" >&2; exit 1; }
  cp "$BUILD/$rel" "$OUT/bin/${rel##*/}"
done
cp -R "$SRC/deps/ariel/tests" "$OUT/ariel-tests"
find "$OUT" -name '._*' -delete
printf '%s\n' "$OUT"
