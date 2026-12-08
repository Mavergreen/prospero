#!/bin/sh
# platform: macOS-only -- Prospero's HTTPS trust on Mavericks, with ca-certs installed
#   usage: trust-on-target.sh STAGED-TEST-DIR
#          The edge connects to real servers through the keychain's verdict (Recaulk's
#          SecTrustEvaluateWithError, mbedTLS given the keychain's anchors), and refuses a
#          certificate that ca-certs denies for TLS.
set -eu
ROOT=${1:-}
[ -n "$ROOT" ] || { echo "trust-on-target: staged test directory required -- skipping"; exit 77; }
E="$ROOT/bin/prospero_edgetest"
[ -x "$E" ] || { echo "FAIL: no prospero_edgetest in $ROOT/bin"; exit 1; }
BLOCKED=/usr/local/mavergreen/ca-certs/share/ca-certs/blocked
for u in https://huggingface.co/ https://us.aws.cdn.hf.co/ https://github.com/; do
  got="$("$E" get "$u" 2>&1)" || { echo "FAIL: $u: $got"; exit 1; }
  echo "PASS: $u: $got"
done
denied="$(ls "$BLOCKED"/*.pem 2>/dev/null | head -1)"
[ -n "$denied" ] || { echo "FAIL: ca-certs installed no denied certificate under $BLOCKED"; exit 1; }
got="$("$E" trust example.com "$denied" 2>&1)" && { echo "FAIL: $denied, which ca-certs denies, was trusted"; exit 1; }
case "$got" in
  *Deny*) echo "PASS: ca-certs' denial refuses $(basename "$denied"): $got" ;;
  *) echo "FAIL: $denied was refused, but not by the denial: $got"; exit 1 ;;
esac
