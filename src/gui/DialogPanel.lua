local Panel = require "src.gui.Panel"

local DialogPanel = setmetatable({}, { __index = Panel})
DialogPanel.__index = DialogPanel

local NAME          = "DIALOG"
local POSX          = 50
local POSY          = 20
local WIDTH         = 800
local HEIGHT        = 180
local PADDING_TOP   = 10
local PADDING_LEFT  = 10
local TEXT_COLOR    = {1, 1, 1, 1}
local ANCHOR        = "top" -- or "bottom"


function DialogPanel:new(def)
    def = def or {}
    
        def.x                       = def.x                 or POSX
        def.y                       = def.y                 or POSY
        def.w                       = def.w                 or WIDTH
        def.h                       = def.h                 or HEIGHT
        def.paddingTop              = def.paddingTop        or PADDING_TOP
        def.paddingLeft             = def.paddingLeft       or PADDING_LEFT
        def.textColor               = def.textColor         or TEXT_COLOR
        def.anchor                  = def.anchor            or ANCHOR
        
    return Panel.new(self, def)
end

function DialogPanel:show(text, oX, oY)
    self.text = text
    -- self.x = oX
    -- self.y = oY
    self.visible = true
end

function DialogPanel:next()
    -- show next chuckn of text till reached end of text 
    --  so now we want to exit the dialog
    -- if text
    --  ...
    -- else
    KnifeEvent.dispatch("closeDialog")
end

function DialogPanel:render(game)
    if self.visible then
        


        Panel.render(self, game)
        
        love.graphics.setColor(self.textColor)
        if type(self.text) ~= "string" then 
            self.text = tostring(self.text)
        end
        love.graphics.printf(
            self.text, 
            self.x + self.paddingLeft, 
            self.y + self.paddingTop, 
            self.x + self.w - self.paddingLeft * 2, 
            "left")

        love.graphics.circle("fill",self.x,self.y,2)
    end
end

return DialogPanel