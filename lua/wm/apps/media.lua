-- =====================================================
-- Enyxma Medya, Video ve Yaratıcı Uygulama Kuralları
-- =====================================================

-- Hafif görsel ve video oynatıcıları yüzer ve tam opak açılır
hl.window_rule({
    name    = "light-media-floating",
    match   = { class = "^(imv|feh|mpv|org\\.gnome\\.Loupe|swappy)$" },
    float   = true,
    center  = true,
    opacity = "1.0 override 1.0 override 1.0 override",
})

-- Profesyonel medya, video kurgu ve yayın uygulamaları renk doğruluğu için tam opak kalır
hl.window_rule({
    name         = "pro-media-opaque",
    match        = { class = "^(vlc|haruna|org\\.kde\\.haruna|io\\.github\\.celluloid_player\\.Celluloid|com\\.obsproject\\.Studio|org\\.kde\\.kdenlive|resolve|gimp.*|blender|inkscape|krita)$" },
    opacity      = "1.0 override 1.0 override 1.0 override",
    idle_inhibit = "fullscreen",
})
