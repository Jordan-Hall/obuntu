#!/usr/bin/env bash
# Assemble the marketing site with the in-browser Obuntu demo.
#
#   scripts/build-site.sh [OUT_DIR]        default: build/site
#
# OUT_DIR/index.html          the landing page (site/index.html)
# OUT_DIR/try/obuntu.ext4     Ubuntu 26.04.1 arm64 + the Obuntu CLI (site/try/build-image.sh)
# OUT_DIR/try/vendor/...      unkernel (Linux on WebAssembly) and xterm.js, pinned from npm
#
# SKIP_IMAGE=1 reuses build/try/obuntu.ext4 when it exists.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:-${ROOT_DIR}/build/site}"
CACHE="${ROOT_DIR}/build/try-cache/npm"

UNKERNEL_VERSION="0.3.0-261211-8c60aa6"
XTERM_VERSION="6.0.0"
XTERM_FIT_VERSION="0.11.0"

mkdir -p "$OUT/try/vendor" "$CACHE"
cp "$ROOT_DIR/site/index.html" "$OUT/index.html"

fetch() { # name version -> extracted dir
  local name=$1 ver=$2 dir="$CACHE/${1//\//-}-$2"
  if [ ! -d "$dir/package" ]; then
    mkdir -p "$dir"
    (cd "$dir" && npm pack --silent "$name@$ver" >/dev/null && tar -xzf ./*.tgz)
  fi
  echo "$dir/package"
}

uk=$(fetch unkernel "$UNKERNEL_VERSION")
rm -rf "$OUT/try/vendor/unkernel" && mkdir -p "$OUT/try/vendor/unkernel/_chunks"
cp "$uk"/dist/{web.mjs,virgl.mjs,unkernel.wasm,virgl.wasm,kwvk-naga.wasm} "$OUT/try/vendor/unkernel/"
cp "$uk"/dist/_chunks/*.mjs "$OUT/try/vendor/unkernel/_chunks/"
rm -f "$OUT/try/vendor/unkernel/_chunks/"{node,cli-imports}.mjs
cp "$uk"/{LICENSE,LICENSE-MIT,THIRD-PARTY.md} "$OUT/try/vendor/unkernel/"

xt=$(fetch @xterm/xterm "$XTERM_VERSION")
fit=$(fetch @xterm/addon-fit "$XTERM_FIT_VERSION")
rm -rf "$OUT/try/vendor/xterm" && mkdir -p "$OUT/try/vendor/xterm"
cp "$xt/lib/xterm.mjs" "$xt/css/xterm.css" "$fit/lib/addon-fit.mjs" "$OUT/try/vendor/xterm/"
cp "$xt/LICENSE" "$OUT/try/vendor/xterm/LICENSE"

if [ "${SKIP_IMAGE:-0}" != 1 ] || [ ! -f "$ROOT_DIR/build/try/obuntu.ext4" ]; then
  "$ROOT_DIR/site/try/build-image.sh"
fi
cp "$ROOT_DIR/build/try/obuntu.ext4" "$OUT/try/obuntu.ext4"
du -sh "$OUT"
