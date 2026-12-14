#!/usr/bin/env bash
# Repackages official Ubuntu 26.04.1 LTS Desktop ISO into a leaner, bootable
# Obuntu Desktop ISO while preserving UEFI Secure Boot shim, BIOS El Torito,
# official signed Ubuntu kernel, Desktop drivers/NVIDIA pool, and genuine
# Ubuntu OS identity (zero custom distro packages in dpkg — only quickshell).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UBUNTU_ISO_NAME="ubuntu-26.04.1-desktop-amd64.iso"
UBUNTU_ISO_SHA256="601e30fbf5d97759367c632e2c33630665039b7e2158fd068403da3ccf1bda1f"
UBUNTU_ISO_URL="https://releases.ubuntu.com/26.04/${UBUNTU_ISO_NAME}"

CACHE_DIR="${ROOT_DIR}/build/cache"
REPO_DIR="${ROOT_DIR}/build/apt-repo"
DIST_DIR="${ROOT_DIR}/dist"
OUT_ISO="${DIST_DIR}/obuntu-26.04.1-desktop-amd64.iso"

mkdir -p "${CACHE_DIR}" "${DIST_DIR}"

if [[ ! -f "${CACHE_DIR}/${UBUNTU_ISO_NAME}" ]]; then
  echo "[obuntu] Downloading official ${UBUNTU_ISO_NAME}..."
  curl -fSL --retry 3 -C - -o "${CACHE_DIR}/${UBUNTU_ISO_NAME}" "${UBUNTU_ISO_URL}"
fi

echo "[obuntu] Verifying official Ubuntu 26.04.1 LTS Desktop ISO SHA256..."
echo "${UBUNTU_ISO_SHA256}  ${CACHE_DIR}/${UBUNTU_ISO_NAME}" | sha256sum -c -

if [[ ! -f "${REPO_DIR}/dists/resolute/InRelease" ]]; then
  echo "[obuntu] Signed APT repository missing; building minimal repo..."
  "${ROOT_DIR}/scripts/build-apt-repo.sh"
fi

echo "[obuntu] Repacking official Ubuntu 26.04.1 Desktop ISO (Secure Boot preserved, non-EN & extra-variant layers stripped)..."
rm -f "${OUT_ISO}" "${OUT_ISO}.sha256"

docker run --rm \
  -v "${CACHE_DIR}:/cache:ro" \
  -v "${REPO_DIR}:/obuntu-repo:ro" \
  -v "${ROOT_DIR}/overlay:/obuntu-overlay:ro" \
  -v "${ROOT_DIR}/iso:/iso-src:ro" \
  -v "${ROOT_DIR}/scripts/install-obuntu-overlay.sh:/install-obuntu-overlay.sh:ro" \
  -v "${DIST_DIR}:/dist" \
  ubuntu:26.04 bash -lc '
    set -euo pipefail
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get install -y -qq --no-install-recommends xorriso >/dev/null

    # Strip non-English language packs & unused enhanced-secureboot snapd variations safely
    # while keeping minimal.squashfs, minimal.standard.squashfs, minimal.standard.live.squashfs
    # (required for Ubuntu Desktop graphical Live installer), NVIDIA pool, and UEFI Secure Boot intact!
    xorriso \
      -indev "/cache/ubuntu-26.04.1-desktop-amd64.iso" \
      -outdev "/dist/obuntu-26.04.1-desktop-amd64.iso" \
      -volid "OBUNTU_26_04_1_DESKTOP" \
      -boot_image any replay \
      -rm_r \
        /casper/minimal.de.* \
        /casper/minimal.es.* \
        /casper/minimal.fr.* \
        /casper/minimal.it.* \
        /casper/minimal.pt.* \
        /casper/minimal.ru.* \
        /casper/minimal.zh.* \
        /casper/minimal.enhanced-secureboot.* \
        /casper/minimal.standard.de.* \
        /casper/minimal.standard.es.* \
        /casper/minimal.standard.fr.* \
        /casper/minimal.standard.it.* \
        /casper/minimal.standard.pt.* \
        /casper/minimal.standard.ru.* \
        /casper/minimal.standard.zh.* \
        /casper/minimal.standard.enhanced-secureboot.* \
      -- \
      -update "/iso-src/grub/grub.cfg" "/boot/grub/grub.cfg" \
      -update "/iso-src/install-sources.yaml" "/casper/install-sources.yaml" \
      -map "/iso-src/autoinstall" "/autoinstall" \
      -map "/obuntu-overlay" "/obuntu-overlay" \
      -map "/obuntu-repo" "/obuntu-repo" \
      -map "/install-obuntu-overlay.sh" "/install-obuntu-overlay.sh" \
      -commit
  '

(cd "${DIST_DIR}" && sha256sum "obuntu-26.04.1-desktop-amd64.iso" > "obuntu-26.04.1-desktop-amd64.iso.sha256")
ls -lh --si "${OUT_ISO}" "${OUT_ISO}.sha256"
cat "${OUT_ISO}.sha256"
