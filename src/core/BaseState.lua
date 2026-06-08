-- BaseState.lua

-- Just how a basic state loooks like,
-- will be inhereted by any other state in the game

local BaseState         = {}
BaseState.__index       = BaseState
BaseState.name          = "BaseState"
BaseState.log_layer     = 3

function BaseState:new(def)
    def = def or {}
    return setmetatable(def, self)
end

function BaseState:enter()        end
function BaseState:exit()         end
function BaseState:handleInput()  end
function BaseState:update(dt)     end
function BaseState:render()       end
function BaseState:renderHUD()    end

return BaseState