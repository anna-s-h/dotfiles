require("binds")
require("animations")

-- TODO: move this somehow? 
--hl.device({
    --name = "kanata",
    --kb_file = "/etc/keyboard/corne.xkb",
--})

hl.config({
    animations = {
        enabled = true,
    },
    decoration = {
        blur = {
            enabled = true,
            passes = 1,
            size = 3,
            special = true,
        },
        shadow = {
            color = 0xee001a1a,
            color_inactive = 0x00000000,
            enabled = true,
            range = 12,
            render_power = 2,
        },
        rounding = 4,
    },
    dwindle = {
        smart_split = true,
    },
    general = {
        allow_tearing = false,
        border_size = 2,
        col = {
            active_border = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        gaps_in = 4,
        gaps_out = 8,
        layout = "dwindle",
    },
    input = {
        float_switch_override_focus = 0,
        follow_mouse = 2,
        -- kb_file = nix.xkbFile,
        kb_file = "/etc/keyboard/corne.xkb", -- moved back to being global
    },
    misc = {
        enable_anr_dialog = false,
        focus_on_activate = true,
        key_press_enables_dpms = true,
    },
})

hl.on("hyprland.start", function()
    --hl.exec_cmd("/nix/store/ai8mmqghspvnhv2jz12pfg6b6dqmg3b3-dbus-1.16.2/bin/dbus-update-activation-environment --systemd --all && systemctl --user stop hyprland-session.target && systemctl --user start hyprland-session.target")
    --hl.exec_cmd("bash ~/dotfiles/startup.sh")
    hl.exec_cmd(nix.terminal, { workspace = "special:term silent" })
    --hl.exec_cmd("kdeconnect-app", { workspace = "special:hidden silent" })
    hl.exec_cmd(nix.hypridle)
    --hl.exec_cmd("solanoid")
end)

hl.env("HYPRCURSOR_THEME", "rose-pine-hyprcursor")

-- TODO: move these to nix set
hl.monitor({
    output = "HDMI-A-1",
    mode = "preferred",
    position = "auto",
    scale = "1",
})

hl.monitor({
    output = "DP-10",
    mode = "preferred",
    position = "auto-left",
    scale = "1",
    transform = 1,
})

hl.monitor({
    output = "DP-9",
    mode = "3840x2160@60",
    position = "auto-up",
    scale = "2",
})

hl.workspace_rule({
    workspace = "1",
    persistent = true,
    monitor = "DP-10",
})

hl.workspace_rule({
    workspace = "2",
    persistent = true,
    monitor = "DP-10",
})

hl.workspace_rule({
    workspace = "3",
    persistent = true,
    monitor = "DP-10",
})

hl.workspace_rule({
    workspace = "4",
    persistent = true,
    monitor = "DP-10",
})

hl.workspace_rule({
    workspace = "5",
    persistent = true,
    monitor = "DP-9",
})

hl.workspace_rule({
    workspace = "6",
    persistent = true,
    monitor = "DP-9",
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

