BankPlaces = {}

--@ Whether a player stands where they say, and the ATMs of added maps that staff found with /bankscan

local Places, Things = BankPlaces, RavenThings
local book <const> = BankAccounts.book

local SLACK <const> = tonumber(Config.DistanceSlack) or 1.5
local FAR <const> = tonumber(Config.CheatDistance) or 15.0
local STATE <const> = "raven_banking"
--@ Two ATMs next to each other are one place
local SAME <const> = 3.0
local SCAN_REACH <const> = 80.0
local SCAN_SECONDS <const> = 20
local SCAN_MOST <const> = 40

--@ Staff who were asked for the ATMs around them: { [playerId] = os.time() until when }
local asked = {}
local found = {}

local function share()
    GlobalState[STATE] = found
end

local function remember(row)
    local place = book.place(row.place)
    local point = place and book.found(row.place, row.id, row.x + 0.0, row.y + 0.0, row.z + 0.0)
    if point then
        found[#found + 1] = { place.index, row.id, row.x + 0.0, row.y + 0.0, row.z + 0.0 }
    end
    return point
end

---@return integer count
function Places.start()
    for _, row in ipairs(Config.DatabasePlaces()) do
        row.id = math.tointeger(row.id)
        remember(row)
    end
    share()
    return #found
end

--@ What hooks get
function Places.shown(place, coords)
    return place and { name = place.name, channel = place.channel.name, label = place.label, coords = coords } or nil
end

--@ The spot a player asked for. An ATM the server does not know counts as standing in front of them, see Config.Strict
---@return table|nil spot { place, point = number, coords, radius }
function Places.spot(playerId, placeIndex, pointIndex)
    local place = math.type(placeIndex) == "integer" and book.places[placeIndex]
    if not place or math.type(pointIndex) ~= "integer" or not book.stands(place) then
        return nil
    end
    if pointIndex == BankBook.LOOSE then
        local ped = GetPlayerPed(playerId)
        if Config.Strict ~= false or #place.models == 0 or ped == 0 then
            return nil
        end
        return { place = place, point = pointIndex, coords = GetEntityCoords(ped), radius = place.radius }
    end
    local point = place.at[pointIndex]
    return point and { place = place, point = pointIndex, coords = vector3(point.coords.x, point.coords.y, point.coords.z), radius = point.radius } or nil
end

--@ The closest sign a player can scan from where they are
---@param name string|nil Only this one
---@return table|nil place, vector3|nil coords
function Places.sign(playerId, name)
    local ped = GetPlayerPed(playerId)
    local here, best, at, closest = ped ~= 0 and GetEntityCoords(ped), nil, nil, nil
    for _, place in ipairs(here and book.places or {}) do
        local signs = place.pays and (not name or place.name == name) and place.rules.features.signs
        for _, point in ipairs(signs and (not place.bucket or GetPlayerRoutingBucket(playerId) == place.bucket) and place.points or {}) do
            local coords = vector3(point.coords.x, point.coords.y, point.coords.z)
            local gap = #(here - coords)
            if gap <= signs.reach and (not closest or gap < closest) then
                best, at, closest = place, coords, gap
            end
        end
    end
    return best, at
end

--@ Why the bank can not be used here and now
---@return string|nil why, any
function Places.barred(playerId, player, spot)
    if not Config.UseWhileDead and RavenHooks.blocks("IsDead", playerId) then
        return "dead"
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return "guarded"
    end
    if not spot then
        return nil
    end
    local place = spot.place
    local ped = GetPlayerPed(playerId)
    local gap = ped ~= 0 and #(GetEntityCoords(ped) - spot.coords) or nil
    if not gap or gap > spot.radius + SLACK then
        if gap and gap > FAR then
            Console.cheat("places", "%s (id %s) used %s from %d metres away", player.name(), playerId, place.name, math.floor(gap))
        end
        return "too_far"
    end
    if place.bucket and GetPlayerRoutingBucket(playerId) ~= place.bucket then
        return "no_access"
    end
    if not Things.jobOk(place.jobs, player.job, player.grade) or place.require and not Config.FrameworkAllowed(playerId, place.require) then
        return "no_access"
    end
    if place.hours then
        local open, seconds = Things.open(place.hours, os.time())
        if not open then
            return seconds and "closed" or "closed_over", seconds and math.ceil(seconds / 60)
        end
    end
    return nil
end

local function number(value)
    return type(value) == "number" and value == value and math.abs(value) < 20000 and value + 0.0 or nil
end

--@ list is flat: number of the place, x, y, z, and the next one
local function scanned(playerId, list)
    if not asked[playerId] or asked[playerId] < os.time() or type(list) ~= "table" then
        return Config.FrameworkFlag(playerId, "sent ATMs nobody asked for")
    end
    asked[playerId] = nil
    local ped, added = GetPlayerPed(playerId), 0
    local here = ped ~= 0 and GetEntityCoords(ped)
    for i = 1, math.min(#list, SCAN_MOST * 4), 4 do
        local place = math.type(list[i]) == "integer" and book.places[list[i]]
        local x, y, z = number(list[i + 1]), number(list[i + 2]), number(list[i + 3])
        if here and place and #place.models > 0 and x and y and z and #(here - vector3(x, y, z)) <= SCAN_REACH and not book.near(place, x, y, z, SAME) then
            local id = Config.DatabaseAddPlace(place.name, x, y, z, GetPlayerName(playerId) or "")
            if id and remember({ place = place.name, id = id, x = x, y = y, z = z }) then
                added = added + 1
            end
        end
    end
    if added > 0 then
        share()
        Console.staff("places", "%s (id %s) added %d ATMs", GetPlayerName(playerId), playerId, added)
        return Config.FrameworkNotify(playerId, "scan_added", "success", added)
    end
    Config.FrameworkNotify(playerId, "scan_none", "info")
end

function Places.forget(playerId)
    asked[playerId] = nil
end

if Config.ScanCommand then
    Config.FrameworkEvent("raven_banking:scanned", scanned, SCAN_MOST * 4 + 1)
    RegisterCommand(Config.ScanCommand, function(playerId)
        if playerId == 0 then
            return Console.reply(Config.Locale.scan_player)
        end
        asked[playerId] = os.time() + SCAN_SECONDS
        TriggerClientEvent("raven_banking:scan", playerId)
    end, true)
end

return Places
