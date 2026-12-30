GardenZones = {}

--@ Places of config.zones.lua: where nothing is planted, and fields with rules of their own

local Zones, Check = GardenZones, GardenCheck

local KNOWN <const> = {
    name = true, coords = true, radius = true, points = true, low = true, high = true, plant = true, kinds = true, most = true, spacing = true,
    speed = true, ground = true,
}

local function kindsOf(entry, name, kinds, say)
    if entry.kinds == nil then
        return nil
    elseif type(entry.kinds) ~= "table" then
        say("%s has kinds that are no list, everything grows there", name)
        return nil
    end
    local out = {}
    for _, kind in ipairs(entry.kinds) do
        if kinds[kind] then
            out[kind] = true
        else
            say("%s names the plant %s that is not in config.plants.lua", name, tostring(kind))
        end
    end
    return out
end

local function shapeOf(entry)
    if entry.points ~= nil then
        local points = {}
        for _, point in ipairs(type(entry.points) == "table" and entry.points or {}) do
            local x, y = tonumber(point.x), tonumber(point.y)
            if not x or not y then
                return nil
            end
            points[#points + 1] = { x = x + 0.0, y = y + 0.0 }
        end
        return #points >= 3 and { points = points, low = tonumber(entry.low), high = tonumber(entry.high) } or nil
    end
    local at = Check.xyz(entry.coords)
    return at and Check.number(entry.radius, 0.5, 10000) and { at = at, radius = entry.radius } or nil
end

---@param raw any Config.Zones
---@param kinds table<string, any> The names of config.plants.lua
---@param say fun(text: string, ...)
---@return table[]
function Zones.read(raw, kinds, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a list, it counts as empty")
        return out
    end
    for i, entry in ipairs(raw or {}) do
        local name = type(entry) == "table" and tostring(entry.name or i) or tostring(i)
        local shape = type(entry) == "table" and shapeOf(entry)
        if not shape then
            say("%s needs coords and a radius, or three points or more. It is left out", name)
        else
            for option in pairs(entry) do
                if not KNOWN[option] then
                    say("%s does not know %s", name, tostring(option))
                end
            end
            local function number(option, least, most)
                local value = entry[option]
                if value ~= nil and not Check.number(value, least, most) then
                    say("%s has %s that is no number from %s to %s, it is left out", name, option, least, most)
                    return nil
                end
                return value
            end
            shape.index = #out + 1
            shape.name = name
            shape.plant = entry.plant ~= false
            shape.kinds = kindsOf(entry, name, kinds, say)
            shape.most = number("most", 1, 100000)
            shape.spacing = number("spacing", 0, 50)
            shape.speed = number("speed", 0.1, 20)
            shape.anyGround = entry.ground == false
            out[#out + 1] = shape
        end
    end
    return out
end

local function inside(points, x, y)
    local hit, j = false, #points
    for i = 1, #points do
        local a, b = points[i], points[j]
        if (a.y > y) ~= (b.y > y) and x < (b.x - a.x) * (y - a.y) / (b.y - a.y) + a.x then
            hit = not hit
        end
        j = i
    end
    return hit
end

---@return boolean
function Zones.has(zone, x, y, z)
    if zone.points then
        return (not zone.low or z >= zone.low) and (not zone.high or z <= zone.high) and inside(zone.points, x, y)
    end
    local dx, dy, dz = x - zone.at.x, y - zone.at.y, z - zone.at.z
    return dx * dx + dy * dy + dz * dz <= zone.radius * zone.radius
end

--@ A place nobody plants in always wins. Of several fields the first in the list counts
---@return table|nil field, boolean forbidden
function Zones.at(zones, x, y, z)
    local field
    for i = 1, #zones do
        local zone = zones[i]
        if (not zone.plant or not field) and Zones.has(zone, x, y, z) then
            if not zone.plant then
                return nil, true
            end
            field = zone
        end
    end
    return field, false
end

return Zones
