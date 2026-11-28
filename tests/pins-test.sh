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
for f in components/clang22/version components/sdl3/version; do
  case "$(tr -d ' \t\n' < "$ROOT/$f")" in
    *[!0-9.]*-mavericks.*|*-mavericks.*[!0-9]*|'') fail "$f is not an <upstream>-mavericks.N release" ;;
    *-mavericks.*) ;;
    *) fail "$f is not an <upstream>-mavericks.N release" ;;
  esac
done
pass "source and product pins are well formed"
