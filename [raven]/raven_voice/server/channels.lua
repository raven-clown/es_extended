VoiceChannels = {}

--@ What the radio and calls have in common: who asks, who may, who is told

local pack <const> = msgpack.pack_args

local function sendTo(ids, event, ...)
    local payload = pack(...)
    local size = #payload
    for i = 1, #ids do
        TriggerClientEventInternal(event, ids[i], payload, size)
    end
end

local function whoIs(id)
    return ("%s (id %d)"):format(GetPlayerName(id) or "?", id)
end

---@param kind table
---   number    what the client knows it by, 1 is the radio and 2 calls
---   feature   its switch in Config.Features
---   decides   its switch in Config.ServerDecides
---   state     the state of a player that holds the number
---   refused   event for a player who may not come in and is on nothing now
---   told      event of raven_voice
---   will, done  its hooks
---   may       fn(id, channel) the checks other scripts added
---   names     fn(ids) names that go along, or nil. It never waits, the messages would change places
---   prepare   fn(id) before somebody comes in, it can wait
---   moved     fn(id) after somebody is on another channel
---@return table
function VoiceChannels.new(kind)
    local self = {}
    local newest, scheduled, warned = {}, false, {}

    local rooms = VoiceRooms.new({
        list = function(id, channel, ids, loud)
            TriggerClientEvent("raven_voice:list", id, kind.number, channel, ids, loud, kind.names and kind.names(ids))
        end,
        change = function(ids, came, left)
            sendTo(ids, "raven_voice:change", kind.number, came, left, kind.names and #came > 0 and kind.names(came) or nil)
        end,
        off = function(id)
            TriggerClientEvent("raven_voice:off", id, kind.number)
        end,
        talk = function(ids, who, on)
            sendTo(ids, "pma-voice:setTalkingOnRadio", who, on)
        end,
    })

    local pace = VoiceWish.pace(Voice.settings.limits.channel, SetTimeout, GetGameTimer)

    local function flushSoon()
        if scheduled or not rooms.waiting() then
            return
        end
        scheduled = true
        SetTimeout(Voice.settings.update, function()
            scheduled = false
            rooms.flush()
        end)
    end

    local function move(id, channel, on)
        local changed, before = rooms.put(id, channel)
        if not changed then
            return
        end
        if on ~= false then
            Player(id).state:set(kind.state, channel, true)
        end
        Voice.debug(4, "%s %s: %s to %s", kind.feature, id, before, channel)
        if kind.moved then
            kind.moved(id)
        end
        flushSoon()
        RavenHooks.run(kind.done, id, channel, before)
        TriggerEvent(kind.told, id, channel, before)
    end

    local function on()
        return Voice.settings.features[kind.feature]
    end

    ---@param value any
    ---@param by? string the resource that asks, nil for the player's own game
    ---@return boolean done
    local function set(id, value, by)
        if not on() then
            return false
        end
        local channel = VoiceWish.channel(value, Voice.settings.limits.highest)
        if not channel then
            if by then
                error(("the channel has to be a number from 0 to %s, got %s"):format(Voice.settings.limits.highest, tostring(value)), 3)
            end
            return false
        end
        if not VoicePlayers.seat(id) then
            return false
        end
        --@ With Config.ServerDecides a game never gets in the way of a move the server is still checking
        local bound = not by and Voice.settings.decides[kind.feature]
        local mine, before = {}, rooms.at(id)
        if not bound then
            newest[id] = mine
        end
        if channel == 0 then
            move(id, 0)
            return true
        end
        if channel == before then
            if not kind.may or kind.may(id, channel) then
                return true
            end
            --@ They lost the right to the channel they are on
            if rooms.at(id) == channel and (bound or newest[id] == mine) then
                move(id, 0)
                if kind.refused then
                    TriggerClientEvent(kind.refused, id)
                end
            end
            return false
        end
        if bound then
            TriggerClientEvent("raven_voice:refused", id, kind.number, channel)
            if not warned[id] then
                warned[id] = true
                Console.each("warning", kind.feature, "The game of %s asked for channel %s, with Config.ServerDecides only the server puts players on one", whoIs(id), channel)
            end
            return false
        end
        local may = RavenHooks.allow(kind.will, id, channel, before) and (not kind.may or kind.may(id, channel))
        if may and kind.prepare then
            kind.prepare(id)
        end
        --@ A check can wait. Somebody who asked for another channel meanwhile, or left, is not moved any more
        if newest[id] ~= mine or not VoicePlayers.here(id) or not on() then
            return false
        end
        if not may then
            move(id, 0)
            if kind.refused then
                TriggerClientEvent(kind.refused, id)
            end
            if not by then
                TriggerClientEvent("raven_voice:refused", id, kind.number, channel)
            end
            return false
        end
        move(id, channel)
        return true
    end

    --@ From an export
    ---@return boolean done
    function self.set(playerId, value)
        local by = GetInvokingResource() or GetCurrentResourceName()
        local id = tonumber(playerId)
        if not id then
            error(("the player has to be a server id, got %s"):format(tostring(playerId)), 3)
        end
        pace.forget(id)
        return set(id, value, by)
    end

    --@ From the player's own game
    function self.ask(id, value)
        if on() and VoicePlayers.seat(id) then
            pace.ask(id, value, function(wish)
                if VoicePlayers.here(id) then
                    set(id, wish)
                end
            end)
        end
    end

    --@ After a restart, everybody was allowed in before it
    function self.restore(id, channel)
        if on() and channel ~= 0 and VoicePlayers.seat(id) then
            if kind.prepare then
                CreateThread(function()
                    kind.prepare(id)
                end)
            end
            move(id, channel)
        end
    end

    function self.ready(id)
        if on() then
            rooms.ready(id)
        end
    end

    function self.at(id)
        return rooms.at(id)
    end

    self.talk = rooms.talk
    self.talking = rooms.talking
    self.members = rooms.members
    self.everyone = rooms.everyone

    VoicePlayers.guard(kind.state, rooms.at)

    VoicePlayers.onLeave(function(id)
        newest[id], warned[id] = nil, nil
        pace.leave(id)
        local before = rooms.leave(id)
        if before ~= 0 then
            flushSoon()
            RavenHooks.run(kind.done, id, 0, before)
            TriggerEvent(kind.told, id, 0, before)
        end
    end)

    Voice.onSettings(function()
        if not on() then
            local ids = {}
            for id in pairs(rooms.everyone()) do
                ids[#ids + 1] = id
            end
            for i = 1, #ids do
                move(ids[i], 0)
            end
        end
    end)

    return self
end
