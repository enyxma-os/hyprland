-- =====================================================
-- enyxma çekirdek donanım modülü
-- Dinamik ekran monitör ve Türkçe klavye ayarları
-- Sabit ekran kartı yolu kullanılmaz
-- Sanal makine entegre grafik ve harici ekran kartları desteklenir
-- =====================================================

-- Ortam değişkeni okuma yardımcısı
-- Boş değerler yok sayılır
local function get_env(name)
    local val = os.getenv(name)
    if val == nil or val == "" then
        return nil
    end
    return val
end

-- Dosya okuma yardımcısı
-- Erişim yoksa boş metin döner
local function read_file(path)
    if not io or not io.open then
        return ""
    end

    local file = io.open(path, "r")
    if not file then
        return ""
    end

    local content = file:read("a")
    file:close()

    if content == nil then
        return ""
    end

    return content
end

-- Metin içinde arama yardımcısı
local function contains(text, pattern)
    if text == nil then
        return false
    end
    return text:lower():find(pattern, 1, true) ~= nil
end

-- Sanal makine tespiti
-- Ortam değişkenleri ve donanım kimliği birlikte değerlendirilir
local function is_virtual_machine()
    local vm_identifiers = { "qemu", "kvm", "virtualbox", "vmware", "innotek", "xen", "bochs", "parallels", "microsoft corporation" }

    if get_env("container") or get_env("WSL_DISTRO_NAME") or get_env("ENYXMA_SANAL_MAKINE") then
        return true
    end

    local cpu_info = read_file("/proc/cpuinfo")
    if contains(cpu_info, "hypervisor") then
        return true
    end

    local sys_vendor = read_file("/sys/class/dmi/id/sys_vendor")
    local product_name = read_file("/sys/class/dmi/id/product_name")

    for _, identifier in ipairs(vm_identifiers) do
        if contains(sys_vendor, identifier) or contains(product_name, identifier) then
            return true
        end
    end

    return false
end

local IS_VM = is_virtual_machine()

-- İsteğe bağlı harici DRM cihaz yolu kancası
local custom_drm = get_env("ENYXMA_DRM_DEVICES")
if custom_drm then
    hl.env("AQ_DRM_DEVICES", custom_drm)
end

-- =====================================================
-- MONITOR AYARLARI
-- =====================================================

-- Boş output değeri hiçbir kurala uymayan tüm çıkışlar için yedek kural oluşturur
-- Bu sayede yapılandırma hiçbir ekran kartına veya bağlantı tipine çakılmaz
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- İsteğe bağlı açık monitör tanımı
-- Kullanıcı ortam değişkenleri ile kendi ekranını tanımlayabilir
local custom_monitor = get_env("ENYXMA_MONITOR")
if custom_monitor then
    hl.monitor({
        output   = custom_monitor,
        mode     = get_env("ENYXMA_MONITOR_MODE") or "preferred",
        position = get_env("ENYXMA_MONITOR_POSITION") or "auto",
        scale    = get_env("ENYXMA_MONITOR_SCALE") or "auto",
    })
end

-- =====================================================
-- GİRİŞ BIRIMI AYARLARI
-- =====================================================

-- Enyxma Ayarlar dosyasindan (~/.config/enyxma/settings.json) giris ayarlari okunur
-- Boylece hyprctl reload / SUPER+SHIFT+R klavye, fare ve dokunmatik yuzey ayarlarini sifirlamaz
local function load_input_settings()
    local xdg = get_env("XDG_CONFIG_HOME")
    local home = get_env("HOME")
    local raw = ""
    if xdg then
        raw = read_file(xdg .. "/enyxma/settings.json")
    end
    if raw == "" and home then
        raw = read_file(home .. "/.config/enyxma/settings.json")
    end

    local kb_layout = get_env("ENYXMA_KB_LAYOUT") or "us"
    local repeat_rate = 35
    local repeat_delay = 250
    local sensitivity = 0.0
    local natural_scroll = false

    if raw ~= "" then
        local val = raw:match('"kbLayout"%s*:%s*"([^"]*)"')
        if val and val ~= "" then
            local clean = val:gsub("[^%w_%-,]", "")
            if clean ~= "" then
                kb_layout = clean
            end
        end
        local rr = tonumber(raw:match('"kbRepeatRate"%s*:%s*(%d+)'))
        if rr then repeat_rate = math.max(15, math.min(80, math.floor(rr))) end

        local rd = tonumber(raw:match('"kbRepeatDelay"%s*:%s*(%d+)'))
        if rd then repeat_delay = math.max(150, math.min(600, math.floor(rd))) end

        local sens = tonumber(raw:match('"mouseSensitivity"%s*:%s*(-?%d+%.?%d*)'))
        if sens then sensitivity = math.max(-1.0, math.min(1.0, sens)) end

        if raw:match('"naturalScroll"%s*:%s*true') then
            natural_scroll = true
        elseif raw:match('"naturalScroll"%s*:%s*false') then
            natural_scroll = false
        end
    end

    return {
        kb_layout = kb_layout,
        repeat_rate = repeat_rate,
        repeat_delay = repeat_delay,
        sensitivity = sensitivity,
        natural_scroll = natural_scroll,
    }
end

local inp = load_input_settings()

-- Klavye ve giris birimi ayarlari
hl.config({
    input = {
        kb_layout = inp.kb_layout,
        kb_variant = "",
        kb_model = "",
        kb_options = "",
        kb_rules = "",

        repeat_rate = inp.repeat_rate,
        repeat_delay = inp.repeat_delay,
        numlock_by_default = true,
        follow_mouse = 1,
        sensitivity = inp.sensitivity,
        accel_profile = get_env("ENYXMA_ACCEL_PROFILE") or "adaptive",

        touchpad = {
            natural_scroll = inp.natural_scroll,
            tap_to_click = true,
            disable_while_typing = true,
        },
    },
})

-- Dokunmatik yüzey hareketi ile çalışma alanı değiştirme
hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

-- =====================================================
-- İMLEC AYARLARI
-- =====================================================

-- no_hardware_cursors değeri 2 otomatik seçim anlamına gelir
-- Sanal makinede veya ENYXMA_NO_HW_CURSORS tanımlıysa yazılım imleci zorlanır
local hw_cursor_override = get_env("ENYXMA_NO_HW_CURSORS")
local no_hw_cursors = (IS_VM or hw_cursor_override == "1" or hw_cursor_override == "true") and 1 or 2
hl.config({
    cursor = {
        no_hardware_cursors = no_hw_cursors,
        enable_hyprcursor = true,
        sync_gsettings_theme = true,
        hide_on_key_press = true,
    },
})

-- =====================================================
-- ORTAM DEĞİŞKENLERİ
-- =====================================================

hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("MOZ_ENABLE_WAYLAND", "1")
