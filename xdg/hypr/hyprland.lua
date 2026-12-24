-- Vanilla HyprArch. This file belongs to the package and is replaced by every
-- update: personal settings go in ~/.config/vanhyprarch/hyprland.lua.

local system = "/usr/share/vanhyprarch/hypr/"
local config = os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config"

require(system .. "keyboard.lua")
require(system .. "primary.lua")
require(system .. "core.lua")
require(system .. "bindings.lua")

-- The first two are written by nwg-displays, the last one by hand. All are
-- optional and come after the defaults, so they win.
for _, name in ipairs({ "/hypr/monitors.lua", "/hypr/workspaces.lua", "/vanhyprarch/hyprland.lua" }) do
    local file = io.open(config .. name)
    if file then
        file:close()
        require(config .. name)
    end
end
