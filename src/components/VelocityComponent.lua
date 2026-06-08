local Component = require "src.core.Component"

local VelocityComponent = setmetatable({}, { __index = Component})
VelocityComponent.__index = VelocityComponent
VelocityComponent.name = "Velocity"

local SPEED             = 2
local JUMP_FORCE        = 3

function VelocityComponent:new(data)
    return Component.new(self, {
        x           = data.x or 0,
        y           = data.y or 0,
        dir         = data.dir or 1, -- right: 1 | left: 
        speed       = data.speed or SPEED,
        jumpForce   = data.jumpForce or JUMP_FORCE,
        
        nextX       = 0,
        nextY       = 0,
        isGrounded  = false,
        isPushing   = false,
    })
end

return VelocityComponent