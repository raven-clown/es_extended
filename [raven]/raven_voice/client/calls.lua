VoiceCall = { net = {} }

local me <const> = Voice.me
local channel = 0

local function setChannel(value)
    if channel == value then
        return
    end
    channel = value
    VoicePage.set({ call = value })
    TriggerEvent("pma-voice:clSetPlayerCall", value)
    TriggerEvent("raven_voice:call", value)
end

local function forgetAll()
    local before = Voice.inCall
    Voice.inCall = {}
    Voice.refreshAll(before)
end

function VoiceCall.net.list(number, ids)
    forgetAll()
    for i = 1, #ids do
        Voice.inCall[ids[i]] = true
    end
    Voice.refreshAll(Voice.inCall)
    setChannel(number)
    TriggerEvent("pma-voice:syncCallData", Voice.inCall)
    VoiceTargets.soon()
end

function VoiceCall.net.change(came, left)
    for i = 1, #left do
        Voice.inCall[left[i]] = nil
        Voice.refresh(left[i])
        TriggerEvent("pma-voice:removePlayerFromCall", left[i])
    end
    for i = 1, #came do
        Voice.inCall[came[i]] = true
        Voice.refresh(came[i])
        TriggerEvent("pma-voice:addPlayerToCall", came[i])
    end
    VoiceTargets.soon()
end

function VoiceCall.net.off()
    forgetAll()
    setChannel(0)
    TriggerEvent("pma-voice:removePlayerFromCall", me)
    VoiceTargets.soon()
end

local function ask(value)
    if not Voice.settings.features.calls then
        return
    end
    local number = tonumber(value)
    if not number then
        error(("the channel has to be a number, got %s"):format(type(value)), 3)
    end
    TriggerServerEvent("pma-voice:setPlayerCall", number)
end

Voice.export("setCallChannel", ask)
Voice.export("SetCallChannel", ask)
--@ Nothing is no mistake here
Voice.export("addPlayerToCall", function(value)
    if tonumber(value) then
        ask(value)
    end
end)
Voice.export("removePlayerFromCall", function()
    ask(0)
end)

---@return number 0 for none
exports("getCallChannel", function()
    return channel
end)
