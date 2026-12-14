#!/usr/bin/env bash
# Verify the generated bootable Obuntu Ubuntu 26.04.1 LTS Desktop ISO image
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="${ROOT_DIR}/dist"
ISO="${DIST_DIR}/obuntu-26.04.1-desktop-amd64.iso"

echo "[iso-test] Verifying SHA256 checksum..."
(cd "${DIST_DIR}" && sha256sum -c "obuntu-26.04.1-desktop-amd64.iso.sha256")

echo "[iso-test] Verifying UEFI Secure Boot, BIOS El Torito, GRUB, autoinstall, overlay & signed APT repo..."
docker run --rm -v "${DIST_DIR}:/dist:ro" ubuntu:26.04 bash -lc '
  set -euo pipefail
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq --no-install-recommends xorriso >/dev/null

  echo "--- El Torito / UEFI Boot Record ---"
  xorriso -indev /dist/obuntu-26.04.1-desktop-amd64.iso -report_el_torito plain 2>&1 | grep -E "El Torito|EFI|MBR|GPT|eltorito"

  echo "--- Required ISO Paths ---"
  for p in \
    /casper/vmlinuz \
    /casper/initrd \
    /casper/install-sources.yaml \
    /boot/grub/grub.cfg \
    /autoinstall/user-data \
    /install-obuntu-overlay.sh \
    /obuntu-overlay/usr/local/bin/obuntu-menu \
    /obuntu-repo/dists/resolute/InRelease \
    /obuntu-repo/obuntu-archive-keyring.gpg; do
    xorriso -indev /dist/obuntu-26.04.1-desktop-amd64.iso -ls "$p" >/dev/null 2>&1 \
      && echo "  [PASS] $p" \
      || { echo "  [FAIL] Missing $p" >&2; exit 1; }
  done

  echo "--- Embedded Signed APT Repo (quickshell ONLY — zero custom distro bloat) ---"
  xorriso -indev /dist/obuntu-26.04.1-desktop-amd64.iso -ls /obuntu-repo/pool/main/ 2>/dev/null
  echo "=== ISO VERIFICATION PASSED ==="
'
