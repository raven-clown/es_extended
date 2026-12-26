Config.Hooks = Config.Hooks or {}

--@ Every message raven_police shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "owner" then ... end
--@ Example with another notification script: exports.my_notify:Show(text, kind)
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

--@ The bar while an officer works. options = { label, duration = ms, anim = { dict, clip, flag } or { scenario }, stopped = function }
--@ Waits until it is over and answers true, or false when the player stopped it. The server keeps its own time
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

--@ Seconds that run down. what is "chase" or "curfew", options = { title, text, seconds }. Return true when something of yours shows it,
--@ false shows the card of raven_police. Yours belongs to the top in the middle, the cards of raven_police stand below it for that time
Config.Hooks.Countdown = function(what, options)
    if what == "chase" and GetResourceState("raven_notify") == "started" then
        return exports.raven_notify:countdown({ id = "police_" .. what, title = options.title, text = options.text, seconds = options.seconds, kind = "warning", icon = "car" }) ~= nil
    end
    return false
end

--@ It was stopped before its time was over. Only for what Countdown showed itself
Config.Hooks.StopCountdown = function(what)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:stopCountdown("police_" .. what)
    end
end

--@ The window of the agency, nil hides the entry in the menu
Config.Hooks.OpenAgency = function()
    exports.raven_agency:open()
end

--@ Whether the entry for it is there
Config.Hooks.HasAgency = function()
    return GetResourceState("raven_agency") == "started"
end

--@ Return false to keep the menu closed, and a text or a key of config.locale.lua to say why
Config.Hooks.CanOpenMenu = function()
    return true
end

--@ A new case is on the screen. kind is the id in Config.Kinds. Only runs with Config.Alerts.sound
Config.Hooks.NewCase = function(kind)
    PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", true)
end

--@ The own player got handcuffs or lost them. Example: closing a radio
Config.Hooks.OnCuffed = function(on)
end

--@ The own player went to jail or left it
Config.Hooks.OnJailed = function(on)
end

--@ The own player walked into a curfew or out of it. name is what it is called, false outside of all of them
Config.Hooks.OnCurfew = function(name)
end
