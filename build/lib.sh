#!/bin/sh
# platform: host-agnostic
: "${MAVERICKS_ROOT:=$(cd "$(dirname "$0")/.." 2>/dev/null && pwd || pwd)}"
export MAVERICKS_ROOT
. "$MAVERICKS_ROOT/build/msc.sh"
. "$SHIPYARD/lib.sh"

prospero_mode() {
  case "${PROSPERO_MODE:-}" in
    '') sh "$SHIPYARD/mavericks_mode.sh" ;;
    mavericks|modern) printf '%s\n' "$PROSPERO_MODE" ;;
    *) echo "prospero_mode: PROSPERO_MODE must be mavericks or modern, not '$PROSPERO_MODE'" >&2; exit 2 ;;
  esac
}

prospero_build_root() {
  _pbr_mode="$(prospero_mode)" || return $?
  printf '%s\n' "${MAVERICKS_BUILD_ROOT:-${TMPDIR:-/tmp}/mm-build}/$(basename "$MAVERICKS_ROOT")-prospero-$_pbr_mode"
}

prospero_source_dir() {
  printf '%s\n' "$(prospero_build_root)/src/prospero-$(upstream_version)"
}

