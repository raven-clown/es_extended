--@ What every part of the client shares: who this player is, how loud things are and how a voice of somebody else is heard

local me = GetPlayerServerId(PlayerId())
local kvp <const> = { radio = "raven_voice_radio", call = "raven_voice_call", click_on = "raven_voice_click_on", click_off = "raven_voice_click_off" }
local SETTING <const> = { radio = "radio", call = "call", click_on = "clickOn", click_off = "clickOff" }

Voice.me = me
--@ { [playerId] = talking } on the radio and { [playerId] = true } in the call, this player is in it too
Voice.onRadio, Voice.inCall = {}, {}
--@ radioEnabled of setVoiceProperty
Voice.radioOn = true

--@ Turned off by this player, and muted by the staff
local off, silenced = {}, {}
local volumes = {}
local effects = { radio = nil, call = nil }
local loud = { radio = 0.6, call = 0.6 }

--@ Whether the radio can be heard and used, scripts turn it off with a bit
function Voice.radioWorks()
    local bits = LocalPlayer.state.disableRadio
    return Voice.settings.features.radio and Voice.radioOn and (bits == nil or bits == 0)
end

local function applyEffect(id, name)
    local effect = name and Voice.settings.features.effects and effects[name]
    if not effect then
        local own = Player(id).state.submix
        effect = own and effects[own]
    end
    MumbleSetSubmixForServerId(id, effect or -1)
end

local hear = VoiceHear.new({
    volume = function(id, volume)
        MumbleSetVolumeOverrideByServerId(id, volume)
    end,
    effect = applyEffect,
    later = function(fn)
        SetTimeout(Config.Effects.tail or 250, fn)
    end,
})
Voice.hear = hear

local who = {}

--@ Works out again how this player hears somebody
function Voice.refresh(id)
    if id == me then
        return
    end
    who.off, who.talking, who.radio, who.call = off[id] or silenced[id], Voice.onRadio[id], Voice.radioWorks(), Voice.inCall[id]
    hear.set(id, VoiceHear.decide(who, loud))
end

---@param list table { [id] = any }
function Voice.refreshAll(list)
    for id in pairs(list) do
        Voice.refresh(id)
    end
end

local function clamp(volume)
    return math.max(0, math.min(100, volume + 0.0))
end

local function setVolume(kind, volume, keep)
    if not kvp[kind] then
        error(("there is no volume %s"):format(tostring(kind)), 3)
    end
    if type(volume) ~= "number" or volume ~= volume then
        error(("the volume has to be a number from 0 to 100, got %s"):format(tostring(volume)), 3)
    end
    volume = clamp(volume)
    if volumes[kind] ~= volume then
        volumes[kind] = volume
        LocalPlayer.state:set(kind, volume, kind == "radio" or kind == "call")
        if kind == "radio" or kind == "call" then
            loud[kind] = volume / 100
            Voice.refreshAll(kind == "radio" and Voice.onRadio or Voice.inCall)
        end
    end
    if keep then
        SetResourceKvpFloat(kvp[kind], volume)
    end
end

--@ kind is "radio", "call", "click_on" or "click_off". With keep it is still so the next time the player joins
Voice.setVolume = setVolume

function Voice.volume(kind)
    return volumes[kind]
end

for kind, key in pairs(kvp) do
    --@ A float that was never saved reads as 0.0, the string tells the two apart
    local saved = GetResourceKvpString(key .. "_set") and GetResourceKvpFloat(key)
    setVolume(kind, saved or Voice.settings.volume[SETTING[kind]])
end

--@ What a player chose
---@param kinds string[]
---@param volume number
function Voice.keepVolume(kinds, volume)
    for i = 1, #kinds do
        setVolume(kinds[i], volume, true)
        SetResourceKvp(kvp[kinds[i]] .. "_set", "1")
    end
end

local EXPORTS <const> = { RadioVolume = "radio", CallVolume = "call", MicClickOnVolume = "click_on", MicClickOffVolume = "click_off" }
for name, kind in pairs(EXPORTS) do
    Voice.export("set" .. name, function(volume)
        setVolume(kind, volume)
    end)
    Voice.export("get" .. name, function()
        return volumes[kind]
    end)
