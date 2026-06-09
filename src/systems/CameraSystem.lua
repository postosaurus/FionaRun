local System = require "src.core.System"

local CameraSystem = setmetatable({}, { __index = System})
CameraSystem.__index     = CameraSystem
CameraSystem.name        = "CameraSystem"
CameraSystem.priority    = 275
CameraSystem.pausable       = true

local level = 3

function CameraSystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function CameraSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "CameraState enters the world", self.priority, "@CameraSystem")
    self.world = world
    self.game = world.game
    
end

function CameraSystem:update(dt)
   local targets = self.world.entMan:getByComponent("Camera")
   if #targets == 0 then return end

   local target = targets[1]
   local pos    = target:get("Position")
   local size   = target:get("Size")
   local cam    = target:get("Camera")
   local vW     = self.game.vW
   local vH     = self.game.vH

    -- center the camera on the player    
    
    local vW = self.world.game.vW
    local vH = self.world.game.vH

    -- center on sprite midpoint
    self.world.camera.x = math.floor(pos.x + size.w / 2 - vW / 2)
    self.world.camera.y = math.floor(pos.y + size.h / 2 - vH / 2)

    local map = self.world:getManager("MapManager"):getCurrentMap()
    local mapW = map.w * map.tileSize
    local mapH = map.h * map.tileSize

    self.world.camera.x = math.floor(math.clamp(self.world.camera.x, 0, mapW - vW))
    self.world.camera.y = math.floor(math.clamp(self.world.camera.y, 0, mapH - vH))

    
    
end

return CameraSystem