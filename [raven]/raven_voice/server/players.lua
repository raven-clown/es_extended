VoicePlayers = {}

--@ The highest number of a voice channel. The ones above belong to setVoiceState, which adds 65535
local LAST <const> = 65534
local SWEEP_MS <const> = 60000

local pool = VoicePool.new(LAST)
--@ { [playerId] = true } for everybody who left. Another script may still ask for them while they are on their way out
local gone = {}
local leaving, full = {}, false

--@ What a player's game may not write about itself: { [state] = fn(playerId) with the right value }
local guarded = {}

local function exists(id)
    return DoesPlayerExist(id) and true or false
end

--@ Gives a player their voice channel and the states other scripts read
---@return boolean here
function VoicePlayers.seat(id)
    if pool.of(id) then
        return true
    end
    if gone[id] or not exists(id) then
        return false
    end
    local number = pool.give(id)
    if not number then
        if not full then
            full = true
            Console.error("channels", "All %d voice channels are taken, %s (id %d) has no voice", LAST, GetPlayerName(id) or "?", id)
        end
        return false
    end
    full = false
    local state, volume = Player(id).state, Voice.settings.volume
    if not state.pmaVoiceInit then
        state:set("radio", volume.radio, true)
        state:set("call", volume.call, true)
        state:set("submix", nil, true)
        state:set("proximity", {}, true)
        state:set("voiceIntent", "speech", true)
        state:set("callChannel", 0, true)
        state:set("radioChannel", 0, true)
        state:set("pmaVoiceInit", true, false)
    end
    state:set("assignedChannel", number, true)
    Voice.debug(4, "%s sits in voice channel %s", id, number)
    return true
end

--@ fn(playerId) when somebody leaves the server
function VoicePlayers.onLeave(fn)
    leaving[#leaving + 1] = fn
end

local function leave(id)
    gone[id] = true
    for i = 1, #leaving do
        leaving[i](id)
    end
    pool.back(id)
end

---@return boolean
function VoicePlayers.here(id)
    return pool.of(id) ~= nil
end

function VoicePlayers.each()
    local ids = {}
    for _, id in ipairs(GetPlayers()) do
        ids[#ids + 1] = tonumber(id)
    end
    return ids
end

--@ Keeps a state what the server says. A game that writes another value into it gets the right one back
---@param key string
---@param truth fun(id: integer): any
function VoicePlayers.guard(key, truth)
    guarded[key] = truth
    local busy, warned = {}, {}
    AddStateBagChangeHandler(key, "", function(bag, _, value)
        local id = tonumber(bag:match("^player:(%d+)$"))
        if not id or busy[id] or not pool.of(id) or value == truth(id) then
            return
        end
        busy[id] = true
        SetTimeout(500, function()
            busy[id] = nil
            if not pool.of(id) then
                warned[id] = nil
                return
            end
            local right, state = truth(id), Player(id).state
            if state[key] ~= right then
                state:set(key, right, true)
                if not warned[id] then
                    warned[id] = true
                    Console.each("warning", "state", "The game of %s (id %d) wrote %s into %s, it is %s again", GetPlayerName(id) or "?", id, tostring(value), key, tostring(right))
                end
            end
        end)
    end)
end

VoicePlayers.guard("assignedChannel", pool.of)

--@ After a restart, what the states still say from before is put right where it is not true any more
function VoicePlayers.settle(id)
    local state = Player(id).state
    for key, truth in pairs(guarded) do
        local right = truth(id)
        if state[key] ~= right then
            state:set(key, right, true)
        end
    end
end

AddEventHandler("playerJoining", function()
    local id = tonumber(source)
    gone[id] = nil
    VoicePlayers.seat(id)
end)

AddEventHandler("playerDropped", function()
    leave(tonumber(source))
end)

--@ Everybody who left without the server saying so
CreateThread(function()
    while true do
        Wait(SWEEP_MS)
        for id in pairs(gone) do
            if not exists(id) then
                gone[id] = nil
            end
        end
        for _, id in ipairs(pool.sweep(exists)) do
            leave(id)
            gone[id] = nil
        end
    end
end)

--@ nil for somebody who is not here, or a table with what they are on, like the one of pma-voice
Voice.export("isValidPlayer", function(playerId)
    local id = tonumber(playerId)
    if not id or not pool.of(id) then
        return nil
    end
    return { radio = VoiceRadio.at(id), call = VoiceCalls.at(id), lastRadio = 0, lastCall = 0 }
end)

exports("getVoiceChannel", function(playerId)
    return pool.of(tonumber(playerId))
end)
