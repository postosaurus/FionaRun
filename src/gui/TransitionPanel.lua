local Panel = require "src.gui.Panel"

local TransitionPanel = setmetatable({}, { __index = Panel})
TransitionPanel.__index = TransitionPanel

local DRAW_LAYER    = 50 -- on top

function TransitionPanel:new(def)
    def = def or {}
        def.layer           = def.layer         or DRAW_LAYER
    
    return Panel.new(self, def)
end

function TransitionPanel:show()
    self.visible = true
    self.active = true
end

function TransitionPanel:render(game)
    if self.visible then

        local wW = game.wW
        local wH = game.wH
        love.graphics.setColor(0, 0, 0, self.alpha)
        love.graphics.rectangle('fill', 0, 0, wW, wH)

    end
end

return TransitionPanel