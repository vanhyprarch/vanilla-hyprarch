-- The primary monitor, for the desktop and for the login screen: the pointer
-- starts there, and with it the login. Chosen in the dock, see
-- shell/services/Appearance.qml. When it is missing, or was never chosen,
-- Hyprland starts on the first monitor it finds.

local function primary()
    local file = io.open("/var/lib/vanhyprarch/login/monitor")
    local name = file and file:read("l") or ""
    if file then
        file:close()
    end
    return name
end

hl.config({ cursor = { default_monitor = primary() } })

-- Many monitors disconnect while they sleep. Hyprland then moves the pointer to
-- another one and leaves it there. Focusing the monitor is not enough, because of
-- cursor.no_warps.
hl.on("monitor.added", function(monitor)
    if monitor.name == primary() then
        hl.dispatch(hl.dsp.cursor.move({
            x = monitor.x + monitor.width / monitor.scale / 2,
            y = monitor.y + monitor.height / monitor.scale / 2,
        }))
    end
end)
