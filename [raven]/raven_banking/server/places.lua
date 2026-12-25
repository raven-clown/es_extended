BankPlaces = {}

--@ Whether a player stands where they say, and the ATMs staff added in the game with /bankscan and /bankplace

local Places, Things = BankPlaces, RavenThings
local book <const> = BankAccounts.book

local SLACK <const> = tonumber(Config.DistanceSlack) or 1.5
local FAR <const> = tonumber(Config.CheatDistance) or 15.0
local TIMES <const> = math.max(1, tonumber(Config.CheatTimes) or 3)
local FAR_SECONDS <const> = 600
--@ What a window still had on its way is the same time
local FAR_ONCE <const> = 5
local STATE <const> = "raven_banking"
--@ Two ATMs next to each other are one place
local SAME <const> = 3.0
local SCAN_REACH <const> = 80.0
local SCAN_SECONDS <const> = 20
local SCAN_MOST <const> = 40
--@ A prop has its origin at its feet, players are measured from the hips
local HIPS <const> = 1.0
local PLACING <const> = Config.Placing or {}

--@ Staff who were asked for the ATMs around them: { [playerId] = os.time() until when }
local asked = {}
--@ Staff who are placing one: { [playerId] = { place, till = os.time() } }
local placing = {}
--@ Who used a place from far away: { [playerId] = { times, since = os.time(), last = os.time() } }
local strays = {}
--@ { index of the place, id, x, y, z, heading, number of its model }, the last two only for one that brings its prop
local found = {}

local function share()
    GlobalState[STATE] = found
end

local function remember(row)
    local place, model = book.place(row.place), nil
    if place and row.model and row.model ~= "" then
        for i, name in ipairs(place.models) do
            model = tostring(name) == row.model and i or model
        end
        if not model then
            Console.warning("places", "the ATM %s of %s has the model %s, which is not in models any more: the first one stands there", row.id, row.place, row.model)
            model = 1
        end
    end
    local heading = model and (row.heading or 0.0) + 0.0 or nil
    local point = place and book.found(row.place, row.id, row.x + 0.0, row.y + 0.0, row.z + 0.0, heading, model)
    if point then
        found[#found + 1] = { place.index, row.id, row.x + 0.0, row.y + 0.0, row.z + 0.0, heading, model }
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

local function strayed(playerId, place, gap)
    local now, stray = os.time(), strays[playerId]
    if not stray or now - stray.since > FAR_SECONDS then
        stray = { times = 0, since = now, last = 0 }
        strays[playerId] = stray
    end
    if now - stray.last < FAR_ONCE then
        return
    end
    stray.times, stray.last = stray.times + 1, now
    if stray.times >= TIMES then
        Config.FrameworkFlag(playerId, ("used %s from %d metres away"):format(place.name, math.floor(gap)))
    end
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
            strayed(playerId, place, gap)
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

--@ x, y, z are the feet of the prop
local function placed(playerId, x, y, z, heading, model)
    local ask = placing[playerId]
    if not ask or ask.till < os.time() then
        return Config.FrameworkFlag(playerId, "placed an ATM nobody asked for")
    end
    placing[playerId] = nil
    if x == nil then
        return
    end
    x, y, z, heading = number(x), number(y), number(z), number(heading)
    local place, ped = ask.place, GetPlayerPed(playerId)
    if not x or not y or not z or not heading or math.type(model) ~= "integer" or not place.models[model] or ped == 0 then
        return Config.FrameworkNotify(playerId, "refused", "error")
    end
    z = z + HIPS
    if #(GetEntityCoords(ped) - vector3(x, y, z)) > (tonumber(PLACING.reach) or 8.0) + SLACK + 2.0 then
        return Config.FrameworkNotify(playerId, "place_far", "error")
    end
    if book.near(place, x, y, z, 1.0) then
        return Config.FrameworkNotify(playerId, "place_known", "error")
    end
    local row = { place = place.name, x = x, y = y, z = z, heading = heading % 360.0, model = tostring(place.models[model]) }
    local ok, id = pcall(Config.DatabaseAddPlace, row.place, x, y, z, GetPlayerName(playerId) or "", row.heading, row.model)
    row.id = ok and id or nil
    if not ok then
        Console.error("places", "an ATM could not be saved: %s", tostring(id))
    end
    if not row.id or not remember(row) then
        return Config.FrameworkNotify(playerId, "database", "error")
    end
    share()
    Console.staff("places", "%s (id %s) placed an ATM of %s at %.1f %.1f %.1f", GetPlayerName(playerId), playerId, place.name, x, y, z)
    Config.FrameworkNotify(playerId, "place_added", "success")
end

--@ Runs with the place and the number of a point that is gone, see server/main.lua
Places.gone = function(place, pointIndex) end

local function takeAway(playerId)
    local ped = GetPlayerPed(playerId)
    local here = ped ~= 0 and GetEntityCoords(ped)
    local best, closest = nil, tonumber(PLACING.remove) or 4.0
    for i, row in ipairs(here and found or {}) do
        local gap = #(here - vector3(row[3], row[4], row[5]))
        if gap <= closest then
            best, closest = i, gap
        end
    end
    if not best then
        return Config.FrameworkNotify(playerId, "place_none", "info")
    end
    local row = found[best]
    local place = book.places[row[1]]
    Config.DatabaseRemovePlace(row[2])
    --@ The list may have changed while the database was asked
    for i = #found, 1, -1 do
        if found[i] == row then
            table.remove(found, i)
        end
    end
    local index = BankBook.FOUND + row[2]
    book.lost(place.name, index)
    share()
    Places.gone(place, index)
    Console.staff("places", "%s (id %s) took away the ATM of %s at %.1f %.1f %.1f", GetPlayerName(playerId), playerId, place.name, row[3], row[4], row[5])
    Config.FrameworkNotify(playerId, "place_removed", "success")
end

--@ The place a new ATM belongs to: the one with this name, or the first one that has models
local function placeOf(name)
    for _, place in ipairs(book.places) do
        if #place.models > 0 and (not name or place.name == name) then
            return place
        end
    end
    return nil
end

function Places.forget(playerId)
    asked[playerId], placing[playerId], strays[playerId] = nil, nil, nil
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

if Config.PlaceCommand then
    Config.FrameworkEvent("raven_banking:placed", placed, 5)
    RegisterCommand(Config.PlaceCommand, function(playerId, args)
        if playerId == 0 then
            return Console.reply(Config.Locale.scan_player)
        end
        if args and args[1] == "remove" then
            local ok, err = pcall(takeAway, playerId)
            if not ok then
                Console.error("places", "an ATM could not be taken away: %s", err)
                Config.FrameworkNotify(playerId, "database", "error")
            end
            return
        end
        local place = placeOf(args and args[1])
        if not place then
            return Config.FrameworkNotify(playerId, "place_unknown", "error")
        end
        placing[playerId] = { place = place, till = os.time() + math.floor((tonumber(PLACING.minutes) or 5) * 60) }
        TriggerClientEvent("raven_banking:place", playerId, place.index)
    end, true)
end

return Places
