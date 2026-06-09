local System        = require "src.core.System"
local CRegistry      = require "src.defs.ComponentRegistry"

local DebugRenderSystem = setmetatable({}, { __index = System})
DebugRenderSystem.__index        = DebugRenderSystem
DebugRenderSystem.name           = "DebugRenderSystem"
DebugRenderSystem.priority       = 1300
DebugRenderSystem.pausable       = false

local level             = 3
local ACTION_COLOR      =   {0, 0, 1, .6} --BLUE
local TRIGGER_COLOR     =   {1, 0, 0, .6} --RED
local COLLIDER_COLOR    =   {1, 1, 1, 1}   -- yellow  


function DebugRenderSystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function DebugRenderSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "DebugRenderSystem enters the world ", self.priority, "@DebugRenderSystem")
    self.world = world
    self.debMan = world:getManager("DebugManager")
end

function DebugRenderSystem:render()
    if not self.debMan:isOn() then return end
    
    local entMan    =   self.world:getManager("EntityManager")
    if not entMan then return end
    
    local cam = self.world.camera
    love.graphics.push()
    love.graphics.translate(-cam.x, -cam.y)
    
    for id, entity in pairs(entMan.entities) do

        local pos       = entity:get("Position")
        local col       = entity:get("Collider")
        local size      = entity:get("Size")
        local action    = entity:get("Action")
        local trigger    = entity:get("Trigger")
        local sprite    = entity:get("Sprite")
        local vel       = entity:get("Velocity")
        if not pos then goto continue end
        
        -- drawing position
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.circle("fill", pos.x, pos.y, 1)
        
        if action then 
            love.graphics.setColor(ACTION_COLOR)
        elseif trigger then
            love.graphics.setColor(TRIGGER_COLOR)
        elseif col then
            love.graphics.setColor(COLLIDER_COLOR)
        else
            goto continue
        end

        if col then     --drawing collider
            if not vel then vel = {dir = 1} end
            
            local posX      = vel.dir < 1 and pos.x + (col.w or size.w/2) or pos.x
            love.graphics.rectangle("line", 
                pos.x + col.offsetX, 
                pos.y + col.offsetY, col.w, col.h)
        end

        -- -- white box = hitbox (pos + offset)
        --   love.graphics.setColor(1, 1, 1, .5)
        --   love.graphics.rectangle("line", pos.x + col.offsetX, pos.y + col.offsetY, col.w, col.h)
        ::continue::
    end
    
    love.graphics.pop()
end


function DebugRenderSystem:renderHUD(game)
    
end

return DebugRenderSystem