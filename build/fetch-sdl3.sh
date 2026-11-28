#!/bin/sh
# platform: host-agnostic
#   usage: fetch-sdl3.sh   prints the verified SDL3 product prefix used for linking
set -eu
MAVERICKS_ROOT="${MAVERICKS_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"; export MAVERICKS_ROOT
. "$MAVERICKS_ROOT/build/lib.sh"
V="$(tr -d ' \t\n' < "$MAVERICKS_ROOT/components/sdl3/version")"
if [ -n "${PROSPERO_DEV_SDL3_PREFIX:-}" ]; then
  PREFIX=$PROSPERO_DEV_SDL3_PREFIX
else
  PREFIX="$(sh "$SHIPYARD/fetch_product_pkg.sh" sdl3 "$V" "$(prospero_build_root)/sdl3-$V")"
fi
[ -f "$PREFIX/lib/libSDL3.0.dylib" ] || { echo "fetch-sdl3: $PREFIX lacks lib/libSDL3.0.dylib" >&2; exit 1; }
[ -f "$PREFIX/lib/cmake/SDL3/SDL3Config.cmake" ] || { echo "fetch-sdl3: $PREFIX lacks SDL3 CMake metadata" >&2; exit 1; }
printf '%s\n' "$PREFIX"

