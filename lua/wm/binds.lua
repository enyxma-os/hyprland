-- =====================================================
-- enyxma pencere yönetimi kısayolları
-- Uygulama başlatma pencere işlemleri odak ve çalışma alanları
-- =====================================================

-- Ana değiştirici tuş
local MOD = "SUPER"

-- Ortam değişkeni okuma yardımcısı
local function get_env(name)
    local val = os.getenv(name)
    if val == nil or val == "" then
        return nil
    end
    return val
end

-- Kurulu olan ilk uygulamayı başlatan kabuk zinciri oluşturulur
-- Böylece aynı yapılandırma farklı sistemlerde doğrudan çalışır
local function find_first_binary(candidates)
    local parts = {}
    for _, binary_name in ipairs(candidates) do
        parts[#parts + 1] = "( command -v " .. binary_name .. " >/dev/null 2>&1 && " .. binary_name .. " )"
    end
    parts[#parts + 1] = "true"
    return table.concat(parts, " || ")
end

-- Tercih edilen uygulamalar
local function read_enyxma_setting(key)
    local home = get_env("HOME")
    if not home then return nil end
    local f = io.open(home .. "/.config/enyxma/settings.json", "r")
    if not f then return nil end
    local content = f:read("*a")
    f:close()
    if not content then return nil end
    return content:match('"' .. key .. '"%s*:%s*"([^"]+)"')
end

local function qs_call(target, action)
    local qs_env = (get_env("QS_CONFIG_PATH") or ""):gsub("'", "'\\''")
    return "if command -v enyxma-shell-ipc >/dev/null 2>&1; then enyxma-shell-ipc "
        .. target .. " " .. action
        .. "; else for p in '" .. qs_env .. "' \"$HOME/.local/share/enyxma-shell/runtime/shell.qml\" \"$HOME/.config/quickshell/enyxma/shell.qml\" \"$HOME/.config/quickshell/shell.qml\"; do "
        .. "[ -n \"$p\" ] && [ -f \"$p\" ] && exec env -u QS_CONFIG_PATH quickshell -p \"$p\" ipc call "
        .. target .. " " .. action .. "; done; fi"
end

local terminal         = get_env("TERMINAL") or "( command -v kitty >/dev/null 2>&1 && kitty -o remember_window_size=no ) || " .. find_first_binary({ "foot", "alacritty", "wezterm", "ghostty" })
local file_manager     = get_env("FILEMANAGER") or find_first_binary({ "dolphin", "nautilus", "thunar", "nemo", "pcmanfm" })
local app_launcher     = get_env("MENU") or qs_call("launcher", "toggle")
local web_browser      = get_env("BROWSER") or find_first_binary({ "librewolf", "firefox", "brave", "chromium", "google-chrome-stable" })
local screen_lock      = find_first_binary({ "enyxma-lock", "hyprlock", "swaylock" })

local function build_term_cmd(pref, run_app)
    local known = {
        kitty     = run_app and ("kitty -o remember_window_size=no -e " .. run_app) or "kitty -o remember_window_size=no",
        foot      = run_app and ("foot -e " .. run_app) or "foot",
        alacritty = run_app and ("alacritty -e " .. run_app) or "alacritty",
        wezterm   = run_app and ("wezterm start -- " .. run_app) or "wezterm",
        ghostty   = run_app and ("ghostty -e " .. run_app) or "ghostty",
    }
    local fallback = run_app
        and ("( command -v kitty >/dev/null 2>&1 && kitty -o remember_window_size=no -e " .. run_app .. " ) || ( command -v foot >/dev/null 2>&1 && foot -e " .. run_app .. " ) || ( command -v alacritty >/dev/null 2>&1 && alacritty -e " .. run_app .. " ) || ( command -v wezterm >/dev/null 2>&1 && wezterm start -- " .. run_app .. " ) || ( command -v ghostty >/dev/null 2>&1 && ghostty -e " .. run_app .. " ) || true")
        or terminal
    if pref and known[pref] then
        return "if command -v " .. pref .. " >/dev/null 2>&1; then " .. known[pref] .. "; else " .. fallback .. "; fi"
    end
    return fallback
end

-- Ekran goruntusu alma komutlari
local screenshot_screen    = "sh -c 'grim - | wl-copy && notify-send -a \"Enyxma\" \"Ekran Goruntusu\" \"Tam ekran panoya kopyalandi\" -t 2000'"
local screenshot_region    = "sh -c 'grim -g \"$(slurp)\" - | wl-copy && notify-send -a \"Enyxma\" \"Ekran Alintisi\" \"Secilen alan panoya kopyalandi\" -t 2000'"
local screenshot_save_full = "sh -c 'mkdir -p \"$HOME/Pictures/Screenshots\" && FILE=\"$HOME/Pictures/Screenshots/enyxma_$(date +%Y%m%d_%H%M%S).png\" && grim \"$FILE\" && notify-send -a \"Enyxma\" \"Ekran Goruntusu\" \"$FILE\" -t 2000'"
local screenshot_studio    = "if command -v enyxma-shot >/dev/null 2>&1; then enyxma-shot; else " .. screenshot_region .. "; fi"
local lens_studio          = "if command -v enyxma-shot >/dev/null 2>&1; then enyxma-shot --lens; else " .. screenshot_region .. "; fi"
local lens_translate       = "if command -v enyxma-shot >/dev/null 2>&1; then enyxma-shot --translate; else " .. screenshot_region .. "; fi"
local clipboard_menu       = qs_call("launcher", "clipboard")

-- =====================================================
-- UYGULAMA KISAYOLLARI
-- =====================================================

hl.bind(MOD .. " + Return", function()
    hl.exec_cmd(build_term_cmd(read_enyxma_setting("defaultTerminal"), nil))
end)
hl.bind(MOD .. " + Q", hl.dsp.window.close())
hl.bind(MOD .. " + SHIFT + Q", hl.dsp.window.kill())
hl.bind(MOD .. " + E", function()
    local pref = read_enyxma_setting("defaultFileManager")
    if pref == "yazi" then
        hl.exec_cmd(build_term_cmd(read_enyxma_setting("defaultTerminal"), "yazi"))
    elseif pref == "dolphin" or pref == "nautilus" or pref == "thunar" or pref == "nemo" or pref == "pcmanfm" then
        hl.exec_cmd("if command -v " .. pref .. " >/dev/null 2>&1; then " .. pref .. "; else " .. file_manager .. "; fi")
    else
        hl.exec_cmd(file_manager)
    end
end)
hl.bind(MOD .. " + Y", function()
    hl.exec_cmd(build_term_cmd(read_enyxma_setting("defaultTerminal"), "yazi"))
end)
hl.bind(MOD .. " + R", hl.dsp.exec_cmd(app_launcher))
hl.bind(MOD .. " + W", hl.dsp.exec_cmd(web_browser))
hl.bind(MOD .. " + L", hl.dsp.exec_cmd(screen_lock))
hl.bind(MOD .. " + SHIFT + V", hl.dsp.exec_cmd(clipboard_menu))
hl.bind(MOD .. " + SHIFT + R", hl.dsp.exec_cmd("hyprctl reload && notify-send -a \"Enyxma\" \"Hyprland\" \"Yapılandırma yenilendi\" -t 1800"))
hl.bind(MOD .. " + SHIFT + E", hl.dsp.exec_cmd(qs_call("session", "toggle")))

-- Ekran goruntusu kisayollari
hl.bind("Print", hl.dsp.exec_cmd(screenshot_screen))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(screenshot_studio))
hl.bind(MOD .. " + Print", hl.dsp.exec_cmd(screenshot_studio))
hl.bind(MOD .. " + SHIFT + S", hl.dsp.exec_cmd(screenshot_studio))
hl.bind(MOD .. " + SHIFT + O", hl.dsp.exec_cmd(lens_studio))
hl.bind(MOD .. " + ALT + T", hl.dsp.exec_cmd(lens_translate))
hl.bind(MOD .. " + ALT + S", hl.dsp.exec_cmd(screenshot_save_full))

-- =====================================================
-- PENCERE DURUMLARI
-- =====================================================

hl.bind(MOD .. " + F", hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
hl.bind(MOD .. " + SHIFT + F", hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }))
hl.bind(MOD .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(MOD .. " + P", hl.dsp.window.pseudo())
hl.bind(MOD .. " + SHIFT + P", hl.dsp.window.pin({ action = "toggle" }))
hl.bind(MOD .. " + J", (EnyxmaLayouts and EnyxmaLayouts.for_layout) and EnyxmaLayouts.for_layout({
    dwindle   = hl.dsp.layout("togglesplit"),
    scrolling = hl.dsp.layout("promote"),
    monocle   = hl.dsp.layout("cyclenext"),
    master    = hl.dsp.layout("swapwithmaster"),
    default   = hl.dsp.layout("togglesplit"),
}) or hl.dsp.layout("togglesplit"))
if EnyxmaLayouts then
    -- Çalışma alanı bazlı düzen değiştir (dwindle -> scrolling -> monocle -> master)
    hl.bind(MOD .. " + ALT + L", EnyxmaLayouts.cycle)
    hl.bind(MOD .. " + ALT + J", EnyxmaLayouts.reset)
    hl.bind(MOD .. " + ALT + left", EnyxmaLayouts.for_layout({
        scrolling = hl.dsp.layout("move -col"),
        monocle   = hl.dsp.layout("cycleprev"),
        master    = hl.dsp.layout("cycleprev"),
    }))
    hl.bind(MOD .. " + ALT + right", EnyxmaLayouts.for_layout({
        scrolling = hl.dsp.layout("move +col"),
        monocle   = hl.dsp.layout("cyclenext"),
        master    = hl.dsp.layout("cyclenext"),
    }))
end
hl.bind(MOD .. " + G", function()
    local ok = os.execute("command -v enyxma-shell-ipc >/dev/null 2>&1")
    if ok == true or ok == 0 then
        hl.exec_cmd(qs_call("scene", "toggle gaming"))
    elseif GamingMode and GamingMode.toggle then
        GamingMode.toggle()
    end
end)
hl.bind(MOD .. " + ALT + G", hl.dsp.exec_cmd(qs_call("scene", "cycle")))
hl.bind(MOD .. " + SHIFT + G", hl.dsp.group.toggle())
hl.bind("ALT + Tab", hl.dsp.focus({ workspace = "previous" }))
hl.bind("ALT + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(MOD .. " + C", hl.dsp.window.center())

-- =====================================================
-- ODAK YÖNLENDİRME VE PENCERE TAŞIMA
-- =====================================================

local directions = { "left", "right", "up", "down" }
local resize_deltas = {
    left  = { x = -40, y = 0 },
    right = { x = 40,  y = 0 },
    up    = { x = 0,   y = -40 },
    down  = { x = 0,   y = 40 },
}

for _, direction in ipairs(directions) do
    hl.bind(MOD .. " + " .. direction, hl.dsp.focus({ direction = direction }))
    hl.bind(MOD .. " + SHIFT + " .. direction, hl.dsp.window.move({ direction = direction }))
    hl.bind(MOD .. " + CTRL + " .. direction, hl.dsp.window.swap({ direction = direction }))

    local delta = resize_deltas[direction]
    hl.bind(MOD .. " + SHIFT + CTRL + " .. direction, hl.dsp.window.resize({ x = delta.x, y = delta.y, relative = true }), { repeating = true })
end

-- =====================================================
-- ÇOKLU EKRAN KONTROLLERİ
-- =====================================================

hl.bind(MOD .. " + comma", hl.dsp.focus({ monitor = "-1" }))
hl.bind(MOD .. " + period", hl.dsp.focus({ monitor = "+1" }))
hl.bind(MOD .. " + SHIFT + comma", hl.dsp.window.move({ monitor = "-1" }))
hl.bind(MOD .. " + SHIFT + period", hl.dsp.window.move({ monitor = "+1" }))

-- ÇALIŞMA ALANLARI
-- =====================================================

-- Onuncu tuş sıfır tuşuna denk gelir
for i = 1, 10 do
    local key = i % 10
    hl.bind(MOD .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(MOD .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Mevcut çalışma alanları arasında tekerlek ile gezinme
hl.bind(MOD .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(MOD .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Özel çalışma alanı (M: aç/kapat, SHIFT+M: pencereyi gönder, geri almak için açıkken SUPER+SHIFT+1..4)
hl.bind(MOD .. " + M", hl.dsp.workspace.toggle_special("magic"))
hl.bind(MOD .. " + SHIFT + M", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(MOD .. " + ALT + R", hl.dsp.exec_cmd("command -v enyxma-record >/dev/null 2>&1 && enyxma-record panel toggle || true"))
hl.bind(MOD .. " + CTRL + R", hl.dsp.exec_cmd("command -v enyxma-record >/dev/null 2>&1 && enyxma-record toggle || true"))
hl.bind(MOD .. " + CTRL + P", hl.dsp.exec_cmd("command -v enyxma-record >/dev/null 2>&1 && enyxma-record pause || true"))
hl.bind(MOD .. " + ALT + BackSpace", hl.dsp.exec_cmd("command -v enyxma-record >/dev/null 2>&1 && enyxma-record replay save || true"))

-- =====================================================
-- FARE ILE PENCERE İŞLEMLERİ
-- =====================================================

hl.bind(MOD .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(MOD .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- =====================================================
-- MEDYA VE DONANIM TUŞLARI
-- =====================================================

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("command -v wpctl >/dev/null 2>&1 && wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ || pactl set-sink-volume @DEFAULT_SINK@ +5%"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("command -v wpctl >/dev/null 2>&1 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- || pactl set-sink-volume @DEFAULT_SINK@ -5%"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("command -v wpctl >/dev/null 2>&1 && wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle || pactl set-sink-mute @DEFAULT_SINK@ toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("command -v wpctl >/dev/null 2>&1 && wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle || pactl set-source-mute @DEFAULT_SOURCE@ toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(qs_call("brightness", "stepUp") .. " || (command -v brightnessctl >/dev/null 2>&1 && brightnessctl -e4 -n2 set 5%+)"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(qs_call("brightness", "stepDown") .. " || (command -v brightnessctl >/dev/null 2>&1 && brightnessctl -e4 -n2 set 5%-)"), { locked = true, repeating = true })

hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })


-- =====================================================
-- ENYXMA SHELL IPC KISAYOLLARI
-- =====================================================
hl.bind(MOD .. " + space", hl.dsp.exec_cmd(qs_call("launcher", "toggle")))
hl.bind(MOD .. " + Tab", hl.dsp.exec_cmd(qs_call("overview", "toggle")))
hl.bind(MOD .. " + ALT + space", hl.dsp.exec_cmd(qs_call("launcher", "menu")))
hl.bind(MOD .. " + D", hl.dsp.exec_cmd(qs_call("dashboard", "toggle")))
hl.bind(MOD .. " + B", hl.dsp.exec_cmd(qs_call("bar", "toggle")))
hl.bind(MOD .. " + N", hl.dsp.exec_cmd(qs_call("notifications", "toggle")))
hl.bind(MOD .. " + T", hl.dsp.exec_cmd(qs_call("wallpaper", "cycle")))
hl.bind(MOD .. " + SHIFT + T", hl.dsp.exec_cmd(qs_call("wallpaper", "toggle")))
hl.bind(MOD .. " + I", hl.dsp.exec_cmd(qs_call("settings", "toggle")))
hl.bind(MOD .. " + idotless", hl.dsp.exec_cmd(qs_call("settings", "toggle")))
hl.bind(MOD .. " + K", hl.dsp.exec_cmd(qs_call("kit", "toggle")))
