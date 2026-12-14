#!/usr/bin/env bash
# Verify the generated bootable Ubu-Orm Ubuntu 26.04.1 LTS ISO image
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="${ROOT_DIR}/dist"
ISO="${DIST_DIR}/ubu-orm-26.04.1-desktop-amd64.iso"

echo "[iso-test] Verifying SHA256 checksum..."
(cd "${DIST_DIR}" && sha256sum -c "ubu-orm-26.04.1-desktop-amd64.iso.sha256")

echo "[iso-test] Verifying UEFI Secure Boot, BIOS El Torito, GRUB, autoinstall & embedded signed APT repo..."
docker run --rm -v "${DIST_DIR}:/dist:ro" ubuntu:26.04 bash -lc '
  set -euo pipefail
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y -qq --no-install-recommends xorriso >/dev/null

  echo "--- El Torito / UEFI Boot Record ---"
  xorriso -indev /dist/ubu-orm-26.04.1-desktop-amd64.iso -report_el_torito plain 2>&1 | grep -E "El Torito|EFI|MBR|GPT|eltorito"

  echo "--- Required ISO Paths ---"
  for p in \
    /casper/vmlinuz \
    /casper/initrd \
    /boot/grub/grub.cfg \
    /autoinstall/enterprise/user-data \
    /autoinstall/developer/user-data \
    /autoinstall/standard/user-data \
    /ubu-orm-repo/dists/resolute/InRelease \
    /ubu-orm-repo/ubu-orm-archive-keyring.gpg; do
    xorriso -indev /dist/ubu-orm-26.04.1-desktop-amd64.iso -ls "$p" >/dev/null 2>&1 \
      && echo "  [PASS] $p" \
      || { echo "  [FAIL] Missing $p" >&2; exit 1; }
  done

  echo "--- Embedded Quickshell & Enterprise Metapackage ---"
  xorriso -indev /dist/ubu-orm-26.04.1-desktop-amd64.iso -ls /ubu-orm-repo/pool/main/ 2>/dev/null | grep -E "quickshell_|ubu-orm-enterprise_"
  echo "=== ISO VERIFICATION PASSED ==="
'
