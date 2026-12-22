Config.Hooks = Config.Hooks or {}

--@ Every message raven_admin shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "Warned" then ... end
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

--@ Announcements and restart warnings. by is the name of the staff member, own is true when the server itself says it.
--@ Return true when you showed it yourself, otherwise the panel's banner is used
Config.Hooks.Announce = function(text, by, seconds, own)
    if GetResourceState("raven_notify") ~= "started" then
        return false
    end
    return exports.raven_notify:announce({ text = text, by = not own and by or nil, seconds = seconds, sender = own and "system" or "admin" })
end

--@ Runs before the panel asks the server to open. Return false to keep it closed
Config.Hooks.CanOpen = function()
    return true
end

--@ Run when the panel opens and closes, to hide your HUD for example
Config.Hooks.Opened = function()
end

Config.Hooks.Closed = function()
end

--@ Runs when a self tool ("noclip", "god", "names" and so on) goes on or off
Config.Hooks.OnTool = function(name, on)
    --@ The names of the panel and those of raven_playersname would lie on top of each other
    if name == "names" and GetResourceState("raven_playersname") == "started" then
        exports.raven_playersname:hide(on)
    end
end

--@ Runs after staff healed or revived this player, for injuries of a medical script for example
Config.Hooks.OnHeal = function()
end

Config.Hooks.OnRevive = function()
end

--@ Runs after staff spawned, repaired, tuned or cleaned a vehicle. what is "spawn", "fix", "tune" or "clean".
--@ Example for a fuel script: if what ~= "clean" then exports.my_fuel:SetFuel(vehicle, 100.0) end
Config.Hooks.OnVehicle = function(what, vehicle)
end
