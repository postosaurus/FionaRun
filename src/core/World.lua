local Factory           = require "src.core.EntityFactory"
local Bump              = require "lib.bump"

local World             = {}
World.__index           = World
World.log_layer         =   3

function World:new(def)
    def = def or {}
        def.log_layer       = def.log_layer         or World.log_layer
        -- game instance will be set onEnter
        def.game            = nil
        -- list of managers and system will be added in the gameState
        def.systems         =  {}
        def.managers        =  {}

        -- list for pushActions (used for game actions)
        def.actionList      =  {}
        -- list for tracking the actions on a Entity with an ActionComponent
        def.activeActions   =  {}
        -- camera belongs to the world and will be used by RenderSystems
        def.camera          = { x = 0, y = 0, w = 0, h = 0, target = nil }
        -- flags for game flow
        def.paused          = false
    
    return setmetatable(def, self)
end

function World:enter(game, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "World:enter()")

    self.game          = game
    self.bumpWorld     = Bump.newWorld(16)
    self.activeActions = {}

    log(self.log_layer, ":", "ordering Managers after priority")
    local orderedManagers = {}
    for _, m in pairs(self.managers) do
        table.insert(orderedManagers, m)
    end
    table.sort(orderedManagers, function(a, b)
        return (a.priority or 0) < (b.priority or 0)
    end)

    log(self.log_layer, ":", "let the managers enter")
    for _, manager in pairs(orderedManagers) do
        if manager.enter then manager:enter(self, self.log_layer+1) end
    end

    self.entMan = self:getManager("EntityManager")
    self.mapMan = self:getManager("MapManager")
    self.hudMan = self:getManager("HUDManager")

    log(self.log_layer, "|", "done with managers")
    log(self.log_layer, ":", "registering entities in bumpWorld (collsion)")
    for _, e in pairs(self.entMan.entities) do
        self:addEntity(e)
    end

    log(self.log_layer, ":", "let the systems enter")
    for _, system in pairs(self.systems) do
        if system.enter then system:enter(self, self.log_layer+1) end
    end
    log(self.log_layer, "|", "All systems are ready")
    log(self.log_layer, "|", "World is ready for the first update() call")
end

function World:changeMap(map, x, y)
    log(self.log_layer, ">", "World:changeMap", map, x, y)

    local player = self.entMan:getById("player")
    player:get("Velocity").x = 0
    player:get("Velocity").y = 0

    log(self.log_layer+1, "|", "clear entMan + new bumpWorld")
    self.entMan:clear()
    self.bumpWorld = Bump.newWorld(16)

    self.mapMan:changeMap(map)
    self.entMan:createEntities(self.mapMan:getCurrentEntitiesDef())

    log(self.log_layer+1, "|", "registering entities in bumpWorld")
    for _, e in pairs(self.entMan.entities) do
        self:addEntity(e)
    end

    log(self.log_layer+1, "|", "resetting player", x, y)
    local pos = player:get("Position")
    pos.x = x or 0
    pos.y = y or 0
    self.entMan:add(player)
    self:addEntity(player)
end

function World:update(dt)
    for _, system in pairs(self.systems) do
        if system.update then
            if self.paused and system.pausable then goto continue end
            system:update(dt)
        end
        ::continue::
    end
end

function World:render(game)
    for _, system in pairs(self.systems) do
        if system.render then
            system:render(game)
        end
    end
end

function World:renderHUD(game)

    for _, system in pairs(self.systems) do
        if system.renderHUD then
            system:renderHUD(game)
        end
    end
end

function World:exit()
    for _, system in pairs(self.systems) do
        if system.exit then system:exit() end
    end
end

-- ––––––––––––––––––––––––––––––––––––
-- ENTITY
-- Registers entity into bumpWorld using its Collider component.
-- Uses col.offsetX/Y for position, col.w/h for size.
-- Falls back to Size if no Collider dimensions.
function World:addEntity(entity)
    if type(entity.id) ~= "number" then -- not log all the tiles
        log(self.log_layer+1, ">", "add Entity(entity)", entity.id)
    end

    local pos = entity:get("Position")
    local col = entity:get("Collider")
    if not pos or not col then return end

    local size = entity:get("Size")
    local offsetX = col.offsetX or 0
    local offsetY = col.offsetY or 0
    local w = col.w or (size and size.w) or 16
    local h = col.h or (size and size.h) or 16

    self.bumpWorld:add(entity, pos.x + offsetX, pos.y + offsetY, w, h)
end

function World:removeEntity(entity)
    if self.bumpWorld:hasItem(entity) then
        self.bumpWorld:remove(entity)
    end
end

-- ––––––––––––––––––––––––––––––––––––
-- ACTIONS
function World:pushAction(action)
    log(1, "^", "pushAction(".. tostring(action.type) .. ") to world's action list")
    table.insert(self.actionList, action)
end

-- ––––––––––––––––––––––––––––––––––––
-- MANAGERS
function World:addManager(id, manager)
    log(self.log_layer+3, "-", "addManager to the world", manager.name, tostring(manager.priority))
    self.managers[id] = manager
end

function World:getManager(id)
    return self.managers[id]
end

function World:addSystem(system)
    log(self.log_layer+3, "-", "addSystem to the world", system.name, "priority: ".. tostring(system.priority))
    table.insert(self.systems, system)
    table.sort(self.systems, function(a, b)
        return (a.priority or 0) < (b.priority or 0)
    end)
end

function World:hasSystem(id)
    return self.systems[id] ~= nil
end

function World:pause()  self.paused = true  end
function World:resume() self.paused = false end

return World
