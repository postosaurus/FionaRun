local Component = require "src.core.Component"

local ActionComponent = setmetatable({}, { __index = Component})
ActionComponent.__index = ActionComponent
ActionComponent.name = "Action"

function ActionComponent:new(data)
    data = data or data 
    return Component.new(self, {
        icon = data.icon or "(...)", 
        interactText = data.interactText or "Interact", 
        type = data.type or nil, 
        data = data.data or {}
    })
end

return ActionComponent