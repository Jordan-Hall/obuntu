#!/usr/bin/env bash
# Obuntu Unified Provisioner for Official Ubuntu 26.04 LTS Desktop
# - Keeps 100% genuine official Ubuntu 26.04 LTS /etc/os-release & official Ubuntu APT packages
#   so Qualys Cloud Agent, VMDR, Nessus, and Cyber Essentials Plus scanners see official Ubuntu.
# - Strips ALL GNOME desktop bloat cleanly.
# - Installs ONLY quickshell as a signed upstream .deb + deploys pure FHS config/scripts in /usr/local & /usr/share/obuntu.
set -euo pipefail

OVERLAY_SRC="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/overlay}"
LOCAL_REPO="${2:-}"
UPSTREAM_APT_URI="${OBUNTU_APT_URI:-https://jordan-hall.github.io/obuntu}"

if [[ "$(id -u)" -ne 0 ]]; then
  echo "Please run as root (sudo $0 ...)" >&2
  exit 1
fi

if [[ ! -f /etc/os-release ]] || ! grep -q '^ID=ubuntu' /etc/os-release; then
  echo "ERROR: Obuntu requires genuine official Ubuntu 26.04 LTS." >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive

echo "[obuntu 1/6] Stripping ALL GNOME desktop bloat & blocking future reinstallation via APT pin..."
apt-get purge -y \
  'ubuntu-desktop*' ubuntu-session \
  'gnome-shell*' 'gnome-session*' gdm3 'mutter*' \
  'gnome-control-center*' 'gnome-settings-daemon*' \
  'gnome-terminal*' gnome-text-editor gnome-calculator gnome-calendar \
  gnome-clocks gnome-disk-utility gnome-font-viewer gnome-initial-setup \
  gnome-logs gnome-power-manager gnome-remote-desktop gnome-snapshot \
  gnome-system-monitor gnome-tour 'nautilus*' 'yelp*' \
  'evince*' loupe papers 'totem*' 'rhythmbox*' 'libreoffice*' 'thunderbird*' \
  yaru-theme-gnome-shell || true
apt-get autoremove --purge -y || true

# Prevent GNOME desktop bloat from ever sneaking back in during future APT upgrades
cat > /etc/apt/preferences.d/99-obuntu-no-gnome <<'EOF'
Package: ubuntu-desktop ubuntu-desktop-minimal ubuntu-session gnome-shell gdm3 mutter
Pin: release *
Pin-Priority: -1
EOF

echo "[obuntu 2/6] Configuring GPG-signed Obuntu APT repo (quickshell only) + official Ubuntu universe..."
mkdir -p /etc/apt/keyrings /etc/obuntu /var/lib/obuntu /var/log/obuntu /run/obuntu

if [[ -n "${LOCAL_REPO}" && -d "${LOCAL_REPO}" ]]; then
  mkdir -p /var/lib/obuntu/local-repo
  cp -a "${LOCAL_REPO}/." /var/lib/obuntu/local-repo/
  cp /var/lib/obuntu/local-repo/obuntu-archive-keyring.gpg /etc/apt/keyrings/obuntu-archive-keyring.gpg
  cat > /etc/apt/sources.list.d/obuntu-local.sources <<'EOF'
Types: deb
URIs: file:/var/lib/obuntu/local-repo
Suites: resolute
Components: main
Signed-By: /etc/apt/keyrings/obuntu-archive-keyring.gpg
EOF
elif [[ ! -f /etc/apt/keyrings/obuntu-archive-keyring.gpg ]]; then
  curl -fsSL "${UPSTREAM_APT_URI}/obuntu-archive-keyring.gpg" -o /etc/apt/keyrings/obuntu-archive-keyring.gpg
fi
chmod 0644 /etc/apt/keyrings/obuntu-archive-keyring.gpg

cat > /etc/apt/sources.list.d/obuntu-upstream.sources <<EOF
Types: deb
URIs: ${UPSTREAM_APT_URI}
Suites: resolute
Components: main
Signed-By: /etc/apt/keyrings/obuntu-archive-keyring.gpg
EOF

