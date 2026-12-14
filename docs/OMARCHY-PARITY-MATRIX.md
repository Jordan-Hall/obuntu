# Omarchy → Obuntu (Official Ubuntu 26.04.1 LTS Desktop) Feature Parity Matrix

All system packages are **official Canonical Ubuntu 26.04 LTS packages** (except `quickshell`, built daily from upstream against Ubuntu 26.04 Qt6 ABI), with GNOME completely stripped and Obuntu's configs/scripts deployed cleanly under `/usr/local/bin/`, `/usr/share/obuntu/`, and `/etc/obuntu/`.

| Omarchy Component | Obuntu Implementation | Source |
|---|---|---|
| Arch Linux base | Official **Ubuntu 26.04.1 LTS Desktop** (full Desktop drivers/NVIDIA/Wi-Fi, **all GNOME stripped & APT-pinned out**, `/etc/os-release` intact for Qualys) | Official Ubuntu 26.04.1 ISO |
| `pacman` / `yay` / AUR | Official Ubuntu `apt` + approved signed catalogue (`obuntu-pkg`) | Official Ubuntu APT |
| Omarchy delayed mirror | **Direct upstream Ubuntu `resolute-security` & `resolute-updates`** + 4h instant `unattended-upgrades` + daily CI signed `quickshell` repo | Official Ubuntu APT + GitHub Pages |
| Limine / Arch boot | Official Ubuntu **signed GRUB2 + UEFI Secure Boot shim + LUKS2 FDE** | Official Ubuntu Boot Chain |
| Hyprland compositor | Official Ubuntu `hyprland` + complete Omarchy Hyprlang config (dwindle/master/floating/grouped/scratchpad/10 workspaces) | Official Ubuntu + `/usr/share/obuntu/hypr/` |
| Omarchy Quickshell | **Quickshell `v0.3.2`** (`quickshell_*.deb`) + native QML `TopBar` & obsidian `MenuOverlay` + automatic Waybar/Fuzzel/Mako fallback | Signed `quickshell` APT + `/usr/share/obuntu/quickshell/` |
| Login manager | Stripped-back official Ubuntu **`greetd` + `tuigreet`** (zero GDM3 / zero GNOME) + TTY recovery | Official Ubuntu + `/usr/share/obuntu/greetd/` |
| Unified Command Menu (`Super+Space`) | Exact Omarchy Quattro `Go...` tree (`Apps`, `Appearance`, `Trigger`, `Setup`, `Install`, `Remove`, `Update`, `Learn`, `System`) | `/usr/share/obuntu/menu/omarchy-menu.json` |
| Quick Actions (`Super+Ctrl+Alt+Space`) | `obuntu-quick-actions` + direct `Super+Ctrl+Alt+*` hotkeys | `/usr/local/bin/obuntu-quick-actions` |
| Tailscale & Taildrop | Full Tailscale signed Ubuntu APT setup, connect/disconnect, exit nodes, Taildrop send & receive | `/usr/local/bin/obuntu-tailscale`, `obuntu-share` |
| Setup Hub | Exact Omarchy `Setup...` (`Defaults`, `Plugins`, `Security`, `Git`, `Config`, `Keyboard`, `Input`, `Region`, `Network` incl. Tailscale/DNS/Hostname/Wi-Fi QR) | `/usr/local/bin/obuntu-setup` |
| Security Hub | All Omarchy security controls + CE+ (`CE+ Audit`, `AI Security Diag`, `Evidence Export`, `Qualys`, `SSH`, `Fingerprint`, `FIDO2`, `Secure Boot & LUKS2`, `TPM2`, `UFW`, `AppArmor & Auditd`, `Sudoless Docker`, `Passwordless Sudo/Login`, `USB Policy`) | `/usr/local/bin/obuntu-security` |
| Shortcut Reference (`Super+K`) | Dynamically parsed from `bindings.conf` + `~/.config/hypr/user.conf` | `/usr/local/bin/obuntu-hotkeys` |
| Theme Engine | Single-source TOML engine with **16 coordinated themes**, live hot-reload, wallpaper generator, cycling & rollback | `/usr/local/bin/obuntu-theme-set` |
| Terminal & Shell | Official Ubuntu **Foot** (default) + **Ghostty**, Bash, Starship, Tmux, Zoxide, Fzf, Ripgrep, `fd`/`bat` shims, Eza, Btop, Fastfetch, Direnv | Official Ubuntu + `/usr/share/obuntu/` |
| Capture, Recording, OCR & QR | Official Ubuntu Grim + Slurp + `wf-recorder` + Hyprpicker + local Tesseract OCR + `zbarimg` QR scan + CE+ capture purge | Official Ubuntu + `/usr/local/bin/obuntu-capture` |
| Clipboard | Official Ubuntu `wl-clipboard` + `cliphist` (RAM-only + instant CE+ wipe) | Official Ubuntu + `/usr/local/bin/obuntu-clipboard` |
| AI Diagnostics & CE+ | `obuntu-diag` (`--ai`, `--json`, `--evidence`) + `obuntu-qualys-check` + 15-min systemd telemetry into Quickshell top bar | `/usr/local/bin/obuntu-diag` |
| AI Voice Dictation | `obuntu-dictate` (`Alt+Space`, UK `AltGr`-safe, local offline Whisper/Voxtype, `en-GB` default) | `/usr/local/bin/obuntu-dictate` |
| AI Developer Integration | `obuntu-ai` (`Super+Ctrl+X`) + `/etc/obuntu/ai-policy.toml` (local-only & PII redaction by default) | `/usr/local/bin/obuntu-ai` |
| Web Apps | 18 isolated WebApp presets (Teams, Outlook, M365, GitHub, Claude, ChatGPT, DeepSeek, Basecamp, HEY, Zoom, WhatsApp, Discord, Spotify, YouTube, X, Maps, Photos, Grafana) | `/usr/local/bin/obuntu-webapp` |
| Config Recovery | Config snapshot & rollback manager | `/usr/local/bin/obuntu-recovery` |
