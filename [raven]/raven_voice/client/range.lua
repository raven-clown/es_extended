VoiceRange = {}

local ranges = VoiceRanges.new(Voice.ranges, Voice.settings.startRange)

--@ Tells the game, the state other scripts read and the page
local function apply()
    local now = ranges.now()
    MumbleSetTalkerProximity(now.distance + 0.0)
    LocalPlayer.state:set("proximity", now, true)
    VoicePage.set({ range = ranges.isCustom() and 0 or now.index, rangeName = now.mode, ranges = #ranges.list })
    RavenHooks.run("RangeChanged", now.index, now.distance, now.mode)
end

VoiceRange.apply = apply

local function cycle()
    if not Voice.settings.features.range or not ranges.cycle() then
        return
    end
    apply()
    TriggerEvent("pma-voice:setTalkingMode", ranges.index())
end

RegisterCommand("cycleproximity", cycle, false)
if Voice.settings.features.range then
    RegisterKeyMapping("cycleproximity", Config.Locale.key_range, "keyboard", Voice.settings.keys.range)
end

local function number(value)
    if type(value) ~= "number" or value ~= value or value < 0 then
        error(("the distance has to be a number, got %s"):format(tostring(value)), 3)
    end
    return value + 0.0
end

Voice.export("addVoiceMode", function(distance, name)
    if type(name) ~= "string" then
        error("the range needs a name")
    end
    local index = ranges.add(number(distance), name)
    if index == ranges.index() and not ranges.isCustom() then
        return apply()
    end
    VoicePage.set({ ranges = #ranges.list })
end)

Voice.export("removeVoiceMode", function(name)
    local removed = ranges.remove(name)
    if removed then
        apply()
    end
    return removed
end)

--@ true stops the key, the name of pma-voice says the opposite
Voice.export("setAllowProximityCycleState", function(stop)
    if type(stop) ~= "boolean" then
        error("true or false is needed")
    end
    ranges.lock(stop)
end)

Voice.export("overrideProximityRange", function(distance, lock)
    ranges.override(number(distance), lock and true or false)
    apply()
end)

Voice.export("clearProximityOverride", function()
    ranges.clear()
    apply()
end)

---@return table { index, distance, mode }
exports("getRange", function()
    return ranges.now()
end)

---@return boolean changed
exports("setRange", function(index)
    local changed = ranges.pick(index)
    if changed then
        apply()
        TriggerEvent("pma-voice:setTalkingMode", ranges.index())
    end
    return changed
end)

AddEventHandler("pma-voice:settingsCallback", function(give)
    give({ voiceModes = ranges.list })
end)
