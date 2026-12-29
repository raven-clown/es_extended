VoiceTargets = {}

--@ Who gets the voice of this player. Everybody sits in a voice channel of their own: people near by and in the call are reached
--@ through their channel, the radio through the players themselves

--@ raven_phone and other scripts add players to the first one as well, so nothing here ever empties it while it is in use
local TARGET <const>, SILENT <const> = 1, 2
--@ Above every channel a player can have
local ABOVE <const> = 65535

local me <const> = Voice.me
local connected, round = false, 0
--@ The channel of setVoiceState, nil for the usual one
local fixed = nil
local muted = false

local channels = VoiceReach.new(function(channel)
    MumbleAddVoiceTargetChannel(TARGET, channel)
end, function(channel)
    MumbleRemoveVoiceTargetChannel(TARGET, channel)
end)

local players = VoiceReach.new(function(id)
    MumbleAddVoiceTargetPlayerByServerId(TARGET, id)
end, function(id)
    MumbleRemoveVoiceTargetPlayerByServerId(TARGET, id)
end)

local ears = VoiceReach.new(function(channel)
    MumbleAddVoiceChannelListen(channel)
end, function(channel)
    MumbleRemoveVoiceChannelListen(channel)
end)

local here, reach = nil, 0.0

local function usualCheck(player)
    local distance = #(here - GetEntityCoords(GetPlayerPed(player)))
    return distance < reach, distance
end

local check, checkOwner = usualCheck, nil
local listenAlways = false

local function own()
    local number = LocalPlayer.state.assignedChannel
    return number and number > 0 and number or nil
end

local function wantChannel(list, id)
    local channel = MumbleGetVoiceChannelFromServerId(id)
    if channel and channel ~= -1 then
        list.want(channel)
    end
end

--@ People who are watched from a camera or in spectate mode are heard as well
local function listens()
    if not Voice.settings.features.spectate then
        return false
    end
    if listenAlways then
        return true
    end
    local watching = NetworkIsInSpectatorMode()
    if watching and watching ~= 0 then
        return true
    end
    return Voice.settings.listenOnCamera and GetRenderingCam() ~= -1
end

local function near(list, active)
    here = GetEntityCoords(PlayerPedId())
    reach = MumbleGetTalkerProximity()
    if Voice.settings.native then
        reach = reach * 3
    end
    for i = 1, #active do
        local player = active[i]
        local id = GetPlayerServerId(player)
        if id ~= me then
            local ok, hears = pcall(check, player)
            if not ok then
                --@ The script behind it is gone or has a mistake in it
                check, checkOwner = usualCheck, nil
                hears = usualCheck(player)
            end
            if hears then
                wantChannel(list, id)
            end
        end
    end
end

--@ The own channel this player listens to, nil before that
local listening = nil

local function listenOwn(channel)
    if listening and listening ~= channel then
        MumbleRemoveVoiceChannelListen(listening)
    end
    listening = channel
    MumbleAddVoiceChannelListen(channel)
end

local function look()
    local mine = own()
    if not mine then
        return
    end
    round = round + 1
    if round >= Voice.settings.rewriteEvery then
        round = 0
        MumbleClearVoiceTargetChannels(TARGET)
        channels.lost()
        listenOwn(mine)
    end
    local active = GetActivePlayers()
    if not LocalPlayer.state.disableProximity then
        channels.want(mine)
        for id in pairs(Voice.inCall) do
            if id ~= me then
                wantChannel(channels, id)
            end
        end
        near(channels, active)
    end
    channels.settle()
    if listens() then
        for i = 1, #active do
            local id = GetPlayerServerId(active[i])
            if id ~= me then
                wantChannel(ears, id)
            end
        end
    end
    ears.settle()
end

--@ Who hears this player on the radio, everybody on it while the key is held
function VoiceTargets.radio(talking)
    if talking then
        for id in pairs(Voice.onRadio) do
            if id ~= me then
                players.want(id)
            end
        end
    end
    players.settle()
end

--@ Somebody who came to the call is reached at once and not with the next look
function VoiceTargets.soon()
    if connected and not fixed then
        look()
    end
end

function VoiceTargets.setMuted(on)
    muted = on
    if on then
        MumbleClearVoiceTarget(SILENT)
    end
    MumbleSetVoiceTarget(on and SILENT or TARGET)
