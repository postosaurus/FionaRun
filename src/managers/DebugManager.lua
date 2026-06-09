local Manager   = require "src.core.Manager"
local Bubble    = require "src.gui.BubblePanel"
local Log       = require "src.core.Log"

local DebugManager = setmetatable({}, { __index = Manager })
DebugManager.__index    = DebugManager
DebugManager.name       = "DebugManager"
DebugManager.priority   = 1200

local SUBSYSTEMS = {
    "InputSystem",
    "GravitySystem",
    "PhysicsSystem",
    "MovementSystem",
    "CameraSystem",
    "CollisionSystem",
    "ActionSystem",
    "AnimationSystem",
    "RenderSystem",
    "MapRenderSystem",
    "DebugRenderSystem",
    "HUDRenderSystem",
    "MapManager",
    "EntityManager",
    "HUDManager",
}

function DebugManager:new(def)
    def = def or {}
        def.displays        = {}
        def.eventListeners  = {}
        def.debug           = false
        def.log_layer       = def.log_layer or Manager.log_layer
        def.focusIndex      = 0
        def.log             = Log
    return Manager.new(self, def)
end

function DebugManager:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "DebugManager enters the world", self.priority, "@DebugManager")
    self.world       = world
    self.game        = world.game
    self.showBubbles = false
    self:setEventListeners()
end

function DebugManager:turnOn()
    log(2, ">", "DebugManager:turnOn()", "@DebugManager")
    self.debug    = true
    self.displays = {}
    local count    = 0
    local entities = self.world:getManager("EntityManager"):get()
    log(3, "°", "DebugManager: creates bubbles for each entity", "@DebugManager")
    
    for id, entity in pairs(entities) do
        if entity:get("Position") and (entity:get("Size") or entity:get("Collider")) then
            self.displays[id] = Bubble:new({ ownerId = id })
            self.displays[id]:show(entity, 0, 0)
            count = count + 1
        end
    end
end

function DebugManager:turnOff()
    log(2, ">", "DebugManager:turnOff()", "@DebugManager")
    self.debug = false
    for _, display in pairs(self.displays) do
        display:hide()
    end
end


function DebugManager:exit()
    KnifeEvent.off("debugOn",            self.eventListeners.debugOn)
    KnifeEvent.off("debugOff",           self.eventListeners.debugOff)
    KnifeEvent.off("debugToggleBubbles", self.eventListeners.debugToggleBubbles)
    KnifeEvent.off("debugFocusNext",     self.eventListeners.debugFocusNext)
    KnifeEvent.off("debugFocusPrev",     self.eventListeners.debugFocusPrev)
    KnifeEvent.off("debugLevelUp",       self.eventListeners.debugLevelUp)
    KnifeEvent.off("debugLevelDown",     self.eventListeners.debugLevelDown)
    KnifeEvent.off("debugLogReset",      self.eventListeners.debugLogReset)
end

function DebugManager:setEventListeners()
    log(self.log_layer + 1, ">", "setEventListeners()", "@DebugManager")

    self.eventListeners.debugOn = function()
        log(1, "^", "debugOn EventReceived", "@DebugManager")
        self:turnOn()
    end
    KnifeEvent.on("debugOn", self.eventListeners.debugOn)

    self.eventListeners.debugOff = function()
        log(1, "^", "debugOff Event", "@DebugManager")
        self:turnOff()
    end
    KnifeEvent.on("debugOff", self.eventListeners.debugOff)

    self.eventListeners.debugToggleBubbles = function()
        log(self.log_layer + 2, "o", "debugToggleBubbles", "@DebugManager")
        self.showBubbles = not self.showBubbles
    end
    KnifeEvent.on("debugToggleBubbles", self.eventListeners.debugToggleBubbles)

    self.eventListeners.debugFocusNext = function()
        self.focusIndex = (self.focusIndex + 1) % (#SUBSYSTEMS + 1)
        self:applyFocus()
    end
    KnifeEvent.on("debugFocusNext", self.eventListeners.debugFocusNext)

    self.eventListeners.debugFocusPrev = function()
        self.focusIndex = (self.focusIndex - 1) % (#SUBSYSTEMS + 1)
        self:applyFocus()
    end
    KnifeEvent.on("debugFocusPrev", self.eventListeners.debugFocusPrev)

    self.eventListeners.debugLevelUp = function()
        self:shiftLevel(1)
    end
    KnifeEvent.on("debugLevelUp", self.eventListeners.debugLevelUp)

    self.eventListeners.debugLevelDown = function()
        self:shiftLevel(-1)
    end
    KnifeEvent.on("debugLevelDown", self.eventListeners.debugLevelDown)

    self.eventListeners.debugLogReset = function()
        Log.reset()
        self.focusIndex = 0
        log(self.log_layer, "|", "Log levels reset to default", "@DebugManager")
    end
    KnifeEvent.on("debugLogReset", self.eventListeners.debugLogReset)
end

function DebugManager:applyFocus()
    Log.reset()
    if self.focusIndex == 0 then
        log(self.log_layer, "|", "Log focus: ALL  (default level)", "@DebugManager")
        return
    end
    local name = SUBSYSTEMS[self.focusIndex]
    Log.quiet(unpack(SUBSYSTEMS))
    Log.focus(name)
    log(self.log_layer, "|", "Log focus:", name, "@DebugManager")
end

function DebugManager:shiftLevel(dir)
    local name    = self.focusIndex == 0 and "default" or SUBSYSTEMS[self.focusIndex]
    local current = Log.getLevel(name)
    local new     = math.max(Log.ERROR, math.min(Log.VERBOSE, current + dir))
    Log.levels[name] = new
    local labels  = { [0]="ERROR", [1]="WARN", [2]="INFO", [3]="DEBUG", [4]="VERBOSE" }
    log(self.log_layer, "|", "Log level:", name, "→", labels[new], "@DebugManager")
end

function DebugManager:getCurrentFocusName()
    if self.focusIndex == 0 then return "ALL" end
    return SUBSYSTEMS[self.focusIndex]
end

function DebugManager:getCurrentLevelName()
    local name   = self.focusIndex == 0 and "default" or SUBSYSTEMS[self.focusIndex]
    local labels = { [0]="ERROR", [1]="WARN", [2]="INFO", [3]="DEBUG", [4]="VERBOSE" }
    return labels[Log.getLevel(name)] or "?"
end

function DebugManager:update(dt)
    if not self.debug then return end
    local entities = self.world:getManager("EntityManager"):get()
    local cam      = self.world.camera
    local rx       = self.game.wW / self.game.vW
    local ry       = self.game.wH / self.game.vH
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
        local wx = pos.x + size.w / 2 - cam.x
        local wy = pos.y - 4 - cam.y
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
        bubble:render(self.game)
    end
end

function DebugManager:isOn()        return self.debug          end
function DebugManager:get(name)     return self.displays[name] end
function DebugManager:getDisplays() return self.displays       end

return DebugManager
