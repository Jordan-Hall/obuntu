#!/usr/bin/env bash
# Builds the slim (~2.9 GB, zero-GNOME, smaller than Pop!_OS!) bootable Obuntu ISO
# from official ubuntu-26.04.1-live-server-amd64.iso while preserving Canonical's
# UEFI Secure Boot shim, BIOS El Torito, signed Ubuntu kernel & untouched /etc/os-release.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UBUNTU_ISO_NAME="ubuntu-26.04.1-live-server-amd64.iso"
UBUNTU_ISO_SHA256="cc8a95cde20f6ced61a322420de00f10cc3c90ced545daa46cb9c1a117f1d927"
UBUNTU_ISO_URL="https://releases.ubuntu.com/26.04/${UBUNTU_ISO_NAME}"

CACHE_DIR="${ROOT_DIR}/build/cache"
REPO_DIR="${ROOT_DIR}/build/apt-repo"
DIST_DIR="${ROOT_DIR}/dist"
OUT_ISO="${DIST_DIR}/obuntu-26.04.1-amd64.iso"

mkdir -p "${CACHE_DIR}" "${DIST_DIR}"

if [[ ! -f "${CACHE_DIR}/${UBUNTU_ISO_NAME}" ]]; then
  echo "[obuntu] Downloading official slim ${UBUNTU_ISO_NAME} (~2.9 GB)..."
  curl -fSL --retry 3 -C - -o "${CACHE_DIR}/${UBUNTU_ISO_NAME}" "${UBUNTU_ISO_URL}"
fi

echo "[obuntu] Verifying official Ubuntu 26.04.1 LTS ISO SHA256..."
echo "${UBUNTU_ISO_SHA256}  ${CACHE_DIR}/${UBUNTU_ISO_NAME}" | sha256sum -c -

if [[ ! -f "${REPO_DIR}/dists/resolute/InRelease" ]]; then
  echo "[obuntu] Signed APT repository missing; building minimal repo..."
  "${ROOT_DIR}/scripts/build-apt-repo.sh"
fi

echo "[obuntu] Repacking slim zero-GNOME Ubuntu 26.04.1 ISO with Secure Boot + Obuntu overlay & quickshell repo..."
rm -f "${OUT_ISO}" "${OUT_ISO}.sha256" "${DIST_DIR}/obuntu-26.04.1-desktop-amd64.iso"*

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

    # Strip 930 MiB of unused offline nvidia-*-server drivers (/pool/restricted) so the
    # complete bootable ISO fits cleanly under 2.0 GiB (~1.9 GB — single direct download
    # on GitHub Releases, half the size of Pop!_OS!). Official GPU drivers (NVIDIA/AMD/Intel)
    # are auto-installed online via ubuntu-drivers during installation.
    xorriso \
      -indev "/cache/ubuntu-26.04.1-live-server-amd64.iso" \
      -outdev "/dist/obuntu-26.04.1-amd64.iso" \
      -volid "OBUNTU_26_04_1" \
      -boot_image any replay \
      -rm_r /pool/restricted -- \
      -update "/iso-src/grub/grub.cfg" "/boot/grub/grub.cfg" \
      -map "/iso-src/autoinstall" "/autoinstall" \
      -map "/obuntu-overlay" "/obuntu-overlay" \
      -map "/obuntu-repo" "/obuntu-repo" \
      -map "/install-obuntu-overlay.sh" "/install-obuntu-overlay.sh" \
      -commit
  '

(cd "${DIST_DIR}" && sha256sum "obuntu-26.04.1-amd64.iso" > "obuntu-26.04.1-amd64.iso.sha256")
ls -lh --si "${OUT_ISO}" "${OUT_ISO}.sha256"
cat "${OUT_ISO}.sha256"
