# Ubu-Orm — Official Ubuntu 26.04 LTS (Stripped-Back) + Full Omarchy Experience + Cyber Essentials Plus

**Ubu-Orm** is a modular Ubuntu 26.04.1 LTS (Resolute Raccoon) distribution overlay and bootable ISO builder that keeps **100% genuine official Ubuntu OS identity, signed kernel, Secure Boot, APT, AppArmor, and UFW** (so enterprise tools like **Qualys Cloud Agent / VMDR** and **Cyber Essentials Plus v3.3.1** work out of the box), strips out **all GNOME desktop bloat**, and recreates the full **Omarchy** keyboard-driven **Hyprland + Quickshell + Foot** experience.

## Key Highlights

- **Genuine Official Ubuntu 26.04.1 LTS Desktop Base (Zero GNOME Bloat):**
  - Built directly from official `ubuntu-26.04.1-desktop-amd64.iso` (`ubuntu-desktop-minimal` seed with full Desktop hardware, Wi-Fi, graphics drivers & codecs, then GNOME is purged completely during install).
  - `/etc/os-release` remains untouched (`ID=ubuntu`, `VERSION_ID="26.04"`) for full **Qualys Cloud Agent**, **Ubuntu Pro**, and **CE+** scanner recognition.
  - Excludes `gnome-shell`, `gdm3`, `ubuntu-desktop`, `ubuntu-desktop-minimal`; uses lightweight `greetd` + `tuigreet` + `Hyprland` with TTY recovery.
- **Full Omarchy Desktop Parity:**
  - **Quickshell `v0.3.2`** compiled cleanly for Ubuntu 26.04 LTS (`quickshell_*.deb`) with automatic theme-synced **Waybar + Fuzzel + Mako** fallback.
  - **Complete Omarchy Hotkeys:** `Super` (windows/workspaces), `Super+Shift` (apps), `Super+Ctrl` (system panels), `Super+Ctrl+Alt` (Quick Actions), `Super+Space` (unified command menu), `Super+K` (auto-generated shortcut overlay).
  - **Omarchy Quick Actions, Setup Hub & Security Hub:** Wi-Fi/VPN, PipeWire audio, Bluetooth, displays, UK AltGr-safe keyboard, power profiles, fingerprint (`fprintd`), FIDO2/YubiKey, firmware (`fwupd`), Qualys setup, UFW, LUKS2, AppArmor, CE+ audit.
  - **16 Coordinated Themes:** Single-source TOML engine (`ubu-orm-theme-set`) live-reloading Hyprland, Hyprlock, Quickshell, Waybar, Mako, Fuzzel, Foot, Ghostty, Starship, Btop, Tmux, Neovim, GTK3/4, and generated wallpapers (including `crown-enterprise`, `tokyo-night`, `catppuccin`, `gruvbox`, `nord`, `kanagawa`, `rose-pine`, etc.).
- **AI Diagnostics & Local AI Voice Dictation:**
  - **`ubu-orm-diag` (`--ai`, `--json`, `--evidence`):** Deterministic Cyber Essentials Plus v3.3.1 + Qualys + hardware/desktop auditor with PII-redacted local LLM triage (Ollama by default, offline deterministic expert fallback), assessor evidence bundle export, and live Quickshell top-bar status badges.
  - **`ubu-orm-dictate` (`Alt+Space`):** Local offline Whisper/Voxtype British English (`en-GB`) dictation preserving UK `AltGr`.
  - **`ubu-orm-ai` (`Super+Ctrl+X`):** Local LLM, GPU monitoring, AI coding CLIs, governed by `/etc/ubu-orm/ai-policy.toml`.
- **Instant Upstream Security Updates (Cyber Essentials Plus 14-Day Patch SLA):**
  - Direct official Ubuntu `resolute`, `resolute-updates`, `resolute-security` repos (no delayed mirrors!).
  - 4-hour `ubu-orm-instant-update.timer` + `unattended-upgrades` + `fwupd` + reboot-required alerts.
  - Automated GitHub Actions workflow (`.github/workflows/upstream-apt-release.yml`) rebuilding Quickshell & `ubu-orm-*` `.deb`s and publishing a GPG-signed APT repository for instant workstation upgrades.

## Quick Build & Usage

```bash
# Build Quickshell .deb, all 25 modular ubu-orm-* .debs, GPG-signed APT repo, bootable ISO, and verify everything:
make all
```

### Bootable ISO (`dist/ubu-orm-26.04.1-desktop-amd64.iso`)
Flash to USB (`dd` / Ventoy / Rufus) and boot under **UEFI Secure Boot** or BIOS. Select one of 4 GRUB profiles:
1. **Ubu-Orm Enterprise** — Official Ubuntu 26.04.1 Desktop (GNOME stripped) + Omarchy + Cyber Essentials Plus hardening + interactive LUKS2 FDE
2. **Ubu-Orm Developer** — Omarchy full developer environment + local AI + dictation
3. **Ubu-Orm Standard** — Stripped-back Ubuntu 26.04.1 Desktop + Omarchy
4. **Try or Install Official Ubuntu 26.04.1 LTS Desktop (Manual / Recovery)**

### Upstream Instant-Update Signed APT Repository (GitHub Pages)
Every ISO installation is automatically configured to pull instant GPG-signed upstream updates from:
`https://jordan-hall.github.io/ubu-orm` (built & verified daily via GitHub Actions against official Ubuntu 26.04 LTS).

### Convert an Existing Ubuntu 26.04 LTS Desktop Machine
```bash
./scripts/install-on-existing-ubuntu.sh enterprise
```
