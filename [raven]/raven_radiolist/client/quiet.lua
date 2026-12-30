RadioQuiet = {}

--@ The own microphone and the sound, only for the radio. Voices near by and calls stay as they are
local MIC <const>, SOUND <const> = 1, 2
--@ The others hear of it no faster than this
local EVERY <const> = 400

local features = RadioPage.settings.features
local value, sent, waiting = 0, 0, false

local function tell()
    if waiting then
        return
    end
    waiting = true
    CreateThread(function()
        while sent ~= value do
            sent = value
            TriggerServerEvent("raven_radiolist:quiet", value)
            Wait(EVERY)
        end
        waiting = false
    end)
end

local function set(next)
    if next == value then
        return
    end
    local before = value
    value = next
    if value ~= 0 then
        ExecuteCommand(Config.VoiceRoute.release)
    end
    if (before & SOUND) ~= (value & SOUND) then
        pcall(Config.VoiceSilent, value & SOUND ~= 0)
    end
    RadioPage.send({ action = "quiet", muted = RadioQuiet.muted(), deaf = RadioQuiet.deaf() })
    tell()
end

--@ Nobody hears this player on the radio. It is also so while they do not hear the others
function RadioQuiet.muted()
    return value & MIC ~= 0
end

function RadioQuiet.deaf()
    return value & SOUND ~= 0
end

---@return boolean done
function RadioQuiet.setMuted(on)
    if not features.mute then
        return false
    end
    set(on and value | MIC or value & ~MIC)
    return true
end

---@return boolean done
function RadioQuiet.setDeaf(on)
    if not features.deafen then
        return false
    end
    set(on and value | SOUND or value & ~SOUND)
    return true
end

--@ The key to talk is let go before anybody hears something
AddEventHandler(Config.VoiceRoute.self, function(on)
    if on and value ~= 0 then
        ExecuteCommand(Config.VoiceRoute.release)
    end
end)

AddEventHandler("onClientResourceStart", function(resource)
    if resource == Config.VoiceRoute.resource and value & SOUND ~= 0 then
        pcall(Config.VoiceSilent, true)
    end
end)

--@ The next character starts with both on
RegisterNetEvent(Config.EventRoute.clientLogout, function()
    set(0)
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() and value & SOUND ~= 0 then
        pcall(Config.VoiceSilent, false)
    end
end)

exports("setMuted", function(on)
    return RadioQuiet.setMuted(on == true)
end)
exports("setDeaf", function(on)
    return RadioQuiet.setDeaf(on == true)
end)
exports("isMuted", RadioQuiet.muted)
exports("isDeaf", RadioQuiet.deaf)
