-- The login screen: Hyprland with nothing but greeter/shell.qml on it, run by
-- greetd as the "greeter" user.

require("/usr/share/vanhyprarch/hypr/keyboard.lua")

-- The primary monitor, chosen in the dock, see shell/services/Appearance.qml. The
-- login opens where the pointer is. When the monitor is missing, or was never
-- chosen, that is the first one Hyprland finds.
local file = io.open("/var/lib/vanhyprarch/login/monitor")
local primary = file and file:read("l") or ""
if file then
    file:close()
end

hl.config({
    animations = { enabled = false },
    cursor = { default_monitor = primary },
    ecosystem = { no_update_news = true, no_donation_nag = true },
    misc = {
        background_color = "rgb(000000)",
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        disable_watchdog_warning = true,
        -- Open where the pointer is now, not where it was when Hyprland started:
        -- a monitor can take a moment to appear.
        initial_workspace_tracking = 0,
    },
    xwayland = { enabled = false },
})

hl.window_rule({ name = "login-fullscreen", match = { class = ".*" }, fullscreen = true })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.on("hyprland.start", function()
    hl.exec_cmd("sh /usr/share/vanhyprarch/greeter/run")
end)
