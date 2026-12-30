--@ { [channel] = { ask = fn(playerId), owner = resource } }
local checks = {}
local nameGetter, nameOwner = nil, nil

local function isFunction(value)
    return type(value) == "function" or type(value) == "table" and value.__cfx_functionReference ~= nil
end

local function may(id, channel)
    local check = checks[channel]
    if not check then
        return true
    end
    local ok, answer = pcall(check.ask, id)
    if not ok then
        Console.each("error", "radio", "The check %s added to channel %s failed, nobody comes in: %s", check.owner, channel, tostring(answer))
        return false
    end
    return answer and true or false
end

local function nameOf(id)
    if nameGetter then
        local ok, name = pcall(nameGetter, id)
        if ok and type(name) == "string" then
            return name
        end
    end
    return tostring(RavenHooks.ask("RadioName", GetPlayerName(id) or "", id))
end

--@ { [playerId] = name } as it was when they came to their channel
local names = {}
local pace = VoiceWish.pace(Voice.settings.limits.talk, SetTimeout, GetGameTimer)

VoiceRadio = VoiceChannels.new({
    number = 1,
    feature = "radio",
    state = "radioChannel",
    refused = "pma-voice:radioChangeRejected",
    told = "raven_voice:radio",
    will = "WillJoinRadio",
    done = "JoinedRadio",
    may = may,
    names = function(ids)
        if not Voice.settings.features.names then
            return nil
        end
        local list = {}
        for i = 1, #ids do
            list[i] = names[ids[i]] or GetPlayerName(ids[i]) or ""
        end
        return list
    end,
    prepare = function(id)
        if Voice.settings.features.names then
            local name = nameOf(id)
            names[id] = VoicePlayers.here(id) and name or nil
        end
    end,
    --@ What they still wanted to say belongs to the channel before
    moved = pace.forget,
})

RegisterNetEvent("pma-voice:setPlayerRadio", function(channel)
    VoiceRadio.ask(source, channel)
end)

local function talk(id, on)
    if on and (not Voice.settings.features.radio or VoiceMute.has(id)) then
        return
    end
    VoiceRadio.talk(id, on)
end

RegisterNetEvent("pma-voice:setTalkingOnRadio", function(on)
    local id = source
    if VoiceRadio.at(id) ~= 0 then
        pace.ask(id, on == true, function(wish)
            talk(id, wish)
        end)
    end
end)

VoicePlayers.onLeave(function(id)
    pace.leave(id)
    names[id] = nil
end)

Voice.export("setPlayerRadio", VoiceRadio.set)

--@ { [playerId] = talking } of everybody on the channel
Voice.export("getPlayersInRadioChannel", VoiceRadio.members)
Voice.export("GetPlayersInRadioChannel", VoiceRadio.members)

---@return number 0 for none
exports("getRadioChannel", function(playerId)
    return VoiceRadio.at(tonumber(playerId))
end)

--@ ask(playerId) before anybody comes to this channel, false keeps them out. One check for each channel
Voice.export("addChannelCheck", function(channel, ask)
    if type(channel) ~= "number" then
        error(("the channel has to be a number, got %s"):format(type(channel)))
    end
    if not isFunction(ask) then
        error(("the check has to be a function, got %s"):format(type(ask)))
    end
    checks[math.tointeger(channel) or channel] = { ask = ask, owner = GetInvokingResource() or GetCurrentResourceName() }
end)

Voice.export("removeChannelCheck", function(channel)
    if type(channel) ~= "number" then
        error(("the channel has to be a number, got %s"):format(type(channel)))
    end
    checks[math.tointeger(channel) or channel] = nil
end)

--@ The first value is not used, pma-voice has it too
Voice.export("overrideRadioNameGetter", function(_, getter)
    if not isFunction(getter) then
        error(("the getter has to be a function, got %s"):format(type(getter)))
    end
    nameGetter, nameOwner = getter, GetInvokingResource()
end)

AddEventHandler("onResourceStop", function(resource)
    for channel, check in pairs(checks) do
        if check.owner == resource then
            checks[channel] = nil
        end
    end
    if nameOwner == resource then
        nameGetter, nameOwner = nil, nil
    end
end)
