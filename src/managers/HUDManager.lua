local Panel             = require "src.gui.Panel"
local Interaction       = require "src.gui.InteractionPanel"
local Inventory         = require "src.gui.InventoryPanel"
local Dialog            = require "src.gui.DialogPanel"
local Menu              = require "src.gui.MenuPanel"
local Transition        = require "src.gui.TransitionPanel"
local Transparent       = require "src.gui.TransparentPanel"
local Manager           = require "src.core.Manager"

local HUDManager        = setmetatable({}, { __index = Manager})
HUDManager.__index      = HUDManager
HUDManager.name         = "HUDManager"
HUDManager.priority     = 1000

local MENU = {
    w       = 350,
    h       = 350,
    alpha   = 1
}

function HUDManager:new(def, log_layer)
    def = def or {}
        def.log_layer       = log_layer         or nil
        def.world           = nil
        def.game            = nil
        def.isActive        = false
        def.displays        = {}
        def.handlers        = {}
    
    return Manager.new(self, def)
end

function HUDManager:enter(world, log_layer)
    self.log_layer = log_layer
    
    log(self.log_layer, ">", "HUDManager enters the world. Priority:", self.priority, "@HUDManager")
    self.world = world
    self.game = world.game 

    local footerDef = {
        x = 8, y = 480, w = 800, h = 100, centered = false
    }

    self.displays = {
        menu        = Menu:new(),   
        interact    = Interaction:new(),
        inventory   = Inventory:new(),
        dialog      = Dialog:new(),
        transition  = Transition:new(),
        transparent = Transparent:new(),
        footer      = Panel:new(footerDef),
        -- label       = Interaction:new()
    }
    local trans = self:get("transparent")

    self:setListeners()
    ------------------------------------------------------------------    
end

function HUDManager:exit()
    log(1, "x", "HUDManager:exit", "@HUDManager")
    KnifeEvent.off("openMenu", self.handlers.openMenu)
    KnifeEvent.off("closeMenu", self.handlers.closeMenu)
    KnifeEvent.off("openInventory", self.handlers.openInventory)
    KnifeEvent.off("closeInventory", self.handlers.closeInventory)
    KnifeEvent.off("showDialog", self.handlers.showDialog)
    KnifeEvent.off("closeDialog", self.handlers.closeDialog)
    KnifeEvent.off("dialogAction", self.handlers.dialogAction)
    KnifeEvent.off("screenTransition", self.handlers.screenTransition)
    KnifeEvent.off("screenTransitDone", self.handlers.screenTransitDone)
    KnifeEvent.off("showInteraction", self.handlers.showInteraction)
    KnifeEvent.off("clearInteraction", self.handlers.clearInteraction)
    KnifeEvent.off("DEBUG", self.handlers.DEBUG)
end

function HUDManager:worldToScreen(wx, wy)

    local rx = self.game.wW / self.game.vW
    local ry = self.game.wH / self.game.vH
    return wx * rx, wy * ry
end

function HUDManager:get(name)
    return self.displays[name]
end

function HUDManager:on(name)
    self.displays[name].visible = true
end

function HUDManager:off(name)
    self.displays[name].visible = false
end

function HUDManager:set(name, v)
    self.displays[name].visible = v
end

function HUDManager:is(name)
    return self.displays[name].visible
end

