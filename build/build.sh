#!/bin/sh
# platform: host-agnostic -- cross-builds Prospero for x86_64 Mac OS X 10.9
set -eu
MAVERICKS_ROOT="${MAVERICKS_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"; export MAVERICKS_ROOT
. "$MAVERICKS_ROOT/build/lib.sh"
ROOT="$(prospero_build_root)"
SRC="$(sh "$MAVERICKS_ROOT/build/fetch-prospero.sh")"
sh "$SHIPYARD/apply_patches.sh" "$SRC" "$MAVERICKS_ROOT/patches" >&2
sh "$MAVERICKS_ROOT/build/fetch-deps.sh" "$SRC" >&2
SDL="$(sh "$MAVERICKS_ROOT/build/fetch-sdl3.sh")"
CL="$(sh "$MAVERICKS_ROOT/build/fetch-clang22.sh")"
if [ "$(uname -s)" = Linux ]; then
  SC="$(command -v cmake)" || { echo "build: no cmake on PATH" >&2; exit 1; }
else
  SC="$(command -v shipyard-cmake || echo /usr/local/mavergreen/bin/shipyard-cmake)"
fi
SY="$(dirname "$SHIPYARD")"
BUILD="$ROOT/build"
rm -rf "$BUILD"
"$SC" -S "$SRC" -B "$BUILD" -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE="$SY/MavericksToolchain.cmake" \
  -DMavericksShipyard_DIR="$SY" \
  -DMAVERICKS_REQUIRE_APPLECLANG=OFF \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_OSX_ARCHITECTURES=x86_64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=10.9 \
  -DCMAKE_C_COMPILER="$CL/bin/clang" \
  -DCMAKE_CXX_COMPILER="$CL/bin/clang++" \
  -DCMAKE_C_COMPILER_TARGET=x86_64-apple-macos10.9 \
  -DCMAKE_CXX_COMPILER_TARGET=x86_64-apple-macos10.9 \
  -DCMAKE_C_COMPILER_AR="$CL/bin/llvm-ar" \
  -DCMAKE_CXX_COMPILER_AR="$CL/bin/llvm-ar" \
  -DCMAKE_C_COMPILER_RANLIB="$CL/bin/llvm-ranlib" \
  -DCMAKE_CXX_COMPILER_RANLIB="$CL/bin/llvm-ranlib" \
  -DCMAKE_AR="$CL/bin/llvm-ar" \
  -DCMAKE_RANLIB="$CL/bin/llvm-ranlib" \
  -DCMAKE_EXE_LINKER_FLAGS="-L$CL/lib -Wl,-hidden-lrecaulk" \
  -DPROSPERO_DEPS=FETCH \
  -DPROSPERO_CROSS_TESTS=ON \
  -DPROSPERO_SDL3_LOCAL=ON \
  -DSDL3_DIR="$SDL/lib/cmake/SDL3" \
  -DPROSPERO_BUNDLE_ID=dev.mavergreen.prospero >&2
"$SC" --build "$BUILD" -- -j"$(sysctl -n hw.ncpu 2>/dev/null || echo 2)" >&2
cp "$SRC/deps/pins.txt" "$BUILD/dependency-pins.txt"
sh "$MAVERICKS_ROOT/build/build-tools.sh" "$BUILD" prospero > "$BUILD/build-tools.txt"
sh "$MAVERICKS_ROOT/build/gate.sh" "$BUILD/Prospero.app" "$BUILD" "$SDL" >&2
printf '%s\n' "$BUILD/Prospero.app"

