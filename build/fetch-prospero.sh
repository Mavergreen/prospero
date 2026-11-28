#!/bin/sh
# platform: host-agnostic
#   usage: fetch-prospero.sh [VERSION]   verifies and freshly extracts the pinned tag archive
set -eu
MAVERICKS_ROOT="${MAVERICKS_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"; export MAVERICKS_ROOT
. "$MAVERICKS_ROOT/build/lib.sh"
. "$SHIPYARD/mavericks_fetch.sh"
V="${1:-$(upstream_version)}"
EXPECTED="${PROSPERO_SOURCE_SHA256:-$(tr -d ' \t\n' < "$MAVERICKS_ROOT/components/prospero/sha256")}"
case "$EXPECTED" in *[!0-9a-f]*|'') echo "fetch-prospero: invalid SHA-256" >&2; exit 2 ;; esac
[ "${#EXPECTED}" -eq 64 ] || { echo "fetch-prospero: invalid SHA-256 length" >&2; exit 2; }
ROOT="$(prospero_build_root)"
DL="$ROOT/dl"
SRCROOT="$ROOT/src"
SRC="$SRCROOT/prospero-$V"
URL="${PROSPERO_SOURCE_BASE:-https://github.com/skeeto/prospero/archive/refs/tags}/v$V.tar.gz"
mkdir -p "$DL"
EXTRACT="$(shipyard_fetch_extract "$URL" "$EXPECTED" "$DL" "prospero-v$V.tar.gz")"
set -- "$EXTRACT"/*
[ "$#" -eq 1 ] && [ -f "$1/CMakeLists.txt" ] || { echo "fetch-prospero: archive has no single source root" >&2; exit 1; }
rm -rf "$SRCROOT"
mkdir -p "$SRCROOT"
mv "$1" "$SRC"
rm -rf "$EXTRACT"
[ -f "$SRC/assets/prospero.icns" ] || { echo "fetch-prospero: archive lacks Prospero's icon" >&2; exit 1; }
printf '%s\n' "$SRC"

