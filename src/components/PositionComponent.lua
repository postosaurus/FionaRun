local Component = require "src.core.Component"

local PositionComponent = setmetatable({}, { __index = Component})
PositionComponent.__index = PositionComponent
PositionComponent.name = "Position"

function PositionComponent:new(data)
    data = data or data 
    return Component.new(self, {
        x = data.x,
        y = data.y
    })
end

return PositionComponent