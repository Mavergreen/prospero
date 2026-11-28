#!/bin/sh
# platform: host-agnostic
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tests/helpers/assert.sh"
f="$ROOT/.github/workflows/release.yml"
grep -q 'release-${{ github.event_name.*github.run_id' "$f" || fail "release concurrency can discard a publishable run"
grep -q 'cancel-in-progress:.*pull_request' "$f" || fail "only PR runs may supersede"
grep -q 'Mavergreen/mavericks-vm@v1' "$f" || fail "release has no real Mavericks acceptance"
grep -q 'needs: \[version-check, build, vm-test, scan\]' "$f" || fail "publish does not wait for version, VM acceptance and key scan"
grep -q 'release-version.sh.*--product prospero' "$f" || fail "release does not use the declared version scheme"
grep -q 'check-release-version.sh.*--product prospero' "$f" || fail "release does not gate its derived version"
grep -q 'name: required (release)' "$f" || fail "release has no aggregate required check"
grep -q 'release-notes.sh' "$f" || fail "release does not use shared notes"
grep -q 'check-artifact-conformance.sh' "$f" || fail "release does not check artifact conformance"
grep -q 'assert-tree-clean.sh.*--record' "$f" || fail "release does not record the pre-build tree"
grep -q 'assert-tree-clean.sh"$' "$f" || fail "release does not assert the post-build tree"
pass "release is green-gated, on-target tested, signed and conformant"

