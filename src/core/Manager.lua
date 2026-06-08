local Manager           = {}
Manager.__index         = Manager
Manager.name            = "Manager"
Manager.log_layer       = 3

function Manager:new(def)
    def = def or {}
        def.log_layer            = def.log_layer            or Manager.log_layer
        def.world                = def.world                or nil
        def.eventListeners       = def.eventListeners       or {}
    return setmetatable(def, self)
end

function Manager:enter(world, log_layer)
    self.log_layer      = log_layer or Manager.log_layer
    self.world          = world
end

return Manager