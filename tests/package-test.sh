#!/bin/sh
# platform: host-agnostic -- reads the built package with shipyard's pkg_read.sh and clang22's llvm-otool
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tests/helpers/assert.sh"
MAVERICKS_ROOT=$ROOT; export MAVERICKS_ROOT
. "$ROOT/build/lib.sh"
set -- "$ROOT"/dist/prospero-*.pkg
[ "$#" -eq 1 ] && [ -f "$1" ] || { echo "package-test: no single dist/prospero-*.pkg -- skipping"; exit 77; }
PKG=$1
T="$(mktemp -d "${TMPDIR:-/tmp}/prospero-package-test.XXXXXX")"; trap 'rm -rf "$T"' EXIT
sh "$SHIPYARD/pkg_read.sh" payload "$PKG" dev.mavergreen.prospero "$T/root" >/dev/null
APP="$T/root/Applications/Mavericks Prospero.app"
TREE="$T/root/usr/local/mavergreen/prospero"
for f in "$APP/Contents/MacOS/prospero" "$APP/Contents/MacOS/prospero-desktop" \
  "$TREE/mavergreen.plist" "$TREE/share/doc/prospero/UNLICENSE.prospero" \
  "$T/root/Library/Application Support/Mavergreen/prospero-updater.app/Contents/MacOS/prospero-updater" \
  "$T/root/Library/LaunchAgents/dev.mavergreen.prospero-updatecheck.plist"; do
  [ -f "$f" ] || fail "the package lacks ${f#"$T/root/"}"
done
OTOOL="$(sh "$ROOT/build/fetch-clang22.sh")/bin/llvm-otool"
"$OTOOL" -L "$APP/Contents/MacOS/prospero" | grep -q '/usr/local/mavergreen/sdl3/lib/libSDL3.0.dylib' \
  || fail "the packaged app does not load the installed SDL3 product"
pass "package installs the app, its updater and docs, and links the installed SDL3"
