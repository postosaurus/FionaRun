return {
    player = {
        components = {
            Position    = { x = 0, y = 0},
            Size        = { w = 16, h = 22},
            Velocity    = {},
            Sprite      = { texture = 'fiona', frame = 1, layer = 5},
            Collider    = { w = 8, h = 18, offsetX = 4  , offsetY = 4},            
            -- Collider    = { w = 16, h = 18, offsetX = 0, offsetY = 4 },        
            Controller  = { active = true },            
            Camera      = { offsetX = 0, offsetY = 0},
            Animation   = {                
                idle    = { frames = {1,2,3,4,5,6,7,8},            speed = 0.12 },
                walk    = { frames = {9,10,11,12,13,14,15},        speed = 0.08 },
                run     = { frames = {17,18,19,20,21,22,23,24,25}, speed = 0.08 },
                jump    = { frames = {26,27},                      speed = 0.1  },
                falling = { frames = {28},                         speed = 1.0  },
                landing = { frames = {29}, speed = 0.1, loop = false },
            }
        }
    },

    tile = {
        components = {
            Position    =  {},
            Sprite      =  {},
            Size        =  {}            
        }
    },
-- In src/defs/Prefabs.lua — replace the npc entry with this:

-- In src/defs/Prefabs.lua
-- NPC: platform=true means player can stand on top, passes through sides
-- Action fires via CollisionSystem cross detection when player overlaps

npc = {
    components = {
        Sprite   = { color = {1, .5, 0, 1} },
        Position = { x = 0, y = 0 },
        Size     = { w = 16, h = 16 },        
        Collider = { platform= true, w = 16, h = 16, offsetX = 0, offsetY = 0 },
        Action   = { interactText = "Talk", type = "talk", data = "" },
    }
},
pushBlock = {
    components = {
        Sprite      = { color  = {.1, .5, .2, 1} },
        Position    = { x = 0, y = 0 },
        Size        = { w = 16, h = 16 },       
        Collider    = {w= 16, h= 16},
        Velocity    = {},
        Physics     = { mass = 150, friction = .8},
    }
},

-- platform block: solid from above, pass through from sides/below
platform = {
    components = {
        Sprite   = { color = {.3, .5, 0, 1} },
        Position = { x = 0, y = 0 },
        Size     = { w = 16, h = 16 },
        Collider = { platform = true, w = 16, h = 16, offsetX = 0, offsetY = 0 },
    }
},

-- solid block: fully solid in all directions
solid = {
    components = {
        Sprite   = { color = {.2, .2, .2, 1} },
        Position = { x = 0, y = 0 },
        Size     = { w = 16, h = 16 },
        Collider = { w = 16, h = 16, offsetX = 0, offsetY = 0 },
    }
},

-- sign: cross-only, interaction only
sign = {
    components = {
        Sprite   = { texture = "tilesheet", frame = 2 },
        Position = { x = 0, y = 0 },
        Size     = { w = 16, h = 16 },
        Collider = { w = 16, h = 16, offsetX = 0, offsetY = 0 },
        Action   = { interactText = "Read", type = "talk", data = "" },
    }
},

-- door: trigger zone, fires changeMap on enter
door = {
    components = {
        Sprite   = { color = {0, 1, 0, 0.3} },
        Position = { x = 0, y = 0 },
        Size     = { w = 16, h = 16 },
        Collider = { w = 16, h = 16, offsetX = 0, offsetY = 0 },
        Trigger  = { onEnter = true, type = "changeMap", data = "" },
    }
},
}