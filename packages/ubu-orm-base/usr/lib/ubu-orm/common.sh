#!/usr/bin/env bash
# Shared helper library for Ubu-Orm utilities
set -euo pipefail

UBU_ORM_SHARE="/usr/share/ubu-orm"
UBU_ORM_ETC="/etc/ubu-orm"
UBU_ORM_LIB="/usr/lib/ubu-orm"
UBU_ORM_USER_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/ubu-orm"
UBU_ORM_USER_STATE="${XDG_STATE_HOME:-$HOME/.local/state}/ubu-orm"
UBU_ORM_USER_DATA="${XDG_DATA_HOME:-$HOME/.local/share}/ubu-orm"

ubu_orm_profile() {
  if [[ -f "${UBU_ORM_ETC}/profile" ]]; then
    tr -d '[:space:]' < "${UBU_ORM_ETC}/profile"
  else
    echo "enterprise"
  fi
}

ubu_orm_notify() {
  local title="$1"
  local body="${2:-}"
  local urgency="${3:-normal}"
  if command -v notify-send >/dev/null 2>&1 && [[ -n "${WAYLAND_DISPLAY:-}${DISPLAY:-}" ]]; then
    notify-send -a "Ubu-Orm" -u "$urgency" "$title" "$body" || true
  fi
}

ubu_orm_term_run() {
  local title="$1"
  shift
  if command -v foot >/dev/null 2>&1 && [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
    foot --app-id="ubu-orm-float" --title="$title" -- "$@"
  elif command -v ghostty >/dev/null 2>&1 && [[ -n "${WAYLAND_DISPLAY:-}" ]]; then
    ghostty --title="$title" -e "$@"
  else
    "$@"
  fi
}

ubu_orm_ensure_user_dirs() {
  mkdir -p \
    "${UBU_ORM_USER_CONFIG}" \
    "${UBU_ORM_USER_STATE}" \
    "${UBU_ORM_USER_DATA}" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/hypr" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/ubu-orm" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/foot" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/waybar" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/mako" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/fuzzel" \
    "${XDG_CONFIG_HOME:-$HOME/.config}/btop/themes"
}
