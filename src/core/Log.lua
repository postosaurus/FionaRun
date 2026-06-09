local Log = {}

Log.ERROR   = 0
Log.WARN    = 1
Log.INFO    = 2
Log.DEBUG   = 3
Log.VERBOSE = 4

Log.enabled = true

Log.levels = {
    default = Log.INFO
}

local SYMBOL_LEVEL = {
    ["!"] = Log.WARN,

    [">"] = Log.INFO,
    ["|"] = Log.INFO,
    [":"] = Log.INFO,
    ["+"] = Log.INFO,

    ["-"] = Log.DEBUG,
    ["<"] = Log.DEBUG,
    ["o"] = Log.DEBUG,
    ["^"] = Log.DEBUG,
    
    ["°"] = Log.VERBOSE,
}

function Log.getLevel(subsystem)
    return Log.levels[subsystem] or Log.levels["default"]
end

function log(depth, symbol, label, ...)
    if not Log.enabled then return end

    local args = { ... }

    local subsystem = "default"
    if #args > 0 and type(args[#args]) == "string" and args[#args]:sub(1,1) == "@" then
        subsystem = args[#args]:sub(2)
        args[#args] = nil
    end

    local msgLevel = SYMBOL_LEVEL[symbol] or Log.INFO
    if msgLevel > Log.getLevel(subsystem) then return end

    local indent = string.rep("  ", depth)
    local parts  = {}
    for _, v in ipairs(args) do
        table.insert(parts, tostring(v))
    end
    local suffix = #parts > 0 and ("  " .. table.concat(parts, "  ")) or ""
    print(indent .. symbol .. " " .. tostring(label) .. suffix)
end

function Log.focus(...)
    for _, name in ipairs({...}) do
        Log.levels[name] = Log.VERBOSE
    end
end

function Log.quiet(...)
    for _, name in ipairs({...}) do
        Log.levels[name] = Log.WARN
    end
end

function Log.reset()
    Log.levels = { default = Log.INFO }
end

return Log
