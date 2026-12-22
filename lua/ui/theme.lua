-- =====================================================
-- enyxma arayüz ve görünüm modülü
-- Boşluklar kenarlık renkler yerleşim ve animasyonlar
-- =====================================================

-- Matugen dinamik renklerini güvenli şekilde yükle Fail-Safe
local function load_dynamic_colors()
    local xdg = os.getenv("XDG_CONFIG_HOME")
    local home = os.getenv("HOME")
    local candidates = {}
    if xdg and xdg ~= "" then
        candidates[#candidates + 1] = xdg .. "/hypr/colors.lua"
    end
    if home and home ~= "" then
        candidates[#candidates + 1] = home .. "/.config/hypr/colors.lua"
    end
    candidates[#candidates + 1] = "colors.lua"
    for _, path in ipairs(candidates) do
        if path then
            local f = io.open(path, "r")
            if f then
                f:close()
                local ok, mod = pcall(dofile, path)
                if ok and type(mod) == "table" then
                    return mod
                end
            end
        end
    end
    return nil
end

-- Enyxma Ayarlar panelinin kalıcı JSON dosyasını güvenli şekilde oku (~/.config/enyxma/settings.json)
-- Böylece hyprctl reload / SUPER+SHIFT+R kullanıcının manuel görünüm ayarlarını asla sıfırlamaz.
local function load_user_settings()
    local xdg = os.getenv("XDG_CONFIG_HOME")
    local home = os.getenv("HOME")
    local candidates = {}
    if xdg and xdg ~= "" then
        candidates[#candidates + 1] = xdg .. "/enyxma/settings.json"
    end
    if home and home ~= "" then
        candidates[#candidates + 1] = home .. "/.config/enyxma/settings.json"
    end
    local raw = nil
    for _, path in ipairs(candidates) do
        local f = io.open(path, "r")
        if f then
            raw = f:read("*a")
            f:close()
            break
        end
    end
    if not raw or raw == "" then
        return nil
    end
    local function get_bool(key)
        if raw:match('"' .. key .. '"%s*:%s*true') then return true end
        if raw:match('"' .. key .. '"%s*:%s*false') then return false end
        return nil
    end
    local function get_num(key)
        local v = raw:match('"' .. key .. '"%s*:%s*(-?%d+%.?%d*)')
        return v and tonumber(v) or nil
    end
    if get_bool("customHyprStyle") ~= true then
        return { vrr = get_num("hyprVrr"), auto_hdr = get_bool("hyprAutoHdr") }
    end
    return {
        custom = true,
        custom_rounding = get_bool("customHyprRounding"),
        gaps_in = get_num("hyprGapsIn"),
        gaps_out = get_num("hyprGapsOut"),
        border_size = get_num("hyprBorderSize"),
        rounding = get_num("hyprRounding"),
        active_opacity = get_num("hyprActiveOpacity"),
        inactive_opacity = get_num("hyprInactiveOpacity"),
        blur = get_bool("hyprBlur"),
        shadow = get_bool("hyprShadow"),
        animations = get_bool("hyprAnimations"),
        vrr = get_num("hyprVrr"),
        auto_hdr = get_bool("hyprAutoHdr"),
    }
end

local dyn = load_dynamic_colors()
local usr = load_user_settings()
local active_a = (dyn and dyn.accent) or "rgba(7aa2f7ee)"
local active_b = (dyn and (dyn.accent_secondary or dyn.outline)) or "rgba(bb9af7ee)"
local inactive_col = (dyn and dyn.outline) or "rgba(3b4261aa)"
local gaps_in = (usr and usr.custom and usr.gaps_in ~= nil) and usr.gaps_in or ((dyn and dyn.gaps_in ~= nil) and dyn.gaps_in or 5)
local gaps_out = (usr and usr.custom and usr.gaps_out ~= nil) and usr.gaps_out or ((dyn and dyn.gaps_out ~= nil) and dyn.gaps_out or 10)
local border_size = (usr and usr.custom and usr.border_size ~= nil) and usr.border_size or ((dyn and dyn.border_size ~= nil) and dyn.border_size or 2)
local is_solid = dyn and (dyn.style_profile == "solid" or dyn.style_profile == "sharp" or dyn.preset == "gotham")
local use_usr_rounding = usr and usr.custom and usr.rounding ~= nil and (not is_solid or usr.custom_rounding == true)
local rounding = use_usr_rounding and usr.rounding or ((dyn and dyn.rounding ~= nil) and dyn.rounding or 10)
local active_opacity = (usr and usr.custom and usr.active_opacity ~= nil) and usr.active_opacity or 1.0
local inactive_opacity = (usr and usr.custom and usr.inactive_opacity ~= nil) and usr.inactive_opacity or 0.95
local shadow_enabled = true
local blur_enabled = true
local anims_enabled = true
if usr and usr.custom then
    if usr.shadow ~= nil then shadow_enabled = usr.shadow end
    if usr.blur ~= nil then blur_enabled = usr.blur end
    if usr.animations ~= nil then anims_enabled = usr.animations end
end
local vrr_mode = (usr and usr.vrr ~= nil) and usr.vrr or nil

-- Genel görünüm ayarları
hl.config({
    general = {
        gaps_in  = gaps_in,
        gaps_out = gaps_out,

        border_size = border_size,

        col = {
            active_border   = { colors = { active_a, active_b }, angle = 45 },
            inactive_border = inactive_col,
        },

        resize_on_border = true,
        allow_tearing    = false,

        layout = "dwindle",
    },
})

-- Süsleme ayarları
hl.config({
    decoration = {
        rounding       = rounding,
        rounding_power = 2,

        active_opacity   = active_opacity,
        inactive_opacity = inactive_opacity,

        shadow = {
            enabled      = shadow_enabled,
            range        = 8,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled  = blur_enabled,
            size     = 4,
            passes   = 2,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = anims_enabled,
    },

    -- Tam ekran video/oyun gecislerinde HDR/SDR modeset kaynakli 1-2sn kararmayi onler (SettingsState.hyprAutoHdr ile yonetilir)
    render = {
        cm_auto_hdr = (usr and usr.auto_hdr == true) and 1 or 0,
    },
})

if vrr_mode ~= nil then
    hl.config({ misc = { vrr = vrr_mode } })
end

-- Yumuşak hareket eğrileri
hl.curve("enyxmaSmooth",     { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1 } } })
hl.curve("enyxmaTransition", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("enyxmaFast",       { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("enyxmaLinear",     { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("enyxmaSpring",     { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

-- Animasyon yaprakları
hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "enyxmaLinear" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "enyxmaSmooth" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "enyxmaSpring" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "enyxmaSpring", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "enyxmaLinear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "enyxmaLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "enyxmaLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "enyxmaFast" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "enyxmaSmooth" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "enyxmaSmooth", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "enyxmaLinear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "enyxmaLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "enyxmaLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "enyxmaLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "enyxmaLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "enyxmaLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "enyxmaFast" })

-- =====================================================
-- DWINDLE YERLEŞİMİ
-- =====================================================

-- force_split değeri 2 yeni pencerenin her zaman sağa veya alta bölünmesini sağlar
-- preserve_split bölünme yönünü korur
-- Bu iki ayar pencerelerin üst üste binmesini engeller
hl.config({
    dwindle = {
        force_split    = 2,
        preserve_split = true,
        smart_split    = false,
        smart_resizing = true,
    },
})

-- Usta yerleşimi için yeni pencere konumu
hl.config({
    master = {
        new_status = "master",
    },
})

-- Kaydırma yerleşimi için tek sütunda tam ekran davranışı
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

-- Akıllı boşluk kuralı
-- Tek pencere kaldığında boşluklar kaldırılır
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })

-- Çeşitli ayarlar, XWayland ve Hyprland 0.56+ ekosistem standartları
hl.config({
    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = 0x0b0f14,
        anr_missed_pings         = 3,
        on_focus_under_fullscreen = 1,
        allow_session_lock_restore = true,
        focus_on_activate        = true,
    },
    xwayland = {
        force_zero_scaling = true,
    },
    ecosystem = {
        no_update_news = true,
        no_donation_nag = true,
    },
    binds = {
        hide_special_on_workspace_change = true,
    },
})

-- Sekmeli pencere grubu çubuğu
hl.config({
    group = {
        col = {
            border_active   = active_a,
            border_inactive = inactive_col,
        },
        groupbar = {
            enabled       = true,
            font_size     = 10,
            gradients     = false,
            render_titles = true,
            col = {
                active   = active_a,
                inactive = inactive_col,
            },
        },
    },
})
