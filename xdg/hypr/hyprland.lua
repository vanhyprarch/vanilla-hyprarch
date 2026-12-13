-- Vanilla HyprArch. This file belongs to the package and is replaced by every
-- update: personal settings go in ~/.config/vanhyprarch/hyprland.lua.

local system = "/usr/share/vanhyprarch/hypr/"
local personal = (os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config") .. "/vanhyprarch/"

require(system .. "core.lua")
require(system .. "bindings.lua")

-- monitors.lua is written by nwg-displays, hyprland.lua by hand. Both are
-- optional and loaded last, so they win over the defaults.
for _, name in ipairs({ "monitors.lua", "hyprland.lua" }) do
    local file = io.open(personal .. name)
    if file then
        file:close()
        require(personal .. name)
    end
end
