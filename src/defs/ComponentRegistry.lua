local Position              = require "src.components.PositionComponent"
local Size                  = require "src.components.SizeComponent"
local Sprite                = require "src.components.SpriteComponent"
local Velocity              = require "src.components.VelocityComponent"
local Collider              = require "src.components.ColliderComponent"
local Controller            = require "src.components.ControllerComponent"
local Action                = require "src.components.ActionComponent"
local Trigger               = require "src.components.TriggerComponent"
local Physics               = require "src.components.PhysicsComponent"
local Camera                = require "src.components.CameraComponent"
local Animation             = require "src.components.AnimationComponent"
local Physics               = require "src.components.PhysicsComponent"
local InterActionZone       = require "src.components.InteractionZoneComponent"

local ComponentRegistry = {}
ComponentRegistry.__index = ComponentRegistry

ComponentRegistry.components = {
    Position    = Position,
    Size        = Size,
    Sprite      = Sprite,
    Velocity    = Velocity,
    Collider    = Collider,
    Controller  = Controller,
    Action      = Action,
    Trigger     = Trigger,
    Physics     = Physics,
    Camera      = Camera,
    Animation   = Animation,
    Zone        = InterActionZone,
}

ComponentRegistry.names = {
    Position    = Position.name,
    Size        = Size.name,
    Sprite      = Sprite.name,
    Velocity    = Velocity.name,
    Collider    = Collider.name,
    Controller  = Controller.name,
    Action      = Action.name,
    Trigger     = Trigger.name,
    Zone        = InterActionZone.name,
    Camera      = Camera.name,
    Animation   = Animation,
    Physics     = Physics.name,  
}

return ComponentRegistry