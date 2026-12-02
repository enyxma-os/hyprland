-- =====================================================
-- Enyxma Geliştirici, Uçbirim ve Sanallaştırma Kuralları
-- =====================================================

-- Uçbirimler için dengeli yarı saydamlık
hl.window_rule({
    name    = "terminal-opacity",
    match   = { class = "^(kitty|foot|alacritty|wezterm|org\\.wezfurlong\\.wezterm|konsole|com\\.mitchellh\\.ghostty)$" },
    opacity = "0.96 0.88",
})

-- Geliştirici ortamı opasitesi
hl.window_rule({
    name    = "ide-opacity",
    match   = { class = "^(code|Code|codium|vscodium|antigravity-ide|dev\\.zed\\.Zed)$" },
    opacity = "0.95 0.90",
})

-- JetBrains IDE açılır tamamlama / boş başlıklı Java pencerelerinde odak çalmayı önle
hl.window_rule({
    name             = "jetbrains-popup-focus-fix",
    match            = { class = "^jetbrains-.*", title = "^win.*$" },
    no_initial_focus = true,
})

-- Sanal makineler ve uzak masaüstü istemcileri tam opak çalışır
hl.window_rule({
    name    = "vm-remote-opaque",
    match   = { class = "^(qemu|virt-manager|\\.virt-manager-wrapped|remote-viewer|Waydroid|org\\.remmina\\.Remmina)$" },
    opacity = "1.0 override 1.0 override 1.0 override",
})
