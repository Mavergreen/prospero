#!/bin/sh
# platform: host-agnostic
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tests/helpers/assert.sh"
f="$ROOT/packaging/build-pkg.sh"
grep -q 'stage_product.sh' "$f" || fail "package does not use stage_product.sh"
grep -q -- '--requires "sdl3>=$SDLV"' "$f" || fail "package does not require its pinned SDL3 runtime"
grep -q 'Applications/Mavericks Prospero.app' "$f" || fail "package does not install the Mavergreen display-name app"
grep -q 'set_install_floor.sh' "$f" || fail "package does not create a product archive with the install floor"
grep -q 'no-standalone:prospero:' "$ROOT/INGREDIENTS.md" || fail "external SDL3 makes a standalone archive misleading and needs a scoped declaration"
grep -q 'dev.mavergreen.prospero' "$f" || fail "package identifier is missing"
grep -q '^prospero dev.mavergreen.prospero prospero$' "$ROOT/tests/fixtures/product-names" || fail "registry contract is missing Prospero"
grep -q '^sdl3 dev.mavergreen.sdl3 sdl3$' "$ROOT/tests/fixtures/product-names" || fail "registry contract is missing SDL3"
pass "package owns one product tree, one app and a pinned SDL3 requirement"

