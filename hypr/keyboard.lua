-- The keyboard, for the desktop and for the login screen. The layout is the one
-- chosen for the whole system, which localed keeps in vconsole.conf as
-- XKBLAYOUT, XKBMODEL, XKBVARIANT and XKBOPTIONS.

local keyboard = { numlock_by_default = true }
local vconsole = io.open("/etc/vconsole.conf")
if vconsole then
    for line in vconsole:lines() do
        local name, value = line:match('^XKB(%u+)="?([^"]*)"?$')
        if name then
            keyboard["kb_" .. name:lower()] = value
        end
    end
    vconsole:close()
end
hl.config({ input = keyboard })
