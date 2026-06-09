local Factorty          = require "src.core.EntityFactory"
local Manager           = require "src.core.Manager"

local EntityManager        = setmetatable({}, {__index = Manager})
EntityManager.__index      = EntityManager
EntityManager.name         = "EntityManager"
EntityManager.priority     = 1000 --needs to run after mapManager

function EntityManager:new(def)
    local def = def or {}
        def.log_layer           = def.log_layer         or nil
        def.entities            = {}
        def.mapEntities         = {}
    return Manager.new(self, def)
end

function EntityManager:enter(world, log_layer)
    self.log_layer = log_layer
    
    log(self.log_layer, ">", "EntityManager enters the world, Priority:", self.priority, "@EntityManager")
    self.world          = world
    self.game           = world.game

    log(self.log_layer+1, "|", "Linking up with MapManager", "@EntityManager")
    local mapMan    = world:getManager("MapManager")

    self:createEntities(mapMan:getCurrentEntitiesDef())    
end

function EntityManager:add(entity)    
    log(self.log_layer+1, "->", "EntityManager:addEntity()", entity.id, "@EntityManager")
    self.entities[entity.id] = entity    
end

function EntityManager:remove(id)
    self.entities[id] = nil
end

function EntityManager:clear()
    self.entities = {}
end

function EntityManager:createEntities(entTable)
    log(self.log_layer+2, ">", "createEntities()", "calling EntityFactory", "@EntityManager")
    
    self.entities = Factorty:createEntitiesFromTable(entTable, self.log_layer+3)
    log(self.log_layer+2,"|","EntityFactory done\n", "@EntityManager")
end

function EntityManager:getByComponent(name)
    local result = {}
    for id, entity in pairs(self.entities) do
        if entity:has(name) then
            table.insert(result, entity)
        end
    end
    return result
end

function EntityManager:getById(id)
    return self.entities[id]
end

function EntityManager:get()
    return self.entities
end

return EntityManager