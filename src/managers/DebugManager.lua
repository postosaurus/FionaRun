local Manager   = require "src.core.Manager"
local Bubble    = require "src.gui.BubblePanel"

local DebugManager = setmetatable({}, { __index = Manager })
DebugManager.__index    = DebugManager
DebugManager.name       = "DebugManager"
DebugManager.priority   = 1200

local level = 3

function DebugManager:new(def)
    def = def or {}        
        def.displays        = {}
        def.eventListeners  = {}   -- must exist before setEventListeners is called
        def.debug           = false
        def.log_layer       = def.log_layer     or Manager.log_layer
    return Manager.new(self, def)
end

function DebugManager:enter(world, log_layer)
    self.log_layer      = log_layer
    
    log(self.log_layer, ">", "DebugManager enters the world", self.priority)
    self.world  = world
    self.game   = world.game
    self.showBubbles = false
    self:setEventListeners()
end

function DebugManager:exit()
    KnifeEvent.off("debugOn",  self.eventListeners.debugOn)
    KnifeEvent.off("debugOff", self.eventListeners.debugOff)
end

function DebugManager:setEventListeners()
    log(self.log_layer + 1, ">", "setEventListeners()")

    self.eventListeners.debugOn = function()
        log(self.log_layer + 2, "o", "bugOn")
        self:turnOn()
    end
    KnifeEvent.on("debugOn", self.eventListeners.debugOn)

    self.eventListeners.debugOff = function()
        log(self.log_layer + 2, "o", "bugOff")
        self:turnOff()
    end
    KnifeEvent.on("debugOff", self.eventListeners.debugOff)

    self.eventListeners.debugToggleBubbles = function()
        log(self.log_layer + 2, "o", "debugToggleBubbles")
        self.showBubbles = not self.showBubbles
    end
    KnifeEvent.on("debugToggleBubbles", self.eventListeners.debugToggleBubbles)
end

-- Build/refresh one bubble per entity that has Position + Size (or Collider)
function DebugManager:turnOn()
    self.debug    = true
    self.displays = {}
    local entities = self.world:getManager("EntityManager"):get()
    for id, entity in pairs(entities) do
        if entity:get("Position") and (entity:get("Size") or entity:get("Collider")) then
            self.displays[id] = Bubble:new({ ownerId = id })
            self.displays[id]:show(entity, 0, 0)   -- position set properly in update
        end
    end
    log(self.log_layer + 1, "|", "DebugManager: created", "bubbles for", tostring(#self.displays))
end

function DebugManager:turnOff()
    self.debug = false
    for _, display in pairs(self.displays) do
        display:hide()
    end
end

-- Called every frame by DebugHUDRenderSystem
function DebugManager:update(dt)
    if not self.debug then return end

    local entities  = self.world:getManager("EntityManager"):get()
    local cam       = self.world.camera
    local rx        = self.game.wW / self.game.vW
    local ry        = self.game.wH / self.game.vH

    for id, bubble in pairs(self.displays) do
        local entity = entities[id]
        if not entity or type(id) == "number" then
            bubble:hide()
            goto continue
        end

        local pos  = entity:get("Position")
        local size = entity:get("Size") or entity:get("Collider")
        local spr  = entity:get("Sprite")
        if not pos or not size then goto continue end

        -- centre of sprite, just above it
        local wx = pos.x + size.w / 2 - cam.x
        local wy = pos.y - 4 - cam.y          -- 4px gap above the sprite top

        bubble.x    = wx * rx
        bubble.y    = wy * ry
        bubble.text = string.format("%.0f / %.0f\nid:%s\nlyr:%s",
            pos.x, pos.y, id,
            spr and tostring(spr.layer) or "–")

        ::continue::
    end
end

function DebugManager:renderHUD(game)
    if not self.debug or not self.showBubbles then return end
    for _, bubble in pairs(self.displays) do
        bubble:render(game)
    end
end

function DebugManager:isOn()    return self.debug   end
function DebugManager:get(name) return self.displays[name] end
function DebugManager:getDisplays() return self.displays   end

return DebugManager