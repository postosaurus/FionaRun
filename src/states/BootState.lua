-- BootState.lua
-- The very first State and impression of the game

local BaseState     = require "src.core.BaseState"

local BootState     = setmetatable({}, { __index = BaseState })
BootState.__index   = BootState
BootState.name      = "BootState"

function BootState:enter()
    log(self.log_layer, ">", "Enter BootState (Game Loaded sucessfully)", "@BootState")
end

function BootState:new()
    log(self.log_layer, ">", self.name .. ":new()")
    return BaseState.new(self, {})
end

function BootState:update(dt)
    if love.keyboard.wasPressed("space") or
    love.keyboard.wasPressed("return") then
            
        self.game.stateMachine:change('menu')     
    end
end

function BootState:render()
    love.graphics.clear(1, 0, 1, 1)

    love.graphics.setColor(0,0,0,.8)
    love.graphics.printf("Game On", 0, self.game.vH/2, self.game.vW, 'center')
end

-- update, exit, handleInput are inherited from BaseState automatically

return BootState