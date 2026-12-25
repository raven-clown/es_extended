Config.Hooks = Config.Hooks or {}

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_your_job". The other hooks run after it happened

--@ Before a popup opens. place is its name in config.places.lua, popup "shop", "gangshop", "welfare" or "rewards"
Config.Hooks.WillOpen = function(playerId, place, popup)
    return true
end

--@ Before a player buys, nothing was taken yet. what = { popup, place, shop, kind = "item", "account", "weapon" or "vehicle", name, count,
--@ price }, with tax and account in a shop for money, with gang and to = "gang" or "buyer" in one for tickets
--@ Example: no weapons without a licence
--@   if what.kind == "weapon" and not exports.my_licences:has(playerId, "weapon") then return false, "You need a licence" end
Config.Hooks.WillBuy = function(playerId, what)
    return true
end

--@ Before a player signs for the welfare of a gang
Config.Hooks.WillSign = function(playerId, gangId)
    return true
end

--@ Before a player takes something out of the welfare store. thing = { kind, name, count }
Config.Hooks.WillTake = function(playerId, gangId, thing)
    return true
end

--@ Before a player takes a reward of the gang, id is its number
Config.Hooks.WillReward = function(playerId, gangId, id)
    return true
end

Config.Hooks.Bought = function(playerId, what)
end

--@ A purchase could not be finished, the gang has its tickets back
Config.Hooks.Returned = function(gangId, what)
end

Config.Hooks.Signed = function(playerId, gangId)
end

Config.Hooks.Taken = function(playerId, gangId, thing)
end

Config.Hooks.Rewarded = function(playerId, gangId, id)
end

--@ True when the player is dead
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end
