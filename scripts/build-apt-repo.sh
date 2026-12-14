#!/usr/bin/env bash
# Generate a GPG-signed APT repository (Ubuntu 26.04 resolute) from build/debs/
# Supports persistent CI signing via UBU_ORM_GPG_PRIVATE_KEY (base64 or armored PGP)
# so GitHub Pages upstream updates match the exact keyring embedded in the ISO.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEBS_DIR="${ROOT_DIR}/build/debs"
REPO_DIR="${ROOT_DIR}/build/apt-repo"
KEY_DIR="${ROOT_DIR}/build/gpg"

mkdir -p "${REPO_DIR}" "${KEY_DIR}"

# Pass optional CI signing key via a temp file inside KEY_DIR (never in git)
if [[ -n "${UBU_ORM_GPG_PRIVATE_KEY:-}" ]]; then
  printf '%s\n' "${UBU_ORM_GPG_PRIVATE_KEY}" > "${KEY_DIR}/ci-signing.key"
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

    if ! gpg --list-secret-keys "security@ubu-orm.local" >/dev/null 2>&1; then
      cat > /tmp/gpg-batch <<EOF
%no-protection
Key-Type: RSA
Key-Length: 4096
Name-Real: Ubu-Orm APT Release Signing Key
Name-Email: security@ubu-orm.local
Expire-Date: 2y
%commit
EOF
      gpg --batch --gen-key /tmp/gpg-batch
    fi

    gpg --armor --export "security@ubu-orm.local" > /repo/ubu-orm-archive-keyring.asc
    gpg --export "security@ubu-orm.local" > /repo/ubu-orm-archive-keyring.gpg

    rm -rf /repo/pool /repo/dists
    mkdir -p /repo/pool/main /repo/dists/resolute/main/binary-amd64
    cp -a /debs/*.deb /repo/pool/main/

    cd /repo
    apt-ftparchive packages pool/main > dists/resolute/main/binary-amd64/Packages
    gzip -9kf dists/resolute/main/binary-amd64/Packages

    cat > /tmp/aptftp.conf <<EOF
APT::FTPArchive::Release {
  Origin "Ubu-Orm";
  Label "Ubu-Orm";
  Suite "resolute";
  Codename "resolute";
  Architectures "amd64";
  Components "main";
  Description "Ubu-Orm Signed Upstream APT Repository for Official Ubuntu 26.04 LTS";
};
EOF

    apt-ftparchive -c /tmp/aptftp.conf release dists/resolute > dists/resolute/Release
    gpg --batch --yes --default-key "security@ubu-orm.local" -abs -o dists/resolute/Release.gpg dists/resolute/Release
    gpg --batch --yes --default-key "security@ubu-orm.local" --clearsign -o dists/resolute/InRelease dists/resolute/Release

    cat > /repo/index.html <<HTML
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>Ubu-Orm Signed APT Repository (Ubuntu 26.04 LTS)</title>
<style>body{font-family:system-ui,sans-serif;max-width:780px;margin:2rem auto;padding:0 1rem;background:#0f172a;color:#f1f5f9}
code,pre{background:#1e293b;padding:.2rem .4rem;border-radius:6px;color:#38bdf8}pre{padding:1rem;overflow-x:auto}a{color:#22c55e}</style>
</head><body>
<h1>Ubu-Orm Signed Upstream APT Repository</h1>
<p>Official Ubuntu 26.04 LTS (<code>resolute</code>) Omarchy overlay &amp; Cyber Essentials Plus instant-update repository.</p>
<pre>sudo install -d /etc/apt/keyrings
curl -fsSL https://jordan-hall.github.io/ubu-orm/ubu-orm-archive-keyring.gpg | sudo tee /etc/apt/keyrings/ubu-orm-archive-keyring.gpg &gt;/dev/null
cat &lt;&lt;EOF | sudo tee /etc/apt/sources.list.d/ubu-orm-upstream.sources
Types: deb
URIs: https://jordan-hall.github.io/ubu-orm
Suites: resolute
Components: main
Signed-By: /etc/apt/keyrings/ubu-orm-archive-keyring.gpg
EOF
sudo apt update &amp;&amp; sudo apt install -y ubu-orm-enterprise</pre>
<p>Files: <a href="ubu-orm-archive-keyring.gpg">ubu-orm-archive-keyring.gpg</a> | <a href="dists/resolute/InRelease">InRelease</a></p>
</body></html>
HTML

    echo "[apt-repo] Signed APT repository generated in /repo"
    ls -la /repo/dists/resolute/
  '
