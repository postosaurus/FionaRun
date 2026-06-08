-- Textbox  — wraps a Panel and renders paginated dialogue.
--
-- Typical usage:
--
--   -- create once, reuse for every conversation
--   local tb = Textbox("", panelConfig)
--   ui:add("textbox", tb)
--
--   -- open with text + optional done-callback
--   tb:open("Hello!", function() talk:finish() end)
--
--   -- player presses Enter / Space / E  →  advance() is called automatically
--   -- last page dismissed               →  callback fires, then 'TextboxCloseEvent'
--
-- Config keys (all optional):
--   x, y, width, height, roundedBorders,
--   backgroundColor, lineColor, lineWidth,
--   textColor, font, offsetX, offsetY, lineSpacing

Textbox = Class{}

function Textbox:init(text, config, callback)
    config = config or {}

    self.panel    = Panel(config)
    self.callback = callback or function() end

    self.textColor   = config.textColor   or {0, 0, 0, 1}
    self.offsetX     = config.offsetX     or 6   -- horizontal padding
    self.offsetY     = config.offsetY     or 6   -- vertical   padding
    self.lineSpacing = config.lineSpacing or 2   -- extra px between lines

    self.limit = self.panel.width - self.offsetX * 2

    self.font = config.font or gFonts['medium']

    self.linesPerPage  = 1
    self.lineHeight    = self.font:getHeight() + self.lineSpacing
    self.displayChunks = {}
    self.chunkCounter  = 1
    self.endOfText     = false
    self.visible       = false

    if text and text ~= "" then
        self:open(text, callback)
    end

    -- Auto-close when the player walks OUT of an auto-talk zone.
    -- CollisionSystem dispatches "talkZoneExitEvent" in onTriggerExit.
    -- Registered once at construction; the isVisible guard makes it a no-op
    -- when the box is already closed, so no double-close or callback re-fire.
    -- KnifeEvent.on("talkZoneExitEvent", function()
    --     if self.visible then self:close() end
    -- end)
    
end

-- -------------------------------------------------------
-- PUBLIC API
-- -------------------------------------------------------

-- Show the textbox.  Replaces any text currently displayed.
-- callback (optional) is called when the last page is dismissed.
function Textbox:open(text, callback)
    if callback then self.callback = callback end
    self:_setText(text)
    self.chunkCounter = 1
    self.endOfText    = false
    if not self.visible then self:_setVisible(true) end
    self.displayChunks = self:_nextChunks()
end

-- Advance to the next page; close on the last page.
function Textbox:advance()
    if not self.visible then return end
    if self.endOfText then
        self:close()
    else
        self.displayChunks = self:_nextChunks()
    end
end

-- Close immediately and fire the callback + close event.
function Textbox:close()
    if self.visible then self:_setVisible(false) end
    self.displayChunks = {}
    self.chunkCounter  = 1
    self.endOfText     = false
    self.callback()
    self.callback = function() end   -- prevent double-fire
    KnifeEvent.dispatch('TextboxCloseEvent')
end

function Textbox:isVisible()
    return self.visible
end

-- -------------------------------------------------------
-- UPDATE / RENDER
-- -------------------------------------------------------

function Textbox:update(dt)
    if not self.visible then return end

    if love.keyboard.wasPressed('return') or
       love.keyboard.wasPressed('space')  or
       love.keyboard.wasPressed('e') then
        self:advance()
    end
end

function Textbox:render()
    if not self.visible then return end

    self.panel:render()

    love.graphics.setFont(self.font)
    love.graphics.setColor(self.textColor)

    for i, line in ipairs(self.displayChunks) do
        if line then
            love.graphics.printf(
                line,
                self.panel.x + self.offsetX,
                self.panel.y + self.offsetY + (i - 1) * self.lineHeight,
                self.limit,
                'left'
            )
        end
    end

    -- "more text" triangle — bottom-right corner of the panel
    if not self.endOfText then
        local px = self.panel.x + self.panel.width
        local py = self.panel.y + self.panel.height
        local s  = 7
        love.graphics.setColor(0.8, 0.1, 0.1, 1)
        love.graphics.polygon('fill',
            px - s, py,
            px,     py - s,
            px,     py
        )
    end

    love.graphics.setColor(1, 1, 1, 1)
end

-- -------------------------------------------------------
-- PRIVATE
-- -------------------------------------------------------

function Textbox:_setText(text)
    self.text = tostring(text or "")
    _, self.textChunks = self.font:getWrap(self.text, self.limit)

    self.lineHeight   = self.font:getHeight() + self.lineSpacing
    self.linesPerPage = math.max(1,
        math.floor((self.panel.height - self.offsetY * 2) / self.lineHeight)
    )
end

function Textbox:_nextChunks()
    local chunks = {}
    local last   = math.min(
        self.chunkCounter + self.linesPerPage - 1,
        #self.textChunks
    )

    for i = self.chunkCounter, last do
        table.insert(chunks, self.textChunks[i])
    end

    if last >= #self.textChunks then
        self.endOfText = true
    end

    self.chunkCounter = last + 1
    return chunks
end

function Textbox:_setVisible(state)
    self.visible = state
    if self.panel.visible ~= state then
        self.panel:toggle()
    end
end
