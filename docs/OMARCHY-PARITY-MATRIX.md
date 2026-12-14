# Omarchy → Ubu-Orm (Ubuntu 26.04 LTS) Feature Parity Matrix

| Omarchy Component | Ubu-Orm Implementation | Package |
|---|---|---|
| Arch Linux base | Official **Ubuntu 26.04.1 LTS Desktop** base (full Desktop drivers/firmware/Wi-Fi, GNOME completely stripped, `/etc/os-release` intact for Qualys) | `ubu-orm-base` |
| `pacman` / `yay` / AUR | Official Ubuntu `apt` + GPG-signed Ubu-Orm APT repo + approved software catalogue (`ubu-orm-pkg`) | `ubu-orm-menu` |
| Omarchy delayed mirror | **Direct upstream Ubuntu `resolute-security` & `resolute-updates`** + 4h instant `unattended-upgrades` + CI signed APT repo | `ubu-orm-updates` |
| Limine / Arch boot | Official Ubuntu **signed GRUB2 + UEFI Secure Boot shim + LUKS2 FDE** | ISO / `ubu-orm-policy` |
| Hyprland compositor | Official Ubuntu 26.04 `hyprland` + complete Omarchy Hyprlang config (dwindle/master/floating/grouped/scratchpad/10 workspaces) | `ubu-orm-hyprland` |
| Omarchy Quickshell | **Quickshell `v0.3.2`** compiled natively on Ubuntu 26.04 (`quickshell_*.deb`) + custom QML `TopBar` + automatic Waybar/Mako fallback | `quickshell`, `ubu-orm-shell` |
| Login manager | Stripped-back **`greetd` + `tuigreet`** (zero GDM3 / zero GNOME) + TTY recovery | `ubu-orm-session` |
| Unified Command Menu (`Super+Space`) | Searchable `ubu-orm-menu` (Apps, Appearance, Setup, Security, AI & Diagnostics, Install/Remove, Update, Capture, Toggle, Dev, WebApps, Hardware, Utilities, Recovery, Hotkeys, System) | `ubu-orm-menu` |
| Quick Actions (`Super+Ctrl+Alt+Space`) | `ubu-orm-quick-actions` + direct `Super+Ctrl+Alt+*` hotkeys (AI Diag, Security, Setup, Instant Updates, Theme cycle, Night-Light, Presentation/DND, Clipboard wipe) | `ubu-orm-menu`, `ubu-orm-hyprland` |
| Setup Hub | `ubu-orm-setup` (Wi-Fi/VPN, PipeWire audio, Bluetooth, displays, UK AltGr-safe keyboard, power profiles, fingerprint, FIDO2/YubiKey, Qualys, DNS/Timezone, printers, firmware) | `ubu-orm-menu` |
| Security Hub | `ubu-orm-security` (CE+ audit, AI triage, Evidence export, Qualys check, UFW, LUKS2/Secure Boot, AppArmor/Auditd, Passwordless-sudo check, USB policy, Screen lock, Clipboard/Capture wipe) | `ubu-orm-menu`, `ubu-orm-policy` |
| Shortcut Reference (`Super+K`) | Dynamically parsed from `bindings.conf` + `~/.config/hypr/user.conf` (`ubu-orm-hotkeys`) | `ubu-orm-hyprland` |
| Theme Engine | Single-source TOML engine with **16 coordinated themes** (`ubu-orm-theme-set`), live hot-reload, wallpaper SVG/PNG generator, cycling & rollback | `ubu-orm-themes` |
| Terminal & Shell | **Foot** (default) + **Ghostty** (optional), Bash, Starship, Tmux, Zoxide, Fzf, Ripgrep, `fd`/`bat` shims, Eza, Btop, Fastfetch, Direnv | `ubu-orm-terminal`, `ubu-orm-cli` |
| Capture, Recording & OCR | Grim + Slurp + `wf-recorder` (PipeWire audio) + Hyprpicker + local offline Tesseract OCR + CE+ retention purge | `ubu-orm-capture` |
| Clipboard | `wl-clipboard` + `cliphist` (RAM-only in Enterprise profile + instant CE+ wipe) | `ubu-orm-clipboard` |
| AI Diagnostics & CE+ | `ubu-orm-diag` (`--ai`, `--json`, `--evidence`) + `ubu-orm-qualys-check` + 15-min systemd telemetry into Quickshell top bar | `ubu-orm-diagnostics` |
| AI Voice Dictation | `ubu-orm-dictate` (`Alt+Space`, UK `AltGr`-safe, local offline Whisper/Voxtype, `en-GB` default) | `ubu-orm-dictation` |
| AI Developer Integration | `ubu-orm-ai` (`Super+Ctrl+X`) + `/etc/ubu-orm/ai-policy.toml` (local-only & PII redaction by default) | `ubu-orm-ai` |
| Web Apps | `ubu-orm-webapp` isolated profiles (Teams, Outlook, M365, GitHub, Claude, ChatGPT, Grafana) | `ubu-orm-webapps` |
| Config Recovery | `ubu-orm-recovery` snapshot & rollback | `ubu-orm-recovery` |
