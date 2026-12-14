-- Keyboard and mouse bindings.

-- Every binding goes through this helper: the shortcut viewer reads the
-- "Category | Action" descriptions back with `hyprctl binds`.
local function bind(keys, category, action, dispatcher, options)
    options = options or {}
    options.description = category .. " | " .. action
    return hl.bind(keys, dispatcher, options)
end

local function installed(command)
    local file = io.open("/usr/bin/" .. command)
    if file then file:close() end
    return file ~= nil
end

-- Asks the running shell to do something.
local function shell(call)
    return hl.dsp.exec_cmd("qs ipc -p /usr/share/vanhyprarch/shell call shell " .. call)
end

local mainMod = "SUPER"

-- Adapted from Omarchy's universal clipboard bindings; see licenses/omarchy.txt.
local terminalClasses = {
    Alacritty = true,
    kitty = true,
    ["com.mitchellh.ghostty"] = true,
    foot = true,
    footclient = true,
    ["org.codeberg.dnkl.foot"] = true,
    wezterm = true,
    ["org.wezfurlong.wezterm"] = true,
    -- The windows of the command center: there Ctrl+C would stop an update.
    ["vanhyprarch-terminal"] = true,
}

local function clipboardShortcut(key)
    return function()
        local window = hl.get_active_window()
        if window == nil or window.mapped ~= true or window.accepts_input ~= true then
            return
        end

        local terminal = (key == "C" or key == "V")
            and (terminalClasses[window.class] or terminalClasses[window.initial_class])
        local mods = terminal and "CTRL SHIFT" or "CTRL"
        -- Explicit modifiers replace held Super; never redirect focus to a window.
        hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
        -- Hyprland retains each one-shot timer and its captured key/modifiers.
        hl.timer(function()
            hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
        end, { timeout = 50, type = "oneshot" })
    end
end

-- Applications. Terminal and browser are the ones chosen in Default Apps.
local browser = 'gtk-launch "$(xdg-mime query default x-scheme-handler/https)"'
bind(mainMod .. " + RETURN", "Apps", "Terminal", hl.dsp.exec_cmd("xdg-terminal-exec"))
bind(mainMod .. " + SHIFT + RETURN", "Apps", "Browser", hl.dsp.exec_cmd(browser))
bind(mainMod .. " + SHIFT + B", "Apps", "Browser", hl.dsp.exec_cmd(browser))
bind(mainMod .. " + SHIFT + F", "Apps", "File manager", hl.dsp.exec_cmd("thunar"))

-- Clipboard
bind(mainMod .. " + A", "Clipboard", "Select all", clipboardShortcut("A"))
bind(mainMod .. " + C", "Clipboard", "Copy", clipboardShortcut("C"))
bind(mainMod .. " + V", "Clipboard", "Paste", clipboardShortcut("V"))
bind(mainMod .. " + X", "Clipboard", "Cut", clipboardShortcut("X"))

-- Shell
bind(mainMod .. " + K", "Shell", "Show shortcuts", shell("toggleShortcuts"))
bind(mainMod .. " + SPACE", "Shell", "Open command center", shell("toggleCommandCenter"))
bind(mainMod .. " + CTRL + SPACE", "Shell", "Choose background", shell("toggleBackgroundPicker"))
-- Also shows the icons of applications installed since the shell started. systemd
-- refuses a sixth start within ten seconds unless the count is reset.
bind(mainMod .. " + CTRL + R", "Shell", "Restart shell", hl.dsp.exec_cmd(
    "systemctl --user reset-failed vanhyprarch-shell; systemctl --user restart vanhyprarch-shell"))

-- System
bind(mainMod .. " + CTRL + L", "System", "Lock system",
    hl.dsp.exec_cmd("systemctl --user start vanhyprarch-hyprlock.service"))
bind(mainMod .. " + CTRL + I", "System", "Toggle Caffeine", shell("toggleCaffeine"))

-- Capture
bind("PRINT", "Capture", "Screenshot", hl.dsp.exec_cmd("bash /usr/share/vanhyprarch/shell/scripts/screenshot"))

-- Dictation
if installed("voxtype") then
    bind("F9", "Dictation", "Start recording", hl.dsp.exec_cmd("voxtype record start"))
    bind("F9", "Dictation", "Stop and transcribe", hl.dsp.exec_cmd("voxtype record stop"),
        { release = true })
end

