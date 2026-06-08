local Panel     = require "src.gui.Panel"

local InventoryPanel = setmetatable({}, { __index = Panel})
InventoryPanel.__index = InventoryPanel

local NAME              = "Inventory"
local WIDTH             = 350   
local HEIGHT            = 450
local ROWS              = 5
local COLS              = 5
local ALPHA             = .8
local PADDING_TOP       = 10
local PADDING_LEFT      = 10

function InventoryPanel:new(def)
    
    def = def or {}   
        def.name            = def.name               or NAME 
        def.w               = def.w                 or WIDTH
        def.h               = def.h                 or HEIGHT
        def.rows            = def.rows              or ROWS
        def.cols            = def.cols              or COLS
        def.alpha           = def.alpha             or ALPHA
        def.paddingLeft     = def.paddingLeft       or PADDING_LEFT
        def.paddingTop      = def.paddingTop        or PADDING_TOP
    return Panel.new(self, def)
end

-- –– Holds logic about rendering items in the menu 
function InventoryPanel:render(game)
    if self:isVisible() then

        Panel.render(self, game)
        
        -- – apply padding to all elements in the Inventory
        local text = 'INVENTORY'
        local posX = self.x + self.paddingLeft
        local posY = self.y + self.paddingTop

        love.graphics.setFont(game.fonts['medium'])
        love.graphics.print(text, posX, posY)
    end
end

return InventoryPanel