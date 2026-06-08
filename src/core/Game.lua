-- Game
--  Setting in love.load()
--      game = Game:new({
--             vW = 300, vH = 200,
--             wW = 900, wH = 700,
--           })
-- then pass game:update(dt) to love.update()
-- and game:render() to love.render
-- there is also a renderHUD() fucntion, but then it needs to be defined in
-- the states we want to use
-- 
-- Game.load() loads all the game assets fonts/pgraphcsi, makes Quads etc,
-- The Game will always be passed down with StateMachine so, it will reach 
-- all the States and/or Systems on the way trhoiugh a update cycle
-- 

local Game = {}
Game.__index = Game

function Game:new(def)
    def = def or {}
        -- window settings
        def.wW              = def.wW        or 900      -- window width
        def.wH              = def.wH        or 700      -- widnow heigth
        def.vW              = def.vW        or 300      -- virtual width
        def.vH              = def.vH        or 200      -- vitual height
        --states and statemachine
        def.states          = {}                        -- – Will be ste main.lua load()
        def.stateMachine    = nil                       -- placeholder, will be set in main.lua
        --assets
        def.textures        = {}                        -- for loading assest acros the game
        def.frames          = {}                        -- Table of Quads for rendering tilesheets
        def.fonts           = {}                        -- table with fonts
        -- for booting up the MapManager
        def.startMap        = "testRoom"                -- mapManager uses this for finding the initial map to Load
        def.entryPoint      =   "boot"                  -- entry point of the StateMachine
        def.maps            = {}
    
    return setmetatable(def, self)
end

function Game:load()
    self.textures = {
        fiona               = love.graphics.newImage("graphics/fiona.png"),
        tilesheet           = love.graphics.newImage("graphics/tilesheet.png")
    }
    self.frames = {
        fiona               = GenerateQuads(self.textures['fiona'], 16, 22),
        tilesheet           = GenerateQuads(self.textures['tilesheet'], 16, 16)
    }
    self.fonts = {
        small               = love.graphics.newFont("fonts/font.ttf", 10),
        medium              = love.graphics.newFont("fonts/font.ttf", 14)
    }
    self.maps = {        
        testRoom            = require "maps.testRoom",
        testRoom2           = require "maps.testRoom2",        
    }
end

function Game:update(dt)    
    self.stateMachine:update(dt, self)
end

function Game:render()
    self.stateMachine:render(self)
end

function Game:renderHUD()
    self.stateMachine:renderHUD(self)
end

return Game