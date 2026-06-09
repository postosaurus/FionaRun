-- MapManager.lua
local Manager           = require "src.core.Manager"
local Factory           = require "src.core.EntityFactory"
local Prefabs           =   require "src.defs.Prefabs"

local MapManager        = setmetatable({}, {__index = Manager})
MapManager.__index      = MapManager
MapManager.name         = "MapManager"
MapManager.priority     = 700

local DRAW_LAYERS = {

    background  =   1,
    parallex    =   2,
    back        =   3,
    middle      =   4,
    player      =   5,
    front       =   6,
    foreground  =   7,
}

function MapManager:new(def)
    def = def or {}
        def.log_layer       = def.log_layer            or nil
        def.maps            = nil
        def.currentMap      = ""

    return Manager.new(self, def)
end

function MapManager:enter(world, log_layer)
    self.log_layer      = log_layer
    log(self.log_layer, ">", "MapManager enters the world. Priority:", self.priority, "@MapManager")
    
    log(self.log_layer+1, "!", "Setting references to world:", world ~= nil, " and game: ", world.game ~=nil, "@MapManager")
    self.world          = world
    self.game           = world.game
    
    log(self.log_layer+1, "!", "Do maps exist on game?", self.game.maps ~=nil, "@MapManager")
    self.maps           = self:processMaps(self.game.maps)

    log(self.log_layer+1, "!", "setting currentMap to game.startMap:", self.game.startMap ~=nil, "@MapManager")
    self.currentMap     = self.game.startMap 
end

-- - process the raw tiled Data
function MapManager:processMaps(maps)    
    if not maps then 

        log(self.log_layer +2, "!>", "MapManager:processMaps(maps) no maps table to process:", tostring(maps), "@MapManager")
        return 
    end

    local processedMaps = {}    
    log(self.log_layer +2, ">", "processMaps()", "@MapManager")

    for mapName, map in pairs(maps) do
        assert(type(map) == "table",
        "MapManager:processMaps — map '" .. mapName .. "' is not a table")
        
        log(self.log_layer + 3, ":", mapName, "@MapManager")

        local processed = {
            name      = mapName or "WORLD",
            w         = map.width    or 20,
            h         = map.height   or 20,
            tileSize  = map.tilewidth or 16,
            layers    = map.layers   or {},
            tileProps = {},
            firstgid  = 1,
            texture   = "tilesheet",
            entities = {}, -- player = { components = { ... } }, npc{..}... }
        }        
                
        if map.tilesets and map.tilesets[1] then
            local ts = map.tilesets[1]
            processed.firstgid = ts.firstgid or 1
            processed.texture  = ts.name     or "tilesheet"

            if ts.tiles then
                for _, tileDef in ipairs(ts.tiles) do
                    processed.tileProps[tileDef.id] = tileDef.properties or {}
                end
            end
        end

        assert(processed.layers ~= nil,
            "MapManager:processMaps — processed map '" .. mapName .. "' has no layers")

        processedMaps[mapName] = processed
        
        
        if map.layers then
            local entities = {}
            
            log(self.log_layer + 4  ,":", "processing layers", "@MapManager")
            for _, layer in ipairs(map.layers) do                

                if layer.data then    

                    log(self.log_layer + 5, ":", "processing", layer.name, "@MapManager")
                    local curLayer = {}
                    
                    for index, gid in ipairs(layer.data) do
                        if gid == 0 then goto continueTile end

                        -- Convert 1-based GID to frame index using firstgid
                        local frameIndex = gid - processed.firstgid + 1
                        
                        
                        local x = ((index - 1) % processed.w)           * processed.tileSize
                        local y = math.floor((index - 1) / processed.w) * processed.tileSize
                        local l = DRAW_LAYERS[layer.name] or DRAW_LAYERS['middle']
                        
                        entities[index] = table.deepCopy(Prefabs.tile)
                        entities[index].components["Position"] = { x =  x, y = y }
                        entities[index].components.Sprite =   { texture = processed.texture, frame = frameIndex, layer =  l } 
                        
                        -- coding all the tiles in here ;)
                        if frameIndex == 1 then                            
                            entities[index].components.Collider = { w = processed.tileSize, h = processed.tileSize }
                        else
                            entities[index].components.Size = { w = processed.tileSize, h = processed.tileSize }
                        end
                        ::continueTile::
                    end


                elseif layer.objects then
                    -- print(" ", " Processing objectLayer")
                    -- log(self.log_layer, ">", "")

                    
                    self:processObjectLayer(layer, processed, entities)                                            
                end

                
                                
                processedMaps[mapName].entities = entities
            end
            
        end
    end

    return processedMaps
end

function MapManager:processObjectLayer(layer, map, entities)
    if not layer.objects then return end 
    log(self.log_layer + 4, ">", "processObjectLayer(layer, map, entities)", "@MapManager")
        
    local objectsTable
    log(self.log_layer + 5, ":", "process object layer", "@MapManager")
    for _, obj in pairs(layer.objects) do
        
        local prefab = Prefabs[obj.type]
        if not prefab then
            goto continue
        end

        log(self.log_layer + 6, "-", "copy prefab:", obj.type, "@MapManager")
        -- deep copy so instances don't share tables
        local def = table.deepCopy(prefab)

        -- position always comes from Tiled
        def.components.Position = { x = math.floor(obj.x), y = math.floor(obj.y) }

        --size comes from tiled when it has the isResized flag
        if obj.properties.isResized then

              log(self.log_layer +7, "-", "overwritting ".. obj.type .." Size", "@MapManager")
            def.components.Size = { w = math.floor(obj.width),
                h = math.floor(obj.height)}

            -- do the same for the collider width and height 
            if def.components.Collider then
                def.components.Collider.w = math.floor(obj.width)
                def.components.Collider.h = math.floor(obj.height)                
            end
        end
        

        -- flat properties override specific component fields
        -- convention: "Action.data" = "Hello" sets def.components.Action.data
        if obj.properties then
            for key, value in pairs(obj.properties) do

                local comp, field = key:match("^(%w+)%.(%w+)$")
                if comp and field and def.components[comp] then

                    log(self.log_layer + 7, "-", "overwritting ".. comp ..".".. field .." =" ,value, "@MapManager")
                    def.components[comp][field] = value                    
                end
            end
        end

        -- name as id, fallback to type_id
        local entityId = (obj.name ~= "") and obj.name
                         or (obj.type .. "_" .. obj.id)
        entities[entityId] = def         

        
        ::continue::
    end

    return objectsTable
end

function MapManager:getCurrentMap()
    return self.maps[self.currentMap]
end

function MapManager:getCurrentEntitiesDef()
    return self.maps[self.currentMap].entities 
end

function MapManager:getMap(id)
    local map = self.maps[id]
    if map ~= nil then return map end
end

function MapManager:changeMap(mapName)    
    log(self.log_layer + 4, ">", "changeMap()", mapName, "MapManager", "@MapManager")
    if not self.maps[mapName] then
        
        log(self.log_layer + 1, "!", "MapManager: map not found:", mapName, "@MapManager")
        log(self.log_layer + 1, "!", "Available maps:", table.concat(self:getMapNames(), ", "), "@MapManager")
        return
    end
    self.currentMap = mapName
end

function MapManager:getMapNames()
    local names = {}
    for k in pairs(self.maps) do table.insert(names, k) end
    return names
end

return MapManager