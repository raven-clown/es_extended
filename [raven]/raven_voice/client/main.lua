local texts <const> = Config.Locale
local features = Voice.settings.features

local NET <const> = { VoiceTalk.net, VoiceCall.net }

--@ kind is 1 for the radio and 2 for calls
RegisterNetEvent("raven_voice:list", function(kind, channel, ids, loud, names)
    NET[kind].list(channel, ids, loud, names)
end)

RegisterNetEvent("raven_voice:change", function(kind, came, left, names)
    NET[kind].change(came, left, names)
end)

RegisterNetEvent("raven_voice:off", function(kind)
    NET[kind].off()
end)

RegisterNetEvent("raven_voice:refused", function(kind)
    if kind == 1 then
        Voice.say("radio_refused", "error")
    end
end)

--@ /vol

local KINDS <const> = {
    radio = { list = { "radio" }, text = "volume_radio" },
    call = { list = { "call" }, text = "volume_call" },
    clicks = { list = { "click_on", "click_off" }, text = "volume_clicks" },
}
local BOTH <const> = { list = { "radio", "call" }, text = "volume_set" }

RegisterCommand("vol", function(_, args)
    if not Voice.settings.features.volume then
        return
    end
    local kind = KINDS[args[1]]
    local volume = tonumber(kind and args[2] or args[1])
    if not volume or volume ~= volume or volume < 0 or volume > 100 then
        return Voice.say("volume_help", "info")
    end
    kind = kind or BOTH
    Voice.keepVolume(kind.list, volume)
    Voice.say(kind.text, "info", math.floor(volume))
end, false)

--@ /setvoiceintent

RegisterCommand("setvoiceintent", function(_, args)
    local intent = args[1]
    if not Voice.settings.features.intent or intent ~= "speech" and intent ~= "music" then
        return
    end
    MumbleSetAudioInputIntent(GetHashKey(intent))
    LocalPlayer.state:set("voiceIntent", intent, true)
end, false)

--@ The game has one key for push to talk, this holds it down for another one

local second = false

RegisterCommand("+secondary_ptt", function()
    if second or not Voice.settings.features.second then
        return
    end
    second = true
    CreateThread(function()
        while second do
            for group = 0, 2 do
                SetControlNormal(group, 249, 1.0)
            end
            Wait(0)
        end
    end)
end, false)

RegisterCommand("-secondary_ptt", function()
    second = false
end, false)

if features.second then
    RegisterKeyMapping("+secondary_ptt", texts.key_second, "PAD_ANALOGBUTTON", Voice.settings.keys.second)
end

CreateThread(function()
    if features.volume then
        TriggerEvent("chat:addSuggestion", "/vol", texts.help_volume, {
            { name = "radio | call | clicks", help = texts.help_volume_what },
            { name = "0 - 100", help = texts.help_volume_much },
        })
    end
    if features.intent then
        TriggerEvent("chat:addSuggestion", "/setvoiceintent", texts.help_intent, { { name = "speech | music", help = texts.help_intent_what } })
    end
    if features.muteply then
        TriggerEvent("chat:addSuggestion", "/muteply", texts.help_muteply, {
            { name = "id", help = texts.help_muteply_id },
            { name = "seconds", help = texts.help_muteply_seconds },
        })
    end
    TriggerServerEvent("raven_voice:ready")
end)

CreateThread(VoiceTargets.start)
