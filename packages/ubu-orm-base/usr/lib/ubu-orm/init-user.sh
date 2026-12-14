#!/usr/bin/env bash
# First-login & upgrade-safe user configuration initialiser (preserves user overrides)
set -euo pipefail
source /usr/lib/ubu-orm/common.sh

ubu_orm_ensure_user_dirs
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"

link_or_copy_default() {
  local src="$1"
  local dst="$2"
  if [[ -e "$src" && ! -e "$dst" ]]; then
    mkdir -p "$(dirname "$dst")"
    cp -a "$src" "$dst"
  fi
}

# Hyprland config entrypoints (user overrides live in ~/.config/hypr/user.conf)
link_or_copy_default "/usr/share/ubu-orm/hypr/hyprland.conf" "${CFG}/hypr/hyprland.conf"
link_or_copy_default "/usr/share/ubu-orm/hypr/hypridle.conf" "${CFG}/hypr/hypridle.conf"
link_or_copy_default "/usr/share/ubu-orm/hypr/hyprlock.conf" "${CFG}/hypr/hyprlock.conf"
link_or_copy_default "/usr/share/ubu-orm/hypr/hyprpaper.conf" "${CFG}/hypr/hyprpaper.conf"
if [[ ! -f "${CFG}/hypr/user.conf" ]]; then
  cat > "${CFG}/hypr/user.conf" <<'EOF'
# Ubu-Orm user overrides — preserved across package upgrades.
# Add custom monitor rules, keybindings, or window rules here.
EOF
fi

# Foot, Starship, Tmux, Btop, Fuzzel, Mako, Waybar defaults
link_or_copy_default "/usr/share/ubu-orm/foot/foot.ini" "${CFG}/foot/foot.ini"
link_or_copy_default "/usr/share/ubu-orm/starship/starship.toml" "${CFG}/starship.toml"
link_or_copy_default "/usr/share/ubu-orm/tmux/tmux.conf" "${CFG}/tmux/tmux.conf"
link_or_copy_default "/usr/share/ubu-orm/btop/btop.conf" "${CFG}/btop/btop.conf"
link_or_copy_default "/usr/share/ubu-orm/waybar/config.jsonc" "${CFG}/waybar/config.jsonc"
link_or_copy_default "/usr/share/ubu-orm/waybar/style.css" "${CFG}/waybar/style.css"
link_or_copy_default "/usr/share/ubu-orm/mako/config" "${CFG}/mako/config"
link_or_copy_default "/usr/share/ubu-orm/fuzzel/fuzzel.ini" "${CFG}/fuzzel/fuzzel.ini"

# Initialise default theme if none active yet
if [[ ! -f "${UBU_ORM_USER_STATE}/current-theme" ]]; then
  if command -v ubu-orm-theme-set >/dev/null 2>&1; then
    default_theme="tokyo-night"
    [[ "$(ubu_orm_profile)" == "enterprise" ]] && default_theme="crown-enterprise"
    ubu-orm-theme-set --no-reload "$default_theme" || true
  fi
fi

# Ensure bashrc sources Ubu-Orm shell integration
if [[ -f "${HOME}/.bashrc" ]] && ! grep -q "ubu-orm/shell/bashrc.sh" "${HOME}/.bashrc"; then
  printf '\n# Ubu-Orm Omarchy shell environment\n[ -f /usr/share/ubu-orm/shell/bashrc.sh ] && source /usr/share/ubu-orm/shell/bashrc.sh\n' >> "${HOME}/.bashrc"
fi

echo "1.0.0" > "${UBU_ORM_USER_STATE}/initialized-version"
