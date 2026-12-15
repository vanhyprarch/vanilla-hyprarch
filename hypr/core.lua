-- Look, behaviour and window rules. Only deliberate choices are listed here:
-- anything absent follows Hyprland's own default.

-- Programs the user installs for themselves stay reachable from launchers and
-- bindings. The check keeps PATH from growing on every configuration reload.
local user_bin = os.getenv("HOME") .. "/.local/bin"
local path = os.getenv("PATH") or ""
if not (":" .. path .. ":"):find(":" .. user_bin .. ":", 1, true) then
    hl.env("PATH", user_bin .. ":" .. path)
end

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,
        border_size = 2,
        col = {
            -- The colours of the logo, in its direction. The fourth one, brown,
            -- would disappear on a dark background.
            active_border = { colors = { "rgb(fcda02)", "rgb(f17902)", "rgb(be5015)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        -- The pseudo and split bindings are written for dwindle.
        layout = "dwindle",
    },
    decoration = {
        rounding = 0,
        blur = { size = 3 },
    },
    dwindle = {
        -- Keep the split chosen with Super+J.
        preserve_split = true,
    },
    cursor = {
        -- Activating a window from the dock must not move the pointer.
        no_warps = true,
    },
    xwayland = {
        -- Without this, X11 applications are blurry on fractional scales.
        force_zero_scaling = true,
    },
    misc = {
        -- Black until the shell draws the wallpaper, as at the end of the login.
        background_color = "rgb(000000)",
        -- Both are needed: either one is visible for a moment at login, before
        -- the shell draws the wallpaper.
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        -- Applications that wait for a password or a file chooser stop
        -- answering pings, so the dialog reports healthy programs as hung.
        -- Super+Shift+Q closes the ones that really are.
        enable_anr_dialog = false,
        -- hypridle turns the display back on, unless it was restarted while the
        -- display was off: then nobody would.
        key_press_enables_dpms = true,
        mouse_move_enables_dpms = true,
        -- Lets vanhyprarch-hyprlock.service come back after a crash.
        allow_session_lock_restore = true,
    },
    ecosystem = {
        -- "Hyprland has been updated!" shows up even on a new installation.
        no_update_news = true,
    },
})

-- Fallback for any monitor without its own rule.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Animations ------------------------------------------------------------------

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
hl.curve("easy", { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Rules -----------------------------------------------------------------------

-- Dock popups open at their final size and place. An animation would make them
-- look as if they were sliding up from the bottom of the screen.
hl.layer_rule({
    name = "dock-popup-no-animation",
    match = { namespace = "^vanhyprarch-dock-popup$" },
    no_anim = true,
})

-- The fading selection outline must not end up inside the screenshot.
hl.layer_rule({
    name = "screenshot-selection-no-animation",
    match = { namespace = "^selection$" },
    no_anim = true,
})

hl.window_rule({
    name = "ignore-maximize-requests",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- XWayland drags create a nameless window that must not steal the focus.
hl.window_rule({
    name = "xwayland-drag-no-focus",
    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },
    no_focus = true,
})

-- Text programs that belong to the shell, like the one that pairs Bluetooth
-- devices.
hl.window_rule({
    name = "shell-terminal",
    match = { class = "^vanhyprarch-terminal$" },
    float = true,
    center = true,
    size = "900 600",
})

-- Tiled, the buttons that apply the changes can end up out of sight.
hl.window_rule({
    name = "nwg-displays-floating",
    match = { class = "^nwg-displays$" },
    float = true,
    center = true,
})

-- The windows that Thunar opens to create and extract archives, not the main one
-- of Xarchiver, which has its name in the title. Tiled in a small space they are
-- squeezed, and the buttons are no longer where they appear. Left alone, they can
-- be larger than the screen of a laptop.
hl.window_rule({
    name = "xarchiver-dialogs",
    match = { class = "^xarchiver$", title = "negative:.*xarchiver.*" },
    float = true,
    center = true,
    max_size = "960 640",
})

-- Thunar's other windows, such as Properties, which Ristretto opens too, or
-- Preferences. Tiled, they are squeezed like those of Xarchiver. Picked by what
-- they are not: the title of the main one ends with "Thunar" in every language.
hl.window_rule({
    name = "thunar-dialogs",
    match = { class = "^thunar$", title = "negative:(.* - )?Thunar" },
    float = true,
    center = true,
})

-- Hyprland's own emergency launcher.
hl.window_rule({
    name = "hyprland-run-position",
    match = { class = "hyprland-run" },
    move = "20 monitor_h-120",
    float = true,
})

-- Session ---------------------------------------------------------------------

-- Hyprland starts hyprland-session.target, and our services with it, on its
-- own. On the way out it disconnects everyone before stopping them, which
-- crashes the polkit agent: stop them here, while the display is still up.
hl.on("hyprland.shutdown", function()
    os.execute("systemctl --user stop graphical-session.target")
end)
