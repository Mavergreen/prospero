#!/bin/sh
# platform: host-agnostic
#   usage: fetch-deps.sh SOURCE   materializes Prospero's own SHA-256-pinned CMake dependencies under SOURCE/deps
set -eu
SRC=${1:?usage: fetch-deps.sh SOURCE}
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
. "$ROOT/build/lib.sh"
. "$SHIPYARD/mavericks_fetch.sh"
[ -f "$SRC/cmake/FetchGui.cmake" ] || { echo "fetch-deps: not a Prospero source tree: $SRC" >&2; exit 2; }
[ ! -e "$SRC/deps" ] || { echo "fetch-deps: $SRC/deps already exists" >&2; exit 1; }
DL="$(prospero_build_root 2>/dev/null || printf '%s\n' "${MAVERICKS_BUILD_ROOT:-${TMPDIR:-/tmp}/mm-build}/prospero-deps")/dependency-downloads"
mkdir -p "$DL" "$SRC/deps"
trap 'rm -rf "$SRC/deps"' EXIT HUP INT TERM

pin() {
  awk -v wanted="$2" '
    function clean(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    /FetchContent_Declare[ \t]*\(/ {
      active=1; name=""; url=""; hash=""
      s=$0; sub(/^.*FetchContent_Declare[ \t]*\(/, "", s); s=clean(s)
      if (s != "") { split(s, a, /[ \t]+/); name=a[1] }
      next
    }
    active {
      s=$0; sub(/[ \t]*#.*/, "", s); s=clean(s)
      if (name == "" && s != "" && s != ")") { split(s, a, /[ \t]+/); name=a[1] }
      if (s ~ /^URL[ \t]+https?:/ && url == "") { split(s, a, /[ \t]+/); url=a[2] }
      if (s ~ /^URL_HASH[ \t]+SHA256=/) { sub(/^URL_HASH[ \t]+SHA256=/, "", s); hash=s }
      if (s == ")") {
        if (name == wanted && url != "" && hash != "") { print url "|" hash; found=1 }
        active=0
      }
    }
    END { if (!found) exit 1 }
  ' "$1"
}

archive() {
  _fd_name=$1; _fd_file=$2; _fd_decl=$3
  _fd_record="$(pin "$_fd_file" "$_fd_decl")" || { echo "fetch-deps: no complete $_fd_decl pin in $_fd_file" >&2; exit 1; }
  _fd_url=${_fd_record%%|*}; _fd_hash=${_fd_record#*|}
  shipyard_fetch_verified "$_fd_url" "$_fd_hash" "$DL" "$_fd_name.archive"
  _fd_unpack="$(mktemp -d "${TMPDIR:-/tmp}/prospero-$_fd_name.XXXXXX")"
  tar -xf "$DL/$_fd_name.archive" -C "$_fd_unpack"
  set -- "$_fd_unpack"/*
  [ "$#" -eq 1 ] && [ -d "$1" ] || { echo "fetch-deps: $_fd_name archive has no single root" >&2; exit 1; }
  mv "$1" "$SRC/deps/$_fd_name"
  rm -rf "$_fd_unpack"
  printf '%s=%s\n' "$_fd_name" "$_fd_hash" >> "$SRC/deps/pins.txt"
}

archive imgui "$SRC/cmake/FetchGui.cmake" imgui
archive md4c "$SRC/cmake/FetchGui.cmake" md4c
archive freetype "$SRC/cmake/FetchGui.cmake" freetype
archive mbedtls "$SRC/cmake/FetchNet.cmake" mbedtls
archive cpp-httplib "$SRC/cmake/FetchNet.cmake" cpp-httplib
archive unabashed "$SRC/cmake/FetchUnabashed.cmake" unabashed
sh "$SHIPYARD/apply_patches.sh" "$SRC/deps/unabashed" "$ROOT/patches/unabashed" >&2
_fd_record="$(pin "$SRC/cmake/FetchWuffs.cmake" wuffs)" || { echo "fetch-deps: no complete wuffs pin" >&2; exit 1; }
_fd_url=${_fd_record%%|*}; _fd_hash=${_fd_record#*|}
shipyard_fetch_verified "$_fd_url" "$_fd_hash" "$DL" wuffs-v0.4.c
mkdir "$SRC/deps/wuffs"
cp "$DL/wuffs-v0.4.c" "$SRC/deps/wuffs/"
printf 'wuffs=%s\n' "$_fd_hash" >> "$SRC/deps/pins.txt"
cat "$SRC/deps/pins.txt" >&2
trap - EXIT HUP INT TERM

