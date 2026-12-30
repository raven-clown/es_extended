VoiceSettings = {}

--@ The config files and the convars of pma-voice put together. A convar that is set wins, one that is not leaves the file alone.
--@ What makes no sense is told once and the usual value takes its place

local function onOff(text)
    local low = text:lower()
    if low == "true" or low == "1" then
        return true
    end
    if low == "false" or low == "0" then
        return false
    end
    return nil
end

local function whole(text)
    local number = tonumber(text)
    return number and number == number and math.abs(number) < 2147483648 and math.floor(number) or nil
end

--@ 0 to 100. Many servers wrote 0.6 for 60, which counts as that here
local function percent(text)
    local number = tonumber(text)
    if not number or number < 0 or number > 100 then
        return nil
    end
    if number > 0 and number < 1 or number == 1 and text:find("%.") then
        return math.floor(number * 100 + 0.5)
    end
    return math.floor(number)
end

local function words(text)
    return text
end

local function reversed(text)
    local value = onOff(text)
    if value == nil then
        return nil
    end
    return not value
end

--@ convar, where it goes in the settings, how it is read
VoiceSettings.CONVARS = {
    { "voice_enableRadios", "features.radio", onOff },
    { "voice_enableCalls", "features.calls", onOff },
    { "voice_enableProximityCycle", "features.range", onOff },
    { "voice_enableUi", "features.plate", onOff },
    { "voice_enableSubmix", "features.effects", onOff },
    { "voice_enableRadioAnim", "features.animation", onOff },
    { "voice_allowSetIntent", "features.intent", onOff },
    { "voice_syncPlayerNames", "features.names", onOff },
    { "voice_disableAutomaticListenerOnCamera", "listenOnCamera", reversed },
    { "voice_disableVehicleRadioAnim", "inVehicles", reversed },
    { "voice_disableRadioWhenShooting", "stopWhenShooting", onOff },
    { "voice_defaultCycle", "keys.range", words },
    { "voice_defaultRadio", "keys.radio", words },
    { "voice_defaultSecondary", "keys.second", words },
    { "voice_defaultRadioVolume", "volume.radio", percent },
    { "voice_defaultCallVolume", "volume.call", percent },
    { "voice_onClickVolume", "volume.clickOn", percent },
    { "voice_offClickVolume", "volume.clickOff", percent },
    { "voice_defaultVoiceMode", "startRange", whole },
    { "voice_refreshRate", "refresh", whole },
    { "voice_useNativeAudio", "native", onOff },
    { "voice_externalAddress", "external.address", words },
    { "voice_externalPort", "external.port", whole },
    { "voice_externalDisallowJoin", "external.refuseJoins", onOff },
    { "voice_debugMode", "debug", whole },
}

local AUDIO <const> = { native = "voice_useNativeAudio", ["3d"] = "voice_use3dAudio", ["2d"] = "voice_use2dAudio" }

local function put(target, path, value)
    local group, key = path:match("^(%w+)%.(%w+)$")
    if group then
        target[group][key] = value
    else
        target[path] = value
    end
end

