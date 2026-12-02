-- =====================================================
-- enyxma pencere ve katman kuralları Rules
-- Hyprland 0.56+ Pure Lua API
-- Modüler alan kuralları, dinamik opaklık etiketi ve Enyxma Shell katmanları
-- =====================================================

-- ═══════════════════════════════════════════
-- 1. ÇEKİRDEK PENCERE VE ETİKET KURALLARI
-- ═══════════════════════════════════════════

-- Tüm uygulamalardan gelen sahte büyütme istekleri yok sayılır
hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

-- XWayland sürükleme ve hayalet odak sorunlarını giderir
hl.window_rule({
    name  = "fix-xwayland-drag-drop",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Akıllı boşluk kurallarına eşlik eden kenarlık sıfırlama
hl.window_rule({
    name        = "collapsed-window-borders",
    match       = { float = false, workspace = "w[tv1]" },
    border_size = 0,
    rounding    = 0,
})

hl.window_rule({
    name        = "single-window-borders",
    match       = { float = false, workspace = "f[1]" },
    border_size = 0,
    rounding    = 0,
})

-- Tam ekranda boşta kalma kilidini önle
hl.window_rule({
    name         = "fullscreen-idle-inhibit",
    match        = { fullscreen = true },
    idle_inhibit = "fullscreen",
})

-- ═══════════════════════════════════════════
-- 2. MODÜLER UYGULAMA KURALLARI lua/wm/apps/*
-- ═══════════════════════════════════════════

local app_rule_modules = {
    "lua.wm.apps.system",
    "lua.wm.apps.browsers",
    "lua.wm.apps.media",
    "lua.wm.apps.gaming",
    "lua.wm.apps.dev",
}

for _, mod_name in ipairs(app_rule_modules) do
    if package and package.loaded then
        package.loaded[mod_name] = nil
    end
    local ok, err = pcall(require, mod_name)
    if not ok and print then
        print("enyxma kural modülü yüklenemedi " .. mod_name .. ": " .. tostring(err))
    end
end

-- Dinamik opaklık etiketi: uygulama kurallarından SONRA gelir ki terminal/IDE
-- kurallarını ve kitty background_opacity alfa kanalını tamamen ezebilsin.
-- SUPER + SHIFT + O ile herhangi bir pencere anında tam opak yapılabilir.
hl.window_rule({
    name    = "tag-opaque-override",
    match   = { tag = "opaque" },
    opaque  = true,
    opacity = "1.0 override 1.0 override 1.0 override",
})

-- ═══════════════════════════════════════════
-- 3. ENYXMA SHELL VE SİSTEM KATMAN KURALLARI
-- ═══════════════════════════════════════════

-- Alan seçim katmanında animasyon kapatılır
hl.layer_rule({
    name    = "selection-layer-no-anim",
    match   = { namespace = "^selection$" },
    no_anim = true,
})

-- Enyxma Shell & Record katmanları tüm animasyonlarını kendi QML motorunda
-- yönetir; Hyprland kompozitör animasyonu kapatılarak çift animasyon ve
-- yön tutarsızlığı tamamen önlenir.
hl.layer_rule({
    name    = "enyxma-shell-no-anim",
    match   = { namespace = "^enyxma-.*" },
    no_anim = true,
})

-- Yalnızca üst bar cam yüzeyinde kontrollü arka plan bulanıklığı;
-- tam ekran saydam açılır katmanlarda hayalet blur kapalı.
hl.layer_rule({
    name         = "enyxma-bar-blur",
    match        = { namespace = "^enyxma-bar$" },
    blur         = true,
    ignore_alpha = 0.2,
})
