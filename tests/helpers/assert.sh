#!/bin/sh
# platform: host-agnostic
fail() { echo "FAIL: $*" >&2; exit 1; }
pass() { echo "PASS: $*"; }

