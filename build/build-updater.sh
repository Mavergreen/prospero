#!/bin/sh
# platform: host-agnostic
#   usage: build-updater.sh VERSION   prints prospero-updater.app, built x86_64 for 10.9 by shipyard's
#          build_updater.sh with the pinned clang22; writes the cmake that built it to build-tools.txt
set -eu
MAVERICKS_ROOT="$(cd "$(dirname "$0")/.." && pwd)"; export MAVERICKS_ROOT
. "$MAVERICKS_ROOT/build/lib.sh"
VER=${1:?usage: build-updater.sh VERSION}
SRC="$(sh "$MAVERICKS_ROOT/build/fetch-prospero.sh")"
OUT="$(prospero_build_root)/updater"
rm -rf "$OUT"
mkdir -p "$OUT"
cp "$SRC/assets/prospero.icns" "$OUT/prospero.icns"
SC="$(command -v shipyard-cmake || echo /usr/local/mavergreen/bin/shipyard-cmake)"
CMAKE="$SC"; export CMAKE
app="$(sh "$SHIPYARD/build_updater.sh" --product prospero --display-name "Mavericks Prospero" \
  --confirm-title "Prospero for Mavericks updated" \
  --confirm-body "Prospero was updated. The new version will open the next time you launch it." \
  --pubkey "$MAVERICKS_ROOT/updater/ed25519_key.pub" --version "$VER" \
  --clang22-pin "$MAVERICKS_ROOT/components/clang22" --arch x86_64 --icon "$OUT/prospero.icns" \
  --out-dir "$OUT")"
printf 'updater-cmake=%s\n' "$("$SC" --version | sed -n 1p)" > "$OUT/build-tools.txt"
printf '%s\n' "$app"
