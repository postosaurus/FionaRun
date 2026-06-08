local Component = require "src.core.Component"

local ColliderComponent = setmetatable({}, { __index = Component })
ColliderComponent.__index = ColliderComponent
ColliderComponent.name    = "Collider"

-- Simple single-collider component.
-- platform = true means one-way collision (solid from above, cross from sides/below)
function ColliderComponent:new(data)
    data = data or {}
    return Component.new(self, {
        w        = data.w        or 16,
        h        = data.h        or 16,
        offsetX  = data.offsetX  or 0,
        offsetY  = data.offsetY  or 0,
        platform = data.platform or false,
    })
end

return ColliderComponent
