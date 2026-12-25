MedicZones = {}

--@ Which part of the map a place belongs to

local Zones = MedicZones

---@param raw any Config.Zones
---@param say fun(text: string, ...: any)
---@param price fun(where: string, value: any): integer
---@return table[] { id, label, price, areas = { { west, south, east, north }, ... } or nil }
function Zones.read(raw, say, price)
    local out, known = {}, {}
    if raw ~= nil and type(raw) ~= "table" then
        say("Config.Zones has to be a table")
        raw = nil
    end
    for i, entry in ipairs(raw or {}) do
        local id = type(entry) == "table" and entry.id
        if type(id) ~= "string" or id == "" or #id > 40 or known[id] then
            say("the zone %d needs an id of its own", i)
        else
            known[id] = true
            local zone = { id = id, label = type(entry.label) == "string" and entry.label or id, price = price(("the price of the zone %s"):format(id), entry.price) }
            if entry.areas ~= nil then
                zone.areas = {}
                for n, area in ipairs(type(entry.areas) == "table" and entry.areas or {}) do
                    local west, south, east, north = nil, nil, nil, nil
                    if type(area) == "table" then
                        west, south, east, north = tonumber(area[1]), tonumber(area[2]), tonumber(area[3]), tonumber(area[4])
                    end
                    if west and south and east and north then
                        zone.areas[#zone.areas + 1] = { math.min(west, east), math.min(south, north), math.max(west, east), math.max(south, north) }
                    else
                        say("the area %d of the zone %s has to be { west, south, east, north }", n, id)
                    end
                end
            end
            out[#out + 1] = zone
        end
    end
    return out
end

---@param list table[]
---@return integer|nil place of the zone in the list
function Zones.at(list, x, y)
    for i, zone in ipairs(list) do
        if not zone.areas then
            return i
        end
        for _, area in ipairs(zone.areas) do
            if x >= area[1] and x <= area[3] and y >= area[2] and y <= area[4] then
                return i
            end
        end
    end
end

return Zones
