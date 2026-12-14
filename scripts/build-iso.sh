#!/usr/bin/env bash
# Repackages the official Ubuntu 26.04.1 LTS Desktop ISO into a bootable
# Ubu-Orm Desktop ISO while preserving UEFI Secure Boot shim, BIOS El Torito
# boot sectors, signed Ubuntu kernel, Desktop drivers/firmware, and genuine
# official Ubuntu OS identity (GNOME is stripped cleanly during install).
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UBUNTU_ISO_NAME="ubuntu-26.04.1-desktop-amd64.iso"
UBUNTU_ISO_SHA256="601e30fbf5d97759367c632e2c33630665039b7e2158fd068403da3ccf1bda1f"
UBUNTU_ISO_URL="https://releases.ubuntu.com/26.04/${UBUNTU_ISO_NAME}"

CACHE_DIR="${ROOT_DIR}/build/cache"
REPO_DIR="${ROOT_DIR}/build/apt-repo"
DIST_DIR="${ROOT_DIR}/dist"
OUT_ISO="${DIST_DIR}/ubu-orm-26.04.1-desktop-amd64.iso"

mkdir -p "${CACHE_DIR}" "${DIST_DIR}"

if [[ ! -f "${CACHE_DIR}/${UBUNTU_ISO_NAME}" ]]; then
  echo "[ubu-orm] Downloading official ${UBUNTU_ISO_NAME}..."
  curl -fSL --retry 3 -C - -o "${CACHE_DIR}/${UBUNTU_ISO_NAME}" "${UBUNTU_ISO_URL}"
fi

echo "[ubu-orm] Verifying official Ubuntu 26.04.1 LTS Desktop ISO SHA256..."
echo "${UBUNTU_ISO_SHA256}  ${CACHE_DIR}/${UBUNTU_ISO_NAME}" | sha256sum -c -

if [[ ! -f "${REPO_DIR}/dists/resolute/InRelease" ]]; then
  echo "[ubu-orm] Signed APT repository missing; building packages and repo..."
  "${ROOT_DIR}/scripts/build-debs.sh"
  "${ROOT_DIR}/scripts/build-apt-repo.sh"
fi

echo "[ubu-orm] Repacking official Ubuntu 26.04.1 Desktop ISO with Secure Boot + Ubu-Orm repo & autoinstall..."
rm -f "${OUT_ISO}" "${OUT_ISO}.sha256" "${DIST_DIR}/ubu-orm-26.04.1-amd64.iso" "${DIST_DIR}/ubu-orm-26.04.1-amd64.iso.sha256"

docker run --rm \
  -v "${CACHE_DIR}:/cache:ro" \
  -v "${REPO_DIR}:/ubu-orm-repo:ro" \
  -v "${ROOT_DIR}/iso:/iso-src:ro" \
  -v "${DIST_DIR}:/dist" \
  ubuntu:26.04 bash -lc '
    set -euo pipefail
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get install -y -qq --no-install-recommends xorriso >/dev/null

    # Modify official Ubuntu 26.04.1 Desktop ISO via xorriso -boot_image any replay
    # Preserves official Ubuntu UEFI Secure Boot GPT partition, signed shim,
    # GRUB2 MBR, and El Torito boot catalog byte-for-byte!
    xorriso \
      -indev "/cache/ubuntu-26.04.1-desktop-amd64.iso" \
      -outdev "/dist/ubu-orm-26.04.1-desktop-amd64.iso" \
      -volid "UBU_ORM_26_04_1_DESKTOP" \
      -boot_image any replay \
      -update "/iso-src/grub/grub.cfg" "/boot/grub/grub.cfg" \
      -map "/iso-src/autoinstall" "/autoinstall" \
      -map "/ubu-orm-repo" "/ubu-orm-repo" \
      -commit
  '

(cd "${DIST_DIR}" && sha256sum "ubu-orm-26.04.1-desktop-amd64.iso" > "ubu-orm-26.04.1-desktop-amd64.iso.sha256")
ls -lh "${OUT_ISO}" "${OUT_ISO}.sha256"
cat "${OUT_ISO}.sha256"
