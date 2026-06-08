local Panel = require "src.gui.Panel"

local TransparentPanel = setmetatable({}, { __index = Panel})
TransparentPanel.__index = TransparentPanel

local NAME              = "TransparentLayer"
local LAYER             = 5
local BG_COLOR          = {.5, .5, .5, .5}

function TransparentPanel:new(def)
    def = def or {}    
        def.name            = def.name              or NAME
        def.layer           = def.layer             or LAYER
        def.backgroundColor = def.backgroundColor   or BG_COLOR   
        -- def.centered        = def.centered           or true
    return Panel.new(self, def)
end

function TransparentPanel:render(game)
    if self.visible then        

        
        love.graphics.setColor(self.backgroundColor)
        love.graphics.rectangle('fill', 0, 0, game.wW, game.wH)        
    end
end

return TransparentPanel