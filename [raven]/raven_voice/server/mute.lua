VoiceMute = {}

--@ A timer can not be longer than 24 days
local LONGEST <const> = 2000000
local CONNECTS <const> = 5000

--@ { [playerId] = the second it ends }, and which timer counts
local ends, timers = {}, {}
--@ { [license] = the second it ends } of players who left while they were muted, it goes on when they come back
local away = {}

local function licenseOf(id)
    return GetPlayerIdentifierByType(id, "license")
end

function VoiceMute.has(id)
    return ends[id] ~= nil
end

function VoiceMute.everyone()
    return ends
end

local apply

local function wait(id, mine)
    SetTimeout(math.max(1, math.min(ends[id] - os.time(), LONGEST)) * 1000, function()
        if timers[id] ~= mine or not VoicePlayers.here(id) then
            return
        end
        if os.time() < ends[id] then
            return wait(id, mine)
        end
        apply(id, false, 0, 0)
        TriggerClientEvent("raven_voice:staffMute", id, false, 0)
    end)
end

function apply(id, muted, seconds, by)
    ends[id] = muted and os.time() + seconds or nil
    local mine = {}
    timers[id] = mine
    MumbleSetPlayerMuted(id, muted)
    Player(id).state:set("muted", muted, true)
    if muted then
        VoiceRadio.talk(id, false)
        wait(id, mine)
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
    if not VoicePlayers.here(id) or not RavenHooks.allow("WillMutePlayer", id, muted, seconds, by) or not VoicePlayers.here(id) then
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

--@ The game of this player listens now
function VoiceMute.ready(id)
    if not ends[id] then
        return
    end
    TriggerClientEvent("raven_voice:staffMute", id, true, math.max(1, ends[id] - os.time()))
    --@ The voice server may not have known them yet when they came back
    SetTimeout(CONNECTS, function()
        if ends[id] then
            MumbleSetPlayerMuted(id, true)
        end
    end)
end

---@return table { [license] = the second it ends }
function VoiceMute.away()
    local now = os.time()
    for license, till in pairs(away) do
        if till <= now then
            away[license] = nil
        end
    end
    return away
end

---@param list any what away gave, read back from text
function VoiceMute.setAway(list)
    for license, till in pairs(type(list) == "table" and list or {}) do
        away[tostring(license)] = tonumber(till)
    end
end

VoicePlayers.onLeave(function(id)
    local license = ends[id] and licenseOf(id)
    if license then
        VoiceMute.away()[license] = ends[id]
    end
    ends[id], timers[id] = nil, nil
end)

--@ After server/players.lua gave them their voice channel
AddEventHandler("playerJoining", function()
    local id = tonumber(source)
    local license = next(away) and licenseOf(id)
    local till = license and VoiceMute.away()[license]
    if till and VoicePlayers.here(id) then
        away[license] = nil
        apply(id, true, till - os.time(), 0)
    end
end)

--@ nil for somebody who was never muted, their state does not have it then
VoicePlayers.guard("muted", function(id)
    if ends[id] then
        return true
    end
    if Player(id).state.muted ~= nil then
        return false
    end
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
