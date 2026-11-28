#!/bin/sh
# platform: host-agnostic
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tests/helpers/assert.sh"
MAVERICKS_ROOT=$ROOT; export MAVERICKS_ROOT
. "$ROOT/build/lib.sh"
T="$(mktemp -d "${TMPDIR:-/tmp}/prospero-patch-test.XXXXXX")"; trap 'rm -rf "$T"' EXIT
SRC="$(MAVERICKS_BUILD_ROOT="$T" sh "$ROOT/build/fetch-prospero.sh")"
sh "$SHIPYARD/apply_patches.sh" "$SRC" "$ROOT/patches" >/dev/null || fail "the Mavericks patches do not apply to the verified pristine source at zero fuzz"
pass "Mavericks patches apply to the verified pristine source at zero fuzz"
