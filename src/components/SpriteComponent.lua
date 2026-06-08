local Component = require "src.core.Component"

local SpriteComponent = setmetatable({}, { __index = Component})
SpriteComponent.__index = SpriteComponent
SpriteComponent.name = "Sprite"

function SpriteComponent:new(def)
    def = def or {}
        def.x               = def.x
        def.y               = def.y
        def.color           = def.color        or {1, 1, 1, 1}  -- fallback
        def.texture         = def.texture      or nil
        def.frame           = def.frame        or 1
        def.rotation        = def.rotation     or 0
        def.scaleX          = def.scaleX       or 1
        def.scaleY          = def.scaleY       or 1        
        def.layer           = def.layer        or 3   -- render order
    return Component.new(self, def)
end

return SpriteComponent