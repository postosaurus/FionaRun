local Panel = require "src.gui.Panel"

local InteractionPanel = setmetatable({}, { __index = Panel})
InteractionPanel.__index = InteractionPanel

local NAME          = "Interaction"
local ICON          = "(..)"
local TEXT_COLOR    = {.3, .3, .3, 1}
local PADDING_TOP   = 5
local PADDING_LEFT  = 5
local OFFSETY       = 5
local OFFSETX       = 0

function InteractionPanel:new(def)
    def = def or {}
        def.name            = def.name              or NAME
        def.icon            = def.icon              or ICON
        def.textColor       = def.textColor         or TEXT_COLOR
        def.interactText    = def.interactText      or ""
        def.paddingTop      = def.paddingTop        or PADDING_TOP        
        def.paddingLeft     = def.paddingLeft       or PADDING_LEFT
        def.offsetY         = def.offsetY           or OFFSETY
        def.target = nil

    return Panel.new(self, def)
end

function  InteractionPanel:show(x, y, text, icon)
    
    self.visible = true            
    self.x = x
    self.y = y
    self.interactText = text
    self.icon = icon
end

function InteractionPanel:follow(target)
    self.visible = true
    self.target = target
end

function InteractionPanel:update(dt, world)
    if not self.visible or not self.target then return end
    
    local pos = self.target:get("Position")
    local size = self.target:get("Size")
    local cam = world.camera
    if not pos or not size or not cam then return end
    self.icon           = math.floor(pos.x)
    self.interactText   = math.floor(pos.y)
    
    local posX = (pos.x -size.w/2)  - cam.x 
    local posY = (pos.y -size.h)    - cam.y


    self.x, self.y = world:getManager("HUDManager"):worldToScreen(posX, posY)

    
end

-- – holds logic about where the interaction is drawn
function InteractionPanel:render(game)
    if self.visible then        
        
        -- ––– setting width and height for the panel according to the text        
        local str = self.icon .. " " ..self.interactText
        self.w = love.graphics.newText(game.fonts['small'], str):getWidth() + self.paddingLeft *2
        self.h = love.graphics.newText(game.fonts['small'], str):getHeight() + self.paddingTop *2        
        
        Panel.render(self, game)

        -- ––– then draw then interaction text
        love.graphics.setFont(game.fonts['small'])
        love.graphics.print(
            str,
            self.x + self.paddingLeft, 
            self.y + self.paddingTop
        )
     
    end
end

return InteractionPanel