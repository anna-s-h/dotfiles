local calculator = "[float] qalculate-qt || hyprctl dispatch focuswindow title:Qalculate"
local terminal = "foot"
local calendar = "[float] " .. terminal .. " cal"
local clipboard = "qs ipc call clipboard toggle"
local clock = "qs ipc call clock toggle"
local controllerbinds = ""
local fileManager = terminal .. " yazi"
local menu = "qs ipc call menu main"
local moda = "SUPER"
local modb = "SUPER + MOD5"
local notes = "obsidian"
local notifications = "qs ipc call notifications toggle"
local runner = "rofi -show drun -show-icons"
local search = "qs ipc call maenu search"
local tasks = "[float] " .. terminal .. " btop"
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("linear", { type = "bezier", points = { { 0.0, 0.0 }, { 1.0, 1.0 } } })
hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 7,
    bezier = "overshot",
})
hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 7,
    bezier = "default",
    style = "popin 80%",
})
hl.animation({
    leaf = "layers",
    enabled = true,
    speed = 7,
    bezier = "overshot",
    style = "slide",
})
hl.animation({
    leaf = "layersOut",
    enabled = true,
    speed = 7,
    bezier = "default",
    style = "popin 80%",
})
hl.animation({
    leaf = "border",
    enabled = true,
    speed = 10,
    bezier = "default",
})
hl.animation({
    leaf = "borderangle",
    enabled = true,
    speed = 100,
    bezier = "linear",
    style = "loop",
})
hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 7,
    bezier = "default",
})
hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 6,
    bezier = "default",
})

hl.bind(moda .. " + space", hl.dsp.exec_cmd(runner))
hl.bind(modb .. " + space", hl.dsp.exec_cmd(search))
hl.bind(moda .. " + A", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + A", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + R", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + R", hl.dsp.exec_cmd(calculator))
hl.bind(moda .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(modb .. " + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(moda .. " + T", hl.dsp.exec_cmd(clock))
hl.bind(modb .. " + T", hl.dsp.exec_cmd(calendar))
hl.bind(moda .. " + G", hl.dsp.window.float({ action = "toggle" }))
hl.bind(modb .. " + G", hl.dsp.window.pin())
hl.bind(moda .. " + M", hl.dsp.exec_cmd(menu))
hl.bind(modb .. " + M", hl.dsp.exec_cmd(tasks))
hl.bind(moda .. " + N", hl.dsp.exec_cmd(notes))
hl.bind(modb .. " + N", hl.dsp.exec_cmd(notifications))
hl.bind(moda .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(modb .. " + E", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + I", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + I", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + O", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + O", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + minus", hl.dsp.workspace.toggle_special("term"))
hl.bind(modb .. " + minus", hl.dsp.exec_cmd(terminal))
hl.bind(moda .. " + Q", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + Q", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + W", hl.dsp.window.close())
hl.bind(modb .. " + W", hl.dsp.window.kill())
hl.bind(moda .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(modb .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(moda .. " + P", hl.dsp.workspace.toggle_special("passwords"))
hl.bind(modb .. " + P", hl.dsp.exec_cmd(clipboard))
hl.bind(moda .. " + B", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + B", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + J", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + J", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + L", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + L", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + U", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + U", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + Y", hl.dsp.exec_cmd(controllerbinds))
hl.bind(modb .. " + Y", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + apostrophe", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + apostrophe", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + Z", hl.dsp.focus({ workspace = 1 }))
hl.bind(modb .. " + Z", hl.dsp.window.move({ workspace = 1 }))
hl.bind(moda .. " + X", hl.dsp.focus({ workspace = 2 }))
hl.bind(modb .. " + X", hl.dsp.window.move({ workspace = 2 }))
hl.bind(moda .. " + C", hl.dsp.focus({ workspace = 3 }))
hl.bind(modb .. " + C", hl.dsp.window.move({ workspace = 3 }))
hl.bind(moda .. " + D", hl.dsp.focus({ workspace = 4 }))
hl.bind(modb .. " + D", hl.dsp.window.move({ workspace = 4 }))
hl.bind(moda .. " + V", hl.dsp.focus({ workspace = 5 }))
hl.bind(modb .. " + V", hl.dsp.window.move({ workspace = 5 }))
hl.bind(moda .. " + K", hl.dsp.focus({ workspace = 6 }))
hl.bind(modb .. " + K", hl.dsp.window.move({ workspace = 6 }))
hl.bind(moda .. " + H", hl.dsp.focus({ workspace = 7 }))
hl.bind(modb .. " + H", hl.dsp.window.move({ workspace = 7 }))
hl.bind(moda .. " + comma", hl.dsp.focus({ workspace = 8 }))
hl.bind(modb .. " + comma", hl.dsp.window.move({ workspace = 8 }))
hl.bind(moda .. " + period", hl.dsp.focus({ workspace = 9 }))
hl.bind(modb .. " + period", hl.dsp.window.move({ workspace = 9 }))
hl.bind(moda .. " + question", hl.dsp.focus({ workspace = 10 }))
hl.bind(modb .. " + question", hl.dsp.window.move({ workspace = 10 }))
hl.bind(moda .. " + 0", hl.dsp.window.move({ workspace = "special:hidden", follow = false }))
hl.bind(modb .. " + 0", hl.dsp.workspace.toggle_special("hidden"))
hl.bind(modb .. " + 0", hl.dsp.window.move({ workspace = "+0" }))
hl.bind("Print", hl.dsp.exec_cmd("screenshot window"))
hl.bind(moda .. " + Print", hl.dsp.exec_cmd("screenshot monitor"))
hl.bind(modb .. " + Print", hl.dsp.exec_cmd("screenshot full"))
hl.bind(moda .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(moda .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(moda .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(moda .. " + down", hl.dsp.focus({ direction = "down" }))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"), { locked = true, repeating = true })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

hl.bind(moda .. " + mouse:272", hl.dsp.window.drag())
hl.bind(moda .. " + mouse:273", hl.dsp.window.resize())

hl.env("HYPRCURSOR_THEME", "rose-pine-hyprcursor")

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
        kb_file = "/home/solanum/dotfiles/modules/nixos/keymap.xkb",
    },
    misc = {
        enable_anr_dialog = false,
        focus_on_activate = true,
        key_press_enables_dpms = true,
    },
})

hl.on("hyprland.start", function()
    hl.exec_cmd("/nix/store/ai8mmqghspvnhv2jz12pfg6b6dqmg3b3-dbus-1.16.2/bin/dbus-update-activation-environment --systemd --all && systemctl --user stop hyprland-session.target && systemctl --user start hyprland-session.target")
    hl.exec_cmd("bash ~/dotfiles/startup.sh")
    hl.exec_cmd(terminal, { workspace = "special:term silent" })
    hl.exec_cmd("kdeconnect-app", { workspace = "special:hidden silent" })
    hl.exec_cmd("hypridle")
    hl.exec_cmd("solanoid")
end)

