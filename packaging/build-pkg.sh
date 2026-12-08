#!/bin/sh
# platform: host-agnostic
#   usage: build-pkg.sh UPDATER-APP PROSPERO-APP VERSION OUT-DIR
set -eu
UPDATER=${1:?usage: build-pkg.sh UPDATER-APP PROSPERO-APP VERSION OUT-DIR}
APP=${2:?usage: build-pkg.sh UPDATER-APP PROSPERO-APP VERSION OUT-DIR}
V=${3:?usage: build-pkg.sh UPDATER-APP PROSPERO-APP VERSION OUT-DIR}
OUTDIR=${4:?usage: build-pkg.sh UPDATER-APP PROSPERO-APP VERSION OUT-DIR}
REPO="$(cd "$(dirname "$0")/.." && pwd)"
MAVERICKS_ROOT=$REPO; export MAVERICKS_ROOT
. "$REPO/build/lib.sh"
MAIN="$APP/Contents/MacOS/prospero"
HELPER="$APP/Contents/MacOS/prospero-desktop"
[ -x "$MAIN" ] && [ -x "$HELPER" ] || { echo "build-pkg: $APP is not a complete Prospero app" >&2; exit 1; }
[ -x "$UPDATER/Contents/MacOS/prospero-updater" ] || { echo "build-pkg: no Prospero updater at $UPDATER" >&2; exit 1; }
BUILDDIR="$(dirname "$APP")"
for f in "$BUILDDIR/build-tools.txt" "$BUILDDIR/dependency-pins.txt" "$(dirname "$UPDATER")/build-tools.txt"; do
  [ -s "$f" ] || { echo "build-pkg: missing build record $f" >&2; exit 1; }
done
SDLV="$(tr -d ' \t\n' < "$REPO/components/sdl3/version")"
rm -f "$OUTDIR"/prospero-*.pkg
COPYFILE_DISABLE=1; export COPYFILE_DISABLE
work="$(mktemp -d "${TMPDIR:-/tmp}/prospero-pkg.XXXXXX")"
trap 'rm -rf "$work"' EXIT
ROOT="$work/root"
TREE="$ROOT/usr/local/mavergreen/prospero"
install -d "$TREE/share/doc/prospero" "$ROOT/Applications"
cp "$REPO/README.md" "$REPO/PROVENANCE.md" "$TREE/share/doc/prospero/"
cp "$REPO/LICENSE" "$TREE/share/doc/prospero/LICENSE.mavergreen"
cp -R "$APP" "$ROOT/Applications/Mavericks Prospero.app"
cp "$(prospero_source_dir)/UNLICENSE" "$TREE/share/doc/prospero/UNLICENSE.prospero"
find "$ROOT" -name '._*' -delete
sh "$SHIPYARD/stage_product.sh" --stage "$ROOT" --product prospero --name "Prospero for Mavericks" \
  --version "$V" --scripts-out "$work/scripts" --updater-app "$UPDATER" --requires "sdl3>=$SDLV" --requires ca-certs >&2
sh "$SHIPYARD/build_component_pkg.sh" --root "$ROOT" --identifier dev.mavergreen.prospero \
  --version "$V" --install-location / --scripts "$work/scripts" --out "$work/prospero-component.pkg" >&2
mkdir -p "$OUTDIR"
OUT="$OUTDIR/prospero-$V.pkg"
sh "$SHIPYARD/set_install_floor.sh" --identifier dev.mavergreen.prospero --title "Prospero for Mavericks" \
  --component "$work/prospero-component.pkg" --out "$OUT" --require-scripts --host-arch x86_64 >&2
set -- variant=release arch=x86_64 prefix=/Applications/Mavericks_Prospero.app pkg="prospero-$V.pkg" \
  identifier=dev.mavergreen.prospero prospero="$(upstream_version)" sdl3="$SDLV" \
  clang22="$(tr -d ' \t\n' < "$REPO/components/clang22/version")" \
  source_sha256="$(tr -d ' \t\n' < "$REPO/components/prospero/sha256")"
for f in "$BUILDDIR/build-tools.txt" "$BUILDDIR/dependency-pins.txt" "$(dirname "$UPDATER")/build-tools.txt"; do
  while IFS= read -r l; do set -- "$@" "$l"; done < "$f"
done
rm -f "$OUTDIR"/build-info-*.txt
sh "$SHIPYARD/build-info.sh" "$OUTDIR/build-info-release.txt" "$@"
printf '%s\n' "$OUT"

