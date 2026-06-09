local System = require "src.core.System"

local MovementSystem = setmetatable({}, { __index = System })
MovementSystem.__index  = MovementSystem
MovementSystem.name     = "MovementSystem"
MovementSystem.priority = 250
MovementSystem.pausable = true

function MovementSystem:new(def)
    def = def or {}
    def.handlers = {}
    return System.new(self, def)
end

function MovementSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "MovementSystem enters the world", self.priority, "@MovementSystem")
    self.world = world

    self.handlers.rightKeyPressed = function(entity)
        local vel = entity:get("Velocity")
        if not vel then return end
        vel.dir = 1
        vel.x   = vel.x + (vel.speed or 2)
    end
    KnifeEvent.on("rightKeyPressed", self.handlers.rightKeyPressed)

    self.handlers.rightKeyReleased = function(entity)
        local vel = entity:get("Velocity")
        if not vel then return end
        vel.x = 0
    end
    KnifeEvent.on("rightKeyReleased", self.handlers.rightKeyReleased)

    self.handlers.leftKeyPressed = function(entity)
        local vel = entity:get("Velocity")
        if not vel then return end
        vel.dir = -1
        vel.x   = vel.x - (vel.speed or 2)
    end
    KnifeEvent.on("leftKeyPressed", self.handlers.leftKeyPressed)

    self.handlers.leftKeyReleased = function(entity)
        local vel = entity:get("Velocity")
        if not vel then return end
        vel.x = 0
    end
    KnifeEvent.on("leftKeyReleased", self.handlers.leftKeyReleased)

    self.handlers.jumpKeyPressed = function(entity)
        local vel = entity:get("Velocity")
        if not vel then return end
        if not vel.isGrounded then return end
        vel.y = vel.y - (vel.jumpForce or 4)
    end
    KnifeEvent.on("jumpKeyPressed", self.handlers.jumpKeyPressed)
end

function MovementSystem:exit()
    KnifeEvent.off("rightKeyPressed",  self.handlers.rightKeyPressed)
    KnifeEvent.off("rightKeyReleased", self.handlers.rightKeyReleased)
    KnifeEvent.off("leftKeyPressed",   self.handlers.leftKeyPressed)
    KnifeEvent.off("leftKeyReleased",  self.handlers.leftKeyReleased)
    KnifeEvent.off("jumpKeyPressed",   self.handlers.jumpKeyPressed)
    log(0, "|", "MovementSystem:exit listeners removed", "@MovementSystem")
end

function MovementSystem:update(dt)
    for id, entity in pairs(self.world.entMan.entities) do
        local vel = entity:get("Velocity")
        local pos = entity:get("Position")
        local col = entity:get("Collider")
        if not vel or not pos or not col then goto continue end

        local offsetX = col.offsetX or 0
        local offsetY = col.offsetY or 0

        -- collision filter:
        -- Trigger  → always cross
        -- Action   → cross UNLESS col.platform is set (then one-way from above)
        -- everything else → slide
        local function collisionFilter(item, other)
            if other:get("Trigger") then return "cross" end

            local otherCol = other:get("Collider")

            if otherCol and otherCol.platform then
                -- one-way platform: solid only when falling onto top surface
                local itemPos     = entity:get("Position")
                local itemBottom  = itemPos.y + offsetY + col.h
                local otherPos    = other:get("Position")
                local platformTop = otherPos.y + (otherCol.offsetY or 0)

                if vel.y >= 0 and itemBottom <= platformTop + 4 then
                    return "slide"
                end
                return "cross"
            end

            if other:get("Action") then return "cross" end

            return "slide"
        end

        local actualX, actualY, cols, len =
            self.world.bumpWorld:move(
                entity,
                pos.x + vel.x + offsetX,
                pos.y + vel.y + offsetY,
                collisionFilter
            )

        pos.x = actualX - offsetX
        pos.y = actualY - offsetY

       -- resolve collisions
        vel.isGrounded = false
        -- vel.isPushing   = false
        for i = 1, len do
            local c     = cols[i]
            local other = c.other
            if c.type == "slide" then
                if c.normal.y == -1 then        -- landed on top of something
                    vel.isGrounded = true
                    vel.y = 0
                end
                if c.normal.x ~= 0 then         -- hit a wall left or right                    
                   vel.isPushing = true
                end

                -- push dynamic objects
                local otherVel  = other:get("Velocity")
                local otherPhys = other:get("Physics")
                if otherVel and otherPhys then
                    local ratio = 1 / (1 + otherPhys.mass)
                    otherVel.x = otherVel.x + vel.x * ratio
                    otherVel.y = otherVel.y + vel.y * ratio

                    -- vel.isPushing = true                    
                -- else
                --     vel.isPushing = false
                end
            
            end
        end

        ::continue::
    end
end

return MovementSystem
