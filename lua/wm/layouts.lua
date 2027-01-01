-- =====================================================
-- enyxma çalışma alanı düzen yöneticisi (Hyprland v0.57+ Layout API)
-- Çalışma alanı bazında dwindle / scrolling / monocle / master geçişi
-- ve aktif düzene duyarlı akıllı kısayol yönlendiricisi
-- =====================================================

local LAYOUT_ORDER = { "dwindle", "scrolling", "monocle", "master" }

local LAYOUT_LABELS = {
    dwindle   = "Dwindle — Akıllı Döşeme",
    scrolling = "Scrolling — Yatay Şerit",
    monocle   = "Monocle — Tek Pencere Odak",
    master    = "Master — Ana ve Yığın",
}

local function active_workspace()
    if hl.get_active_special_workspace then
        local sp = hl.get_active_special_workspace()
        if sp then return sp end
    end
    if hl.get_active_workspace then
        return hl.get_active_workspace()
    end
    return nil
end

local function notify_layout(ws_name, layout_id)
    local label = LAYOUT_LABELS[layout_id] or layout_id
    local title = "Düzen · Alan " .. tostring(ws_name)
    local cmd = string.format(
        'command -v notify-send >/dev/null 2>&1 && notify-send -a "Enyxma" -t 1800 %q %q || true',
        title,
        label
    )
    hl.exec_cmd(cmd)
end

local function set_active_layout(target_layout)
    local ws = active_workspace()
    if not ws or not hl.workspace_rule then return end
    hl.workspace_rule({
        workspace = tostring(ws.name),
        layout    = target_layout,
    })
    notify_layout(ws.name, target_layout)
end

local function cycle_layout()
    local ws = active_workspace()
    if not ws or not hl.workspace_rule then return end

    local current = ws.tiled_layout or "dwindle"
    local next_idx = 1
    for i, name in ipairs(LAYOUT_ORDER) do
        if name == current then
            next_idx = (i % #LAYOUT_ORDER) + 1
            break
        end
    end

    local next_layout = LAYOUT_ORDER[next_idx]
    hl.workspace_rule({
        workspace = tostring(ws.name),
        layout    = next_layout,
    })
    notify_layout(ws.name, next_layout)
end

local function reset_layout()
    set_active_layout("dwindle")
end

-- Aktif çalışma alanının düzenine göre doğru layoutmsg gönderir
local function dispatch_for_layout(handlers)
    return function()
        local ws = active_workspace()
        local current = (ws and ws.tiled_layout) or "dwindle"
        local action = handlers[current] or handlers.default
        if not action then return end
        if type(action) == "function" then
            action()
        elseif hl.dispatch then
            hl.dispatch(action)
        end
    end
end

EnyxmaLayouts = {
    order       = LAYOUT_ORDER,
    cycle       = cycle_layout,
    reset       = reset_layout,
    set         = set_active_layout,
    for_layout  = dispatch_for_layout,
}

return EnyxmaLayouts
