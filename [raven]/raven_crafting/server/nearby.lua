CraftNearby = {}

--@ Who stands close enough to a table to see a craft. The positions of all players are read once for every table that is in
--@ use, and used again until they are old, so a thousand crafts cost no more than one

local Nearby = CraftNearby
local places, placesAt = {}, nil
local lists = {}

local function refresh()
    return math.max(500, tonumber(Config.Nearby.refresh) or 3000)
end

local function positions(now)
    if not placesAt or now - placesAt >= refresh() then
        places, placesAt, lists = {}, now, {}
        for _, id in ipairs(GetPlayers()) do
            local ped = GetPlayerPed(id)
            if ped ~= 0 then
                places[#places + 1] = { id = tonumber(id), coords = GetEntityCoords(ped), bucket = GetPlayerRoutingBucket(id) }
            end
        end
    end
    return places
end

local function around(key, coords, bucket, now)
    local all = positions(now)
    key = key .. ":" .. bucket
    if lists[key] then
        return lists[key]
    end
    local list = {}
    local reach = tonumber(Config.Nearby.distance) or 25.0
    for _, place in ipairs(all) do
        local gap = place.bucket == bucket and #(place.coords - coords) or nil
        if gap and gap <= reach then
            list[#list + 1] = { id = place.id, gap = gap }
        end
    end
    table.sort(list, function(a, b)
        return a.gap < b.gap
    end)
    lists[key] = list
    return list
end

--@ Sends the event to everyone near the point but the player who crafts. key is a name for the point
function Nearby.send(event, playerId, key, coords, ...)
    if not Config.Nearby or not Config.Nearby.enable then
        return
    end
    local list = around(key, coords, GetPlayerRoutingBucket(playerId), GetGameTimer())
    local left = tonumber(Config.Nearby.most) or 32
    for i = 1, #list do
        if left <= 0 then
            return
        end
        if list[i].id ~= playerId then
            left = left - 1
            TriggerClientEvent(event, list[i].id, playerId, ...)
        end
    end
end
