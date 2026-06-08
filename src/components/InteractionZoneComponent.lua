local Component = require "src.core.Component"

local InteractionZoneComponent = setmetatable({}, { __index = Component})
InteractionZoneComponent.__index = InteractionZoneComponent
InteractionZoneComponent.name = "InteractionZone"

function InteractionZoneComponent:new(data)    
    return Component.new(self, {data})      -- presence is key
end

return InteractionZoneComponent