-- Window state
bind(mainMod .. " + W", "Window", "Close window", hl.dsp.window.close())
bind(mainMod .. " + Q", "Window", "Close window", hl.dsp.window.close())
bind(mainMod .. " + SHIFT + Q", "Window", "Force close", hl.dsp.window.kill())
bind(mainMod .. " + T", "Window", "Toggle floating", hl.dsp.window.float({ action = "toggle" }))
bind(mainMod .. " + F", "Window", "Fullscreen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind(mainMod .. " + ALT + F", "Window", "Maximize window", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind(mainMod .. " + P", "Window", "Toggle pseudo", hl.dsp.window.pseudo())
bind(mainMod .. " + J", "Window", "Toggle split", hl.dsp.layout("togglesplit"))

-- Focus and window movement
bind(mainMod .. " + LEFT", "Window", "Focus left", hl.dsp.focus({ direction = "l" }))
bind(mainMod .. " + RIGHT", "Window", "Focus right", hl.dsp.focus({ direction = "r" }))
bind(mainMod .. " + UP", "Window", "Focus up", hl.dsp.focus({ direction = "u" }))
bind(mainMod .. " + DOWN", "Window", "Focus down", hl.dsp.focus({ direction = "d" }))
bind(mainMod .. " + SHIFT + LEFT", "Window", "Swap left", hl.dsp.window.swap({ direction = "l" }))
bind(mainMod .. " + SHIFT + RIGHT", "Window", "Swap right", hl.dsp.window.swap({ direction = "r" }))
bind(mainMod .. " + SHIFT + UP", "Window", "Swap up", hl.dsp.window.swap({ direction = "u" }))
bind(mainMod .. " + SHIFT + DOWN", "Window", "Swap down", hl.dsp.window.swap({ direction = "d" }))

-- Workspaces
for workspace = 1, 5 do
    bind(mainMod .. " + " .. workspace, "Workspace", "Workspace " .. workspace,
        hl.dsp.focus({ workspace = tostring(workspace) }))
    bind(mainMod .. " + SHIFT + " .. workspace, "Workspace", "Move to workspace " .. workspace,
        hl.dsp.window.move({ workspace = tostring(workspace) }))
    bind(mainMod .. " + SHIFT + ALT + " .. workspace, "Workspace", "Move silently to workspace " .. workspace,
        hl.dsp.window.move({ workspace = tostring(workspace), follow = false }))
end

bind(mainMod .. " + S", "Workspace", "Toggle scratchpad",
    hl.dsp.workspace.toggle_special("magic"))
bind(mainMod .. " + ALT + S", "Workspace", "Move to scratchpad",
    hl.dsp.window.move({ workspace = "special:magic", follow = false }))

bind(mainMod .. " + TAB", "Workspace", "Next workspace",
    hl.dsp.focus({ workspace = "e+1" }))
bind(mainMod .. " + SHIFT + TAB", "Workspace", "Previous workspace",
    hl.dsp.focus({ workspace = "e-1" }))
bind(mainMod .. " + CTRL + TAB", "Workspace", "Former workspace",
    hl.dsp.focus({ workspace = "previous" }))

bind(mainMod .. " + mouse_down", "Workspace", "Next workspace",
    hl.dsp.focus({ workspace = "e+1" }))
bind(mainMod .. " + mouse_up", "Workspace", "Previous workspace",
    hl.dsp.focus({ workspace = "e-1" }))

-- Mouse window actions
bind(mainMod .. " + mouse:272", "Window", "Move window", hl.dsp.window.drag(),
    { mouse = true })
bind(mainMod .. " + mouse:273", "Window", "Resize window", hl.dsp.window.resize(),
    { mouse = true })

-- Audio hardware keys: continuous adjustments may repeat; toggles execute once per press.
bind("XF86AudioRaiseVolume", "Audio", "Volume up",
    hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true })
bind("XF86AudioLowerVolume", "Audio", "Volume down",
    hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true })
bind("XF86AudioMute", "Audio", "Toggle mute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true })
bind("XF86AudioMicMute", "Audio", "Toggle microphone mute",
    hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true })

-- Whatever is playing, in the browser too. Some keyboards have a Pause of its own.
bind("XF86AudioPlay", "Audio", "Play or pause", hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true })
bind("XF86AudioPause", "Audio", "Play or pause", hl.dsp.exec_cmd("playerctl play-pause"),
    { locked = true })
bind("XF86AudioNext", "Audio", "Next track", hl.dsp.exec_cmd("playerctl next"),
    { locked = true })
bind("XF86AudioPrev", "Audio", "Previous track", hl.dsp.exec_cmd("playerctl previous"),
    { locked = true })

-- Screen brightness keys of laptops. The floor keeps the panel from going dark.
bind("XF86MonBrightnessUp", "Display", "Brightness up",
    hl.dsp.exec_cmd("brightnessctl -q -c backlight set 5%+"),
    { locked = true, repeating = true })
bind("XF86MonBrightnessDown", "Display", "Brightness down",
    hl.dsp.exec_cmd("brightnessctl -q -c backlight -n1% set 5%-"),
    { locked = true, repeating = true })
