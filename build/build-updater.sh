#!/bin/sh
# platform: host-agnostic
#   usage: build-updater.sh VERSION   prints prospero-updater.app built for x86_64 Mac OS X 10.9
set -eu
MAVERICKS_ROOT="$(cd "$(dirname "$0")/.." && pwd)"; export MAVERICKS_ROOT
. "$MAVERICKS_ROOT/build/lib.sh"
VER=${1:?usage: build-updater.sh VERSION}
SRC="$(sh "$MAVERICKS_ROOT/build/fetch-prospero.sh")"
if [ "$(uname -s)" = Linux ]; then
  SC="$(command -v cmake)" || { echo "build-updater: no cmake on PATH" >&2; exit 1; }
else
  SC="$(command -v shipyard-cmake || echo /usr/local/mavergreen/bin/shipyard-cmake)"
fi
SY="$(dirname "$SHIPYARD_SCRIPTS")"
CL="$(sh "$MAVERICKS_ROOT/build/fetch-clang22.sh")"
export LIPO="$CL/bin/llvm-lipo" OTOOL="$CL/bin/llvm-otool" NM="$CL/bin/llvm-nm" STRINGS="$CL/bin/llvm-strings"
W="$(prospero_build_root)"
rm -rf "$W/updater"
"$SC" -S "$MAVERICKS_ROOT" -B "$W/updater" -DCMAKE_TOOLCHAIN_FILE="$SY/MavericksToolchain.cmake" \
  -DMavericksShipyard_DIR="$SY" -DCMAKE_OSX_ARCHITECTURES=x86_64 \
  -DCMAKE_OBJC_COMPILER="$CL/bin/clang" -DCMAKE_OBJC_COMPILER_TARGET=x86_64-apple-macos10.9 \
  -DCMAKE_OBJC_FLAGS=--no-default-config \
  -DCMAKE_EXE_LINKER_FLAGS="-fuse-ld=lld --ld-path=$CL/bin/ld64.lld" \
  -DPKG_VERSION="$VER" -DUPDATER_ICON="$SRC/assets/prospero.icns" >&2
"$SC" --build "$W/updater" >&2
sh "$MAVERICKS_ROOT/build/build-tools.sh" "$W/updater" updater > "$W/updater/build-tools.txt"
printf '%s\n' "$W/updater/prospero-updater.app"

