Voice = {}

local OWN <const> = GetCurrentResourceName()
local SERVER <const> = IsDuplicityVersion()

local function convar(name)
    return GetConvar(name, "")
end

--@ Both sides read the same files, so a mistake is told once, on the server
local told = {}
local function wrong(text)
    if SERVER and not told[text] then
        told[text] = true
        Console.warning("config", "%s", text)
    end
end

Voice.convar = convar
Voice.wrong = wrong
Voice.settings = VoiceSettings.read(Config, convar, wrong)
--@ Other scripts get this very table with pma-voice:settingsCallback
Voice.ranges = VoiceSettings.ranges(type(Config.Ranges) == "table" and Config.Ranges[Voice.settings.native and "native" or "plain"], wrong)

local listeners = {}

--@ fn(settings) after a voice_ convar changed while the server runs
function Voice.onSettings(fn)
    listeners[#listeners + 1] = fn
end

local waiting = false
AddConvarChangeListener("voice_*", function()
    if waiting then
        return
    end
    waiting = true
    SetTimeout(200, function()
        waiting = false
        Voice.settings = VoiceSettings.read(Config, convar, wrong)
        for i = 1, #listeners do
            listeners[i](Voice.settings)
        end
    end)
end)

---@param level integer 1 for what happens, 4 for everything. Set with the convar voice_debugMode
function Voice.debug(level, text, ...)
    if Voice.settings.debug >= level then
        print(text:format(...))
    end
end

--@ An export under its own name and under the names scripts for pma-voice call
---@param name string
---@param fn function
function Voice.export(name, fn)
    exports(name, fn)
    for _, old in ipairs(Config.OldNames or {}) do
        AddEventHandler(("__cfx_export_%s_%s"):format(old, name), function(set)
            set(fn)
        end)
    end
end

--@ Scripts wait for "pma-voice" to start or stop and compare the name, so they hear of it under the old names too. The game clears
--@ what it knows of the exports of a resource with these events
local function tell(event)
    Voice.telling = true
    for _, old in ipairs(Config.OldNames or {}) do
        TriggerEvent(event, old)
    end
    Voice.telling = false
end

local start, stop = "onClientResourceStart", "onClientResourceStop"
if SERVER then
    start, stop = "onServerResourceStart", "onServerResourceStop"
end

AddEventHandler("onResourceStart", function(resource)
    if resource == OWN then
        tell("onResourceStart")
    end
end)

AddEventHandler(start, function(resource)
    if resource == OWN then
        tell(start)
    end
end)

local leaving = {}

--@ fn() when this resource stops, before anybody else hears of it
function Voice.onStop(fn)
    leaving[#leaving + 1] = fn
end

AddEventHandler("onResourceStop", function(resource)
    if resource == OWN then
        for i = 1, #leaving do
            leaving[i]()
        end
        tell("onResourceStop")
        tell(stop)
    end
end)
