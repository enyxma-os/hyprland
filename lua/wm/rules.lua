-- =====================================================
-- enyxma pencere ve katman kuralları Rules
-- Hyprland 0.56+ Pure Lua API
-- Pencere davranışları, opasite, sistem float ve Enyxma Shell blur katmanları
-- =====================================================

-- ═══════════════════════════════════════════
-- 1. TEMEL PENCERE KURALLARI Declarative API
-- ═══════════════════════════════════════════

-- Tüm uygulamalardan gelen sahte büyütme istekleri yok sayılır
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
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
    name  = "collapsed-window-borders",
    match = { float = false, workspace = "w[tv1]" },
    border_size = 0,
    rounding    = 0,
})

hl.window_rule({
    name  = "single-window-borders",
    match = { float = false, workspace = "f[1]" },
    border_size = 0,
    rounding    = 0,
})

-- Kimlik doğrulama pencereleri her zaman yüzer konumda açılır
hl.window_rule({
    name  = "auth-dialogs-floating",
    match = { class = "^(pinentry|pinentry-gtk-2|pinentry-qt|pinentry-gnome3|hyprpolkitagent|org.kde.polkit-kde-authentication-agent-1)$" },
    float  = true,
    center = true,
})

-- Dosya seçme ve sistem paylaşım pencereleri yüzer konumda açılır
hl.window_rule({
    name  = "file-pickers-floating",
    match = {
        class = "^(xdg-desktop-portal-gtk|xdg-desktop-portal-kde|org.gnome.Nautilus|hyprland-share-picker)$",
        title = "^(Open|Save|Save As|Select|Choose).*",
    },
    float  = true,
    size   = { "monitor_w*0.55", "monitor_h*0.65" },
    center = true,
})

-- Resim içinde resim penceresi sağ alt köşede açılır ve sabitlenir
hl.window_rule({
    name  = "picture-in-picture-floating",
    match = { title = "^(Picture-in-Picture|Picture in picture|Resim içinde resim|Pencere içinde pencere|Görüntü içinde görüntü)$" },
    float = true,
    pin   = true,
    keep_aspect_ratio = true,
    size  = { "monitor_w*0.25", "monitor_h*0.25" },
    move  = { "monitor_w-window_w-24", "monitor_h-window_h-24" },
})

-- Uçbirimler için hafif saydamlık
hl.window_rule({
    name  = "terminal-opacity",
    match = { class = "^(kitty|foot|alacritty|wezterm|konsole)$" },
    opacity = "0.96 0.88",
})

-- Hyprland çalıştır penceresi
hl.window_rule({
    name  = "hyprland-run-floating",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})

-- Alan seçim katmanında animasyon kapatılır
hl.layer_rule({
    name  = "selection-layer-no-anim",
    match = { namespace = "^selection$" },
    no_anim = true,
})

-- ═══════════════════════════════════════════
-- 2. UYGULAMA VE OYUN PENCERE KURALLARI
-- ═══════════════════════════════════════════

-- Sistem araçları ve medya oynatıcıları yüzer konumda açılır
hl.window_rule({
    name  = "system-tools-floating",
    match = { class = "^(pavucontrol|blueman-manager|\\.blueman-manager-wrapped|nm-connection-editor|org\\.gnome\\.Calculator|imv|mpv)$" },
    float = true,
})

-- Dosya işlem ve değiştirme onay pencereleri
hl.window_rule({
    name  = "file-op-dialogs-floating",
    match = { title = "^(Confirm to replace files|File Operation Progress)$" },
    float = true,
})

-- Steam diyalogları yüzer, ana Steam vitrini döşemeli açılır
hl.window_rule({
    name  = "steam-dialogs-floating",
    match = { class = "^steam$" },
    float = true,
})

hl.window_rule({
    name  = "steam-main-tiled",
    match = { class = "^steam$", title = "^Steam$" },
    tile  = true,
})

-- Geliştirici ortamı opasitesi
hl.window_rule({
    name    = "ide-opacity",
    match   = { class = "^(code|Code|codium|vscodium|antigravity-ide)$" },
    opacity = "0.95 0.90",
})

-- Tam ekranda boşta kalma kilidini önle
hl.window_rule({
    name         = "fullscreen-idle-inhibit",
    match        = { fullscreen = true },
    idle_inhibit = "fullscreen",
})

-- ═══════════════════════════════════════════
-- 3. ENYXMA SHELL KATMAN KURALLARI Blur & Animasyonlar
-- ═══════════════════════════════════════════

hl.layer_rule({
    name         = "enyxma-shell-blur",
    match        = { namespace = "^enyxma-.*" },
    blur         = true,
    ignore_alpha = 0,
})

hl.layer_rule({
    name      = "enyxma-bar-anim",
    match     = { namespace = "^enyxma-bar$" },
    animation = "slide top",
})

hl.layer_rule({
    name      = "enyxma-sidebars-anim",
    match     = { namespace = "^(enyxma-cc|enyxma-ai)$" },
    animation = "slide right",
})

hl.layer_rule({
    name      = "enyxma-launcher-anim",
    match     = { namespace = "^enyxma-launcher$" },
    animation = "popin 80%",
})

hl.layer_rule({
    name      = "enyxma-pickers-anim",
    match     = { namespace = "^(enyxma-wallpaper-picker|enyxma-media-browser)$" },
    animation = "popin 85%",
})

hl.layer_rule({
    name      = "enyxma-fade-overlays",
    match     = { namespace = "^(enyxma-notifications|enyxma-notify|enyxma-osd|enyxma-shot|enyxma-record|enyxma-record-osd|enyxma-overview)$" },
    animation = "fade",
})

hl.layer_rule({
    name    = "enyxma-record-reticle-no-anim",
    match   = { namespace = "^enyxma-record-reticle$" },
    no_anim = true,
})
