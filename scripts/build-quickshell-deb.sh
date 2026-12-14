#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
QUICKSHELL_VERSION="${QUICKSHELL_VERSION:-v0.3.2}"
OUT_DIR="${ROOT_DIR}/build/debs"
mkdir -p "${OUT_DIR}"

echo "[ubu-orm] Building quickshell ${QUICKSHELL_VERSION} .deb on official ubuntu:26.04..."
docker build \
  --load \
  --build-arg "QUICKSHELL_VERSION=${QUICKSHELL_VERSION}" \
  -f "${ROOT_DIR}/docker/Dockerfile.quickshell" \
  -t "ubu-orm-quickshell-builder:${QUICKSHELL_VERSION}" \
  "${ROOT_DIR}/docker"

docker run --rm \
  -v "${OUT_DIR}:/export" \
  "ubu-orm-quickshell-builder:${QUICKSHELL_VERSION}"

ls -lh "${OUT_DIR}"/quickshell_*.deb
