local Panel = require "src.gui.Panel"

local BubblePanel = setmetatable({}, { __index = Panel })
BubblePanel.__index = BubblePanel

local TEXT_COLOR  = { 1, 1, 0, 1 }
local PADDING_TOP       = 7
local PADDING_LEFT      = 7

function BubblePanel:new(def)
    def = def or {}
    def.ownerId     = def.ownerId   or nil
    def.text        = def.text      or "–"
    def.textColor   = TEXT_COLOR
    def.paddingTop  = PADDING_TOP
    def.paddingLeft = PADDING_LEFT
    def.alpha       = def.alpha         or.1
    return Panel.new(self, def)
end

-- Called once by DebugManager:turnOn to attach the entity reference.
-- Position is set every frame in DebugManager:update.
function BubblePanel:show(entity, x, y)
    self.owner   = entity
    self.x       = x or self.x
    self.y       = y or self.y
    self.visible = true
end

-- DebugManager drives the position; nothing to do here.
function BubblePanel:update(dt, world) end

function BubblePanel:render(game)
    if not self.visible then return end

    local font = game.fonts["small"]
    local tw   = font:getWidth(self.text)
    local th   = font:getHeight()

    -- count newlines for multi-line height
    local lines = 1
    for _ in self.text:gmatch("\n") do lines = lines + 1 end
    th = th * lines

    self.w = tw + self.paddingLeft * 2
    self.h = th + self.paddingTop  * 2

    -- draw the panel background
    Panel.render(self, game)

    love.graphics.setFont(font)
    love.graphics.setColor(self.textColor)
    love.graphics.print(self.text,
        self.x + self.paddingLeft,
        self.y + self.paddingTop)
    love.graphics.setColor(1, 1, 1, 1)
end

return BubblePanel