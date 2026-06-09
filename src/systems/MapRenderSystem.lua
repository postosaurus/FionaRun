local System        = require "src.core.System"
local MapManager    = require "src.managers.MapManager"

local MapRenderSystem = setmetatable({}, { __index = System})
MapRenderSystem.__index = MapRenderSystem
MapRenderSystem.name           = "MapRenderSystem"
MapRenderSystem.priority       = 1000
MapManager.pausable             = true

local level = 3

function MapRenderSystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function MapRenderSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "MapRenderSystem enters the world ", self.priority, "@MapRenderSystem")
    self.world = world    
end

function MapRenderSystem:render()
end

return MapRenderSystem