local System        = require "src.core.System"
local CRegistry      = require "src.defs.ComponentRegistry"

local RenderSystem = setmetatable({}, { __index = System})
RenderSystem.__index        = RenderSystem
RenderSystem.name           = "RenderSystem"
RenderSystem.priority       = 1200
RenderSystem.pausable        = true

local level = 3

function RenderSystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function RenderSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "RenderSystem enters the world", self.priority, "@RenderSystem")
    self.world = world
    self.game = world.game
end

function RenderSystem:render()

    local cam = self.world.camera
    love.graphics.push()
    love.graphics.translate( -cam.x, -cam.y)

    local entMan = self.world:getManager("EntityManager")
    if not entMan then return end

    -- build a sortable array (pairs() gives a hash, table.sort needs integer keys)
    local sortedList = {}
    for _, entity in pairs(entMan:get()) do
        table.insert(sortedList, entity)
    end

    -- sort by sprite layer; entities without Sprite go to the back
    table.sort(sortedList, function(a, b)
        local as = a:get("Sprite")
        local bs = b:get("Sprite")
        local al = as and as.layer or 0
        local bl = bs and bs.layer or 0
        return al < bl
    end)


    for id, entity in pairs(sortedList) do
        local pos    = entity:get("Position")
        local size   = entity:get("Size")
        local sprite = entity:get("Sprite")
        local col    = entity:get("Collider")

        if sprite and pos and (size or col) then
            
            -- no sprite? go down
            if sprite.texture then 
            
                local vel = entity:get("Velocity")
                local dir = 1            
                if vel then dir = vel.dir or 1 end  -- add fallback
                            
                local posX      = dir < 1 and pos.x + (size.w or col.w) or pos.x
                -- local offsetX   = col.offsetX or 0
                -- local offsetY   = col.offsetY or 0

                love.graphics.draw(
                    self.game.textures[sprite.texture],
                    self.game.frames[sprite.texture][sprite.frame],
                    posX,
                    pos.y,
                    sprite.rotation,
                    sprite.scaleX * dir or 1,
                    sprite.scaleY
                    -- offsetX
                    -- offsetY
                )
            elseif sprite.color then
                if not size or not col then
                    error("RenderSystem needs at least Size or Collider Component   to draw Entity ith the id: '".. entity.id.."'")
                end
            -- -- – having no spirte.texture? come here, get a shape
            -- else
            --     if debug then
                    love.graphics.setColor(sprite.color)
                    love.graphics.rectangle(
                        "fill",
                        pos.x,
                        pos.y,
                        (size.w or col.w) or 16,
                        (size.h or col.h) or 16
                    )
                    love.graphics.setColor(1, 1, 1, 1)
                -- end
            end

            goto continue
        end
   
        -- basically debug render from here
        ::continue::
    end
    love.graphics.pop()
end

return RenderSystem