#!/usr/bin/env bash
# Generate a multi-arch (amd64 + arm64) GPG-signed APT repository (Ubuntu 26.04 resolute)
# shipping ONLY quickshell (all other software comes straight from official Ubuntu 26.04 LTS repos)
# plus a signed overlay tarball for instant upstream config updates.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEBS_DIR="${ROOT_DIR}/build/debs"
REPO_DIR="${ROOT_DIR}/build/apt-repo"
KEY_DIR="${ROOT_DIR}/build/gpg"

mkdir -p "${REPO_DIR}" "${KEY_DIR}"

tar -czf "${REPO_DIR}/obuntu-overlay.tar.gz" -C "${ROOT_DIR}" overlay

if [[ -n "${OBUNTU_GPG_PRIVATE_KEY:-}" ]]; then
  printf '%s\n' "${OBUNTU_GPG_PRIVATE_KEY}" > "${KEY_DIR}/ci-signing.key"
  chmod 0600 "${KEY_DIR}/ci-signing.key"
fi

docker run --rm \
  -v "${DEBS_DIR}:/debs:ro" \
  -v "${REPO_DIR}:/repo" \
  -v "${KEY_DIR}:/gpg" \
  ubuntu:26.04 bash -lc '
    set -euo pipefail
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get install -y -qq --no-install-recommends apt-utils gnupg >/dev/null

    export GNUPGHOME=/gpg/gnupg
    mkdir -p "$GNUPGHOME"
    chmod 700 "$GNUPGHOME"

    if [[ -s /gpg/ci-signing.key ]]; then
      gpg --batch --import /gpg/ci-signing.key || base64 -d /gpg/ci-signing.key | gpg --batch --import
      rm -f /gpg/ci-signing.key
    fi

    if ! gpg --list-secret-keys "security@obuntu.local" >/dev/null 2>&1; then
      cat > /tmp/gpg-batch <<EOF
%no-protection
Key-Type: RSA
Key-Length: 4096
Name-Real: Obuntu APT Release Signing Key
Name-Email: security@obuntu.local
Expire-Date: 2y
%commit
EOF
      gpg --batch --gen-key /tmp/gpg-batch
    fi

    gpg --armor --export "security@obuntu.local" > /repo/obuntu-archive-keyring.asc
    gpg --export "security@obuntu.local" > /repo/obuntu-archive-keyring.gpg
    gpg --batch --yes --default-key "security@obuntu.local" --detach-sign --armor -o /repo/obuntu-overlay.tar.gz.asc /repo/obuntu-overlay.tar.gz

    rm -rf /repo/pool /repo/dists
    mkdir -p /repo/pool/main \
      /repo/dists/resolute/main/binary-amd64 \
      /repo/dists/resolute/main/binary-arm64

    cp -a /debs/quickshell_*.deb /repo/pool/main/

    cd /repo
    apt-ftparchive --arch amd64 packages pool/main > dists/resolute/main/binary-amd64/Packages
    gzip -9kf dists/resolute/main/binary-amd64/Packages
    apt-ftparchive --arch arm64 packages pool/main > dists/resolute/main/binary-arm64/Packages
    gzip -9kf dists/resolute/main/binary-arm64/Packages

    cat > /tmp/aptftp.conf <<EOF
APT::FTPArchive::Release {
  Origin "Obuntu";
  Label "Obuntu";
  Suite "resolute";
  Codename "resolute";
  Architectures "amd64 arm64";
  Components "main";
  Description "Obuntu Multi-Arch Signed Upstream APT Repository (Quickshell for Official Ubuntu 26.04 LTS)";
};
EOF

    apt-ftparchive -c /tmp/aptftp.conf release dists/resolute > dists/resolute/Release
    gpg --batch --yes --default-key "security@obuntu.local" -abs -o dists/resolute/Release.gpg dists/resolute/Release
    gpg --batch --yes --default-key "security@obuntu.local" --clearsign -o dists/resolute/InRelease dists/resolute/Release

    cat > /repo/index.html <<HTML
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>Obuntu Multi-Arch Signed APT Repository (Ubuntu 26.04 LTS)</title>
<style>body{font-family:system-ui,sans-serif;max-width:780px;margin:2rem auto;padding:0 1rem;background:#0f172a;color:#f1f5f9}
code,pre{background:#1e293b;padding:.2rem .4rem;border-radius:6px;color:#38bdf8}pre{padding:1rem;overflow-x:auto}a{color:#22c55e}</style>
</head><body>
<h1>Obuntu — Official Ubuntu 26.04 LTS + Omarchy Overlay (amd64 &amp; arm64)</h1>
<p>100% genuine official Ubuntu 26.04 LTS (<code>resolute</code>) packages for Intel/AMD 64-bit (<code>amd64</code>) and ARM 64-bit (<code>arm64</code>). Provides upstream signed <code>quickshell</code> builds and the GPG-signed Obuntu overlay.</p>
<pre>git clone https://github.com/Jordan-Hall/obuntu.git
cd obuntu
sudo ./scripts/install-obuntu-overlay.sh</pre>
<p>Files: <a href="obuntu-archive-keyring.gpg">obuntu-archive-keyring.gpg</a> | <a href="dists/resolute/InRelease">InRelease</a> | <a href="obuntu-overlay.tar.gz">obuntu-overlay.tar.gz</a></p>
</body></html>
HTML

    echo "[apt-repo] Multi-arch (amd64 + arm64) signed APT repository generated in /repo"
    ls -la /repo/pool/main/ /repo/dists/resolute/
  '
