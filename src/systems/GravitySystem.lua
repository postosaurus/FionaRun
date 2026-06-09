local System = require "src.core.System"

local GravitySystem = setmetatable({}, { __index = System})
GravitySystem.__index = GravitySystem
GravitySystem.name              = "GravitySystem"
GravitySystem.priority          = 200 
GravitySystem.Gravity           = 10
GravitySystem.pausable        = true

function GravitySystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function GravitySystem:enter(world, log_layer)
    self.log_layer = log_layer 
    log(self.log_layer, ">", "GravitySystem enters the world ", self.priority, "@GravitySystem")
    log(self.log_layer +1, "|", "Gravity:", self.Gravity, "@GravitySystem")
    self.world = world

end

function GravitySystem:update(dt)
    
    for id, entity in pairs(self.world.entMan.entities) do
        if entity:has("Velocity") then
            
            local vel = entity:get("Velocity") 
            
            vel.y = vel.y + self.Gravity * dt

        end
    end

end

return GravitySystem