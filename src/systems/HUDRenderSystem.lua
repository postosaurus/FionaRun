local System        = require "src.core.System"
local HUDManager    = require "src.managers.HUDManager"

local HUDRenderSystem = setmetatable({}, { __index = System})
HUDRenderSystem.__index         = HUDRenderSystem
HUDRenderSystem.name            = "HUDRenderSystem"
HUDRenderSystem.priority        = 1400 
HUDRenderSystem.HUD             = true
HUDRenderSystem.pausable        = false

local level = 3

function HUDRenderSystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function HUDRenderSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "HUDRenderSystem enters the world", self.priority, "@HUDRenderSystem")
    self.world      = world
    self.game       = world.game
    local hudMan     = world:getManager(HUDManager.name)
    self.displays   = hudMan.displays
    self.HUD        = true  -- should not have pop() and push()
    
end

function HUDRenderSystem:update(dt)
    
    for _, display in pairs(self.displays) do
        if display.update then display:update(dt, self.world) end
    end
end

function HUDRenderSystem:renderHUD(game)
    
    local game = self.game
    local cam = self.game.camera
    local wW = self.game.wW
    local wH = self.game.wH

    table.sort(self.displays, 
        function (a, b) return a.layer < b.layer
    end)
    

    for _, display in pairs(self.displays) do
        display:render(game, cam)        
    end
end

return HUDRenderSystem