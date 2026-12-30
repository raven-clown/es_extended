VoiceOwn = {}

--@ The own microphone. While it is off the voice goes to a list with nobody on it, so the voice server gets it and gives it to no one

local muted, byStaff = false, false

function VoiceOwn.muted()
    return muted or byStaff
end

local function show()
    VoicePage.set({ muted = VoiceOwn.muted() })
end

---@return boolean done
local function set(on, quiet)
    if on == muted then
        return true
    end
    if not RavenHooks.allow("WillMute", on) then
        return false
    end
    muted = on
    if on then
        VoiceTalk.release()
    end
    VoiceTargets.setMuted(VoiceOwn.muted())
    show()
    if not quiet then
        Voice.say(on and "mute_on" or "mute_off", "info")
    end
    TriggerEvent("raven_voice:muted", on)
    RavenHooks.run("Muted", on)
    return true
end

RegisterCommand("raven_voice_mute", function()
    if Voice.settings.features.mute then
        set(not muted)
    end
end, false)
if Voice.settings.features.mute then
    RegisterKeyMapping("raven_voice_mute", Config.Locale.key_mute, "keyboard", Voice.settings.keys.mute)
end

--@ quiet shows no notice
---@return boolean done
exports("setMuted", function(on, quiet)
    return set(on and true or false, quiet and true or false)
end)

exports("isMuted", function()
    return muted
end)

--@ The voice server of this server lets nobody hear them either, one on another machine knows nothing of it
RegisterNetEvent("raven_voice:staffMute", function(on, seconds)
    byStaff = on and true or false
    VoiceTargets.setMuted(VoiceOwn.muted())
    if on then
        VoiceTalk.release()
        Voice.say("staff_muted", "error", seconds)
    else
        Voice.say("staff_unmuted", "success")
    end
    show()
end)

Voice.onSettings(function(settings)
    --@ Nobody stays muted without a key to undo it
    if not settings.features.mute and muted then
        set(false, true)
    end
end)
