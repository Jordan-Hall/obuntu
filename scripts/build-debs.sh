#!/usr/bin/env bash
# Build all modular ubu-orm-*.deb packages into build/debs/
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${ROOT_DIR}/build/debs"
STAGE_DIR="${ROOT_DIR}/build/stage"

mkdir -p "${OUT_DIR}"
rm -rf "${STAGE_DIR}"
mkdir -p "${STAGE_DIR}"

count=0
for pkg_dir in "${ROOT_DIR}"/packages/*; do
  [[ -d "${pkg_dir}/DEBIAN" ]] || continue
  pkg_name="$(basename "${pkg_dir}")"
  stage_pkg="${STAGE_DIR}/${pkg_name}"
  cp -a "${pkg_dir}" "${stage_pkg}"

  # Enforce strict Debian permissions
  find "${stage_pkg}" -type d -exec chmod 0755 {} +
  find "${stage_pkg}" -type f -exec chmod 0644 {} +
  [[ -d "${stage_pkg}/usr/bin" ]] && find "${stage_pkg}/usr/bin" -type f -exec chmod 0755 {} +
  [[ -d "${stage_pkg}/usr/lib/ubu-orm" ]] && find "${stage_pkg}/usr/lib/ubu-orm" -type f -name '*.sh' -exec chmod 0755 {} +
  for m in preinst postinst prerm postrm; do
    [[ -f "${stage_pkg}/DEBIAN/${m}" ]] && chmod 0755 "${stage_pkg}/DEBIAN/${m}"
  done

  ver="$(awk '/^Version:/{print $2}' "${stage_pkg}/DEBIAN/control")"
  arch="$(awk '/^Architecture:/{print $2}' "${stage_pkg}/DEBIAN/control")"
  out_deb="${OUT_DIR}/${pkg_name}_${ver}_${arch}.deb"

  dpkg-deb --root-owner-group --build "${stage_pkg}" "${out_deb}" >/dev/null
  echo "[deb] Built $(basename "${out_deb}")"
  count=$((count + 1))
done

echo "[ubu-orm] Built ${count} modular Debian packages in ${OUT_DIR}"
ls -lh "${OUT_DIR}"/*.deb
