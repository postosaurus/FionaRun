local Component = require "src.core.Component"

local ControllerComponent = setmetatable({}, { __index = Component})
ControllerComponent.__index = ControllerComponent
ControllerComponent.name = "Controller"

function ControllerComponent:new(data)
    data = data or data 
    return Component.new(self, {
        active = data.active or false
    })
end

return ControllerComponent