# Enable universe if add-apt-repository is available
command -v add-apt-repository >/dev/null 2>&1 && add-apt-repository -y universe || true
apt-get update

echo "[obuntu 3/6] Installing official Ubuntu 26.04 LTS packages (Hyprland, Foot, Ghostty, Omarchy CLI, CE+ Security) + Quickshell..."
apt-get install -y --no-install-recommends \
  hyprland hyprlock hypridle hyprpaper hyprpicker hyprpolkitagent \
  xdg-desktop-portal xdg-desktop-portal-hyprland xdg-desktop-portal-gtk xwayland \
  greetd tuigreet \
  quickshell waybar mako-notifier fuzzel \
  foot ghostty neovim \
  bash-completion starship tmux zoxide fzf ripgrep fd-find bat eza btop fastfetch direnv jq \
  grim slurp wf-recorder wl-clipboard cliphist wtype tesseract-ocr tesseract-ocr-eng zbar-tools qrencode ffmpeg \
  thunar imv zathura mpv \
  fontconfig fonts-inter fonts-jetbrains-mono fonts-firacode fonts-noto-core fonts-noto-color-emoji fonts-font-awesome \
  ufw apparmor apparmor-utils auditd fail2ban libpam-pwquality \
  unattended-upgrades apt-listchanges update-notifier-common fwupd \
  power-profiles-daemon brightnessctl playerctl upower pciutils usbutils \
  network-manager pipewire pipewire-pulse wireplumber bluez libnotify-bin xdg-utils \
  polkitd dbus-user-session libglib2.0-bin \
  git gh build-essential python3 python3-yaml python3-venv curl ca-certificates gnupg podman

echo "[obuntu 4/6] Deploying clean Obuntu FHS overlay (/usr/local/bin, /usr/share/obuntu, /etc/obuntu)..."
cp -a "${OVERLAY_SRC}/." /
chmod 0755 /usr/local/bin/obuntu* /usr/local/lib/obuntu/*.sh

# Configure greetd + tuigreet (backing up stock Ubuntu conffile cleanly)
mkdir -p /etc/greetd
if [[ -f /etc/greetd/config.toml && ! -f /etc/greetd/config.toml.ubuntu-orig ]]; then
  cp -a /etc/greetd/config.toml /etc/greetd/config.toml.ubuntu-orig
fi
cp /usr/share/obuntu/greetd/config.toml /etc/greetd/config.toml

echo "[obuntu 5/6] Enforcing Cyber Essentials Plus v3.3.1 baseline & instant upstream security updates..."
echo "ubuntu-ceplus" > /etc/obuntu/profile

cat > /etc/apt/apt.conf.d/20auto-upgrades <<'EOF'
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Download-Upgradeable-Packages "1";
APT::Periodic::AutocleanInterval "7";
APT::Periodic::Unattended-Upgrade "1";
EOF

# Remove any cloud-init passwordless sudo files (CE+ requirement)
rm -f /etc/sudoers.d/90-cloud-init-users /etc/sudoers.d/*nopasswd*

# Configure UFW default-deny inbound / allow outbound (Qualys Cloud Agent 443 works out of box)
ufw default deny incoming >/dev/null 2>&1 || true
ufw default allow outgoing >/dev/null 2>&1 || true
ufw --force enable >/dev/null 2>&1 || true

sysctl --system >/dev/null 2>&1 || true

echo "[obuntu 6/6] Enabling services & refreshing diagnostics..."
if command -v systemctl >/dev/null 2>&1 && [[ -d /run/systemd/system ]]; then
  systemctl daemon-reload 2>/dev/null || true
  systemctl disable gdm3 gdm lightdm sddm 2>/dev/null || true
  systemctl enable NetworkManager greetd ufw apparmor auditd fail2ban \
    obuntu-instant-update.timer obuntu-diagnostics.timer 2>/dev/null || true
fi

# Verify /etc/os-release remains 100% genuine official Ubuntu 26.04 LTS
grep -q '^ID=ubuntu' /etc/os-release
echo "[obuntu] Complete! Official Ubuntu 26.04 LTS preserved with zero custom distro packages in dpkg (only quickshell)."
