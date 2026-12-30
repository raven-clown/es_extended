VoiceTalk = {}

local me <const> = Voice.me
local PUSH_TO_TALK <const> = 249
--@ Between two questions to CanTalk while the key is held
local ASK_MS <const> = 200

local channel = 0
local pressed = false
local names = {}
local noAnimation = false
--@ The text of the channel, asked once for each
local written = { channel = 0, text = "" }
local animation = { dict = Config.Animation.dict, name = Config.Animation.name }

function VoiceTalk.active()
    return pressed
end

local function show()
    if written.channel ~= channel then
        written.channel, written.text = channel, channel > 0 and tostring(RavenHooks.ask("ChannelText", channel, channel)) or ""
    end
    VoicePage.set({ radio = Voice.radioWorks() and channel or 0, radioText = written.text, sending = pressed })
end

--@ Talking

local function animates()
    return Voice.settings.features.animation and not noAnimation
        and (Voice.settings.inVehicles or not IsPedInAnyVehicle(PlayerPedId(), false))
end

local function release()
    if not pressed then
        return
    end
    pressed = false
    VoiceTargets.radio(false)
    TriggerServerEvent("pma-voice:setTalkingOnRadio", false)
    --@ The server does not send it back to who talks, scripts wait for it
    TriggerEvent("pma-voice:setTalkingOnRadio", me, false)
    TriggerEvent("pma-voice:radioActive", false)
    LocalPlayer.state:set("radioActive", false, true)
    VoicePage.click(false)
    show()
end

local function mayTalk()
    return channel > 0 and Voice.radioWorks() and RavenHooks.allow("CanTalk", channel)
end

--@ Holds push to talk down and the hand at the shoulder until the key is let go
local function hold(moves)
    local dict, name = animation.dict, animation.name
    if moves then
        RequestAnimDict(dict)
    end
    local ask = GetGameTimer() + ASK_MS
    while pressed do
        local ped = PlayerPedId()
        local time = GetGameTimer()
        if time >= ask then
            ask = time + ASK_MS
            if not mayTalk() then
                release()
                break
            end
        end
        if Voice.settings.stopWhenShooting and IsPedShooting(ped) then
            release()
            break
        end
        if moves and HasAnimDictLoaded(dict) and not IsEntityPlayingAnim(ped, dict, name, 3) then
            TaskPlayAnim(ped, dict, name, 8.0, 2.0, -1, 50, 2.0, false, false, false)
        end
        for group = 0, 2 do
            SetControlNormal(group, PUSH_TO_TALK, 1.0)
        end
        Wait(0)
    end
    if moves then
        StopAnimTask(PlayerPedId(), dict, name, -4.0)
        RemoveAnimDict(dict)
    end
end

RegisterCommand("+radiotalk", function()
    if pressed or channel <= 0 or not Voice.radioWorks() then
        return
    end
    if VoiceOwn.muted() then
        return Voice.say("radio_muted", "error")
    end
    if not mayTalk() then
        return
    end
    pressed = true
    VoiceTargets.radio(true)
    TriggerServerEvent("pma-voice:setTalkingOnRadio", true)
    TriggerEvent("pma-voice:setTalkingOnRadio", me, true)
    VoicePage.click(true)
    show()
    CreateThread(function()
        --@ Let go again in the same moment
        if not pressed then
            return
        end
        TriggerEvent("pma-voice:radioActive", true)
        LocalPlayer.state:set("radioActive", true, true)
        hold(animates())
    end)
end, false)

RegisterCommand("-radiotalk", release, false)
if Voice.settings.features.radio then
    RegisterKeyMapping("+radiotalk", Config.Locale.key_radio, "keyboard", Voice.settings.keys.radio)
end

VoiceTalk.release = release

--@ The channel

local function setChannel(value)
    if channel == value then
        return
    end
    channel = value
    show()
    TriggerEvent("pma-voice:clSetPlayerRadio", value)
    TriggerEvent("raven_voice:radio", value)
end

local function forgetAll()
    local before = Voice.onRadio
    Voice.onRadio, names = {}, {}
    Voice.refreshAll(before)
end

VoiceTalk.net = {}

function VoiceTalk.net.list(number, ids, loud, given)
    release()
    forgetAll()
    for i = 1, #ids do
        Voice.onRadio[ids[i]] = false
        names[ids[i]] = given and given[i]
    end
    for i = 1, #loud do
        Voice.onRadio[loud[i]] = true
    end
    Voice.refreshAll(Voice.onRadio)
    setChannel(number)
    TriggerEvent("pma-voice:syncRadioData", Voice.onRadio, names[me])
