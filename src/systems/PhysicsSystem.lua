local System = require "src.core.System"

local PhysicsSystem = setmetatable({}, { __index = System })
PhysicsSystem.__index   = PhysicsSystem
PhysicsSystem.name      = "PhysicsSystem"
PhysicsSystem.priority  = 300
PhysicsSystem.pausable  = true

local MAX_FALL_SPEED = 8
local MAX_RUN_SPEED  = 6

local level = 3
-- The push logic (velocity transfer on collision) goes here too once you wire it up — 
-- MovementSystem detects the collision and calls 
-- world:pushAction({ type="physicsHit", data={ a=entity, b=other, normal=col.normal }}), 
-- then PhysicsSystem processes it next frame.

function PhysicsSystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function PhysicsSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "PhysicsSystem enters the world", self.priority, "@PhysicsSystem")
    self.world = world
end

function PhysicsSystem:update(dt)

    for id, entity in pairs(self.world.entMan.entities) do
        local vel     = entity:get("Velocity")
        local physics = entity:get("Physics")

        if not vel then goto continue end

        -- friction (only entities with a Physics component get damped)
        if physics then
            vel.x = vel.x * physics.friction
            if math.abs(vel.x) < 0.01 then vel.x = 0 end
        end

        -- velocity caps (apply to everything with velocity)
        if vel.y > MAX_FALL_SPEED then vel.y = MAX_FALL_SPEED end
        if vel.x >  MAX_RUN_SPEED  then vel.x =  MAX_RUN_SPEED end
        if vel.x < -MAX_RUN_SPEED  then vel.x = -MAX_RUN_SPEED end

        ::continue::
    end
end

return PhysicsSystem