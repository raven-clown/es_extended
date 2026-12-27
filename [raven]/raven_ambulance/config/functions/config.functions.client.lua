Config.Hooks = Config.Hooks or {}

--@ Every message raven_ambulance shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "called_medic" then ... end
--@ Example with another notification script: exports.my_notify:Show(text, kind)
---@param text string what it says
---@param kind string "success", "error" or "info"
---@param code string|nil the key in config.locale.lua, nil for a text of your own
Config.Hooks.Notify = function(text, kind, code)
    local list = Config.Notify or {}
    local look = code and list[code]
    if look == nil then
        look = list.default or {}
    end
    if look == false then
        return
    end
    TriggerEvent(Config.EventRoute.notify, text, kind, look.duration, look.title)
end

--@ The text at a desk, shown when the player steps up to it, and taking it away. point = { key, index, coords }
---@param text string what the player reads
---@param point table { key, index, coords }
Config.Hooks.ShowText = function(text, point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:prompt({ text = text, coords = point.coords })
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:TextUI(text)
    end
end

---@param point table { key, index, coords }
Config.Hooks.HideText = function(point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:hidePrompt()
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:HideUI()
    end
end

--@ The bar while a medic works. options = { label, duration = ms, anim = { dict, clip, flag } or { scenario } }
--@ Waits until it is over and answers true, or false when the player stopped it. The server keeps its own time
---@param options table { label, duration, anim, stopped = a function that says it is over }
---@return boolean true when it ran to the end, false when the player stopped it
Config.Hooks.Progress = function(options)
    if GetResourceState("raven_notify") == "started" then
        return exports.raven_notify:progress({ label = options.label, duration = options.duration, anim = options.anim, disable = { move = true, combat = true } }) == true
    end
    local act, ends, done = RavenAct.start({ anim = options.anim }, options.duration), GetGameTimer() + options.duration, true
    while done and GetGameTimer() < ends do
        DisableControlAction(0, 24, true)
        DisableControlAction(0, 25, true)
        --@ 73 is X
        done = not IsControlJustPressed(0, 73) and not IsEntityDead(PlayerPedId()) and not options.stopped()
        Wait(0)
    end
    act.stop(true)
    return done
end

--@ The server ended it early
Config.Hooks.StopProgress = function()
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:cancelProgress()
    end
end

--@ The page that writes a bill, nil hides the entry in the menu
Config.Hooks.WriteBill = function()
    exports.raven_billing:open("pad")
end

--@ Whether the entry for it is there
---@return boolean true shows it, false and nil hide it
Config.Hooks.CanBill = function()
    return GetResourceState("raven_billing") == "started"
end

--@ Return false to keep the menu of the medics closed, and a text or a key of config.locale.lua to say why
---@return boolean|nil false keeps the menu closed
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpenMenu = function()
    return true
end

--@ A medic is asked for a case. name is who needs help
---@param name string the name of who needs help
Config.Hooks.OnAsked = function(name)
    PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", true)
end

--@ The player went down, got up again. Example: closing a radio, stopping a sound
Config.Hooks.OnDown = function()
end

Config.Hooks.OnUp = function()
end
