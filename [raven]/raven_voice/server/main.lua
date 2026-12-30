--@ Not sent to players, and gone with the process
local SEATS <const>, AWAY <const> = "raven_voice_seats", "raven_voice_away"
local MINE <const> = "raven_voice_audio"
local OTHER <const> = "pma-voice"

RegisterNetEvent("raven_voice:ready", function()
    local id = source
    if VoicePlayers.seat(id) then
        VoiceRadio.ready(id)
        VoiceCalls.ready(id)
        VoiceMute.ready(id)
    end
end)

--@ The sound of the voices, at once, so nobody who joins right after the start gets another one
local function audio()
    local wanted = VoiceSettings.audio(Config.Audio, Voice.convar, Voice.convar(MINE))
    if wanted.clear then
        SetConvarReplicated(wanted.clear, "false")
    end
    if wanted.set then
        SetConvarReplicated(wanted.set, "true")
    end
    SetConvar(MINE, wanted.set or "")
end

local function restore()
    local text, away = GetConvar(SEATS, ""), GetConvar(AWAY, "")
    SetConvar(SEATS, "")
    SetConvar(AWAY, "")
    if away ~= "" then
        local ok, list = pcall(json.decode, away)
        VoiceMute.setAway(ok and list)
    end
    if text == "" then
        return
    end
    local ok, rows = pcall(json.decode, text)
    local highest = Voice.settings.limits.highest
    for _, seat in ipairs(VoiceSeats.unpack(ok and rows, VoicePlayers.here, os.time(), function(value)
        return VoiceWish.channel(value, highest)
    end)) do
        VoiceRadio.restore(seat.id, seat.radio)
        VoiceCalls.restore(seat.id, seat.call)
        VoiceMute.restore(seat.id, seat.seconds)
    end
end

Voice.onStop(function()
    local rows = VoiceSeats.pack(VoiceRadio.everyone(), VoiceCalls.everyone(), VoiceMute.everyone())
    SetConvar(SEATS, #rows > 0 and json.encode(rows) or "")
    local away = VoiceMute.away()
    SetConvar(AWAY, next(away) and json.encode(away) or "")
end)

--@ Whether the folder of the other voice resource is on this server. GetResourceState would answer for this one, which provides the name
local function otherFolder()
    for i = 0, GetNumResources() - 1 do
        if GetResourceByFindIndex(i) == OTHER then
            return true
        end
    end
    return false
end

local warned = false

--@ Every resource that answers for an export of the other one is asked, so two answers are two voice resources
local function warnTwo()
    local answers = 0
    TriggerEvent(("__cfx_export_%s_isValidPlayer"):format(OTHER), function()
        answers = answers + 1
    end)
    if answers > 1 and not warned then
        warned = true
        Console.error("start", "%s runs too. Two voice resources fight over the same microphones: take one of them out of server.cfg", OTHER)
    end
    return answers > 1
end

AddEventHandler("onServerResourceStart", function(resource)
    if resource == OTHER and not Voice.telling then
        warnTwo()
    end
end)

if Voice.settings.external.refuseJoins then
    AddEventHandler("playerConnecting", function(_, _, deferrals)
        deferrals.defer()
        Wait(0)
        deferrals.done("This server only carries voices, nobody can play on it.")
    end)
end

audio()
local here = VoicePlayers.each()
for i = 1, #here do
    VoicePlayers.seat(here[i])
end
restore()
for i = 1, #here do
    if VoicePlayers.here(here[i]) then
        VoicePlayers.settle(here[i])
    end
end

if not warnTwo() and otherFolder() then
    Console.warning("start", "The folder %s is still on this server. raven_voice answers to its name, so take the folder out", OTHER)
end

Console.loaded(#Voice.ranges, "ranges")
