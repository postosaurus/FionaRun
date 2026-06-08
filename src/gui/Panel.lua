local Panel = {}
Panel.__index = Panel

-- – Default values for a plain Panel
local NAME                = Panel
local DRAW_LAYER          = 10
local BG_COLOR            = {0.2, 0.2, 0.2, .7}
local LINE_COLOR          = {.3, .3, .3, .8}
local LINE_WIDTH          = 3
local ROUNDED_BORDERS     = 10
local TEXT_COLOR          = {1, 1, 1, .9}
local ALPHA               = .7
local PANEL_MIN_WIDTH     = 100
local PANEL_MIN_HEIGHT    = 32

function Panel:new(c)
    c = c or {}
    local panel = {}
    
    -- copy everything from c onto the instance first
    for k, v in pairs(c) do
        panel[k] = v
    end
    
    -- then apply defaults for Panel's own fields if missing
    panel.name            = panel.name            or NAME
    panel.layer           = panel.layer           or DRAW_LAYER
    panel.x               = panel.x               or 8
    panel.y               = panel.y               or 16
    panel.w               = panel.w               or PANEL_MIN_WIDTH
    panel.h               = panel.h               or PANEL_MIN_HEIGHT
    panel.roundedBorders  = panel.roundedBorders  or ROUNDED_BORDERS
    panel.backgroundColor = panel.backgroundColor or BG_COLOR
    panel.alpha           = panel.alpha           or ALPHA
    panel.lineColor       = panel.lineColor       or LINE_COLOR
    panel.lineWidth       = panel.lineWidth       or LINE_WIDTH
    panel.visible         = panel.visible         or false
    panel.centered        = panel.centered        or false
    -- panel.offset          = panel.offset          or OFFSET
    

    return setmetatable(panel, { __index = self })
end

function Panel:update(dt) end

function Panel:render(game)
  if self.visible then
    
    if self.centered then self:center(game) end
    self:setAlpha(self.alpha)

    local posX = self.x --+ cam.x
    local posY = self.y --+ cam.y
    
    love.graphics.setColor(self.backgroundColor)
    love.graphics.rectangle('fill', posX, posY, self.w, self.h, self.roundedBorders)

    love.graphics.setColor(self.lineColor)
    love.graphics.setLineWidth(self.lineWidth)
    love.graphics.rectangle('line', posX, posY, self.w, self.h, self.roundedBorders)
    
    love.graphics.setLineWidth(1)
    love.graphics.setColor(1, 1, 1, 1)
  end
end

function Panel:setAlpha(a)  
  self.backgroundColor[4] = a
  self.lineColor[4]       = a +.1
end

function Panel:center(game)
  self.x = game.wW     / 2 - self.w / 2
  self.y = game.wH   / 2 - self.h / 2
end

function Panel:show()
  self.visible = true
end

function Panel:hide()
  self.visible = false
end

function Panel:isVisible()
  return self.visible
end

return Panel