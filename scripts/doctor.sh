#!/usr/bin/env bash
set -euo pipefail

# Read-only dependency and session check for Enyxma Hyprland.
# Exit 0 when all required tools are present; exit 1 otherwise.

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_OK=$'\e[32m' C_WARN=$'\e[33m' C_FAIL=$'\e[31m' C_DIM=$'\e[2m' C_RST=$'\e[0m'
else
  C_OK="" C_WARN="" C_FAIL="" C_DIM="" C_RST=""
fi

IS_TR=0
case "${LC_ALL:-${LANG:-}}" in tr*|TR*) IS_TR=1 ;; esac
t() { if (( IS_TR )); then printf '%s' "$1"; else printf '%s' "$2"; fi; }

FAIL=0
WARN=0
MISSING_REQ=()

ok()   { printf '%s[ OK ]%s %-18s %s\n' "$C_OK"   "$C_RST" "$1" "$2"; }
warn() { printf '%s[WARN]%s %-18s %s\n' "$C_WARN" "$C_RST" "$1" "$2"; WARN=$((WARN + 1)); }
fail() { printf '%s[FAIL]%s %-18s %s\n' "$C_FAIL" "$C_RST" "$1" "$2"; FAIL=$((FAIL + 1)); }

check_req() {
  if command -v "$1" >/dev/null 2>&1; then
    ok "$1" "$(t "$2" "$3")"
  else
    fail "$1" "$(t "eksik; $4" "missing; $5")"
    [[ " ${MISSING_REQ[*]} " == *" $1 "* ]] || MISSING_REQ+=("$1")
  fi
}

check_opt() {
  if command -v "$1" >/dev/null 2>&1; then
    ok "$1" "$(t "$2" "$3")"
  else
    warn "$1" "$(t "isteğe bağlı; $4" "optional; $5")"
  fi
}

printf '%s== %s ==%s\n' "$C_DIM" "$(t "Enyxma Hyprland Teşhis" "Enyxma Hyprland Doctor")" "$C_RST"

printf '\n%s\n' "$(t "Zorunlu:" "Required:")"
check_req Hyprland "Hyprland 0.56+ pencere yöneticisi" "Hyprland 0.56+ compositor" "oturum başlatılamaz"                   "session cannot start"
check_req hyprctl  "Hyprland IPC"                      "Hyprland IPC"              "canlı yenileme ve ayarlar çalışmaz"    "live reload and settings IPC fail"

printf '\n%s\n' "$(t "İsteğe bağlı:" "Optional:")"
if command -v kitty >/dev/null 2>&1 || command -v foot >/dev/null 2>&1; then
  ok "terminal" "$(t "kitty veya foot bulundu" "kitty or foot detected")"
else
  warn "terminal" "$(t "isteğe bağlı; SUPER + Return tepki vermez" "optional; SUPER + Return does nothing")"
fi
check_opt hyprlock         "Ekran kilidi"           "Lock screen"             "SUPER + L tepki vermez"                                  "SUPER + L has no effect"
check_opt hypridle         "Otomatik kilit / DPMS"  "Idle lock / DPMS"        "boşta kalma otomasyonu devre dışı"                       "idle automation disabled"
check_opt wpctl            "Ses tuşları"            "Volume keys"             "ses kısayolları işlemez"                                 "audio keys have no effect"
check_opt brightnessctl    "Parlaklık tuşları"      "Brightness keys"         "parlaklık kısayolları işlemez"                           "backlight keys have no effect"
check_opt playerctl        "Medya tuşları"          "Media keys"              "medya kısayolları işlemez"                               "play/pause keys have no effect"
check_opt wl-copy          "Wayland pano"           "Wayland clipboard"       "pano kısayolları çalışmaz"                               "clipboard shortcuts fail"
check_opt cliphist         "Pano geçmişi"           "Clipboard history"       "SUPER + SHIFT + V tepki vermez"                          "SUPER + SHIFT + V has no effect"
check_opt notify-send      "Masaüstü bildirimleri"  "Desktop notifications"   "mod bildirimleri atlanır"                                "mode notifications skipped"
check_opt lua              "Lua geliştirici aracı"  "Lua dev tooling"         "sadece just check için gerekir"                          "only needed for just check"
check_opt enyxma-shell-ipc "Enyxma Shell IPC"       "Enyxma Shell companion"  "SUPER + I / SUPER + K işlemez — codeberg.org/enyxma/shell" "SUPER + I / SUPER + K ignored — codeberg.org/enyxma/shell"
check_opt enyxma-record    "Enyxma Record"          "Enyxma Record companion" "SUPER + CTRL + R işlemez — codeberg.org/enyxma/record"   "SUPER + CTRL + R ignored — codeberg.org/enyxma/record"

printf '\n%s\n' "$(t "Yapılandırma ve Oturum:" "Config & Session:")"
HYPR_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
if [[ -f "$HYPR_DIR/hyprland.lua" ]]; then
  ok "hyprland.lua" "$(t "bulundu: $HYPR_DIR/hyprland.lua" "found at $HYPR_DIR/hyprland.lua")"
else
  warn "hyprland.lua" "$(t "bulunamadı: $HYPR_DIR/hyprland.lua" "not found at $HYPR_DIR/hyprland.lua")"
fi

if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  ok "session" "$(t "aktif Hyprland oturumu algılandı" "active Hyprland session detected")"
else
  warn "session" "$(t "aktif Hyprland oturumu dışında" "not inside an active Hyprland session")"
fi

printf '\n%s\n' "$(t "Özet: $FAIL eksik zorunlu, $WARN uyarı." "Summary: $FAIL failed, $WARN warnings.")"
if (( ${#MISSING_REQ[@]} > 0 )); then
  printf '%s %s\n' "$(t "Eksik zorunlu araçlar:" "Missing required tools:")" "${MISSING_REQ[*]}"
  printf '%s\n' "$(t "Not: Hyprland 0.56+ Fedora'da COPR, Arch'ta resmi depo/AUR veya NixOS Flake üzerinden kurulur." "Note: Hyprland 0.56+ requires COPR on Fedora, official repos/AUR on Arch, or the NixOS Flake.")"
fi

(( FAIL == 0 ))
