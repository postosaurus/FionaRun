-- process sprite sheets
function GenerateQuads(atlas, tilewidth, tileheight, space)
    local space = space or 0
    local sheetWidth = atlas:getWidth() / tilewidth + space
    local sheetHeight = atlas:getHeight() / tileheight + space
    local counter = 1
    local quads = {}

    for y = 0, sheetHeight - 1 do
        for x = 0, sheetWidth - 1 do
            quads[counter] = love.graphics.newQuad(
                x * tilewidth,
                y * tileheight,
                tilewidth,
                tileheight,
                atlas:getDimensions()
            )
            counter = counter + 1
        end
    end

    return quads
end

-- table functions
function table.copy(orignal)
  local copy = {}
  for k, v in pairs(orignal) do
    copy[k] = v
  end

  return copy
end

function table.slice(tbl, first, last, step)
    local sliced = {}

    for i = first or 1, last or #tbl, step or 1 do
        sliced[#sliced+1] = tbl[i]
    end
    return sliced
end

function table.contains(table, element)
  return table[element] ~= nil
end

function table.deepCopy(orig)
    local copy = {}
    for k, v in pairs(orig) do
        copy[k] = type(v) == "table" and table.deepCopy(v) or v
    end
    return copy
end

-- log(depth, symbol, label, ...)
-- depth  = number of indents (0 = top level)
-- symbol = ">" enter, "|" info, "<" dispatch, "o" receive, "!" warning, ":" call a funtion
function log(depth, symbol, label, ...)
    local indent = string.rep("  ", depth)
    local args   = {...}
    local parts  = {}
    for _, v in ipairs(args) do
        table.insert(parts, tostring(v))
    end
    local suffix = #parts > 0 and ("  " .. table.concat(parts, "  ")) or ""
    print(indent .. symbol .. " " .. tostring(label) .. suffix)
end

function math.clamp(value, min, max)
    if value < min then
        return min
    elseif value > max then
        return max
    else
        return value
    end
end

function tprint(t)
    local s = "{ "
    for k,v in pairs(t) do s = s..tostring(k).."="..tostring(v).." " end
    return s.."}"
end


-- transform a coordinate into map coordinate
function withGrid(n)
  return n * 16
end

-- transform coordinates to map coordinates
function asGridCoords(x, y)
  return x * 16, y * 16
end


return

