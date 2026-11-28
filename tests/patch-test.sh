#!/bin/sh
# platform: host-agnostic
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tests/helpers/assert.sh"
MAVERICKS_ROOT=$ROOT; export MAVERICKS_ROOT
SRC="$(sh "$ROOT/build/fetch-prospero.sh")"
(cd "$SRC" && patch --dry-run -p1 -F 0 < "$ROOT/patches/mavericks.patch") >/dev/null || fail "Mavericks patch does not apply at zero fuzz"
grep -q 'PROSPERO_SDL3_LOCAL' "$ROOT/patches/mavericks.patch" || fail "patch does not separate SDL3 from bundled dependencies"
grep -q '__ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__ <= 1090' "$ROOT/patches/mavericks.patch" || fail "attention tolerance is not scoped to Mavericks"
pass "Mavericks patch applies to the verified pristine source at zero fuzz"

