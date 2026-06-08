local Component = require "src.core.Component"

local CameraComponent = setmetatable({}, { __index = Component})
CameraComponent.__index = CameraComponent
CameraComponent.name = "Camera"

function CameraComponent:new(data)
    data = data or data 
    return Component.new(self, {
      offsetX = data.offsetX or 0,
      offsetY = data.offsetY or 0  
    })
end

return CameraComponent