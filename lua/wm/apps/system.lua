-- =====================================================
-- Enyxma Sistem, Portal ve Yardımcı Pencere Kuralları
-- =====================================================

-- Kimlik doğrulama ve GPG pinentry pencereleri odakta, sabit ve arka plan karartmalı açılır
hl.window_rule({
    name         = "auth-dialogs-floating",
    match        = { class = "^(pinentry(-.*)?|hyprpolkitagent|polkit-gnome-authentication-agent-1|lxqt-policykit-agent|org\\.kde\\.polkit-kde-authentication-agent-1|gcr-prompter)$" },
    float        = true,
    center       = true,
    pin          = true,
    stay_focused = true,
    dim_around   = true,
})

-- Dosya seçme ve sistem paylaşım pencereleri yüzer konumda açılır
hl.window_rule({
    name  = "file-pickers-floating",
    match = {
        class = "^(xdg-desktop-portal-gtk|xdg-desktop-portal-kde|org\\.gnome\\.Nautilus|hyprland-share-picker|zenity)$",
        title = "^(Open|Save|Save As|Select|Choose|Aç|Kaydet|Seç).*",
    },
    float  = true,
    size   = { "monitor_w*0.55", "monitor_h*0.65" },
    center = true,
})

-- Dosya işlem ve değiştirme onay pencereleri
hl.window_rule({
    name  = "file-op-dialogs-floating",
    match = { title = "^(Confirm to replace files|File Operation Progress|Dosya İşlemi|Değiştirmeyi Onayla)$" },
    float = true,
})

-- Sistem araçları ve hafif paylaşım uygulamaları yüzer konumda açılır
hl.window_rule({
    name  = "system-tools-floating",
    match = { class = "^(pavucontrol|org\\.pulseaudio\\.pavucontrol|blueman-manager|\\.blueman-manager-wrapped|nm-connection-editor|org\\.gnome\\.Calculator|qalculate-gtk|localsend_app|org\\.localsend\\.localsend_app|nwg-look|qt5ct|qt6ct)$" },
    float  = true,
    center = true,
})

-- Enyxma Ayarlar gerçek yüzer pencere olarak ekran oranına göre ortalanmış açılır
hl.window_rule({
    name   = "enyxma-settings-floating",
    match  = { title = "^(Enyxma Ayarlar|Enyxma Settings)$" },
    float  = true,
    size   = { "monitor_w*0.58", "monitor_h*0.66" },
    center = true,
})

-- Hyprland çalıştır penceresi
hl.window_rule({
    name  = "hyprland-run-floating",
    match = { class = "^hyprland-run$" },
    move  = "20 monitor_h-120",
    float = true,
})
