local Entity = {}
Entity.__index = Entity

function Entity:new(id)
    return setmetatable({
        id              = id,
        components      = {}        
    }, self)
end

function Entity:add(name, component)
    self.components[name] = component
end

function Entity:has(name)
    return self.components[name] ~= nil
end

function Entity:get(name)
    if self:has(name) then
        return self.components[name]
    end
end

return Entity