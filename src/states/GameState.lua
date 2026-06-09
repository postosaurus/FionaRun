-- GameState.lua
-- –– Loading Core
local BaseState             = require "src.core.BaseState"
local World                 = require "src.core.World"
local System                = require "src.core.System"

-- –– Loading Systems
local RenderSystem          = require "src.systems.RenderSystem"
local MovementSystem        = require "src.systems.MovementSystem"
local MapRenderSystem       = require "src.systems.MapRenderSystem"
local HUDRenderSystem       = require "src.systems.HUDRenderSystem"
local InputSystem           = require "src.systems.InputSystem"
local ActionSystem          = require "src.systems.ActionSystem"
local GravitySystem         = require "src.systems.GravitySystem"
local CollisionSystem       = require "src.systems.CollisionSystem"
local PhysicsSystem         = require "src.systems.PhysicsSystem"
local CameraSystem          = require "src.systems.CameraSystem"
local AnimationSystem       = require "src.systems.AnimationSystem"
local DebugRenderSystem     = require "src.systems.DebugRenderSystem"
local DebugHUDRenderSystem  = require "src.systems.DebugHUDRenderSystem"


-- –– Loading Managers
local MapManager            = require "src.managers.MapManager"
local HUDManager            = require "src.managers.HUDManager"
local EntityManager         = require "src.managers.EntityManager"
local DebugManager          = require "src.managers.DebugManager"

-- GameState code
local GameState             = setmetatable({}, { __index = BaseState})
GameState.__index           = GameState
GameState.name              = "GameState"

function GameState:new(def)    
    log(self.log_layer, ">", self.name .. ":new()")
    def = def or {} 
        def.world = nil
    return BaseState.new(self, def)
end

-- Entry point of the whole gamethingy
function GameState:enter(enterData, log_layer)
    
    self.log_layer = log_layer
    log(0, "", "")
    log(self.log_layer, ">", "Enter GameState")
    log(self.log_layer+ 1, "!", "World reference exists on GameState:", self.game ~= nil)
    
    log(self.log_layer+1 , "+", "Creating new world")
    self.world = World:new() 

    -- –– System process or render data
    log(self.log_layer + 2, ":", "adding Systems to the world")
    self.world:addSystem(InputSystem:new())
    self.world:addSystem(GravitySystem:new())
    self.world:addSystem(PhysicsSystem:new())
    self.world:addSystem(MovementSystem:new())
    self.world:addSystem(CameraSystem:new())
    self.world:addSystem(CollisionSystem:new())
    self.world:addSystem(ActionSystem:new())
    
    -- Render
    log(self.log_layer + 2, ":", "adding RenderSystems to the world")
    self.world:addSystem(AnimationSystem:new())
    self.world:addSystem(MapRenderSystem:new())
    self.world:addSystem(RenderSystem:new())
    self.world:addSystem(DebugRenderSystem:new())
    self.world:addSystem(HUDRenderSystem:new())
    self.world:addSystem(DebugHUDRenderSystem:new())
    
    
    
    -- –– Managers hold and operate with data like maps, cutscenes aso
    log(self.log_layer + 2, ":", "adding Managers to the world")
    self.world:addManager(MapManager.name, MapManager:new())
    self.world:addManager(EntityManager.name, EntityManager:new())
    self.world:addManager(HUDManager.name, HUDManager:new())
    self.world:addManager(DebugManager.name, DebugManager:new())
    
    log(self.log_layer, "!", "World is ready to enter")
    self.world:enter(self.game, self.log_layer+2)
end

function GameState:exit()
    KnifeEvent.handlers = {} -- reset handlers when changing state
end

function GameState:update(dt)
   self.world:update(dt) 

end

function GameState:render(game)
    love.graphics.clear(0,0,0,0)
    self.world:render(game)      -- world-space systems (camera transform applies)    
end

function GameState:renderHUD(game)
    self.world:renderHUD(game)
end

return GameState