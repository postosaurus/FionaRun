-- StateMachine
-- 
-- Will be used in main to switch between different States
-- The StateMachine will be attached to the gameObject, so it can be accessed everywhere
-- by passing the game instance to the state in change() methode

-- Usage
-- game:load()
-- 
-- Pass game into StateMachine so it injects self.game onto every state
-- game.stateMachine = StateMachine:new({
--     explore = GameState:new(),
--     boot = BootState:new(),
--     menu = MenuState:new(),
-- }, game)                          <-- game passed here
-- 
-- swtting entryPoint of the game
-- game.stateMachine:change(game.entryPoint)


local StateMachine          = {}
StateMachine.__index        = StateMachine
StateMachine.log_layer      = 3

function StateMachine:new(states, game)
    return setmetatable({
        states = states or {},
        game   = game,
        currentState = {
            enter  = function() end,
            exit   = function() end,
            update = function() end,
            render = function() end,
        }
    }, self)
end

function StateMachine:change(state, params)
    log(self.log_layer, ">", "StateMachine:change()", state, params)
    assert(self.states[state],
        "StateMachine: state does not exist: " .. tostring(state))

    if self.currentState.exit then
        self.currentState:exit()
    end

    self.currentState = self.states[state]

    -- Inject game onto the state so self.game is always available
    log(self.log_layer+1, "°", "Game injection into the new State: ", tostring(self.game ~= nil))
    self.currentState.game = self.game

    -- if self.currentState.enter then
    self.currentState:enter(params)
    -- end
end

function StateMachine:getCurrentState()
    return self.currentState
end

function StateMachine:update(dt)
    self.currentState:update(dt)
end

function StateMachine:render()
    self.currentState:render()
end

function StateMachine:renderHUD()
    self.currentState:renderHUD()
end

return StateMachine