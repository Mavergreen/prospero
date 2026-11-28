#!/bin/sh
# platform: host-agnostic
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/tests/helpers/assert.sh"
f="$ROOT/build/build.sh"
grep -q -- '-DCMAKE_OSX_ARCHITECTURES=x86_64' "$f" || fail "build does not pin x86_64"
grep -q -- '-DCMAKE_OSX_DEPLOYMENT_TARGET=10.9' "$f" || fail "build does not pin the 10.9 floor"
grep -q -- '-DPROSPERO_SDL3_LOCAL=ON' "$f" || fail "build does not select the external SDL3 product"
grep -q -- '-DPROSPERO_CROSS_TESTS=ON' "$f" || fail "build does not produce tests for execution on Mavericks"
grep -q -- '-DSDL3_DIR=' "$f" || fail "build does not pass SDL3 CMake metadata"
grep -q -- '-DPROSPERO_BUNDLE_ID=dev.mavergreen.prospero' "$f" || fail "build does not set the registered bundle id"
grep -q -- '-DCMAKE_AR=.*llvm-ar' "$f" || fail "build can fall back to the Command Line Tools archiver"
grep -q -- '-DCMAKE_RANLIB=.*llvm-ranlib' "$f" || fail "build can fall back to the Command Line Tools indexer"
grep -q 'apply_patches.sh' "$f" || fail "build does not use Shipyard's strict patch applicator"
grep -q 'fetch-deps.sh' "$f" || fail "build does not prefetch upstream dependencies"
grep -q 'uname -s.*Linux' "$f" || fail "build does not select ordinary CMake on Linux"
pass "build contract supports Linux and pins Mavericks, clang22, external SDL3 and strict patches"

