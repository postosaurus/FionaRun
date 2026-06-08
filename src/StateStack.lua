StateStack = Class{}

function StateStack:init()
  self.states = {}
  return self
end

function StateStack:Push(state)
  table.insert(self.states, state)
  state:enter()
end

function StateStack:Pop()
  local top = self.states[#self.states]
  table.remove(self.states)
  top:exit()
  return top
end

function StateStack:Top()
  return self.states[#self.states]
end

function StateStack:update(dt)
  for k = #self.states, 1, -1 do
    local state = self.states[k]
    local continue = state:update(dt)
    if not continue then
      break
    end

    local top = self.states[#self.states]

    if not top then
      return
    end
    top:handleInput()

  end
end

function StateStack:render()
  for k, state in ipairs(self.states) do
    state:render()
  end
end
