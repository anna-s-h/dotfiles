-- ════════════════════════════════════════════════════════════════════
-- tempest: monitor and workspace rules
-- MOVED from features/hyprland/hyprland.lua (backlog "monitors per system with fallback").
-- Installed as /etc/hypr/monitors.lua by tempest/system.nix; monitors not listed
-- here use the fallback rule in hyprland.lua. Check names with `hyprctl monitors`:
-- on the MS-S1 MAX, HDMI is HDMI-A-1 and the USB-C/USB4 outputs are DP-n.
-- ════════════════════════════════════════════════════════════════════

-- ── Monitors ──
hl.monitor({
    output = "HDMI-A-1",
    mode = "preferred",
    position = "auto",
    scale = "1",
})

hl.monitor({
    output = "DP-1",
    mode = "preferred",
    position = "auto-left",
    scale = "1",
    transform = 1,
})

hl.monitor({
    output = "DP-2",
    mode = "1920x1080@119.88Hz",
    position = "auto-up",
    scale = "1.333",
})

--hl.monitor({
--    output = "DP-2",
    --mode = "preferred",
    --position = "auto-up",
    --scale = "2",
--})

-- ── Workspaces 1-5 on DP-1, 6-10 on HDMI-A-1 ──
hl.workspace_rule({
    workspace = "1",
    persistent = true,
    monitor = "DP-1",
})

hl.workspace_rule({
    workspace = "2",
    persistent = true,
    monitor = "DP-1",
})

hl.workspace_rule({
    workspace = "3",
    persistent = true,
    monitor = "DP-1",
})

hl.workspace_rule({
    workspace = "4",
    persistent = true,
    monitor = "DP-1",
})

hl.workspace_rule({
    workspace = "5",
    persistent = true,
    monitor = "DP-1",
})

hl.workspace_rule({
    workspace = "6",
    persistent = true,
    monitor = "HDMI-A-1",
})

hl.workspace_rule({
    workspace = "7",
    persistent = true,
    monitor = "HDMI-A-1",
})

hl.workspace_rule({
    workspace = "8",
    persistent = true,
    monitor = "HDMI-A-1",
})

hl.workspace_rule({
    workspace = "9",
    persistent = true,
    monitor = "HDMI-A-1",
})

hl.workspace_rule({
    workspace = "10",
    persistent = true,
    monitor = "HDMI-A-1",
})

