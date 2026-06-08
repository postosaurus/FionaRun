local Component = require "src.core.Component"

local AnimationComponent = setmetatable({}, { __index = Component})
AnimationComponent.__index = AnimationComponent
AnimationComponent.name = "Animation"

function AnimationComponent:new(data)
    data = data or {}
    data.animTimer = data.animTimer or 0
    data.animIndex = data.animIndex or 1
    return Component.new(self, data)
end

return AnimationComponent