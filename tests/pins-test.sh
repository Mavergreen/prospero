#!/bin/sh
# platform: host-agnostic
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tests/helpers/assert.sh"
for f in components/prospero/sha256 components/clang22/version components/sdl3/version; do
  [ -s "$ROOT/$f" ] || fail "$f is empty"
done
sha="$(tr -d ' \t\n' < "$ROOT/components/prospero/sha256")"
case "$sha" in *[!0-9a-f]*|'') fail "Prospero SHA-256 is malformed" ;; esac
[ "${#sha}" -eq 64 ] || fail "Prospero SHA-256 is not 64 hex characters"
grep -q 'components/prospero/sha256' "$ROOT/.github/workflows/pins-bot.yml" || fail "pins bot does not write the source digest"
grep -q 'components/clang22/version' "$ROOT/.github/workflows/repackage-on-ingredient-bump.yml" || fail "clang22 bump does not repackage"
grep -q 'components/sdl3/version' "$ROOT/.github/workflows/repackage-on-ingredient-bump.yml" || fail "SDL3 bump does not repackage"
pass "source and product pins are well formed and automated"