end

function VoiceTalk.net.change(came, left, given)
    for i = 1, #left do
        local id = left[i]
        Voice.onRadio[id], names[id] = nil, nil
        Voice.refresh(id)
        TriggerEvent("pma-voice:removePlayerFromRadio", id)
    end
    for i = 1, #came do
        local id = came[i]
        Voice.onRadio[id], names[id] = false, given and given[i]
        Voice.refresh(id)
        TriggerEvent("pma-voice:addPlayerToRadio", id, given and given[i])
    end
    VoiceTargets.radio(pressed)
end

function VoiceTalk.net.off()
    release()
    forgetAll()
    setChannel(0)
    TriggerEvent("pma-voice:removePlayerFromRadio", me)
end

--@ Somebody else begins or stops to talk
RegisterNetEvent("pma-voice:setTalkingOnRadio", function(id, on)
    on = on and true or false
    if Voice.onRadio[id] == nil or Voice.onRadio[id] == on then
        return
    end
    Voice.onRadio[id] = on
    Voice.refresh(id)
    if id ~= me and Voice.radioWorks() and not Voice.isOff(id) then
        VoicePage.click(on)
    end
end)

local function ask(value)
    if not Voice.settings.features.radio then
        return
    end
    local number = tonumber(value)
    if not number then
        error(("the channel has to be a number, got %s"):format(type(value)), 3)
    end
    TriggerServerEvent("pma-voice:setPlayerRadio", number)
end

Voice.export("setRadioChannel", ask)
Voice.export("SetRadioChannel", ask)
--@ Nothing is no mistake here
Voice.export("addPlayerToRadio", function(value)
    if tonumber(value) then
        ask(value)
    end
end)
Voice.export("removePlayerFromRadio", function()
    ask(0)
end)

---@return number 0 for none
exports("getRadioChannel", function()
    return channel
end)

--@ { [playerId] = talking }
exports("getRadioMembers", function()
    return Voice.onRadio
end)

--@ What scripts can turn off

local function radioChanged()
    if not Voice.radioWorks() then
        release()
    end
    Voice.refreshAll(Voice.onRadio)
    show()
end

local function setProperty(name, value)
    local on = value and value ~= "false" and true or false
    if name == "radioEnabled" then
        Voice.radioOn = on
        radioChanged()
    elseif name == "micClicks" then
        VoicePage.setClicks(on)
    end
end

Voice.export("setVoiceProperty", setProperty)
Voice.export("SetMumbleProperty", setProperty)
Voice.export("SetTokoProperty", setProperty)

local function bits()
    return math.tointeger(LocalPlayer.state.disableRadio) or 0
end

--@ Each script takes a bit of its own (1, 2, 4, 8 ...), the radio works again when all of them are gone
Voice.export("addRadioDisableBit", function(bit)
    LocalPlayer.state:set("disableRadio", bits() | bit, true)
end)

Voice.export("removeRadioDisableBit", function(bit)
    LocalPlayer.state:set("disableRadio", bits() & ~bit, true)
end)

AddStateBagChangeHandler("disableRadio", ("player:%s"):format(me), function()
    --@ The state has the new value after this handler
    SetTimeout(0, radioChanged)
end)

Voice.onSettings(radioChanged)

--@ The movement

Voice.export("toggleRadioAnim", function()
    noAnimation = not noAnimation
    TriggerEvent("pma-voice:toggleRadioAnim", noAnimation)
end)

Voice.export("setDisableRadioAnim", function(disabled)
    noAnimation = disabled and true or false
end)

--@ true while it is turned off, as in pma-voice
Voice.export("getRadioAnimState", function()
    return noAnimation
end)

Voice.export("setRadioTalkAnim", function(dict, name)
    if type(dict) ~= "string" or type(name) ~= "string" then
        error("the dictionary and the name of the movement are needed")
    end
    if not DoesAnimDictExist(dict) then
        error(("there is no dictionary %s"):format(dict))
    end
    animation.dict, animation.name = dict, name
end)

if not LocalPlayer.state.disableRadio then
    LocalPlayer.state:set("disableRadio", 0, true)
end

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        release()
        StopAnimTask(PlayerPedId(), animation.dict, animation.name, -4.0)
    end
end)
