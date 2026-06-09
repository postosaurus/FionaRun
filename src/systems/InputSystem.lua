local System = require "src.core.System"

local InputSystem = setmetatable({}, { __index = System})
InputSystem.__index         = InputSystem
InputSystem.name            = "InputSystem"
InputSystem.priority        = 100
InputSystem.pausable       = false

local level = 3

function InputSystem:new(def)
    def = def or {}
    return System.new(self, def)
end

function InputSystem:enter(world, log_layer)
    self.log_layer          = log_layer
    log(self.log_layer, ">", "InputSystem enters the world", self.priority, "@InputSystem")

    self.world              = world
    self.game               = world.game
    self.hudMan             = self.world.hudMan    
end

function InputSystem:update(dt)

    -- Will be wired up with  events later
    for id, entity in pairs(self.world.entMan.entities) do
        
        local controller = entity:get("Controller")
        if controller then

            
            -- – we are here because we opened a menu
            if not controller.active or self.world.paused then 


                
                -- – Close inventory
                if love.keyboard.wasPressed("i") then                    
                    controller.active = true
                    KnifeEvent.dispatch("closeInventory", entity)
                    print("\n<––", "",  "closeInventory", "InputSystem")
                end   
                if love.keyboard.wasPressed("m") then
                    self.world:resume()
                    KnifeEvent.dispatch("closeMenu", entity)
                    print("\n<––", "",  "closeMenu", "InputSystem")
                end
                -- –– acrionKey in menu/dialog
                if love.keyboard.wasPressed("e") then                    
                    KnifeEvent.dispatch("dialogAction", entity)                                        
                end
                -- –– move inside a menu
                if love.keyboard.wasPressed("w") or love.keyboard.wasPressed("up") then
                    KnifeEvent.dispatch("upMenuKeyPressed", entity)
                    print("\n<––", "",  "upMenuKeyPressed", "InputSystem")
                end
                if love.keyboard.wasPressed("s") or love.keyboard.wasPressed("down") then
                    KnifeEvent.dispatch("downMenuKeyPressed", entity)
                    print("\n<––", "",  "downMenuKeyPressed", "InputSystem")
                end

                goto continue
            end

            -- –– ––––– -----–––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––
            -- RIGHT KEYS
            if love.keyboard.wasPressed("d") or love.keyboard.wasPressed("right") then
                -- print("\n<–– InputSystem: rightKeyPressed")
                KnifeEvent.dispatch("rightKeyPressed", entity)
            end

            if love.keyboard.wasReleased("d") or love.keyboard.wasReleased("right") then
                -- print("\n<–– InputSystem: rightKeyReleased")
                KnifeEvent.dispatch("rightKeyReleased", entity) 
            end
            
            --–– –––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––
            -- LEFT KEYS
            if love.keyboard.wasPressed("a") or love.keyboard.wasPressed("left") then
                -- print("\n<–– InputSystem: leftKeyPressed")
                KnifeEvent.dispatch("leftKeyPressed", entity)    
            end

            if love.keyboard.wasReleased("a") or love.keyboard.wasReleased("left") then
                -- print("\n<–– InputSystem: leftKeyPressed")
                KnifeEvent.dispatch("leftKeyReleased", entity) 
            end

            --––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––
            -- ––– DOWN KEYS
            if love.keyboard.wasPressed("s") or love.keyboard.wasPressed("down") then
                -- print("\n<–– InputSystem: downKeyPressed")
                KnifeEvent.dispatch("downKeyPressed", entity)
            end

            if love.keyboard.wasReleased("s") or love.keyboard.wasReleased("down") then
                -- print("\n<–– InputSystem: downKeyReleased")
                KnifeEvent.dispatch("downKeyReleased", entity) 
            end


            -- ––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––
            -- ––– JUMP 
            if love.keyboard.wasPressed("w") or love.keyboard.wasPressed("space") then
                -- print("\n<–– InputSystem: jumpkeyPressed")   
                if entity:get("Velocity").isGrounded then             
                    KnifeEvent.dispatch("jumpKeyPressed", entity)
                end
            end            

            -- –––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––
            --–– Interaction
            if love.keyboard.wasPressed("e") then
                
                -- find action where this entity is the owner
                for actionId, action in pairs(self.world.activeActions) do
                    
                    if action.ownerId == entity.id then  -- matches what CollisionSystem stores                        
                        -- print("^– InputSystem interact:", action.type)
                        log(2, "^", "interaction key was pressed", "@InputSystem")
                        self.world:pushAction({ type = action.type, data = action.data, ownerId = entity.id})
                        break
                    end
                end

                log(self.log_layer, "<", "interactKeyPressed", "@InputSystem")
                KnifeEvent.dispatch("interactKeyPressed", entity)
            end


            -- –––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––            
            -- – Open Menu
            if love.keyboard.wasPressed("m") or love.keyboard.wasPressed("return") then
                self.world:pause()
                print("\n<––", "", "openMenu","ActionSystem")
                KnifeEvent.dispatch("openMenu")
            end
            
            --–––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––
            -- – Open Inventory
            if love.keyboard.wasPressed("i") then
                
                local i = self.hudMan:get("inventory")
                local player = self.world:getManager("EntityManager"):getById("player")
                if not i.visible then
        
                    controller.active = false
                    KnifeEvent.dispatch("openInventory")
                    print("\n<––", "", "openInventory", "InputSystem")                                    
                end
            end

            -- ––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––––
            -- DEBUG
            local debug = self.world:getManager("DebugManager"):isOn()

            -- –– DEBUG
            if love.keyboard.wasPressed("q") then     
                
                log(0, "°", "q Pressed", "@InputSystem")
                
                if not debug then
                    KnifeEvent.dispatch("debugOn", {player = player, world = self.world})                
                else                    
                    if love.keyboard.wasPressed("q") then
                        KnifeEvent.dispatch("debugOff")                        
                    end       
                end
            end
            if debug then
                if love.keyboard.wasPressed("t") then   
                    log(0, "°", "t Pressed", "@InputManager") 
                    log(1, "<", "debugToggleBubbles event", "@InputSystem")
                    KnifeEvent.dispatch("debugToggleBubbles")
                end          
                if love.keyboard.wasPressed("f") then
                    log(0, "°", "f Pressed", "@InputManager") 
                    log(1, "<", "debugFocusNext event", "@InputSystem")
                    KnifeEvent.dispatch("debugFocusNext")
                end

                if love.keyboard.wasPressed("g") then
                    log(0, "°", "g Pressed", "@InputManager") 
                    log(1, "<", "debugFocusPrev event", "@InputSystem")
                    KnifeEvent.dispatch("debugFocusPrev")
                end

                if love.keyboard.wasPressed("+") then
                    log(0, "°", "+ Pressed", "@InputManager") 
                    log(1, "<", "debugLevelUp event", "@InputSystem")
                    KnifeEvent.dispatch("debugLevelUp")
                end

                if love.keyboard.wasPressed("-") then
                    log(0, "°", "- Pressed", "@InputManager") 
                    log(1, "<", "debugLevelDown event", "@InputSystem")
                    KnifeEvent.dispatch("debugLevelDown")
                end

                if love.keyboard.wasPressed("0") then
                    log(0, "°", "0 Pressed", "@InputManager") 
                    log(1, "<", "debugLogReset event", "@InputSystem")
                    KnifeEvent.dispatch("debugLogReset")
                end
            
            end

            if love.keyboard.wasPressed("z") then
                self.world:pushAction( { type = "fadeIn", data = { timer = 1 }})
            end

            
        end

        ::continue::
    end
end

return InputSystem