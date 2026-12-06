---------------------
---- KEYBINDINGS ----
---------------------

local vars    = require("variables")
local todo    = require("todo")
local mainMod = vars.mainMod

-- Core apps & session
hl.bind(mainMod .. " + RETURN",    hl.dsp.exec_cmd(vars.terminal))
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd(vars.fileManager))
hl.bind(mainMod .. " + SPACE",     hl.dsp.exec_cmd(vars.menu))
hl.bind(mainMod .. " + T",         hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/wallpaper-picker.sh"))
hl.bind(mainMod .. " + SHIFT + T", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/theme-switcher.py"))
hl.bind(mainMod .. " + N",         todo.toggle)
hl.bind(mainMod .. " + I",         hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/wifi-menu.py"))
hl.bind(mainMod .. " + slash",     hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/keybinds.py"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh area"))
hl.bind("Print",                   hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh area"))
hl.bind(mainMod .. " + Print",     hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh screen"))
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/screenshot.sh window"))
hl.bind(mainMod .. " + W",         hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exec_cmd("$HOME/.config/hypr/scripts/power-menu.sh"))

-- Move focus with mainMod + h/j/k/l
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))

-- Move active window with mainMod + SHIFT + h/j/k/l
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ direction = "right" }))

-- Floating windows: toggle, center, pin, switch focus tiled <-> floating
hl.bind(mainMod .. " + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + C", hl.dsp.window.center())
hl.bind(mainMod .. " + P", hl.dsp.window.pin())
hl.bind(mainMod .. " + TAB", function()
    local active = hl.get_active_window()
    local ws = (active and active.workspace) or hl.get_active_workspace()
    if not ws then
        return
    end

    local want_floating = not (active and active.floating)
    local best = nil
    for _, win in ipairs(hl.get_workspace_windows(ws)) do
        if win.mapped and win.floating == want_floating then
            if not best or win.focus_history_id < best.focus_history_id then
                best = win
            end
        end
    end

    if best then
        hl.dispatch(hl.dsp.focus({ window = best }))
        if want_floating then
            hl.dispatch(hl.dsp.window.bring_to_top())
        end
    end
end)

-- Move floating window with mainMod + CTRL + h/j/k/l
hl.bind(mainMod .. " + CTRL + H", hl.dsp.window.move({ x = -40, y = 0,   relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + J", hl.dsp.window.move({ x = 0,   y = 40,  relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + K", hl.dsp.window.move({ x = 0,   y = -40, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + L", hl.dsp.window.move({ x = 40,  y = 0,   relative = true }), { repeating = true })

-- Resize active window with mainMod + ALT + h/j/k/l or mainMod + SHIFT + arrow keys
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.resize({ x = -40, y = 0,   relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 40,  y = 0,   relative = true }), { repeating = true })

-- Switch workspaces with mainMod + [1-9, 0]
-- Move active window to a workspace with mainMod + SHIFT + [1-9, 0]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),        { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                    { locked = true, repeating = true })
