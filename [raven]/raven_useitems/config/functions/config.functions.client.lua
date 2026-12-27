Config.Hooks = Config.Hooks or {}
Config.ClientChecks = Config.ClientChecks or {}
Config.ClientEffects = Config.ClientEffects or {}
Config.Progress = Config.Progress or {}

local L = Config.Locale

local function started(name)
    return GetResourceState(name) == "started"
end

--@ Every message raven_useitems shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "no_money" then ... end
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

--@ key is a key of config.locale.lua or a text of your own
local function notify(key, kind)
    Config.Hooks.Notify(L[key] or key, kind or "error", L[key] and key or nil)
end

--@ Runs before a use starts, after the checks of the item. Return false to stop it, and a text or a key of
--@ config.locale.lua to say why. def is the entry of the item in config.items.lua
---@param name string the name of the item
---@param def table the entry in config.items.lua
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillUse = function(name, def)
    return true
end

---@param name string the name of the item
---@param def table the entry in config.items.lua
Config.Hooks.OnStart = function(name, def)
end

--@ done is true when the item was used, false when the use was cancelled or refused
---@param name string the name of the item
---@param def table the entry in config.items.lua
---@param done boolean true when it was used, false when it was cancelled or refused
Config.Hooks.OnEnd = function(name, def, done)
end

--@ Checks run on the user's client before a use starts. Return false and a text or a key of config.locale.lua to stop it
---@return boolean false stops the use
---@return string|nil why, a text or a key of config.locale.lua
Config.ClientChecks.on_land = function()
    local ped = PlayerPedId()
    if IsPedSwimming(ped) or IsPedSwimmingUnderWater(ped) then
        return false, "failed"
    end
    return true
end

---@return boolean false stops the use
---@return string|nil why, a text or a key of config.locale.lua
Config.ClientChecks.in_water = function()
    local ped = PlayerPedId()
    if not (IsPedSwimming(ped) or IsEntityInWater(ped)) then
        return false, "not_in_water"
    end
    if started("raven_oxygen") and exports.raven_oxygen:getUse() then
        return false, "oxygen_on"
    end
    return true
end

--@ Effects the server hands back to the user's client once it has taken the item
--@ target is the server id or vehicle net id the use was aimed at
---@param args table { seconds, label }, the args of the effect in config.items.lua
Config.ClientEffects.unjail = function(args)
    if not started("r5x_jailsystems") then
        return
    end
    if exports.r5x_jailsystems:Unjail(args.seconds) then
        notify(args.label, "success")
    else
        notify("unjail_failed")
    end
end

---@param args table { ped }, the args of the effect in config.items.lua
Config.ClientEffects.ped = function(args)
    if started("raven_pedmenu") then
        exports.raven_pedmenu:ChangePed(args.ped)
    end
end

Config.ClientEffects.oxygen = function()
    if started("raven_oxygen") then
        exports.raven_oxygen:UseOxygen()
    end
end

---@param target integer the server id the use was aimed at
Config.ClientEffects.bodybag = function(_, target)
    TriggerServerEvent("r5x_bodybag:server:addbodybag", target)
end

--@ Progress bar while a use runs
---@param name string the name of the item
---@param def table the entry in config.items.lua
Config.Progress.start = function(name, def)
    if started("raven_progress") then
        exports.raven_progress:progress({ item = name, duration = def.duration })
    end
end

---@param name string the name of the item
---@param def table the entry in config.items.lua
Config.Progress.stop = function(name, def)
end
