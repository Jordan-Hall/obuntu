#!/usr/bin/env bash
# End-to-end verification inside a pristine official ubuntu:26.04 container:
# - Installs our GPG-signed APT repo & full ubu-orm-enterprise metapackage
# - Verifies Quickshell binary, Hyprland, zero GNOME bloat, genuine Ubuntu /etc/os-release,
#   16 themes, hotkeys, Qualys check, AI & CE+ diagnostics, evidence export, and APT policy.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[test] Validating autoinstall YAML manifests..."
python3 - <<PY
import pathlib, yaml
for p in sorted(pathlib.Path("${ROOT_DIR}/iso/autoinstall").glob("*/user-data")):
    data = yaml.safe_load(p.read_text())
    assert "autoinstall" in data and data["autoinstall"]["version"] == 1, f"Invalid autoinstall in {p}"
    print(f"  [PASS] Valid YAML: {p}")
PY

echo "[test] Running full end-to-end install & verification in clean official ubuntu:26.04..."
docker run --rm \
  -v "${ROOT_DIR}/build/apt-repo:/ubu-orm-repo:ro" \
  ubuntu:26.04 bash -lc '
    set -euo pipefail
    export DEBIAN_FRONTEND=noninteractive

    apt-get update -qq
    apt-get install -y -qq --no-install-recommends ca-certificates gnupg >/dev/null

    mkdir -p /etc/apt/keyrings /etc/ubu-orm
    cp /ubu-orm-repo/ubu-orm-archive-keyring.gpg /etc/apt/keyrings/ubu-orm-archive-keyring.gpg
    chmod 0644 /etc/apt/keyrings/ubu-orm-archive-keyring.gpg

    cat > /etc/apt/sources.list.d/ubu-orm.sources <<EOF
Types: deb
URIs: file:/ubu-orm-repo
Suites: resolute
Components: main
Signed-By: /etc/apt/keyrings/ubu-orm-archive-keyring.gpg
EOF

    echo "[1/9] Verifying GPG-signed APT repository update..."
    apt-get update

    echo "[2/9] Installing full ubu-orm-enterprise metapackage (includes Quickshell + Hyprland + CE+ policy)..."
    apt-get install -y ubu-orm-enterprise

    echo "[3/9] Verifying official Ubuntu 26.04 LTS identity intact (Qualys Cloud Agent requirement)..."
    grep -q "^ID=ubuntu" /etc/os-release
    grep -q "^VERSION_ID=\"26.04\"" /etc/os-release

    echo "[4/9] Verifying GNOME bloat is completely excluded..."
    for forbidden in gnome-shell gdm3 ubuntu-desktop ubuntu-desktop-minimal; do
      if dpkg-query -W --showformat="\${Status}" "$forbidden" 2>/dev/null | grep -q "install ok installed"; then
        echo "FAIL: Forbidden GNOME package installed: $forbidden" >&2
        exit 1
      fi
    done

    echo "[5/9] Verifying compiled Quickshell binary & dynamic library resolution..."
    command -v quickshell
    if ldd /usr/bin/quickshell | grep -q "not found"; then
      ldd /usr/bin/quickshell
      echo "FAIL: Missing shared libraries for quickshell" >&2
      exit 1
    fi
    quickshell --version || true
    command -v Hyprland
    command -v foot
    command -v ghostty

    echo "[6/9] Verifying Theme Engine (16 themes) & User Init..."
    /usr/lib/ubu-orm/init-user.sh
    test "$(ubu-orm-theme-set --list | wc -l)" -ge 16
    ubu-orm-theme-set --no-reload tokyo-night
    ubu-orm-theme-set --no-reload crown-enterprise
    ubu-orm-theme-set --no-reload --rollback
    test -f ~/.config/ubu-orm/current/shell.json
    test -f ~/.config/ubu-orm/current/hyprland.conf
    test -f ~/.config/ubu-orm/current/foot-colors.ini

    echo "[7/9] Verifying Omarchy Menu Tree, Tailscale, Hotkeys & Approved APT Catalogue policy..."
    ubu-orm-menu --dump | grep -q "\[setup.security\]"
    ubu-orm-menu --dump | grep -q "\[install.service\]"
    ubu-orm-menu --dump | grep -q "\[trigger.capture\]"
    command -v ubu-orm-tailscale
    test "$(ubu-orm-hotkeys --plain | wc -l)" -ge 50
    ubu-orm-pkg list | grep -q "thunar"
    if ubu-orm-pkg install some-unapproved-package 2>/dev/null; then
      echo "FAIL: Enterprise policy should block unapproved packages!" >&2
      exit 1
    fi

    echo "[8/9] Verifying Qualys Cloud Agent readiness check..."
    ubu-orm-qualys-check

    echo "[9/9] Verifying AI Diagnostics, CE+ Audit JSON & Assessor Evidence Bundle..."
    ubu-orm-diag --json | jq -e ".os_pretty and .qualys_ready == true and (.checks | length >= 10)" >/dev/null
    ubu-orm-diag --ai
    ubu-orm-diag --evidence
    ls -la ~/ubu-orm-ceplus-evidence-*

    echo "=== ALL END-TO-END PACKAGE, QUICKSHELL, QUALYS & CE+ TESTS PASSED ==="
  '
