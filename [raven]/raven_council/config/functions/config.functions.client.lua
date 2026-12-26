Config.Hooks = Config.Hooks or {}

--@ Every message raven_council shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "you_got" then ... end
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

--@ The text during community service, and taking it away. It is only called when the text is another one
Config.Hooks.ShowText = function(text)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:prompt({ text = text })
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:TextUI((text:gsub("<.->", "")))
    end
end

Config.Hooks.HideText = function()
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:hidePrompt()
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:HideUI()
    end
end

--@ The bar for one task. options = { label, duration = ms, anim = Config.Work.anim, stopped = function that says it is over }
--@ Waits until it is over and answers true, or false when the player stopped it. The server keeps its own time
Config.Hooks.Progress = function(options)
    if GetResourceState("raven_notify") == "started" then
        return exports.raven_notify:progress({
            label = options.label, duration = options.duration, anim = options.anim, disable = { move = true, combat = true },
        }) == true
    end
    local act, ends, done = RavenAct.start({ anim = options.anim }, options.duration), GetGameTimer() + options.duration, true
    while done and GetGameTimer() < ends do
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

--@ Return false to keep the menu of the council closed, and a text or a key of config.locale.lua to say why
Config.Hooks.CanOpenMenu = function()
    return true
end

--@ Community service began, goes on after joining, or another number is left. Example: hiding the radar, closing a phone
Config.Hooks.OnService = function(left, total)
end

--@ It is over, or the player left the character
Config.Hooks.OnServiceEnd = function()
end