---@param config table Config
---@param convar fun(name: string): string? nil or "" when it is not set
---@param wrong fun(text: string)
---@return table settings
function VoiceSettings.read(config, convar, wrong)
    local function pick(path, value, kind, usual, fits)
        if type(value) == kind and (not fits or fits(value)) then
            return value
        end
        if value ~= nil then
            wrong(("Config.%s is not what it should be, %s is used"):format(path, tostring(usual)))
        end
        return usual
    end

    local function between(low, high)
        return function(value)
            return value >= low and value <= high
        end
    end

    local function group(name)
        return pick(name, config[name], "table", {})
    end

    local function pair(path, value, usual)
        if type(value) == "table" and tonumber(value[1]) and tonumber(value[2]) and value[1] >= 1 and value[2] >= 1 then
            return { value[1], value[2] }
        end
        wrong(("Config.%s is not what it should be, { %d, %d } is used"):format(path, usual[1], usual[2]))
        return usual
    end

    local keys, volume, limits, external, decides, given = group("Keys"), group("Volume"), group("Limits"), group("External"), group("ServerDecides"), group("Features")
    local animation = group("Animation")
    local loud = between(0, 100)

    local out = {
        features = {},
        keys = {
            range = pick("Keys.range", keys.range, "string", "Z"),
            mute = pick("Keys.mute", keys.mute, "string", "SEMICOLON"),
            radio = pick("Keys.radio", keys.radio, "string", "LMENU"),
            second = pick("Keys.second", keys.second, "string", "LUP_INDEX"),
        },
        volume = {
            radio = pick("Volume.radio", volume.radio, "number", 60, loud),
            call = pick("Volume.call", volume.call, "number", 60, loud),
            clickOn = pick("Volume.clickOn", volume.clickOn, "number", 10, loud),
            clickOff = pick("Volume.clickOff", volume.clickOff, "number", 3, loud),
        },
        startRange = pick("StartRange", config.StartRange, "number", 2),
        refresh = pick("Refresh", config.Refresh, "number", 200),
        rewriteEvery = pick("RewriteEvery", config.RewriteEvery, "number", 10, between(1, 1000)),
        muteSeconds = pick("MuteSeconds", config.MuteSeconds, "number", 900, between(1, 31536000)),
        update = pick("Update", config.Update, "number", 50, between(0, 5000)),
        decides = {
            radio = pick("ServerDecides.radio", decides.radio, "boolean", false),
            calls = pick("ServerDecides.calls", decides.calls, "boolean", false),
        },
        limits = {
            channel = pair("Limits.channel", limits.channel, { 6, 3000 }),
            talk = pair("Limits.talk", limits.talk, { 12, 3000 }),
            highest = pick("Limits.highest", limits.highest, "number", 9007199254740991, between(1, 2 ^ 53)),
        },
        external = {
            address = pick("External.address", external.address, "string", ""),
            port = pick("External.port", external.port, "number", 0, between(0, 65535)),
            refuseJoins = pick("External.refuseJoins", external.refuseJoins, "boolean", false),
        },
        listenOnCamera = true,
        inVehicles = pick("Animation.inVehicles", animation.inVehicles, "boolean", true),
        stopWhenShooting = pick("StopWhenShooting", config.StopWhenShooting, "boolean", false),
        native = config.Audio == "native",
        debug = 0,
    }

    for _, name in ipairs({ "radio", "calls", "range", "mute", "clicks", "effects", "animation", "plate", "spectate", "second", "intent", "volume", "muteply" }) do
        out.features[name] = pick("Features." .. name, given[name], "boolean", true)
    end
    out.features.names = pick("Features.names", given.names, "boolean", false)
    for name in pairs(given) do
        if out.features[name] == nil then
            wrong(("Config.Features.%s is no part of raven_voice"):format(tostring(name)))
        end
    end
    if config.Audio ~= false and not AUDIO[config.Audio] then
        wrong(("Config.Audio is %q, it can be \"native\", \"3d\", \"2d\" or false. \"native\" is used"):format(tostring(config.Audio)))
    end

    for _, entry in ipairs(VoiceSettings.CONVARS) do
        local text = convar(entry[1])
        if text and text ~= "" then
            local value = entry[3](text)
            if value == nil then
                wrong(("%s is %q, which says nothing. The config file counts"):format(entry[1], text))
            else
                put(out, entry[2], value)
            end
        end
    end

    --@ The owner chose another sound with a convar, whatever Config.Audio says
    local native = convar(AUDIO.native)
    if not native or native == "" then
        for _, name in pairs(AUDIO) do
            local text = convar(name)
            if text and text ~= "" then
                out.native = false
            end
        end
    end

    out.refresh = math.max(50, math.min(2000, out.refresh))
    return out
end

---@param list any Config.Ranges.native or Config.Ranges.plain
---@param wrong fun(text: string)
---@return table { { distance, name }, ... } always at least one
function VoiceSettings.ranges(list, wrong)
    local out = {}
    for i, entry in ipairs(type(list) == "table" and list or {}) do
        local distance, name = type(entry) == "table" and tonumber(entry[1]), type(entry) == "table" and entry[2]
        if distance and distance > 0 and distance < 1000 and type(name) == "string" then
            out[#out + 1] = { distance + 0.0, name }
        else
            wrong(("Number %d of Config.Ranges is no { distance, name } and is left out"):format(i))
        end
    end
    if #out == 0 then
        wrong("Config.Ranges has no range, one of 3.0 is used")
        out[1] = { 3.0, "Normal" }
    end
    return out
end

--@ Which of the three sound convars the server sets by itself. Only when the owner set none of them; what was set here at an
--@ earlier start does not count as the owner
---@param audio any Config.Audio
---@param convar fun(name: string): string?
---@param mine string? the convar raven_voice set the last time
---@return table { set = name?, clear = name? }
function VoiceSettings.audio(audio, convar, mine)
    local owner = false
    for _, name in pairs(AUDIO) do
        local text = convar(name)
        if text and text ~= "" and name ~= mine then
            owner = true
        end
    end
    local wanted = nil
    if not owner and audio ~= false then
        wanted = AUDIO[audio] or AUDIO.native
    end
    if mine == "" then
        mine = nil
    end
    return { set = wanted, clear = mine ~= wanted and mine or nil }
end

return VoiceSettings
