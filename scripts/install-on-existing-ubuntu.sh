#!/usr/bin/env bash
# One-command installer to convert an existing minimal Ubuntu 26.04 LTS host to Obuntu
# Defaults to the live GPG-signed upstream instant-update APT repository on GitHub Pages.
set -euo pipefail

PROFILE="${1:-enterprise}"
REPO_URI="${OBUNTU_APT_URI:-https://jordan-hall.github.io/obuntu}"

if [[ ! -f /etc/os-release ]] || ! grep -q '^ID=ubuntu' /etc/os-release; then
  echo "ERROR: Obuntu requires genuine official Ubuntu 26.04 LTS." >&2
  exit 1
fi

sudo mkdir -p /etc/apt/keyrings /etc/obuntu

if [[ -n "${OBUNTU_KEY_PATH:-}" && -f "${OBUNTU_KEY_PATH}" ]]; then
  sudo cp "${OBUNTU_KEY_PATH}" /etc/apt/keyrings/obuntu-archive-keyring.gpg
else
  curl -fsSL "${REPO_URI}/obuntu-archive-keyring.gpg" | sudo tee /etc/apt/keyrings/obuntu-archive-keyring.gpg >/dev/null
fi
sudo chmod 0644 /etc/apt/keyrings/obuntu-archive-keyring.gpg

cat <<EOF | sudo tee /etc/apt/sources.list.d/obuntu-upstream.sources >/dev/null
Types: deb
URIs: ${REPO_URI}
Suites: resolute
Components: main
Signed-By: /etc/apt/keyrings/obuntu-archive-keyring.gpg
EOF

echo "${PROFILE}" | sudo tee /etc/obuntu/profile >/dev/null
echo "[obuntu] Stripping GNOME bloat while preserving Ubuntu 26.04 Desktop drivers, kernel & identity..."
sudo env DEBIAN_FRONTEND=noninteractive apt-get purge -y \
  ubuntu-desktop ubuntu-desktop-minimal ubuntu-session \
  gnome-shell gdm3 gnome-control-center gnome-terminal gnome-text-editor nautilus || true
sudo apt-get autoremove --purge -y || true
sudo apt-get update
sudo apt-get install -y "obuntu-${PROFILE}"
echo "Obuntu (${PROFILE}) installed cleanly on official Ubuntu 26.04 LTS with instant upstream updates."
echo "Reboot to enter Hyprland + Quickshell (zero GNOME)."
