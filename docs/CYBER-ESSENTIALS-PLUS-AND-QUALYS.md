# Cyber Essentials Plus v3.3.1 & Qualys Cloud Agent Compliance Guide (Obuntu)

## 1. Official Ubuntu 26.04 LTS Identity (Qualys Cloud Agent / VMDR)

Qualys Cloud Agent reads `/etc/os-release` and the `dpkg` database to match Ubuntu USNs (Ubuntu Security Notices) and QIDs.

- **Untouched OS Identity:** Obuntu never alters `/etc/os-release` (`ID=ubuntu`, `VERSION_ID="26.04"`, `VERSION_CODENAME=resolute`).
- **Official Kernel & Boot Chain:** Uses the official Ubuntu 26.04.1 LTS signed Linux kernel, signed GRUB2, and UEFI Secure Boot shim.
- **Qualys Enrollment:** Run `obuntu-qualys-check --setup` (or via `Super + Ctrl + S` -> *Qualys Cloud Agent*).

## 2. Instant Upstream Security Updates (14-Day CE+ Patch SLA)

Unlike Omarchy on Arch Linux (which uses a delayed mirror), Obuntu connects directly to official Ubuntu `resolute`, `resolute-updates`, and `resolute-security` repositories:

- `obuntu-instant-update.timer` runs every **4 hours** (`apt-get update && unattended-upgrade -v`).
- `fwupd` keeps UEFI/BIOS and peripheral firmware patched.
- `.github/workflows/upstream-apt-release.yml` automatically rebuilds `quickshell` and `obuntu-*` `.deb` packages daily against `ubuntu:26.04`, signs the APT repository (`InRelease` / `Release.gpg`), and publishes instant signed updates.
- The Quickshell top bar shows live security patch status (`🛡 CE+ PASS` vs `↑ N Sec`) and flags `reboot-required` immediately.

## 3. Cyber Essentials Plus Control Mapping

| CE+ Control | Obuntu Implementation | Verification Command |
|---|---|---|
| Supported OS & Software | Official Ubuntu 26.04 LTS + signed Obuntu APT repo | `obuntu-diag` |
| Automatic Security Updates | `unattended-upgrades` + 4h systemd timer (zero delay) | `systemctl status obuntu-instant-update.timer` |
| Host Firewall | `ufw` enabled by default (`deny incoming`, `allow outgoing`) | `sudo ufw status verbose` |
| Mandatory Access Control | AppArmor enforcing + `auditd` + `fail2ban` + sysctl hardening | `sudo aa-status` |
| Full-Disk Encryption | Interactive LUKS2 FDE in ISO autoinstall (`storage`) | `lsblk -f` |
| UEFI Secure Boot | Official Ubuntu signed shim & kernel preserved in ISO | `mokutil --sb-state` |
| Least Privilege | Passwordless `sudo` explicitly removed; PAM pwquality | `obuntu-security sudo` |
| Screen Lock Timeout | `hypridle` 5-minute mandatory lock (`hyprlock` PAM) | `/usr/share/obuntu/hypr/hypridle.conf` |
| Application Control | Approved signed APT catalogue (`obuntu-pkg`) | `obuntu-pkg list` |
| Data Hygiene (PII) | RAM-only clipboard in Enterprise profile + instant wipe | `obuntu-clipboard wipe` |
| AI Data Boundary | Local-only Ollama/Whisper + PII redaction by default | `/etc/obuntu/ai-policy.toml` |
| Audit Evidence | One-command JSON + Markdown + dpkg inventory bundle | `obuntu-diag --evidence` |
