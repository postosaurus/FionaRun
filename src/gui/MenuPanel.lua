local Panel = require "src.gui.Panel"

local MenuPanel = setmetatable({}, { __index = Panel})
MenuPanel.__index = MenuPanel

local NAME          = "Menu"
local MENU_WIDTH    = 350
local MENU_HEIGHT   = 350
local CENTERED      = true
local ALPHA         = 1

function MenuPanel:new(def)
    def = def or {}
        def.name        =def.name           or NAME
        def.w           = def.w             or MENU_WIDTH
        def.h           = def.h             or MENU_HEIGHT
        def.centered    = def.centered      or CENTERED
        def.alpha       = def.alpha         or ALPHA
    return Panel.new(self, def)
end

return MenuPanel