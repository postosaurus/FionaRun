local Component = require "src.core.Component"

local SizeComponent = setmetatable({}, { __index = Component})
SizeComponent.__index = SizeComponent
SizeComponent.name = "Size"

function SizeComponent:new(data)
    return Component.new(self, {
        w = data.w,
        h = data.h
    })
end

return SizeComponent