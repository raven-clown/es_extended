Config.Hooks = Config.Hooks or {}

--@ Every message raven_gameshop shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "full" then ... end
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

--@ The text shown while the player stands at a point, and taking it away again
--@ point = { key = the name of the machine, index = its place in points, coords = vector3 }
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

--@ Run when the player steps into and out of a point. ExitedPoint runs after the text is hidden, so it can show another one
---@param point table { key, index, coords }
Config.Hooks.EnteredPoint = function(point)
end

---@param point table { key, index, coords }
Config.Hooks.ExitedPoint = function(point)
end

--@ Runs after a prop or ped of a point is placed and before it is removed. kind is "object" or "ped"
---@param kind string "object" or "ped"
---@param entity integer the handle of the entity
---@param point table { key, index, coords }
Config.Hooks.PropSpawned = function(kind, entity, point)
end

---@param kind string "object" or "ped"
---@param entity integer the handle of the entity
---@param point table { key, index, coords }
Config.Hooks.PropRemoved = function(kind, entity, point)
end

--@ Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why.
--@ Put rules that must hold in config.functions.server.lua, a player can change this file
---@param machineName string the name of the machine
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(machineName)
    return true
end

--@ The window is there. machineName is nil for an item
---@param setName string the name of the set
---@param machineName string|nil the name of the machine, nil for an item
Config.Hooks.Opened = function(setName, machineName)
end

---@param setName string the name of the set
---@param machineName string|nil the name of the machine, nil for an item
Config.Hooks.Closed = function(setName, machineName)
end

--@ Somebody on the server won something big. kind and name are what it is, rarity is a name of Config.Rarities
---@param text string what everybody reads
---@param kind string "item", "account", "weapon" or "vehicle"
---@param name string its name
---@param rarity string|nil a name of Config.Rarities
Config.Hooks.Announced = function(text, kind, name, rarity)
    Config.Hooks.Notify(text, "info", "announce")
end

--@ Plays a sound of config.effects.lua. coords is where it comes from, nil when only this player hears it. loop = true goes on
--@ until StopSound gets what this returned
---@param sound string|table the name of the sound of raven_notify, or { name, set } of the game
---@param volume number|nil 0.0 to 1.0
---@param coords vector3|nil the place in the world, nil when only this player hears it
---@param distance number|nil how far it can be heard, in metres
---@param loop boolean|nil true goes on until StopSound
---@return any what StopSound gets to end it
Config.Hooks.PlaySound = function(sound, volume, coords, distance, loop)
    if GetResourceState("raven_notify") == "started" then
        return exports.raven_notify:playSound(sound, { volume = volume, coords = coords, distance = distance, loop = loop })
    elseif type(sound) == "table" and sound.name then
        PlaySoundFrontend(-1, sound.name, sound.set, true)
    end
end

--@ Ends a sound that was played with loop = true
---@param id any what PlaySound returned
Config.Hooks.StopSound = function(id)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:stopSound(id)
    end
end
