local System     =   require "src.core.System"
local Panel      =   require "src.gui.Panel"

local DebugHUDRenderSystem = setmetatable({}, { __index = System })
DebugHUDRenderSystem.__index    = DebugHUDRenderSystem
DebugHUDRenderSystem.name       = "DebugHUDRenderSystem"
DebugHUDRenderSystem.priority   = 1500
DebugHUDRenderSystem.HUD        = true    -- routed through World:renderHUD
DebugHUDRenderSystem.pausable   = false

local INFOBOX       = {    
    visible = true, alpha = .9,
    x = 900-200-10, y =50,
    w= 200, h = 150, text = "Debug Mode on"
}

function DebugHUDRenderSystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function DebugHUDRenderSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "DebugHUDRenderSystem enters the world", self.priority, "@DebugHUDRenderSystem")
    self.world              =    world
    self.game               =    world.game

    self.debMan             =    world:getManager("DebugManager")
    self.displays           =    {
        infoBox             = Panel:new(INFOBOX)
    }
end

function DebugHUDRenderSystem:exit()
    
end

function DebugHUDRenderSystem:update(dt)
    self.debMan:update(dt)
end

function DebugHUDRenderSystem:renderHUD(game)
    self.debMan:renderHUD(game)

    if self.debMan:isOn() then
        for _, display in pairs(self.displays) do

            display:render(self.game)
        end

        local x = self.displays.infoBox.x
        local y = self.displays.infoBox.y
        local focus = self.debMan:getCurrentFocusName()
        local level = self.debMan:getCurrentLevelName()
        love.graphics.setFont(self.game.fonts["small"])
        love.graphics.setColor(1, 1, 1, 0.8)
        love.graphics.print(
            "LOG  focus: \n" .. focus
            .."\n  level: " .. level
            .."\n[F] next  [G] prev"
            .."\n[+/-] level"
            .."\n[0] reset",
            x, y
        )
        love.graphics.setColor(1, 1, 1, 1)
    end
end

return DebugHUDRenderSystem