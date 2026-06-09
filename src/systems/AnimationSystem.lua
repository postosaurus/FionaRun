-- AnimationSystem: advances animation timers and writes sprite.frame.
--
-- Animations live on a dedicated Animations component, separate from Sprite:
--
--   Animations = {
--       idle    = { frames = {1,2,3},    speed = 0.4 },
--       walk    = { frames = {4,5,6,7},  speed = 0.1 },
--       jump    = { frames = {8,9},      speed = 0.1 },
--       falling = { frames = {10},       speed = 1.0 },
--       landing = { frames = {11},       speed = 1.0, loop = false },
--   }
--
-- Usage from any system:
--   local sprite = entity:get("Sprite")
--   local anims  = entity:get("Animations")
--   AnimationSystem.play(sprite, anims, "walk")
local System = require "src.core.System"

local AnimationSystem = setmetatable({}, { __index = System})
AnimationSystem.__index         = AnimationSystem
AnimationSystem.name            = "AnimationSystem"
AnimationSystem.priority        = 900 
AnimationSystem.pausable        = true

function AnimationSystem:new(def)
    def = def or {}
        def.eventListeners = {}
    return System.new(self, def)
end

function  AnimationSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "AnimationSystem enters the world", self.priority, "@AnimationSystem")
    self.world = world
    self.game = world.game
end

function AnimationSystem:exit()
    
end

-- Switch to animName. Safe to call every frame — won't restart if already playing.
-- Returns true if the animation exists, false if not found (so caller can react).
function AnimationSystem.play(sprite, anims, animName)
    if not anims or not anims[animName] then return false end
    if anims.currentAnim == animName then return true end
    anims.currentAnim = animName
    anims.animIndex   = 1
    anims.animTimer   = 0
    sprite.frame      = anims[animName].frames[1]
    return true
end

-- Stop animating; hold on `frame` (or keep current frame if nil).
function AnimationSystem.stop(sprite, frame)
    sprite.currentAnim = nil
    if frame then sprite.frame = frame end
end

function AnimationSystem:update(dt)
    local entities = self.world.entMan.entities
    for _, entity in pairs(entities) do
        local sprite = entity:get("Sprite")
        local anims  = entity:get("Animation")
        if not (sprite and anims) then goto continue end

        -- ── decide which animation to play ──────────────────
        local vel = entity:get("Velocity")
        if vel then
            if not vel.isGrounded then
                if vel.y < 0 then
                    AnimationSystem.play(sprite, anims, "jump")
                else
                    AnimationSystem.play(sprite, anims, "falling")
                end
            elseif math.abs(vel.x) > 0 then                
                -- if vel.isPushing then 
                --     AnimationSystem:play(sprite, anims, "walk")
                -- else
                    AnimationSystem.play(sprite, anims, "run")
                -- end
            else
                AnimationSystem.play(sprite, anims, "idle")                
            end
        end
        -- ────────────────────────────────────────────────────

        local animName = anims.currentAnim
        if not animName then goto continue end

        local anim = anims[animName]
        if not anim or not anim.frames or #anim.frames == 0 then goto continue end

        anims.animTimer = anims.animTimer + dt
        local speed = anim.speed or 0.1
        if anims.animTimer >= speed then
            anims.animTimer = anims.animTimer - speed
            anims.animIndex = anims.animIndex + 1

            local loop = anim.loop ~= false
            if anims.animIndex > #anim.frames then
                if loop then
                    anims.animIndex = 1
                else
                    anims.animIndex   = #anim.frames
                    anims.currentAnim = nil
                end
            end
            sprite.frame = anim.frames[anims.animIndex]
        end

        ::continue::
    end
end

return AnimationSystem