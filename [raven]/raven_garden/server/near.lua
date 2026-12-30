GardenNear = {}

--@ Who hears of which plants: a player knows the nine squares around them, and only what is new or changed is sent

local Near, Store, Clock = GardenNear, GardenStore, GardenClock
local grid <const> = GardenStore.grid
--@ How far the server may see a player from the square they say they are in. They keep moving while the server hears of it
local LATE <const> = 40.0

--@ { [player] = { cx, cy, key } } and { [key of a square] = { [player] = true } }
local at, inside = {}, {}

local function leave(playerId)
    local place = at[playerId]
    if place then
        at[playerId] = nil
        inside[place.key][playerId] = nil
        if next(inside[place.key]) == nil then
            inside[place.key] = nil
        end
    end
    return place
end
Near.leave = leave

local function squareOf(playerId, cx, cy)
    if GetPlayerRoutingBucket(playerId) ~= 0 then
        return nil
    end
    local coords = GardenSetup.where(playerId)
    if not coords then
        return nil
    end
    if math.type(cx) == "integer" and math.type(cy) == "integer" and grid.gap(coords.x, coords.y, cx, cy) <= LATE then
        return cx, cy
    end
    return grid.cell(coords.x, coords.y)
end

--@ A player is in another square now, or is new. What they say only decides between squares they stand next to
function Near.look(playerId, cx, cy)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return
    end
    cx, cy = squareOf(playerId, cx, cy)
    local before = leave(playerId)
    if not cx then
        TriggerClientEvent("raven_garden:area", playerId, 0, 0, Clock.now(), Clock.raining(), 0, "")
        return
    end
    local key = grid.key(cx, cy)
    at[playerId] = { cx = cx, cy = cy, key = key }
    inside[key] = inside[key] or {}
    inside[key][playerId] = true
    local parts = {}
    for _, square in ipairs(grid.around(cx, cy)) do
        local x, y = grid.place(square)
        if not before or math.abs(x - before.cx) > 1 or math.abs(y - before.cy) > 1 then
            parts[#parts + 1] = Store.cell(square)
        end
    end
    --@ The number is 0 when there is nobody to belong to, so it is never the one of a player
    TriggerClientEvent("raven_garden:area", playerId, cx, cy, Clock.now(), Clock.raining(), Store.number(player.identifier), table.concat(parts))
end

local function tell(plant, event, ...)
    local cx, cy = grid.cell(plant.x, plant.y)
    local payload, size
    for _, square in ipairs(grid.around(cx, cy)) do
        for playerId in pairs(inside[square] or {}) do
            if not payload then
                payload = msgpack.pack_args(...)
                size = #payload
            end
            TriggerClientEventInternal(event, playerId, payload, size)
        end
    end
end

--@ A plant is new or changed
function Near.tell(plant)
    if not plant.hidden then
        tell(plant, "raven_garden:plant", Clock.now(), Clock.raining(), Store.pack(plant))
    end
end

function Near.gone(plant)
    tell(plant, "raven_garden:gone", plant.id)
end

--@ The weather is the same for everybody. Only who knows plants has to hear of it
function Near.rain(rain)
    local payload = msgpack.pack_args(rain.from, rain.till or 0)
    for playerId in pairs(at) do
        TriggerClientEventInternal("raven_garden:rain", playerId, payload, #payload)
    end
end

return Near
