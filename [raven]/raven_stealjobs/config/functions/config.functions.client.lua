Config.Hooks = Config.Hooks or {}

--@ Every message raven_stealjobs shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "full" then ... end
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

--@ The text at a place, shown when the player steps up to it and again whenever it changes, and taking it away.
--@ point = { key = the name of the job, index = the number of the point, nil for a prop of the map, coords = vector3, look }
--@ look = { place, style, offset, distance, position, icon, kind, keys, hold, fill }. hold is the ms the key has to be held, fill
--@ the ms of a theft that runs now
--@ Example with another script: exports.my_text3d:show(text, point.coords)
Config.Hooks.ShowText = function(text, point)
    if GetResourceState("raven_notify") == "started" then
        local look = point.look or {}
        exports.raven_notify:prompt({
            text = text, coords = point.coords, place = look.place, style = look.style, offset = look.offset, distance = look.distance,
            position = look.position, icon = look.icon, kind = look.kind, keys = look.keys, hold = look.hold, fill = look.fill,
        })
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:TextUI(text)
    end
end

Config.Hooks.HideText = function(point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:hidePrompt()
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:HideUI()
    end
end

--@ on is true when the player begins to hold the key of a job with hold, false when they let go or it is over
Config.Hooks.Holding = function(on, point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:holdPrompt(on)
    end
end

--@ Run when the player steps up to a place and away from it
Config.Hooks.EnteredPoint = function(point)
end

Config.Hooks.ExitedPoint = function(point)
end

--@ Runs after a prop or ped of a point is placed and before it is removed. kind is "object" or "ped"
Config.Hooks.PropSpawned = function(kind, entity, point)
end

Config.Hooks.PropRemoved = function(kind, entity, point)
end

--@ theft = { job, label, coords, point }. Return false to stop it before the server is asked, and a text or a key of
--@ config.locale.lua to say why. Put rules that must hold in config.functions.server.lua, a player can change this file
Config.Hooks.CanSteal = function(theft)
    return true
end

Config.Hooks.Started = function(theft)
end

--@ outcome is "success", "failed" or "stop"
Config.Hooks.Ended = function(theft, outcome)
end

--@ The bar of a theft with show = "bar". Return false when the player stopped it with the cancel key of the bar, everything else
--@ goes on. The server counts the time by itself, the bar only shows it. cancel is false when the job can not be given up
Config.Hooks.Progress = function(text, duration, cancel)
    if GetResourceState("raven_notify") ~= "started" then
        return true
    end
    return exports.raven_notify:progress({ label = text, duration = duration, cancel = cancel }) ~= false
end

--@ The theft is over before the bar was, take it away
Config.Hooks.ProgressOver = function()
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:cancelProgress()
    end
end

--@ The inventory stays closed during a theft. on is true at the start and false at the end.
--@ Example with another inventory: LocalPlayer.state:set("invBusy", on, false)
Config.Hooks.BlockInventory = function(on)
    if GetResourceState("raven_inventory") == "started" then
        exports.raven_inventory:block(on)
    end
end

--@ An officer hears about a theft. text is ready to read, alert is the alert of the job. Return true when your own dispatch shows
--@ it, then there is no message and no blip
Config.Hooks.Alert = function(text, coords, alert)
    return false
end

--@ Plays a sound of config.effects.lua. coords is where it comes from, nil when only this player hears it. loop = true goes on
--@ until StopSound gets what this returned
Config.Hooks.PlaySound = function(sound, volume, coords, distance, loop)
    if GetResourceState("raven_notify") == "started" then
        return exports.raven_notify:playSound(sound, { volume = volume, coords = coords, distance = distance, loop = loop })
    elseif type(sound) == "table" and sound.name then
        PlaySoundFrontend(-1, sound.name, sound.set, true)
    end
end

--@ Ends a sound that was played with loop = true
Config.Hooks.StopSound = function(id)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:stopSound(id)
    end
end
