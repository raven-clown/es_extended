BattleArena = {}

--@ The arenas of Config.Arenas: who is inside, where a side stands, and how small the ring is

local Arena, Read = BattleArena, BattleRead

---@param say fun(text: string, ...: any)
---@return table[] { name, x, y, z, radius, low, high, base, bases = { { x, y, z, h }, { x, y, z, h } }, victory }
function Arena.read(raw, say)
    local out, names = {}, {}
    for i, entry in ipairs(Read.table(say, "Config.Arenas", raw)) do
        entry = type(entry) == "table" and entry or {}
        local where = ("the arena %s"):format(tostring(entry.name or i))
        local center = Read.place(entry.center)
        local bases = type(entry.bases) == "table" and entry.bases or {}
        local a, b = Read.place(bases[1]), Read.place(bases[2])
        if type(entry.name) ~= "string" or entry.name == "" or names[entry.name] then
            say("%s needs a name of its own, it is left out", where)
        elseif not center or not a or not b then
            say("%s needs a center and two bases, it is left out", where)
        else
            names[entry.name] = true
            out[#out + 1] = {
                name = entry.name, x = center.x, y = center.y, z = center.z,
                radius = Read.number(say, where .. " radius", entry.radius, 45.0, 5, 500) + 0.0,
                low = Read.number(say, where .. " low", entry.low, 30, 1, 500), high = Read.number(say, where .. " high", entry.high, 60, 1, 500),
                base = Read.number(say, where .. " base", entry.base, 7.0, 2, 50) + 0.0, bases = { a, b }, victory = Read.place(entry.victory),
            }
        end
    end
    return out
end

local function flat(a, b)
    local dx, dy = a.x - b.x, a.y - b.y
    return math.sqrt(dx * dx + dy * dy)
end

Arena.flat = flat

---@param left number seconds the round still has
---@param shrink table|nil { seconds, to }
---@return number radius
function Arena.radius(arena, left, shrink)
    if not shrink or left >= shrink.seconds then
        return arena.radius
    end
    local gone = 1 - math.max(0, left) / shrink.seconds
    return arena.radius * (1 - (1 - shrink.to) * gone)
end

--@ A base that lies outside of the ring is a safe place only as long as the ring has its full size
---@param radius number|nil the one of now
---@return boolean inside, number meters to get back
function Arena.inside(arena, at, radius)
    radius = radius or arena.radius
    local far = flat(arena, at)
    local height = at.z >= arena.z - arena.low and at.z <= arena.z + arena.high
    if height and far <= radius then
        return true, 0
    end
    return false, math.max(1, far - radius)
end

function Arena.inBase(arena, side, at, more)
    local base = arena.bases[side]
    return base ~= nil and flat(base, at) <= arena.base + (more or 0) and math.abs(base.z - at.z) <= 8
end

--@ Where the i-th of a side stands: rows of six behind each other, looking the way the base looks
---@return number x, number y, number z, number h
function Arena.spot(arena, side, i)
    local base = arena.bases[side]
    local row, column = (i - 1) // 6, (i - 1) % 6
    local wide = math.min(1.5, arena.base * 2 / 7)
    local right, back = (column - 2.5) * wide, (row - 3) * wide
    local turn = math.rad(base.h)
    --@ Heading 0 looks to +y
    local fx, fy = -math.sin(turn), math.cos(turn)
    return base.x + fy * right - fx * back, base.y - fx * right - fy * back, base.z, base.h
end

return Arena
