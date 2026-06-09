-- MenuState.lua
local BaseState         = require "src.core.BaseState"

local MenuState         = setmetatable({}, { __index = BaseState })
MenuState.__index       = MenuState
MenuState.name          = "MenuState"

function MenuState:new(def)
    log(self.log_layer, ">", self.name .. ":new()")
    def = def or {}
    return BaseState.new(self, def)
end

function MenuState:enter(d)
    log(0, "", "")
    log(self.log_layer, ">", "Enter MenuState", "@MenuState")
end

function MenuState:update(dt)
    if love.keyboard.wasPressed("space") or
       love.keyboard.wasPressed("return") then
        self.game.stateMachine:change("explore")
    end
end

function MenuState:render()
    love.graphics.clear(1, 1, 1, 1)
end

return MenuState