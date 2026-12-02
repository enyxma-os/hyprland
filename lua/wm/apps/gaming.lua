-- =====================================================
-- Enyxma Oyun, Steam ve Düşük Gecikme Kuralları
-- =====================================================

-- Steam alt diyalogları yüzer, ana vitrin döşemeli açılır
hl.window_rule({
    name  = "steam-dialogs-floating",
    match = { class = "^steam$" },
    float = true,
})

hl.window_rule({
    name    = "steam-main-tiled",
    match   = { class = "^steam$", title = "^Steam$" },
    tile    = true,
    opacity = "1.0 override 1.0 override 1.0 override",
})

-- Steam, Proton, Gamescope ve native oyun pencereleri tam opak ve düşük gecikmeli çalışır
hl.window_rule({
    name         = "games-performance",
    match        = { class = "^(steam_app_.*|gamescope|lutris|heroic|bottles|cs2|dota2)$" },
    opacity      = "1.0 override 1.0 override 1.0 override",
    idle_inhibit = "fullscreen",
    immediate    = true,
})