function HUDManager:setListeners()
    
    -- – Setting up Event Listenter or Manager.log_layer
    log(1 + self.log_layer, ">", "setinng Listeners", "@HUDManager")


    self.handlers.openMenu = function()
        log(0, "o", "openMenu", "HUDManager", "@HUDManager")
        

        self:get("menu"):show()       
        self:get("transparent"):show()        
    end
    KnifeEvent.on("openMenu", self.handlers.openMenu)

    self.handlers.closeMenu = function()
        log(0, "o", "closeMenu", "HUDManager", "@HUDManager")

        self:get("menu"):hide()       
        self:get("transparent"):hide()        
    end
    KnifeEvent.on("closeMenu", self.handlers.closeMenu)


    self.handlers.openInventory = function()
        log(0, "o", "openInventar", "HUDManager", "@HUDManager")
        
        self:get("inventory"):show()     
        self:get("footer"):show()   
    end
    KnifeEvent.on("openInventory", self.handlers.openInventory)

    self.handlers.closeInventory = function()
        log(0, "o", "closeInventory", "HUDManager", "@HUDManager")
        
        self:get("inventory"):hide()        
        self:get("footer"):hide()
    end
    KnifeEvent.on("closeInventory", self.handlers.closeInventory)


    self.handlers.showDialog = function(data)
        log(2, "^", "showDialog", "HUDManager", "@HUDManager")
            
        local text = data.text
        local pos = data.pos    
        local sx, sy = self:worldToScreen(pos.x, pos.y)

        self:get("dialog"):show(data.text, sx, sy)

        self:get("dialog"):show(text, pos.x, pos.y)        
        KnifeEvent.dispatch("clearInteraction", {})
    end
    KnifeEvent.on("showDialog", self.handlers.showDialog)

    self.handlers.closeDialog = function()
        log(1, "^", "closeDialog", "HUDManager", "@HUDManager")
        
        self:get("dialog"):hide()    
        local player = self.world.entMan:getById("player")
        self.world:pushAction({ type="playerOn", data = player}) -- unfreeze playerController    
    end
    KnifeEvent.on("closeDialog", self.handlers.closeDialog)

    self.handlers.dialogAction = function(data)        
        log(1, ">", "dialogAction", "HUDManager", "@HUDManager")

        self.displays.dialog:next()
    end
    KnifeEvent.on("dialogAction", self.handlers.dialogAction)


    self.handlers.screenTransition = function(data)
        
        local sc        = self:get("transition")
        sc:show()
        
        sc.color        = data.color or {0, 0, 0}
        sc.alpha        = data.alpha or 0
        sc.targetAlpha  = data.targetAlpha or 1
        sc.timer        = data.timer or 2
            
        Timer.tween(sc.timer, { [sc] = { alpha = sc.targetAlpha } })
            :finish(function()
                sc.active = false
                KnifeEvent.dispatch("screenTransitDone")
            end)
        log(0, "o", "screenTransition", "HUDManager", "@HUDManager")
    end
    KnifeEvent.on("screenTransition", self.handlers.screenTransition)

    self.handlers.screenTransitDone = function (data)
        
        local sc        = self:get("transition")
        sc.visible      = false
        sc.active       = false
        log(0, "o", "screenTransitDone", "HUDManager", "@HUDManager")
    end
    KnifeEvent.on("screenTransitDone", self.handlers.screenTransitDone)


    self.handlers.showInteraction = function(entity)
        if entity:has("Action") and entity:has("Position") and 
        (entity:has("Size") or entity:has("Collider")) then                
            
            local text  = entity:get("Action").interactText
            local icon  = entity:get("Action").icon
            local pos   = entity:get("Position")
            local size  = entity:get("Collider") or entity:get("Size")
            local cam   = self.world.camera
            if not size or not pos then return end

            local offsetY = 5 -- so the interactionm gets drawn over the entity's head

            local wPos = { x = 0, y = 0}
            wPos.x, wPos.y = self:alignWithTarget(entity, pos, size, cam, offsetY)            
                
            local i = self:get("interact")
            if i then                
                i:show(wPos.x, wPos.y, text, icon)
            end
            
        end
        log(1, "^", "showInteraction Event HUDManager", "@HUDManager")
    end
    KnifeEvent.on("showInteraction", self.handlers.showInteraction)

    self.handlers.clearInteraction = function()              
        self:get("interact"):hide()        
        log(1, "^", "clearInteraction Event", "HUDManager", "@HUDManager")
    end
    KnifeEvent.on("clearInteraction", self.handlers.clearInteraction)
end

function Manager:alignWithTarget(entity, pos , size, cam, offsetY)
    offsetY = offsetY or 0
    local wPos = { x = 0, y = 0}

    return self:worldToScreen((pos.x - size.w/2) - cam.x or 0, 
                                        (pos.y - size.h - offsetY) - cam.y or 0)
    
end

return HUDManager