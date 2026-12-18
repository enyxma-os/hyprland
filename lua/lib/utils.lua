-- =====================================================
-- enyxma yardımcı kütüphane Utils Library
-- Hyprland 0.56+ Pure Lua API
-- Global Utils nesnesi: Asenkron komutlar, native bildirimler ve Shell IPC
-- =====================================================

Utils = {}

-- Asenkron kabuk komutu Hyprland UI ana döngüsünü asla bloklamaz
function Utils.async_cmd(cmd)
    if cmd and cmd ~= "" then
        os.execute(cmd .. " > /dev/null 2>&1 &")
    end
end

-- Enyxma dil ayarını ~/.config/enyxma/settings.json dosyasından okur
function Utils.is_en()
    local home = os.getenv("HOME")
    if not home or home == "" then return false end
    local f = io.open(home .. "/.config/enyxma/settings.json", "r")
    if not f then return false end
    local content = f:read("*a")
    f:close()
    if not content then return false end
    return content:match('"language"%s*:%s*"([^"]+)"') == "en"
end

function Utils.t(tr, en)
    if Utils.is_en() then return en end
    return tr
end

-- Enyxma Shell bildirim sistemine notify-send üzerinden bildirim gönderir
function Utils.notify(title, message, timeout)
    Utils.notify_send(title, message, timeout)
end

-- Zengin masaüstü bildirimi libnotify üzerinden
function Utils.notify_send(title, message, timeout)
    timeout = timeout or 2500
    local safe_title = tostring(title):gsub("'", "'\\''")
    local safe_msg = tostring(message or ""):gsub("'", "'\\''")
    Utils.async_cmd(string.format("notify-send -a 'Enyxma' '%s' '%s' -t %d", safe_title, safe_msg, timeout))
end

-- Enyxma Shell Quickshell IPC çağrısı Örn: Utils.qs_ipc("bar", "show")
function Utils.qs_ipc(target, action)
    local qs_env = (os.getenv("QS_CONFIG_PATH") or ""):gsub("'", "'\\''")
    Utils.async_cmd(string.format(
        "if command -v enyxma-shell-ipc >/dev/null 2>&1; then enyxma-shell-ipc %s %s; else " ..
        "for p in '%s' \"$HOME/.local/share/enyxma-shell/runtime/shell.qml\" \"$HOME/.config/quickshell/enyxma/shell.qml\" \"$HOME/.config/quickshell/shell.qml\"; do " ..
        "[ -n \"$p\" ] && [ -f \"$p\" ] && exec env -u QS_CONFIG_PATH quickshell -p \"$p\" ipc call %s %s; " ..
        "done; fi",
        target, action, qs_env, target, action
    ))
end

return Utils
