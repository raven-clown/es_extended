VoiceMute = {}

--@ { [playerId] = the second it ends }, and which timer counts
local ends, timers = {}, {}

function VoiceMute.has(id)
    return ends[id] ~= nil
end

function VoiceMute.everyone()
    return ends
end

local function apply(id, muted, seconds, by)
    ends[id] = muted and os.time() + seconds or nil
    local mine = {}
    timers[id] = mine
    MumbleSetPlayerMuted(id, muted)
    Player(id).state:set("muted", muted, true)
    if muted then
        VoiceRadio.talk(id, false)
        --@ A timer can not be longer than 24 days
        SetTimeout(math.min(seconds, 2000000) * 1000, function()
            if timers[id] == mine and VoicePlayers.here(id) then
                apply(id, false, 0, 0)
                TriggerClientEvent("raven_voice:staffMute", id, false, 0)
            end
        end)
    end
    RavenHooks.run("MutedPlayer", id, muted, seconds, by)
    TriggerEvent("raven_voice:staffMute", id, muted, seconds, by)
end

---@param id integer
---@param muted boolean
---@param seconds integer
---@param by integer
---@return boolean done
local function set(id, muted, seconds, by)
    if not VoicePlayers.here(id) or not RavenHooks.allow("WillMutePlayer", id, muted, seconds, by) then
        return false
    end
    apply(id, muted, muted and seconds or 0, by)
    TriggerClientEvent("raven_voice:staffMute", id, muted, seconds)
    --@ For scripts that wait for the event of pma-voice, a log for example
    TriggerEvent("pma-voice:playerMuted", id, by, muted, seconds)
    return true
end

local function secondsOf(value)
    local seconds = math.tointeger(tonumber(value))
    return seconds and seconds > 0 and seconds <= 31536000 and seconds or Voice.settings.muteSeconds
end

--@ After a restart, for the time that was left
function VoiceMute.restore(id, seconds)
    if seconds > 0 and VoicePlayers.here(id) then
        apply(id, true, seconds, 0)
    end
end

VoicePlayers.onLeave(function(id)
    ends[id], timers[id] = nil, nil
end)

RegisterCommand("muteply", function(by, args)
    local id = math.tointeger(tonumber(args[1]))
    if not Voice.settings.features.muteply or not id then
        return
    end
    set(id, not VoiceMute.has(id), secondsOf(args[2]), by)
end, true)

--@ muted false lets them talk again. Nobody's rights are asked, the script decides
exports("mutePlayer", function(playerId, muted, seconds)
    local id = math.tointeger(tonumber(playerId))
    return id ~= nil and set(id, muted ~= false, secondsOf(seconds), 0)
end)

exports("isPlayerMutedByStaff", function(playerId)
    return VoiceMute.has(tonumber(playerId))
end)
