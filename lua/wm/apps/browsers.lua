-- =====================================================
-- Enyxma Tarayıcı ve Picture-in-Picture Kuralları
-- =====================================================

-- Modern tarayıcılar okunabilirlik ve video doğruluğu için tam opak çalışır
hl.window_rule({
    name    = "browsers-opaque",
    match   = { class = "^(firefox|librewolf|chromium|chromium-browser|brave-browser|google-chrome|vivaldi-stable|zen|zen-alpha|zen-beta)$" },
    opacity = "1.0 override 1.0 override 1.0 override",
})

-- Resim içinde resim penceresi sağ alt köşede sabitlenir ve tam opak kalır
hl.window_rule({
    name              = "picture-in-picture-floating",
    match             = { title = "^(Picture-in-Picture|Picture in picture|Resim içinde resim|Pencere içinde pencere|Görüntü içinde görüntü)$" },
    float             = true,
    pin               = true,
    keep_aspect_ratio = true,
    opacity           = "1.0 override 1.0 override 1.0 override",
    size              = { "monitor_w*0.25", "monitor_h*0.25" },
    move              = { "monitor_w-window_w-24", "monitor_h-window_h-24" },
})
