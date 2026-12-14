# Omarchy → Obuntu (Ubuntu 26.04 LTS) Feature Parity Matrix

| Omarchy Component | Obuntu Implementation | Package |
|---|---|---|
| Arch Linux base | Official **Ubuntu 26.04.1 LTS Desktop** base (full Desktop drivers/firmware/Wi-Fi, GNOME completely stripped, `/etc/os-release` intact for Qualys) | `obuntu-base` |
| `pacman` / `yay` / AUR | Official Ubuntu `apt` + GPG-signed Obuntu APT repo + approved software catalogue (`obuntu-pkg`) | `obuntu-menu` |
| Omarchy delayed mirror | **Direct upstream Ubuntu `resolute-security` & `resolute-updates`** + 4h instant `unattended-upgrades` + CI signed APT repo | `obuntu-updates` |
| Limine / Arch boot | Official Ubuntu **signed GRUB2 + UEFI Secure Boot shim + LUKS2 FDE** | ISO / `obuntu-policy` |
| Hyprland compositor | Official Ubuntu 26.04 `hyprland` + complete Omarchy Hyprlang config (dwindle/master/floating/grouped/scratchpad/10 workspaces) | `obuntu-hyprland` |
| Omarchy Quickshell | **Quickshell `v0.3.2`** compiled natively on Ubuntu 26.04 (`quickshell_*.deb`) + custom QML `TopBar` + automatic Waybar/Mako fallback | `quickshell`, `obuntu-shell` |
| Login manager | Stripped-back **`greetd` + `tuigreet`** (zero GDM3 / zero GNOME) + TTY recovery | `obuntu-session` |
| Unified Command Menu (`Super+Space`) | Searchable `obuntu-menu` (Apps, Appearance, Setup, Security, AI & Diagnostics, Install/Remove, Update, Capture, Toggle, Dev, WebApps, Hardware, Utilities, Recovery, Hotkeys, System) | `obuntu-menu` |
| Quick Actions (`Super+Ctrl+Alt+Space`) | `obuntu-quick-actions` + direct `Super+Ctrl+Alt+*` hotkeys (AI Diag, Security, Setup, Instant Updates, Theme cycle, Night-Light, Presentation/DND, Clipboard wipe) | `obuntu-menu`, `obuntu-hyprland` |
| Setup Hub | `obuntu-setup` (Wi-Fi/VPN, PipeWire audio, Bluetooth, displays, UK AltGr-safe keyboard, power profiles, fingerprint, FIDO2/YubiKey, Qualys, DNS/Timezone, printers, firmware) | `obuntu-menu` |
| Security Hub | `obuntu-security` (CE+ audit, AI triage, Evidence export, Qualys check, UFW, LUKS2/Secure Boot, AppArmor/Auditd, Passwordless-sudo check, USB policy, Screen lock, Clipboard/Capture wipe) | `obuntu-menu`, `obuntu-policy` |
| Shortcut Reference (`Super+K`) | Dynamically parsed from `bindings.conf` + `~/.config/hypr/user.conf` (`obuntu-hotkeys`) | `obuntu-hyprland` |
| Theme Engine | Single-source TOML engine with **16 coordinated themes** (`obuntu-theme-set`), live hot-reload, wallpaper SVG/PNG generator, cycling & rollback | `obuntu-themes` |
| Terminal & Shell | **Foot** (default) + **Ghostty** (optional), Bash, Starship, Tmux, Zoxide, Fzf, Ripgrep, `fd`/`bat` shims, Eza, Btop, Fastfetch, Direnv | `obuntu-terminal`, `obuntu-cli` |
| Capture, Recording & OCR | Grim + Slurp + `wf-recorder` (PipeWire audio) + Hyprpicker + local offline Tesseract OCR + CE+ retention purge | `obuntu-capture` |
| Clipboard | `wl-clipboard` + `cliphist` (RAM-only in Enterprise profile + instant CE+ wipe) | `obuntu-clipboard` |
| AI Diagnostics & CE+ | `obuntu-diag` (`--ai`, `--json`, `--evidence`) + `obuntu-qualys-check` + 15-min systemd telemetry into Quickshell top bar | `obuntu-diagnostics` |
| AI Voice Dictation | `obuntu-dictate` (`Alt+Space`, UK `AltGr`-safe, local offline Whisper/Voxtype, `en-GB` default) | `obuntu-dictation` |
| AI Developer Integration | `obuntu-ai` (`Super+Ctrl+X`) + `/etc/obuntu/ai-policy.toml` (local-only & PII redaction by default) | `obuntu-ai` |
| Web Apps | `obuntu-webapp` isolated profiles (Teams, Outlook, M365, GitHub, Claude, ChatGPT, Grafana) | `obuntu-webapps` |
| Config Recovery | `obuntu-recovery` snapshot & rollback | `obuntu-recovery` |
