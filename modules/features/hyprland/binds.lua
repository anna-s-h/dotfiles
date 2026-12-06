local moda = "SUPER"
local modb = "SUPER + MOD5"

local calculator = "[float] qalculate-qt || hyprctl dispatch focuswindow title:Qalculate"
local calendar = "[float] " .. nix.terminal .. " cal"
local clipboard = "qs ipc call clipboard toggle"
local clock = "qs ipc call clock toggle"
local controllerbinds = ""
local fileManager = nix.terminal .. " " .. nix.yazi
local menu = "qs ipc call menu main"
local notes = nix.obsidian
local notifications = "qs ipc call notifications toggle"
local top = "[float] " .. nix.terminal .. " " .. nix.btop
local runner = nix.rofi .. " -show drun -show-icons"
local search = "qs ipc call menu search"

hl.bind(moda .. " + space", hl.dsp.exec_cmd(runner))
--hl.bind(modb .. " + space", hl.dsp.exec_cmd(search))

hl.bind(moda .. " + A", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + A", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + R", hl.dsp.exec_cmd(""))
--hl.bind(modb .. " + R", hl.dsp.exec_cmd(calculator))
hl.bind(moda .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(modb .. " + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(moda .. " + T", hl.dsp.exec_cmd(clock))
hl.bind(modb .. " + T", hl.dsp.exec_cmd(calendar))
hl.bind(moda .. " + G", hl.dsp.window.float({ action = "toggle" }))
hl.bind(modb .. " + G", hl.dsp.window.pin())
hl.bind(moda .. " + M", hl.dsp.exec_cmd(menu))
hl.bind(modb .. " + M", hl.dsp.exec_cmd(top))
hl.bind(moda .. " + N", hl.dsp.exec_cmd(notes))
hl.bind(modb .. " + N", hl.dsp.exec_cmd(notifications))
hl.bind(moda .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(modb .. " + E", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + I", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + I", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + O", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + O", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + minus", hl.dsp.workspace.toggle_special("term"))
hl.bind(modb .. " + minus", hl.dsp.exec_cmd(nix.terminal))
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
hl.bind(modb .. " + J", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + L", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + L", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + U", hl.dsp.exec_cmd(""))
hl.bind(modb .. " + U", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + Y", hl.dsp.exec_cmd(controllerbinds))
hl.bind(modb .. " + Y", hl.dsp.exec_cmd(""))
hl.bind(moda .. " + apostrophe", hl.dsp.exec_cmd(""))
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

--hl.bind(moda .. " + 0", hl.dsp.window.move({ workspace = "special:hidden", follow = false }))
--hl.bind(modb .. " + 0", hl.dsp.workspace.toggle_special("hidden"))
--hl.bind(modb .. " + 0", hl.dsp.window.move({ workspace = "+0" }))

hl.bind("Print", hl.dsp.exec_cmd(nix.screenshot .. " window"))
hl.bind(moda .. " + Print", hl.dsp.exec_cmd(nix.screenshot .. " monitor"))
hl.bind(modb .. " + Print", hl.dsp.exec_cmd(nix.screenshot .. " full"))

hl.bind(moda .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(moda .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(moda .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(moda .. " + down", hl.dsp.focus({ direction = "down" }))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(nix.wpctl .. " set-volume @DEFAULT_AUDIO_SINK@ 1%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(nix.wpctl .. " set-volume @DEFAULT_AUDIO_SINK@ 1%-"), { locked = true, repeating = true })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(nix.playerctl .. " play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(nix.playerctl .. " next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(nix.playerctl .. " previous"), { locked = true })

hl.bind(moda .. " + mouse:272", hl.dsp.window.drag())
hl.bind(moda .. " + mouse:273", hl.dsp.window.resize())

