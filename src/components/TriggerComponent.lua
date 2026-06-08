local Component = require "src.core.Component"

local TriggerComponent = setmetatable({}, { __index = Component})
TriggerComponent.__index = TriggerComponent
TriggerComponent.name = "Trigger"

function TriggerComponent:new(data)
    data = data or {}
    return Component.new(self, {
        onEnter = data.onEnter  or false,
        onExit  = data.onExit   or false,
        type    = data.type     or "talk",
        data    = data.data     or {},
        newPosX = data.newPosX  or 0,
        newPosY = data.newPosY  or 0
    })
end

return TriggerComponent