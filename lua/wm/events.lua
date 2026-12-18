-- =====================================================
-- enyxma akıllı olaylar ve uzaysal mantık Smart Event Hooks
-- Hyprland 0.56+ Pure Lua API
-- GamingMode, Odak Koruma, Geometrik Auto-Tab ve Zen Modu
-- =====================================================

-- ═══════════════════════════════════════════
-- 1. DURUM YÖNETİMİ RAM İçi, Sıfır Gecikme
-- ═══════════════════════════════════════════
local ws_window_counts = {}
local zen_bar_hidden = false

-- Dikkat dağıtıcı iletişim ve medya uygulamaları
local DISTRACTORS = {
    "discord", "telegram-desktop", "org.telegram.desktop",
    "slack", "signal", "spotify", "webcord", "vesktop"
}

local function is_distractor(class)
    for _, d in ipairs(DISTRACTORS) do
        if class == d then return true end
    end
    return false
end

local function get_ws_id(w)
    if not w then return -1 end
    if type(w.workspace) == "table" and w.workspace.id then
        return w.workspace.id
    elseif type(w.workspace) == "number" then
        return w.workspace
    end
    return -1
end

-- ═══════════════════════════════════════════
-- 2. GAMING / DÜŞÜK GECİKME MODU SUPER+G
-- ═══════════════════════════════════════════
GamingMode = {
    active = false,
    saved = nil,
}

local function safe_get_cfg(key, fallback)
    if type(hl.get_config) ~= "function" then
        return fallback
    end
    local ok, val = pcall(hl.get_config, key)
    if ok and val ~= nil then
        return val
    end
    return fallback
end

function GamingMode.toggle()
    GamingMode.active = not GamingMode.active
    if GamingMode.active then
        GamingMode.saved = {
            allow_tearing = safe_get_cfg("general.allow_tearing", false),
            vrr = safe_get_cfg("misc.vrr", 0),
            animations = safe_get_cfg("animations.enabled", true),
            blur = safe_get_cfg("decoration.blur.enabled", true),
            shadow = safe_get_cfg("decoration.shadow.enabled", true),
        }
        hl.config({
            general = { allow_tearing = true },
            misc = { vrr = 2 },
            animations = { enabled = false },
            decoration = {
                blur = { enabled = false },
                shadow = { enabled = false },
            },
        })
        Utils.notify(Utils.t("Oyun Modu Aktif", "Gaming Mode Enabled"), Utils.t("Düşük gecikme — VRR etkin; bulanıklık, gölge ve animasyonlar kapatıldı.", "Low latency — VRR enabled; blur, shadows, and animations disabled."), 3000)
    else
        local s = GamingMode.saved or {}
        hl.config({
            general = { allow_tearing = s.allow_tearing == true },
            misc = { vrr = s.vrr ~= nil and s.vrr or 0 },
            animations = { enabled = s.animations ~= false },
            decoration = {
                blur = { enabled = s.blur ~= false },
                shadow = { enabled = s.shadow ~= false },
            },
        })
        GamingMode.saved = nil
        if zen_bar_hidden then
            zen_bar_hidden = false
            hl.config({
                decoration = { dim_inactive = false, dim_strength = 0.0 }
            })
            Utils.qs_ipc("bar", "show")
        end
        Utils.notify(Utils.t("Normal Mod Aktif", "Normal Mode Restored"), Utils.t("Bulanıklık, gölgeler ve animasyonlar yeniden açıldı.", "Blur, shadows, and animations re-enabled."), 3000)
    end
end

-- ═══════════════════════════════════════════
-- 3. WINDOW OPEN — Auto-Tab + Focus Stealing Koruması
-- ═══════════════════════════════════════════
hl.on("window.open", function(w)
    if not w then return end

    local class = string.lower(w.class or "")

    -- Dikkat dağıtıcı uygulama → sessizce Workspace 9'a taşı, odağı koru
    if is_distractor(class) then
        local addr = w.address or ""
        if addr ~= "" then
            hl.dispatch(hl.dsp.window.move({ workspace = 9, silent = true, window = "address:" .. addr }))
            Utils.notify(Utils.t("Odak Korundu", "Focus Preserved"), (w.title or class) .. Utils.t(" sessizce Çalışma Alanı 9'a taşındı.", " moved silently to Workspace 9."), 3000)
        end
        return
    end

    -- Normal uygulama → Çalışma alanı pencere sayacı ve Auto-Tab
    local ws_id = get_ws_id(w)
    if ws_id ~= -1 then
        ws_window_counts[ws_id] = (ws_window_counts[ws_id] or 0) + 1

        if ws_window_counts[ws_id] >= 3 and not w.floating then
            hl.dispatch(hl.dsp.group.toggle())
            Utils.notify(Utils.t("Otomatik Sekme", "Auto-Tab Enabled"), Utils.t("Alan daraldığı için pencereler sekmeli gruba alındı.", "Windows grouped into tabs to preserve space."), 2500)
        end
    end
end)

-- ═══════════════════════════════════════════
-- 4. WINDOW CLOSE — Pencere Sayacı ve Zen Bar Kurtarma
-- ═══════════════════════════════════════════

local function is_zen_window(w)
    if not w then return false end
    local class = string.lower(w.class or "")
    local is_zen_app = (class == "mpv" or class == "gamescope" or class == "steam_app" or string.find(class, "steam_app_") ~= nil)
    local is_fullscreen = (w.fullscreen == true or w.fullscreen == 1 or w.fullscreen == 2)
    return is_zen_app or is_fullscreen
end

local function hide_bar_for_zen()
    if zen_bar_hidden then return end
    zen_bar_hidden = true
    hl.config({
        decoration = { dim_inactive = true, dim_strength = 0.4 }
    })
    Utils.qs_ipc("bar", "hide")
end

local function restore_bar_from_zen()
    if not zen_bar_hidden then return end
    zen_bar_hidden = false
    hl.config({
        decoration = { dim_inactive = false, dim_strength = 0.0 }
    })
    Utils.qs_ipc("bar", "show")
end

hl.on("window.close", function(w)
    if not w then return end
    local ws_id = get_ws_id(w)

    if ws_id ~= -1 and ws_window_counts[ws_id] then
        ws_window_counts[ws_id] = math.max(0, ws_window_counts[ws_id] - 1)
    end

    if is_zen_window(w) then
        restore_bar_from_zen()
    end
end)

-- ═══════════════════════════════════════════
-- 5. ZEN MODE Focus Tracker & Bar Gizleme
-- ═══════════════════════════════════════════
hl.on("window.active", function(w)
    -- GamingMode aktifken özel parlaklık/dim ayarlarını ezme
    if GamingMode.active then return end

    if not w then
        restore_bar_from_zen()
        return
    end

    if is_zen_window(w) then
        hide_bar_for_zen()
    else
        restore_bar_from_zen()
    end
end)

return {
    GamingMode = GamingMode
}