end

local turn = 0

--@ Sits this player in their channel. Runs again after every connection to a voice server
---@param new boolean|nil true: this voice server knows nothing of what was told before
local function sit(new)
    turn = turn + 1
    local mine = turn
    connected = false
    if new then
        ears.lost()
        listening = nil
    end
    local waited = 0
    while not fixed and not own() do
        --@ The server gives the number out while the player joins
        Wait(100)
        waited = waited + 100
        if turn ~= mine then
            return
        end
        if waited == 10000 then
            Voice.debug(1, "no voice channel from the server yet")
        end
    end
    VoiceRange.apply()
    MumbleClearVoiceTarget(TARGET)
    channels.lost()
    players.lost()
    --@ Who is still watched is wanted again with the next look
    ears.settle()
    VoiceTargets.setMuted(muted)
    while true do
        local channel = fixed or own()
        MumbleSetVoiceChannel(channel)
        if MumbleGetVoiceChannelFromServerId(me) == channel then
            break
        end
        Wait(100)
        if turn ~= mine then
            return
        end
    end
    connected, round = true, 0
    Voice.hear.again()
    if fixed then
        MumbleAddVoiceTargetChannel(TARGET, fixed)
    else
        listenOwn(own())
        look()
    end
    VoiceTargets.radio(VoiceTalk.active())
end

AddEventHandler("mumbleConnected", function(address, again)
    Voice.debug(1, "connected to the voice server%s%s", again and " again" or "", GetConvarInt("voice_hideEndpoints", 1) == 0 and (" " .. tostring(address)) or "")
    sit(true)
end)

AddEventHandler("mumbleDisconnected", function()
    connected, turn = false, turn + 1
    Voice.debug(1, "the voice server is gone")
end)

AddStateBagChangeHandler("assignedChannel", ("player:%s"):format(me), function(_, _, value)
    if value and connected and not fixed then
        --@ The state has the new number after this handler
        SetTimeout(0, sit)
    end
end)

--@ The numbers are given out again after a restart, an old one can belong to somebody else then
Voice.onStop(function()
    ears.settle()
    if listening then
        MumbleRemoveVoiceChannelListen(listening)
    end
end)

local function isConnected()
    local answer = MumbleIsConnected()
    return answer and answer ~= 0
end

--@ Once, when everything is loaded
function VoiceTargets.start()
    if isConnected() then
        sit()
    end
    local talking = nil
    while true do
        Wait(Voice.settings.refresh)
        if connected then
            if not fixed then
                look()
            end
            local answer = MumbleIsPlayerTalking(PlayerId())
            local now = answer and answer ~= 0 or false
            if now ~= talking then
                talking = now
                VoicePage.set({ talking = now })
            end
        end
    end
end

--@ "channel" puts everybody with the same number together, wherever they are. "proximity" is the usual way
Voice.export("setVoiceState", function(state, channel)
    if state == "channel" then
        if type(channel) ~= "number" then
            error(("the channel has to be a number, got %s"):format(type(channel)))
        end
        fixed = math.floor(channel) + ABOVE
    elseif state == "proximity" then
        fixed = nil
    else
        error(("the state is \"proximity\" or \"channel\", got %s"):format(tostring(state)))
    end
    if isConnected() then
        sit()
    end
end)

--@ hears(player) decides who is near enough, player is the local number of a player
Voice.export("overrideProximityCheck", function(hears)
    check, checkOwner = hears or usualCheck, hears and GetInvokingResource() or nil
end)

Voice.export("resetProximityCheck", function()
    check, checkOwner = usualCheck, nil
end)

AddEventHandler("onClientResourceStop", function(resource)
    if checkOwner and checkOwner == resource then
        check, checkOwner = usualCheck, nil
    end
end)

Voice.export("setListenerOverride", function(on)
    if type(on) ~= "boolean" then
        error("true or false is needed")
    end
    listenAlways = on
end)

--@ A voice server on another machine, "" and 0 is the one of this server

local address, port = "", 0

local function connect()
    local external = Voice.settings.external
    if external.address ~= address or external.port ~= port then
        address, port = external.address, external.port
        MumbleSetServerAddress(address, port)
    end
end

Voice.onSettings(connect)
connect()
