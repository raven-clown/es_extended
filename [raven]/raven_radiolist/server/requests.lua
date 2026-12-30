--@ What an open window asks for: raven_radiolist:ask (number, action, ...), answered with raven_radiolist:answer (number, why, ...).
--@ why is false when it was done. A game can send anything, so every value is looked at again where it is used

--@ So many at once, and so many more every second
local BURST <const>, EACH_SECOND <const> = 10, 4

local Hall = RadioHall
local notice = RavenNotice.new(Config.Locale)

--@ [playerId] = { left, at }
local buckets = {}
--@ [playerId] = true while something that may wait is on its way for them
local busy = {}

local function maySend(playerId)
    local now, bucket = GetGameTimer(), buckets[playerId]
    if not bucket then
        bucket = { left = BURST, at = now }
        buckets[playerId] = bucket
    end
    bucket.left = math.min(BURST, bucket.left + (now - bucket.at) / 1000 * EACH_SECOND)
    bucket.at = now
    if bucket.left < 1 then
        return false
    end
    bucket.left = bucket.left - 1
    return true
end

local function answer(playerId, number, why, ...)
    if why then
        TriggerClientEvent("raven_radiolist:answer", playerId, number, notice.pack(why, "error", ...))
    else
        TriggerClientEvent("raven_radiolist:answer", playerId, number, false, ...)
    end
end

--@ A link and an upload give a key back in place of nothing
local function key(value, why)
    if value then
        return nil, value
    end
    return why or "picture_failed"
end

--@ Each gets (playerId, person, ...) and returns why not, with the values for the text
local ACTIONS <const> = {
    open = Hall.open,
    look = Hall.look,
    create = function(playerId, person, frequency, password, lock)
        return Hall.create(playerId, person, { frequency = frequency, password = password, lock = lock == true })
    end,
    enter = Hall.enter,
    change = function(playerId, person, channel, given)
        if type(given) ~= "table" then
            return "refused"
        end
        local lock = given.lock
        if type(lock) ~= "boolean" then
            lock = nil
        end
        return Hall.change(playerId, person, channel, { frequency = given.frequency, password = given.password, lock = lock })
    end,
    delete = Hall.delete,
    picture = function(playerId, _, value)
        local why = RadioFaces.choose(playerId, value)
        return why, not why and RadioFaces.of(playerId) or nil
    end,
    link = function(playerId, _, url)
        return key(RadioFaces.link(playerId, url))
    end,
    ticket = function(playerId, _, bytes)
        return key(RadioFaces.ticket(playerId, bytes))
    end,
}

--@ These may wait for a hook or a site, one at a time for each player
local WAITS <const> = { create = true, enter = true, change = true, delete = true, picture = true, link = true, ticket = true }

RegisterNetEvent("raven_radiolist:ask", function(number, action, ...)
    local playerId = source
    if math.type(number) ~= "integer" or type(action) ~= "string" or not ACTIONS[action] then
        return
    end
    if not maySend(playerId) then
        return answer(playerId, number, "room_slow")
    end
    if WAITS[action] and busy[playerId] then
        return answer(playerId, number, "room_slow")
    end
    local person = Config.FrameworkPerson(playerId)
    if not person then
        return answer(playerId, number, "refused")
    end
    busy[playerId] = WAITS[action] or busy[playerId]
    local out = table.pack(pcall(ACTIONS[action], playerId, person, ...))
    if WAITS[action] then
        busy[playerId] = nil
    end
    if not out[1] then
        Console.error("rooms", "%s of %s failed: %s", action, playerId, tostring(out[2]))
        return answer(playerId, number, "refused")
    end
    answer(playerId, number, table.unpack(out, 2, out.n))
end)

--@ No answer, and never too early
RegisterNetEvent("raven_radiolist:closed", function()
    Hall.close(source)
end)

--@ Only the last one before the next round goes out, so it needs no limit
RegisterNetEvent("raven_radiolist:quiet", function(value)
    Hall.setFlags(source, value)
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    buckets[playerId], busy[playerId] = nil, nil
end)
