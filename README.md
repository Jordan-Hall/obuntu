# Obuntu — Official Ubuntu 26.04.1 LTS Desktop (GNOME Stripped) + Omarchy + Cyber Essentials Plus

**Obuntu** gives you the complete **Omarchy Quattro** keyboard-driven desktop (**Hyprland + Quickshell + Foot**, exact `Go...` menus, Quick Actions, Tailscale, 16 themes, AI Diagnostics & Local Voice Dictation) on **100% genuine official Ubuntu 26.04.1 LTS Desktop** — with **GNOME stripped out** and **zero custom distro packages polluting `dpkg`** so vulnerability & compliance scanners (**Qualys Cloud Agent / VMDR**, **Nessus**, **Cyber Essentials Plus v3.3.1**) see a pure official Ubuntu 26.04 LTS system.

## Architecture (Pure Official Ubuntu `dpkg` for Qualys & CE+)

- **100% Official Ubuntu 26.04.1 LTS Identity & Packages:**
  - `/etc/os-release`, kernel, UEFI Secure Boot shim, GRUB2, drivers, and **every single installed package** (`hyprland`, `foot`, `ghostty`, `greetd`, `tuigreet`, `ufw`, `apparmor`, `auditd`, `fail2ban`, `unattended-upgrades`, `fwupd`, `neovim`, `starship`, `tmux`, `tesseract-ocr`, `thunar`, etc.) come directly from official Canonical Ubuntu 26.04 LTS repositories (`archive.ubuntu.com` & `security.ubuntu.com`).
  - The **only** custom `.deb` in `dpkg` is **`quickshell`** (rebuilt daily against official Ubuntu 26.04 LTS Qt6 ABI via GitHub Actions and GPG-signed at [https://jordan-hall.github.io/obuntu/](https://jordan-hall.github.io/obuntu/)).
  - All Obuntu Omarchy configs, Quickshell QML, 16 themes, menus, Tailscale helpers, AI diagnostics, and dictation scripts live cleanly as an FHS overlay in `/usr/local/bin/`, `/usr/share/obuntu/`, and `/etc/obuntu/`.
- **Zero GNOME Bloat:** Purges `ubuntu-desktop*`, `gnome-shell`, `gdm3`, `nautilus`, `libreoffice-core`, `rhythmbox`, `yelp`, etc.; uses lightweight `greetd` + `tuigreet` launching Hyprland.
- **Exact Omarchy Quattro Menu & Desktop:** Native Quickshell `TopBar` + obsidian `MenuOverlay` (`Go...` → Apps, Appearance, Trigger, Setup, Install, Remove, Update, Learn, System), Quick Actions (`Super+Ctrl+Alt+Space`), Tailscale & Taildrop, Capture (Screenshot, Screenrecord, Local OCR, QR scan, Colour picker), 18 WebApps, and all Omarchy Security & CE+ controls.
- **AI Diagnostics & Local AI Voice Dictation:** `obuntu-diag --ai` / `--evidence` (deterministic CE+ v3.3.1 & Qualys auditor + PII-redacted local Ollama triage) and `obuntu-dictate` (`Alt+Space`, `en-GB`, UK `AltGr`-safe).
- **Instant Upstream Security Updates:** Direct official Ubuntu security/updates repos (zero delayed mirrors) + 4-hour `obuntu-instant-update.timer` + `fwupd`.

## Usage

### 1. Slim Single-File Zero-GNOME Bootable ISOs (~1.9 GB — half the size of Pop!_OS!)
Real single-file direct-download ISOs published automatically on [GitHub Releases](https://github.com/Jordan-Hall/obuntu/releases) (zero splitting!):

| Architecture | ISO File | CPUs Supported |
|---|---|---|
| **Intel & AMD 64-bit** | `obuntu-26.04.1-amd64.iso` (~1.9 GB) | All Intel & AMD 64-bit (`x86_64` — unified architecture, zero bloat) |
| **ARM 64-bit** | `obuntu-26.04.1-arm64.iso` (~1.9 GB) | ARM64 / Apple Silicon VMs / Snapdragon / Ampere / Raspberry Pi UEFI |

Built from official minimal Ubuntu 26.04.1 LTS Live with zero GNOME and zero duplicate offline `nvidia-*-server` blobs. Features a clean Omarchy-style TUI installer (interactive Wi-Fi/Network, LUKS2 FDE & user setup) and automatic official Ubuntu GPU/hardware driver detection via `ubuntu-drivers install` + `linux-firmware` + NetworkManager + PipeWire.

Download from [GitHub Releases](https://github.com/Jordan-Hall/obuntu/releases) or build locally with `make all`, copy onto Ventoy or flash to USB, and boot under **UEFI Secure Boot** or BIOS:
1. **Install Obuntu (Official Ubuntu 26.04.1 LTS — Slim Zero-GNOME + Omarchy + CE+)**
2. **Official Ubuntu 26.04.1 LTS Minimal Recovery / Manual Install**

### 2. Convert Any Existing Official Ubuntu 26.04 LTS Machine
```bash
git clone https://github.com/Jordan-Hall/obuntu.git
cd obuntu
sudo ./scripts/install-obuntu-overlay.sh
```
