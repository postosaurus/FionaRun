local System = require "src.core.System"

local ActionSystem = setmetatable({}, { __index = System})
ActionSystem.__index  = ActionSystem
ActionSystem.name     = "ActionSystem"
ActionSystem.priority = 500
ActionSystem.pausable = true

local ACTIONCATALOGUE = {
    changeMap               = ActionSystem.changeMap
}

local level = 0

function ActionSystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function ActionSystem:enter(world, log_layer)
    self.log_layer = log_layer
    log(self.log_layer, ">", "ActionSystem enters the world", self.priority, "@ActionSystem")
    self.world = world
    self.game  = world.game    
end

function ActionSystem:update(dt)
    if not self.world.actionList then return end
    local queue = self.world.actionList
    self.world.actionList = {}
    for _, action in ipairs(queue) do
        self:execute(action)
    end
end

function ActionSystem:execute(action)    
    log(2, ">", "actSys:execute()", "Type:" ..action.type, "Data:" .. tostring(action.data), "@ActionSystem")
    action = action or {}
    if     action.type == "changeMap" then self:changeMap(action.data)
    elseif action.type == "talk"      then self:talk(action.data)
    elseif action.type == "playerOn"  then self:playerOn(action.data)
    elseif action.type == "playerOff" then self:playerOff(action.data)
    elseif action.type == "fadeOut"   then self:fadeOut(action.data)
    elseif action.type == "fadeIn"    then self:fadeIn(action.data)
    elseif action.type == "switch"    then
        --find  target

        -- action.data is like this:
        --  { type=switch data= targetId .... }
        local targetId  =    action.data.data
        local target    =    self.world:getManager("EntityManager"):getById(targetId)
        local targetTrigger    =    target:get("Trigger")
        -- a lot of checks if everything is right
        -- 
        -- 
        --execute action
        log(3, "!", tprint(action.data), "@ActionSystem")
        log(3, "!", tostring(targetTrigger), target, targetId)
        ACTIONCATALOGUE[targetTrigger.type](action.data)
                
    end
end


function ActionSystem:changeMap(trigger)
    local map = trigger.data
    local x   = trigger.newPosX
    local y   = trigger.newPosY
    log(2 + level, ">", "changeMap()", map, x, y, "ActionSystem", "@ActionSystem")
    self.world:changeMap(map, x, y)
end

function ActionSystem:talk(data)
    local player = self.world.entMan:getByComponent("Controller")[1]
    log(2, ">", "ActionSystem:fadeOut(".. tostring(player.id) ..")", "@ActionSystem")

    local pos = player:get("Position")
    self.world:pushAction({ type = "playerOff", data = player })
    
    log(2, "^", "showDialog Event", "@ActionSystem")
    KnifeEvent.dispatch("showDialog", { text = data.data, pos = pos })
end

function ActionSystem:playerOn(player)
    local controller = player:get("Controller")
    if not controller then log(1, "!", "playerOn - no controller", "@ActionSystem") return end
    controller.active = true
    log(2, ">", "ActionSystem:playerOn(".. tostring(player.id) ..")", "@ActionSystem")
end

function ActionSystem:playerOff(player)
    local controller = player:get("Controller")
    if not controller then log(1, "!", "playerOff - no controller", "@ActionSystem") return end
    controller.active = false
    log(2, ">", "ActionSystem:playerOff(".. tostring(player.id) ..")", "@ActionSystem")
end

function ActionSystem:fadeOut(data)
    log(2, ">", "ActionSystem:fadeOut(".. tostring(data) ..")", "@ActionSystem")
    KnifeEvent.dispatch("screenTransition", {
        alpha = 0, targetAlpha = 1, timer = data and data.timer or 2
    })
end

function ActionSystem:fadeIn(data)
    log(2, ">", "ActionSystem:fadeIn(".. tostring(data) ..")", "@ActionSystem")
    KnifeEvent.dispatch("screenTransition", {
        alpha = 1, targetAlpha = 0, timer = data and data.timer or 2
    })
end

function ActionSystem:switch(data)
    log(2, "", "ActionSystem:switch("..tostring(data)..")", "@ActionSystem")
    KnifeEvent.dispatch("onSwitchTriggerEvent", data.id) -- needs to contain the id of the object the signal should be send to
    log(1, "^", "onSwitchTriggerEvent dispatched", "@ActionSystem")
end

return ActionSystem