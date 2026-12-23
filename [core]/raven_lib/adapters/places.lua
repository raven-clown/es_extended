RavenPlaces = {}

--@ Points only a few players can use at once: who uses one right now and who waits for it. Nothing here runs while nobody waits.
--@ An entry needs index, people, idle, queue and time, Things.readPlace of shared/domain/things.lua makes them

local Places = RavenPlaces
local CHECK <const> = 1000
--@ The window closes by itself. This is for one that never says so
local HOLD_LEAST <const> = 300000

--@ { entry, point, users = { [player] = { open, at, since, turn } }, line = { player, ... }, told = { [player] = place } } of every
--@ point in use
local spots = {}
local looking = false

--@ The resource fills these in
Places.busy = function(playerId, entry, point)
    return false
end
--@ A player who stands there but can not use it any more hears why
---@return boolean near, string|nil why
Places.near = function(playerId, spot)
    return false
end
--@ Players who wait hear their place in the line, whose turn it is, and who kept a place too long
Places.tell = function(playerId, spot, place)
end
Places.turn = function(playerId, spot)
end
---@param over boolean The time of the entry is over, false when nothing happened for too long
Places.late = function(playerId, spot, over)
end
Places.gone = function(playerId, spot, why)
end

local function keyOf(entry, point)
    return entry.index .. ":" .. point.index
end

local function placeIn(line, playerId)
    for i = 1, #line do
        if line[i] == playerId then
            return i
        end
    end
end

--@ time = 120 in an entry. With waiting = true it only counts while somebody waits
local function isOver(spot, user, now)
    local time = spot.entry.time
    return time and now - user.since >= time.seconds * 1000 and (not time.waiting or #spot.line > 0)
end

local function uses(spot, playerId, user, now)
    if Places.busy(playerId, spot.entry, spot.point) then
        user.turn = nil
        return true
    end
    if not user.open or not Places.near(playerId, spot) then
        return false
    end
    if user.turn then
        return now - user.at < spot.entry.queue.turn * 1000
    end
    if isOver(spot, user, now) then
        Places.late(playerId, spot, true)
        return false
    end
    --@ Nobody is late while nobody waits
    if #spot.line == 0 or spot.entry.idle == false or now - user.at < math.max(HOLD_LEAST, (spot.entry.idle or 0) * 3000) then
        return true
    end
    Places.late(playerId, spot, false)
    return false
end

--@ Lets go of who left and gives free places to who waits the longest
local function settle(key, spot)
    local now, count = GetGameTimer(), 0
    for playerId, user in pairs(spot.users) do
        if uses(spot, playerId, user, now) then
            count = count + 1
        else
            spot.users[playerId] = nil
        end
    end
    local line, before = {}, spot.told
    spot.told = {}
    for i = 1, #spot.line do
        local playerId = spot.line[i]
        local near, why = Places.near(playerId, spot)
        if not near then
            if why then
                Places.gone(playerId, spot, why)
            end
        elseif count < spot.entry.people then
            count = count + 1
            spot.users[playerId] = { open = true, at = now, since = now, turn = true }
            Places.turn(playerId, spot)
        else
            line[#line + 1] = playerId
            spot.told[playerId] = #line
            if before[playerId] ~= #line then
                Places.tell(playerId, spot, #line)
            end
        end
    end
    spot.line = line
    if count == 0 and #line == 0 then
        spots[key] = nil
    end
    return count
end

local function look()
    if looking then
        return
    end
    looking = true
    CreateThread(function()
        while looking do
            Wait(CHECK)
            local waits = false
            for key, spot in pairs(spots) do
                if #spot.line > 0 then
                    settle(key, spot)
                    waits = waits or #spot.line > 0
                end
            end
            looking = waits
        end
    end)
end

---@param open boolean The player opens the window and waits in line when it is full. false only asks to use it once
---@return boolean free, integer|nil place In the line
function Places.enter(playerId, entry, point, open)
    if not entry.people or not point then
        return true
    end
    Places.leave(playerId, entry, point)
    local key = keyOf(entry, point)
    local spot = spots[key] or { entry = entry, point = point, users = {}, line = {}, told = {} }
    spots[key] = spot
    local count = settle(key, spot)
    spots[key] = spot
    local user = spot.users[playerId]
    if user or count < entry.people then
        --@ A turn is not a window: who only asks to use it once keeps the place until that is over
        --@ Asking again does not make the time longer, only Places.touch does
        spot.users[playerId] = {
            open = open or user ~= nil and user.open and not user.turn,
            at = user and not user.turn and user.at or GetGameTimer(),
            since = user and not user.turn and user.since or GetGameTimer(),
        }
        local place = placeIn(spot.line, playerId)
        if place then
            table.remove(spot.line, place)
        end
        return true
    end
    local place = placeIn(spot.line, playerId)
    if not place and open and entry.queue.enable then
        --@ Until now nobody waited, so nobody kept anybody waiting
        if #spot.line == 0 then
            for _, other in pairs(spot.users) do
                other.at = other.turn and other.at or GetGameTimer()
                if entry.time and entry.time.waiting then
                    other.since = GetGameTimer()
                end
            end
        end
        spot.line[#spot.line + 1] = playerId
        place = #spot.line
        spot.told[playerId] = place
        look()
    end
    return false, place
end

--@ The window was closed or the player walked away. What still runs keeps the place until it is over
---@param entry table|nil Every point but this one, nil is all of them
function Places.leave(playerId, entry, point)
    for key, spot in pairs(spots) do
        if spot.entry ~= entry or spot.point ~= point then
            local place, user = placeIn(spot.line, playerId), spot.users[playerId]
            if place then
                table.remove(spot.line, place)
            end
            if user then
                user.open = false
            end
            if place or user then
                settle(key, spot)
            end
        end
    end
end

--@ Something was done, the player gets the whole idle time for the next one
function Places.touch(playerId, entry, point)
    local spot = point and spots[keyOf(entry, point)]
    local user = spot and spot.users[playerId]
    if user then
        user.at = GetGameTimer()
    end
end

---@return table { users = { player, ... }, line = { player, ... } }
function Places.list(entry, point)
    local key = keyOf(entry, point)
    local spot, out = spots[key], { users = {}, line = {} }
    if spot then
        settle(key, spot)
        for playerId in pairs(spot.users) do
            out.users[#out.users + 1] = playerId
        end
        table.sort(out.users)
        for i = 1, #spot.line do
            out.line[i] = spot.line[i]
        end
    end
    return out
end
