#!/bin/sh
# platform: host-agnostic
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tests/helpers/assert.sh"
f="$ROOT/.github/renovate.json"
grep -q 'skeeto/prospero' "$f" || fail "Renovate does not track Prospero"
grep -q 'Mavergreen/clang-22' "$f" || fail "Renovate does not track clang22"
grep -q 'Mavergreen/sdl3' "$f" || fail "Renovate does not track SDL3"
[ "$(grep -c 'versioningTemplate.*mavericks' "$f")" -eq 2 ] || fail "Mavergreen release pins need suffix-aware versioning"
! grep -q 'ignoreTests' "$f" || fail "Renovate must inherit the green-build gate"
pass "Renovate tracks upstream and both Mavergreen ingredients"

