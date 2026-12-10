#!/usr/bin/env bash
set -euo pipefail

# Read-only, distro-agnostic preflight check for Enyxma Hyprland (pure Lua, 0.56+).
# Exit 0 when all required dependencies are present (warnings allowed); exit 1 otherwise.

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_OK=$'\e[32m' C_WARN=$'\e[33m' C_FAIL=$'\e[31m' C_DIM=$'\e[2m' C_RST=$'\e[0m'
else
  C_OK="" C_WARN="" C_FAIL="" C_DIM="" C_RST=""
fi

FAIL=0
WARN=0

ok()   { printf '%s[ OK ]%s %-18s %s\n' "$C_OK"   "$C_RST" "$1" "$2"; }
warn() { printf '%s[WARN]%s %-18s %s\n' "$C_WARN" "$C_RST" "$1" "$2"; WARN=$((WARN + 1)); }
fail() { printf '%s[FAIL]%s %-18s %s\n' "$C_FAIL" "$C_RST" "$1" "$2"; FAIL=$((FAIL + 1)); }

check_req() {
  if command -v "$1" >/dev/null 2>&1; then ok "$1" "$2"; else fail "$1" "missing — $2"; fi
}

check_opt() {
  if command -v "$1" >/dev/null 2>&1; then ok "$1" "$2"; else warn "$1" "optional — $2"; fi
}

printf '%s== Enyxma Hyprland Doctor ==%s\n' "$C_DIM" "$C_RST"

printf '\nRequired:\n'
check_req Hyprland "Hyprland compositor (0.56+ Lua API)"
check_req hyprctl  "Hyprland IPC control"
check_req lua      "Lua syntax and tooling"

printf '\nOptional (keybinds fall back cleanly if missing):\n'
if command -v kitty >/dev/null 2>&1 || command -v foot >/dev/null 2>&1; then
  ok "terminal" "kitty or foot detected"
else
  warn "terminal" "optional — install kitty or foot (SUPER + Return)"
fi
check_opt hyprlock         "Screen lock (SUPER + L)"
check_opt hypridle         "Idle lock and DPMS automation"
check_opt wpctl            "Volume keys (WirePlumber)"
check_opt brightnessctl    "Brightness keys"
check_opt playerctl        "Media playback keys"
check_opt wl-copy          "Wayland clipboard (wl-clipboard)"
check_opt cliphist         "Clipboard history (SUPER + SHIFT + V)"
check_opt notify-send      "Desktop notifications (libnotify)"
check_opt enyxma-shell-ipc "Enyxma Shell panels, Settings (SUPER + I), Kit (SUPER + K)"
check_opt enyxma-record    "Screen recorder keybinds (SUPER + CTRL + R)"

printf '\nConfig & Session:\n'
HYPR_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
if [[ -f "$HYPR_DIR/hyprland.lua" ]]; then
  ok "hyprland.lua" "found at $HYPR_DIR/hyprland.lua"
else
  warn "hyprland.lua" "not linked yet at $HYPR_DIR/hyprland.lua"
fi

if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  ok "session" "active Hyprland session detected"
else
  warn "session" "not inside an active Hyprland session"
fi

printf '\nSummary: %d failed, %d warnings.\n' "$FAIL" "$WARN"
(( FAIL == 0 ))