end

local KEPT <const> = { radio = { "radio" }, call = { "call" }, clickOn = { "click_on" }, clickOff = { "click_off" }, clicks = { "click_on", "click_off" } }

--@ Kept on the computer of the player, unlike setRadioVolume and the others. kind is "radio", "call", "clickOn", "clickOff" or
--@ "clicks" for both
exports("keepVolume", function(kind, volume)
    if not KEPT[kind] then
        error(("there is no volume %s"):format(tostring(kind)))
    end
    Voice.keepVolume(KEPT[kind], volume)
end)

--@ The radio and phone sound

local function submix(name, slot, sides, radio)
    local id = CreateAudioSubmix(name)
    if radio then
        SetAudioSubmixEffectRadioFx(id, 0)
        SetAudioSubmixEffectParamInt(id, 0, GetHashKey("default"), 1)
    end
    SetAudioSubmixOutputVolumes(id, slot, sides.left + 0.0, sides.right + 0.0, 0.0, 0.0, 1.0, 1.0)
    AddAudioSubmixOutput(id, slot)
    return id
end

effects.radio = submix("Radio", 0, Config.Effects.radio, true)
effects.call = submix("Call", 1, Config.Effects.call, false)

--@ make() gives { name, id } of a submix a script made
Voice.export("registerCustomSubmix", function(make)
    local made = make()
    local name, id = made and made[1], made and made[2]
    if type(name) ~= "string" or type(id) ~= "number" then
        error("the function has to give back { name, id }")
    end
    effects[name] = id
end)

Voice.export("setEffectSubmix", function(name, id)
    if type(name) ~= "string" or type(id) ~= "number" then
        error("a name and the number of a submix are needed")
    end
    if effects[name] then
        effects[name] = id
        hear.again()
    end
end)

--@ A sound of its own for the voice of a player, for a mask for example
AddStateBagChangeHandler("submix", "", function(bag, _, value)
    local id = tonumber(bag:match("^player:(%d+)$"))
    if not id or id == me or hear.effect(id) then
        return
    end
    MumbleSetSubmixForServerId(id, value and effects[value] or -1)
end)

--@ Muted by the staff. The voice server does it too, unless it is one on another machine
AddStateBagChangeHandler("muted", "", function(bag, _, value)
    local id = tonumber(bag:match("^player:(%d+)$"))
    if id and id ~= me then
        silenced[id] = value and true or nil
        Voice.refresh(id)
    end
end)

--@ Who was muted before this start
CreateThread(function()
    for _, player in ipairs(GetActivePlayers()) do
        local id = GetPlayerServerId(player)
        if id ~= me and Player(id).state.muted then
            silenced[id] = true
            Voice.refresh(id)
        end
    end
end)

--@ The next start knows nothing of what was told to the voices of the others
Voice.onStop(hear.clear)

RegisterNetEvent("onPlayerDropped", function(id)
    id = tonumber(id)
    if id then
        silenced[id] = nil
    end
    if id and not off[id] and Voice.onRadio[id] == nil and not Voice.inCall[id] then
        hear.forget(id)
        MumbleSetSubmixForServerId(id, -1)
    end
end)

--@ Players this one does not want to hear

local function toggleOff(id)
    off[id] = not off[id] or nil
    Voice.refresh(id)
end

function Voice.isOff(id)
    return off[id] == true
end

Voice.export("toggleMutePlayer", toggleOff)
Voice.export("isPlayerMuted", function(id)
    return off[id]
end)
Voice.export("getMutedPlayers", function()
    return off
end)

Voice.onSettings(function()
    hear.again()
    Voice.refreshAll(Voice.onRadio)
    Voice.refreshAll(Voice.inCall)
end)

local notice = {}
--@ The same text only once in a while, a key can be pressed fast
function Voice.say(key, kind, ...)
    local now = GetGameTimer()
    if notice.key == key and now - notice.at < 700 then
        return
    end
    notice.key, notice.at = key, now
    local text = Config.Locale[key] or key
    RavenHooks.run("Notify", select("#", ...) > 0 and text:format(...) or text, kind, key)
end

CreateThread(function()
    TriggerEvent("pma-voice:registerCustomSubmixes")
end)
