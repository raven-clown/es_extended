Config.ClientChecks = Config.ClientChecks or {}
Config.ClientEffects = Config.ClientEffects or {}
Config.Progress = Config.Progress or {}

local L = Config.Locale

local function started(name)
    return GetResourceState(name) == "started"
end

local function notify(text, kind)
    TriggerEvent("esx:showNotification", text, kind or "error")
end

--@ Checks run on the user's client before a use starts. Return false and a message to stop it
Config.ClientChecks.on_land = function()
    local ped = PlayerPedId()
    if IsPedSwimming(ped) or IsPedSwimmingUnderWater(ped) then
        return false, L.failed
    end
    return true
end

Config.ClientChecks.in_water = function()
    local ped = PlayerPedId()
    if not (IsPedSwimming(ped) or IsEntityInWater(ped)) then
        return false, L.not_in_water
    end
    if started("raven_oxygen") and exports.raven_oxygen:getUse() then
        return false, L.oxygen_on
    end
    return true
end

--@ Effects the server hands back to the user's client once it has taken the item
--@ target is the server id or vehicle net id the use was aimed at
Config.ClientEffects.unjail = function(args)
    if not started("r5x_jailsystems") then
        return
    end
    if exports.r5x_jailsystems:Unjail(args.seconds) then
        notify(args.label, "success")
    else
        notify(L.unjail_failed)
    end
end

Config.ClientEffects.reskin = function()
    TriggerEvent("sm_skin:OpenMenuSkin")
end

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

Config.ClientEffects.bodybag = function(_, target)
    TriggerServerEvent("r5x_bodybag:server:addbodybag", target)
end

--@ Progress bar while a use runs
Config.Progress.start = function(name, def)
    if started("raven_progress") then
        exports.raven_progress:progress({ item = name, duration = def.duration })
    end
end

Config.Progress.stop = function(name, def)
end
