Config.Hooks = Config.Hooks or {}

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_for_you". The other hooks run after it happened

--@ Before a panel opens. shop is its name in config.shops.lua, "wardrobe" or "staff". The character creator does not ask
Config.Hooks.WillOpen = function(playerId, shop)
    return true
end

--@ Before a player buys, nothing was taken yet. what = { shop, parts = { "torso", ... }, changes = { torso_1 = 5, ... }, price, account }
--@ Example: nobody changes their face while they are wanted
--@   if what.shop == "surgery" and exports.my_police:isWanted(playerId) then return false, "Not while the police looks for you" end
Config.Hooks.WillBuy = function(playerId, what)
    return true
end

--@ Before a player keeps what they wear
Config.Hooks.WillSave = function(playerId, name)
    return true
end

--@ Before a player puts on an outfit, id is its number
Config.Hooks.WillWear = function(playerId, id, name)
    return true
end

--@ Before somebody nearby is asked whether they want an outfit
Config.Hooks.WillSend = function(playerId, targetId, name)
    return true
end

--@ Before staff or a script lock a piece or unlock it. staffId is 0 for a script. lock = { id, sex, part, piece, colour, who }
Config.Hooks.WillLock = function(staffId, lock)
    return true
end

Config.Hooks.WillUnlock = function(staffId, lock)
    return true
end

--@ A character is finished. again is true when it was finished before, for example with a reskin card
--@ Example: a starter outfit in the wardrobe, only for a new one: if not again then ... end
Config.Hooks.Created = function(playerId, again)
end

Config.Hooks.Bought = function(playerId, what)
end

Config.Hooks.Worn = function(playerId, id, name)
end

Config.Hooks.SlotBought = function(playerId, slots)
end

Config.Hooks.Sent = function(playerId, targetId, name)
end

Config.Hooks.Locked = function(staffId, lock)
end

Config.Hooks.Unlocked = function(staffId, lock)
end

--@ True when the player is dead
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end
