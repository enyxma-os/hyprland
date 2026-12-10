#!/usr/bin/env bash
set -euo pipefail

# Read-only dependency and session check for Enyxma Hyprland.
# Exit 0 when all required tools are present; exit 1 otherwise.

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_OK=$'\e[32m' C_WARN=$'\e[33m' C_FAIL=$'\e[31m' C_DIM=$'\e[2m' C_RST=$'\e[0m'
else
  C_OK="" C_WARN="" C_FAIL="" C_DIM="" C_RST=""
fi

FAIL=0
WARN=0
MISSING_REQ=()
MISSING_OPT=()

ok()   { printf '%s[ OK ]%s %-18s %s\n' "$C_OK"   "$C_RST" "$1" "$2"; }
warn() { printf '%s[WARN]%s %-18s %s\n' "$C_WARN" "$C_RST" "$1" "$2"; WARN=$((WARN + 1)); }
fail() { printf '%s[FAIL]%s %-18s %s\n' "$C_FAIL" "$C_RST" "$1" "$2"; FAIL=$((FAIL + 1)); }

check_req() {
  if command -v "$1" >/dev/null 2>&1; then
    ok "$1" "$2"
  else
    fail "$1" "missing; $3"
    [[ " ${MISSING_REQ[*]} " == *" $4 "* ]] || MISSING_REQ+=("$4")
  fi
}

check_opt() {
  if command -v "$1" >/dev/null 2>&1; then
    ok "$1" "$2"
  else
    warn "$1" "optional; $3"
    [[ " ${MISSING_OPT[*]} " == *" $4 "* ]] || MISSING_OPT+=("$4")
  fi
}

print_install_hint() {
  local label="$1"; shift
  local pkgs=("$@")
  (( ${#pkgs[@]} == 0 )) && return
  if command -v pacman >/dev/null 2>&1; then
    printf '  %s (Arch):   sudo pacman -S %s\n' "$label" "${pkgs[*]}"
  elif command -v dnf >/dev/null 2>&1; then
    printf '  %s (Fedora): sudo dnf install %s\n' "$label" "${pkgs[*]}"
  elif command -v apt-get >/dev/null 2>&1; then
    printf '  %s (Debian): sudo apt install %s\n' "$label" "${pkgs[*]}"
  elif command -v nix >/dev/null 2>&1; then
    printf '  %s (Nix):    use nixosModules.default or homeManagerModules.default\n' "$label"
  else
    printf '  %s packages: %s\n' "$label" "${pkgs[*]}"
  fi
}

printf '%s== Enyxma Hyprland Doctor ==%s\n' "$C_DIM" "$C_RST"

printf '\nRequired:\n'
check_req Hyprland "Hyprland 0.56+ compositor" "session cannot start"        hyprland
check_req hyprctl  "Hyprland IPC"              "live reload and binds fail"  hyprland
check_req lua      "Lua syntax tooling"        "just check cannot validate"  lua

printf '\nOptional:\n'
if command -v kitty >/dev/null 2>&1 || command -v foot >/dev/null 2>&1; then
  ok "terminal" "kitty or foot detected"
else
  warn "terminal" "optional; SUPER + Return will do nothing"
  MISSING_OPT+=(kitty)
fi
check_opt hyprlock         "Lock screen"            "SUPER + L has no effect"          hyprlock
check_opt hypridle         "Idle lock / DPMS"       "idle automation disabled"         hypridle
check_opt wpctl            "Volume keys"            "audio keys have no effect"        wireplumber
check_opt brightnessctl    "Brightness keys"        "backlight keys have no effect"    brightnessctl
check_opt playerctl        "Media keys"             "play/pause keys have no effect"   playerctl
check_opt wl-copy          "Wayland clipboard"      "clipboard shortcuts fail"         wl-clipboard
check_opt cliphist         "Clipboard history"      "SUPER + SHIFT + V has no effect"  cliphist
check_opt notify-send      "Desktop notifications"  "mode notifications skipped"       libnotify
check_opt enyxma-shell-ipc "Enyxma Shell IPC"       "SUPER + I / SUPER + K ignored"    enyxma-shell
check_opt enyxma-record    "Screen recorder"        "SUPER + CTRL + R ignored"         enyxma-record

printf '\nConfig & Session:\n'
HYPR_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
if [[ -f "$HYPR_DIR/hyprland.lua" ]]; then
  ok "hyprland.lua" "found at $HYPR_DIR/hyprland.lua"
else
  warn "hyprland.lua" "not found at $HYPR_DIR/hyprland.lua"
fi

if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  ok "session" "active Hyprland session detected"
else
  warn "session" "not inside an active Hyprland session"
fi

printf '\nSummary: %d failed, %d warnings.\n' "$FAIL" "$WARN"
if (( ${#MISSING_REQ[@]} > 0 || ${#MISSING_OPT[@]} > 0 )); then
  printf '\nSuggested next step (read-only hint; nothing was installed):\n'
  print_install_hint "Required" "${MISSING_REQ[@]}"
  print_install_hint "Optional" "${MISSING_OPT[@]}"
fi

(( FAIL == 0 ))
