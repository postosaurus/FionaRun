-- main.lua
require "src.core.Util"
Log = require "src.core.Log"
print("#######################################################")
print("#######            FIONA RUN                    #######")
print("#######################################################\n\n")

print("Welcome to the log, this is a experience for it self.\n Believe me!")
print("Here a quick overview of the sysmbols and what they mean\n")

log(1, ">", "enter a function followed by parameters to be checked in log")
log(1, "|", "a general message what is going on")
log(1, "-", "insert something in to a table")
log(1, ":", "going to interate over a table, followed by table name ")
log(1, "+", "creating an instance of an object")
log(1, "!", "a warning")
log(1, "<", "event dispatch")
log(1, "o", "event received")
log(1, "°", "for outputs and checks ..")
print("Let's get into it\n\n")

log(0, "!","Starting main.lua")
-- loading libraries

log(1, "|", "Loading libraries")
KnifeEvent          = require "lib/knife.event"
Class               = require "lib/class"
Timer               = require "lib/knife/timer"
push                = require "lib/push"

log(1, "|", "Loading core ")
local Game          = require 'src.core.Game'
local StateMachine  = require 'src.core.StateMachine'

log(1, "|", "Loading states ")
local BootState     = require "src.states.BootState"
local MenuState     = require "src.states.MenuState"
local GameState     = require "src.states.GameState"



local game = nil
math.randomseed(os.time())

function love.load()

    log(1, ">", "love.load()")

    log(2, "|", "setting Default filter for graphics and title")
    love.graphics.setDefaultFilter('nearest', 'linear')
    love.window.setTitle('Fiona run')

    log(2, "+", "creating Game instance with entry point on 'boot'")
    game = Game:new({
        vW = 300, vH = 200,
        wW = 900, wH = 700,
        entryPoint = "boot"
    })
    game:load()

    log(2, "|", "setting up window")
    push:setupScreen(game.vW, game.vH, game.wW, game.wH, {
        fullscreen = false,
        vsync      = true,
        resizable  = true,
    })

    log(2, "+", "setting up StateMachine and states")
    game.stateMachine = StateMachine:new({
        explore         = GameState:new(),
        boot            = BootState:new(),
        menu            = MenuState:new(),
    }, game)                          

    log(2, "|", "ChangeState to entry point")
    game.stateMachine:change(game.entryPoint)  -- <–– entry point to the game flow
    log(0, ">", "We have a running game")
    log(0, "", "")


    -- Focus Log on one system––––––––––––––
    Log.focus("MapManager")    
    Log.levels.default = Log.VERBOSE
    Log.focus("InputManger")

    love.keyboard.keysPressed = {}
    love.keyboard.keysReleased = {}
    
    love.mouse.keysPressed    = {}
    love.mouse.keysReleased   = {}
end

function love.resize(w, h)
    push:resize(w, h)
end

function love.keypressed(key)
    love.keyboard.keysPressed[key] = true
end

function love.keyreleased(key)
    love.keyboard.keysReleased[key] = true
end

function love.mousepressed(x, y, button)
    love.mouse.keysPressed[button] = true
end

function love.mousereleased(x, y, button)
    love.mouse.keysReleased[button] = true
end

function love.keyboard.wasPressed(key)
    return love.keyboard.keysPressed[key]
end

function love.keyboard.wasReleased(key)
    return love.keyboard.keysReleased[key]
end

function love.mouse.wasPressed(key)
    return love.mouse.keysPressed[key]
end

function love.mouse.wasReleased(key)
    return love.mouse.keysReleased[key]
end

function love.update(dt)
    if love.keyboard.wasPressed('escape') then
        love.event.quit()
    elseif love.keyboard.wasPressed('r') then
        love.event.quit('restart')
    elseif love.keyboard.wasPressed('q') then
        -- nothing here
    end

    Timer.update(dt)
    game:update(dt)

    love.keyboard.keysPressed = {}
    love.keyboard.keysReleased = {}    
    love.mouse.keysPressed    = {}
    love.mouse.keysReleased   = {}
end

function love.draw()
    push:start()
    game:render()
    push:finish()
    
    game:renderHUD()
end