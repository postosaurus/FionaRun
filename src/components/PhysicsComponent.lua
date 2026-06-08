local Component = require "src.core.Component"

local PhysicsComponent = setmetatable({}, { __index = Component})
PhysicsComponent.__index = PhysicsComponent
PhysicsComponent.name = "Physics"

function PhysicsComponent:new(data)
    data = data or data 
    return Component.new(self, {
        mass        = data.mass or 1,
        friction    = data.friction or 0.1,
        bounciness  = data.bounciness or 0
    })
end

return PhysicsComponent