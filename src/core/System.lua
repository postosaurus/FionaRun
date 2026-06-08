local System = {}
System.__index = System
System.name = System
System.priority = 0 
System.log_layer = 3

function System:new(def)
    def = def or {}
        def.log_layer           = def.log_layer             or System.log_layer
    return setmetatable(def, self)
end

function System:enter(world, log_layer)
    self.log_layer = log_layer or System.log_layer
    log(self.log_layer, ">", "System enters the world")
    self.world = world
end

function System:update(world, dt)
    -- print("System update running")
end

function System:render(world)
    -- print("System render running")
end

return System