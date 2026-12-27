#!/bin/sh
# platform: host-agnostic -- validates the app and runs target binaries when the host is macOS
set -eu
APP=${1:?usage: gate.sh APP BUILD-DIR SDL3-PREFIX}
BUILD=${2:?usage: gate.sh APP BUILD-DIR SDL3-PREFIX}
SDL=${3:?usage: gate.sh APP BUILD-DIR SDL3-PREFIX}
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MAVERICKS_ROOT="$ROOT"; export MAVERICKS_ROOT
. "$ROOT/build/lib.sh"
CL="$(sh "$ROOT/build/fetch-clang22.sh")"
export LIPO="$CL/bin/llvm-lipo" OTOOL="$CL/bin/llvm-otool" NM="$CL/bin/llvm-nm" STRINGS="$CL/bin/llvm-strings"
MAIN="$APP/Contents/MacOS/prospero"
HELPER="$APP/Contents/MacOS/prospero-desktop"
[ -x "$MAIN" ] && [ -x "$HELPER" ] || { echo "gate: app lacks one or both executables" >&2; exit 1; }
MAVERICKS_DEVIATIONS_ROOT="$ROOT" sh "$SHIPYARD/assert_binary_compatible.sh" "$MAIN" "$HELPER" >&2
for bin in "$MAIN" "$HELPER"; do
  bad="$($OTOOL -L "$bin" | tail -n +2 | awk '{print $1}' | grep -v -E '^(/usr/local/mavergreen/sdl3/lib/libSDL3[.]0[.]dylib|/usr/lib/|/System/Library/Frameworks/)' || true)"
  [ -z "$bad" ] || { printf 'gate: non-system dependencies in %s:\n%s\n' "$bin" "$bad" >&2; exit 1; }
done
$OTOOL -L "$MAIN" | grep -q '/usr/local/mavergreen/sdl3/lib/libSDL3.0.dylib' || { echo "gate: main executable does not use Mavergreen SDL3" >&2; exit 1; }
for testbin in prospero_test prospero_fonttest prospero-desktop-test _deps/ariel-build/ariel_test _deps/ariel-build/ariel_fuzzcheck; do
  [ -x "$BUILD/$testbin" ] || { echo "gate: cross-test binary is missing: $testbin" >&2; exit 1; }
done
if [ "$(uname -s)" = Darwin ]; then
  DYLD_LIBRARY_PATH="$SDL/lib" "$MAIN" --version | grep -q "prospero $(upstream_version)" || { echo "gate: version output is wrong" >&2; exit 1; }
  DYLD_LIBRARY_PATH="$SDL/lib" shipyard-ctest --test-dir "$BUILD" --output-on-failure -R '^(unit|fonts|desktop_unit|ariel_unit|ariel_fuzz)$'
  echo "gate: Prospero app shape and deterministic tests clean" >&2
else
  echo "gate: Prospero app shape and cross-test binaries clean; execution is deferred to the Mavericks VM" >&2
fi

