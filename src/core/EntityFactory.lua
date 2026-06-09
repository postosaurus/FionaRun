local Entity = require "src.core.Entity"
local Registry = require "src.defs.ComponentRegistry"

local EntityFactory = {}


function EntityFactory:createEntitiesFromTable(entitiesTable, log_layer) -- comes from MapManager
    
    self.log_layer = log_layer or 0
    log(self.log_layer,">","EntityFactory", "createEntitiesFromTable()", entitiesTable ~= nil)
    
    local output = {}
    for entName, entity in pairs(entitiesTable) do
            
        if type(entName) ~= "number" then log(self.log_layer +1, "+", entName) end -- skipping all the tiles
        local ent = Entity:new(entName)

        -- ––Component creation
        -- – continue if entity has no components
        if not entity.components then goto continue end
        
        -- log(1 + self.log_layer ,"|" ,"creating Components for", entName)
        for name, component in pairs(entity.components) do      
            
            if type(entName) ~= "number" then log(self.log_layer +2, "-", "adding "..name.."Component") end
            -- This is for depper debug to see component data in the log
            -- tprint(component) to see table content in log
            -- if type(entName) ~= "number" then log(self.log_layer+3, "|", name, component) end 
            
            local instance = Registry.components[name]:new(component)
            ent:add(name, instance)
        end
        ::continue::
        output[entName] = ent
        
    end

    return output
end

return EntityFactory