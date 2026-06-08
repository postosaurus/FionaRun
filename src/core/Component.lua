local Component = {}
Component.__index = Component
Component.name = "Component"

function Component:new(def)
    def = def or {}
    return setmetatable(def, self)
end

function Component:update(world, dt) end

function Component:render(world) end

return Component