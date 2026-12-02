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
      active=1; name=""; urls=""; hash=""; reading_urls=0
      s=$0; sub(/^.*FetchContent_Declare[ \t]*\(/, "", s); s=clean(s)
      if (s != "") { split(s, a, /[ \t]+/); name=a[1] }
      next
    }
    active {
      s=$0; sub(/[ \t]*#.*/, "", s); s=clean(s)
      if (name == "" && s != "" && s != ")") { split(s, a, /[ \t]+/); name=a[1] }
      if (s ~ /^URL[ \t]+/) { sub(/^URL[ \t]+/, "", s); reading_urls=1 }
      if (reading_urls && s ~ /^https?:\/\//) {
        count=split(s, a, /[ \t]+/)
        for (i=1; i<=count && a[i] ~ /^https?:\/\//; i++) urls=urls "\n" a[i]
        next
      }
      reading_urls=0
      if (s ~ /^URL_HASH[ \t]+SHA256=/) { sub(/^URL_HASH[ \t]+SHA256=/, "", s); hash=s }
      if (s == ")") {
        if (name == wanted && urls != "" && hash != "") { print hash urls; found=1 }
        active=0
      }
    }
    END { if (!found) exit 1 }
  ' "$1"
}

fetch_dependency() {
  record="$(pin "$1" "$2")" || { echo "fetch-deps: no complete $2 pin in $1" >&2; return 1; }
  printf '%s\n' "$record" | {
    IFS= read -r hash
    while IFS= read -r url; do
      if shipyard_fetch_verified "$url" "$hash" "$DL" "$3"; then
        printf '%s\n' "$hash"
        return 0
      fi
      # spec: Shipyard's mavericks_fetch.sh sets this reason only on download failure.
      [ -n "$shipyard_fetch_why" ] || return 1
      printf 'fetch-deps: %s: %s\n' "$url" "$shipyard_fetch_why" >&2
    done
    return 1
  }
}

archive() {
  _fd_name=$1; _fd_file=$2; _fd_decl=$3
  _fd_hash="$(fetch_dependency "$_fd_file" "$_fd_decl" "$_fd_name.archive")"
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
_fd_hash="$(fetch_dependency "$SRC/cmake/FetchWuffs.cmake" wuffs wuffs-v0.4.c)"
mkdir "$SRC/deps/wuffs"
cp "$DL/wuffs-v0.4.c" "$SRC/deps/wuffs/"
printf 'wuffs=%s\n' "$_fd_hash" >> "$SRC/deps/pins.txt"
cat "$SRC/deps/pins.txt" >&2
trap - EXIT HUP INT TERM

