Config.Hooks = Config.Hooks or {}

--@ Every message raven_garage shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "no_money" then ... end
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

--@ The text shown while the player stands at a point, and taking it away again
--@ point = { kind = "garage", "pound" or "store", index = its place in Config.Garages, Config.Pounds or Config.Stores, coords = vector3 }
Config.Hooks.ShowText = function(text, point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:prompt({ text = text, coords = point.coords })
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

--@ Run when the player steps into and out of a point. ExitedPoint runs after the text is hidden, so it can show another one
Config.Hooks.EnteredPoint = function(point)
end

Config.Hooks.ExitedPoint = function(point)
end

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "no_access". The hooks without Will run after it happened. The server has the same hooks in
--@ config.functions.server.lua, put rules that must hold there

--@ kind is "garage" or "pound", def is its entry in config/garages or config/pounds
Config.Hooks.CanOpen = function(kind, def)
    return true
end

Config.Hooks.Opened = function(kind, def)
end

Config.Hooks.Closed = function(kind, def)
end

--@ action is "spawn", "repair", "refuel", "rename", "trunk" or "rent" in a garage, "retrieve", "retrieve_repair" or "send" in a pound
Config.Hooks.WillAction = function(kind, action, plate, def)
    return true
end

--@ Runs on the driver after a vehicle is taken out. Swap in your fuel script here
Config.Hooks.OnSpawned = function(vehicle, fuel, plate)
    SetVehicleFuelLevel(vehicle, fuel + 0.0)
end

--@ def is the entry in config/stores
Config.Hooks.WillStore = function(vehicle, plate, def)
    return true
end

Config.Hooks.OnStored = function(plate, garage)
end

--@ A vehicle was sent from a pound to a garage
Config.Hooks.OnSent = function(plate, garage)
end

--@ Fuel of the vehicle being stored. Swap in your fuel script here
Config.Hooks.GetFuel = function(vehicle)
    return GetVehicleFuelLevel(vehicle)
end

--@ Runs after a prop or ped of a point is placed and before it is removed. kind is "object" or "ped"
Config.Hooks.PropSpawned = function(kind, entity, point)
end

Config.Hooks.PropRemoved = function(kind, entity, point)
end

--@ True while another window is open, the garage does not open on top of it
Config.Hooks.Busy = function()
    return GetResourceState("raven_inventory") == "started" and exports.raven_inventory:isOpen()
end
