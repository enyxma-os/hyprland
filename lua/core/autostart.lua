-- =====================================================
-- enyxma otomatik başlatma modülü
-- Temel arka plan servisleri burada başlatılır
-- Enyxma Shell ve Wayland oturum standartlarıyla tam uyumludur
-- =====================================================

-- Başlatma olayı dinlenir
hl.on("hyprland.start", function()
    -- 1. UWSM oturumunu hazır işaretle → graphical-session.target aktifleşir
    -- Bu çağrı olmadan systemd user servisleri quickshell, cliphist ve benzeri servisler başlayamaz
    hl.exec_cmd("command -v uwsm >/dev/null 2>&1 && uwsm finalize")

    -- 2. Masaüstü oturum değişkenleri D-Bus ve systemd ortamına aktarılır
    hl.exec_cmd("command -v dbus-update-activation-environment >/dev/null 2>&1 && dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP")

    -- 3. Enyxma Shell masaüstü kabuğu
    -- Systemd user servisi enyxma-shell etkinse mükerrer başlatılmaz, değilse yedek olarak çalıştırılır
    hl.exec_cmd("systemctl --user is-enabled --quiet enyxma-shell 2>/dev/null || ( command -v enyxma-shell >/dev/null 2>&1 && enyxma-shell ) || ( command -v quickshell >/dev/null 2>&1 && [ -f \"$HOME/.config/quickshell/enyxma/shell.qml\" ] && quickshell -p \"$HOME/.config/quickshell/enyxma/shell.qml\" ) || ( command -v quickshell >/dev/null 2>&1 && quickshell ) || true")

    -- 4. Duvar kağıdı motoru (enyxma-shell kendi BackgroundLayer'ını çizdiği için yalnızca yedek modda açılır)
    hl.exec_cmd("systemctl --user is-enabled --quiet enyxma-shell 2>/dev/null || if command -v awww-daemon >/dev/null 2>&1; then exec awww-daemon; elif command -v swww-daemon >/dev/null 2>&1; then exec swww-daemon; fi")

    -- 5. Güç yönetimi ve ekran kilidi zamanlayıcısı
    hl.exec_cmd("if command -v hypridle >/dev/null 2>&1; then if [ -f \"$HOME/.config/enyxma/hypridle.conf\" ]; then exec hypridle -c \"$HOME/.config/enyxma/hypridle.conf\"; else exec hypridle; fi; fi")

    -- 6. Polkit yetki istemcisi (systemd user servisi etkinse mükerrer başlatmaz)
    hl.exec_cmd("systemctl --user is-enabled --quiet hyprpolkitagent 2>/dev/null || if command -v hyprpolkitagent >/dev/null 2>&1; then exec hyprpolkitagent; elif command -v polkit-gnome-authentication-agent-1 >/dev/null 2>&1; then exec polkit-gnome-authentication-agent-1; elif command -v lxpolkit >/dev/null 2>&1; then exec lxpolkit; fi")

    -- 7. Pano geçmişi cliphist (resmi Hyprland Wiki: metin ve görsel ayrı izleyiciler)
    hl.exec_cmd("command -v cliphist >/dev/null 2>&1 && command -v wl-paste >/dev/null 2>&1 && wl-paste --type text --watch cliphist store")
    hl.exec_cmd("command -v cliphist >/dev/null 2>&1 && command -v wl-paste >/dev/null 2>&1 && wl-paste --type image --watch cliphist store")

    -- 8. İmleç teması ve boyutu
    local cursor_theme = "Bibata-Modern-Ice"
    local cursor_size = 24
    local home = os.getenv("HOME")
    if home then
        local ok, cols = pcall(dofile, home .. "/.config/hypr/colors.lua")
        if ok and type(cols) == "table" then
            if type(cols.cursor_theme) == "string" and cols.cursor_theme ~= "" then
                cursor_theme = cols.cursor_theme:gsub("[^%w%-%_]", "")
            end
            if type(cols.cursor_size) == "number" then
                cursor_size = math.floor(cols.cursor_size)
            end
        end
    end
    hl.exec_cmd(string.format("command -v hyprctl >/dev/null 2>&1 && (hyprctl setcursor %s %d || hyprctl setcursor Adwaita %d)", cursor_theme, cursor_size, cursor_size))
end)
