local System = require "src.core.System"

local CollisionSystem = setmetatable({}, { __index = System })
CollisionSystem.__index  = CollisionSystem
CollisionSystem.name     = "CollisionSystem"
CollisionSystem.priority = 400
CollisionSystem.pausable = true

function CollisionSystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function CollisionSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "CollisionSystem enters the world", self.priority, "@CollisionSystem")
    self.world        = world
    self.lastOverlaps = {}
    -- entities already registered in bumpWorld by World:enter
end

function CollisionSystem:update(dt)
    local currentOverlaps = {}
    local entities        = self.world.entMan.entities

    for id, entity in pairs(entities) do
        local col = entity:get("Collider")
        local pos = entity:get("Position")
        local vel = entity:get("Velocity")
        if not col or not pos or not vel then goto continue end

        local offsetX = col.offsetX or 0
        local offsetY = col.offsetY or 0

        local function collisionFilter(item, other)
            if other:get("Trigger") or other:get("Action") then return "cross" end
            return "slide"
        end

        local _, _, cols, len = self.world.bumpWorld:check(
            entity,
            pos.x + vel.x + offsetX,
            pos.y + vel.y + offsetY,
            collisionFilter
        )

        for i = 1, len do
            local c     = cols[i]
            local other = c.other

            if c.type == "cross" then
                local trigger = other:get("Trigger")
                local action  = other:get("Action")
                local key     = id .. "_" .. other.id

                currentOverlaps[key] = {
                    entity  = entity,
                    other   = other,
                    trigger = trigger,
                    action  = action
                }

                if not self.lastOverlaps[key] then
                    if trigger and trigger.onEnter then
                        log(0, "o", "onEnter trigger:", trigger.type,
                           "data".. tostring(trigger.data), "@CollisionSystem")
                        self.world:pushAction({
                            type = trigger.type,
                            data = trigger
                        })
                    end

                    if action and action.type then
                        log(0, "o", "onEnter interaction:", action.type, "@CollisionSystem")
                        self.world.activeActions[other.id] = {
                            type    = action.type,
                            data    = action,
                            ownerId = id
                        }
                        KnifeEvent.dispatch("showInteraction", other)
                    end
                end
            end
        end

        ::continue::
    end

    -- onExit
    for key, overlap in pairs(self.lastOverlaps) do
        if not currentOverlaps[key] then
            local trigger = overlap.trigger
            local action  = overlap.action

            if trigger and trigger.onExit then
                log(0, "o", "onExit trigger:", trigger.type, tostring(trigger.data), "@CollisionSystem")
                self.world:pushAction({ type = trigger.type, data = trigger })
            end

            if action and action.type then
                log(0, "o", "onExit interaction:", action.type, "@CollisionSystem")
                self.world.activeActions[overlap.other.id] = nil
                KnifeEvent.dispatch("clearInteraction", overlap.other)
            end
        end
    end

    self.lastOverlaps = currentOverlaps
end

function CollisionSystem:addEntity(entity)
    -- kept for compatibility but World:addEntity is the primary registration path
    local pos = entity:get("Position")
    local col = entity:get("Collider")
    if not pos or not col then return end
    if self.world.bumpWorld:hasItem(entity) then return end  -- already added

    local size    = entity:get("Size")
    local offsetX = col.offsetX or 0
    local offsetY = col.offsetY or 0
    local w = col.w or (size and size.w) or 16
    local h = col.h or (size and size.h) or 16

    self.world.bumpWorld:add(entity, pos.x + offsetX, pos.y + offsetY, w, h)
end

return CollisionSystem
