Config.Hooks = Config.Hooks or {}

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "not_for_you". The other hooks run after it happened

--@ Before a panel opens. shop is its name in config.shops.lua, "wardrobe" or "staff". The character creator does not ask
---@param playerId integer the server id of the player
---@param shop string its name in config.shops.lua, "wardrobe" or "staff"
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillOpen = function(playerId, shop)
    return true
end

--@ Before a player buys, nothing was taken yet. what = { shop, parts = { "torso", ... }, changes = { torso_1 = 5, ... }, price, account }
--@ Example: nobody changes their face while they are wanted
--@   if what.shop == "surgery" and exports.my_police:isWanted(playerId) then return false, "Not while the police looks for you" end
---@param playerId integer the server id of the player
---@param what table { shop, parts, changes, price, account }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillBuy = function(playerId, what)
    return true
end

--@ Before a player keeps what they wear
---@param playerId integer the server id of the player
---@param name string the name of the outfit
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillSave = function(playerId, name)
    return true
end

--@ Before a player puts on an outfit, id is its number
---@param playerId integer the server id of the player
---@param id integer the number of the outfit
---@param name string its name
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillWear = function(playerId, id, name)
    return true
end

--@ Before somebody nearby is asked whether they want an outfit
---@param playerId integer the server id of the player
---@param targetId integer the server id of the other player
---@param name string the name of the outfit
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillSend = function(playerId, targetId, name)
    return true
end

--@ Before staff or a script lock a piece or unlock it. staffId is 0 for a script. lock = { id, sex, part, piece, colour, who }
---@param staffId integer the server id of the staff member
---@param lock table { id, sex, part, piece, colour, who }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillLock = function(staffId, lock)
    return true
end

---@param staffId integer the server id of the staff member
---@param lock table { id, sex, part, piece, colour, who }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillUnlock = function(staffId, lock)
    return true
end

--@ A character is finished. again is true when it was finished before, for example with a reskin card
--@ Example: a starter outfit in the wardrobe, only for a new one: if not again then ... end
---@param playerId integer the server id of the player
---@param again boolean true for a character that was finished before
Config.Hooks.Created = function(playerId, again)
end

---@param playerId integer the server id of the player
---@param what table { shop, parts, changes, price, account }
Config.Hooks.Bought = function(playerId, what)
end

---@param playerId integer the server id of the player
---@param id integer the number of the outfit
---@param name string its name
Config.Hooks.Worn = function(playerId, id, name)
end

---@param playerId integer the server id of the player
---@param slots integer how many places for outfits they bought so far
Config.Hooks.SlotBought = function(playerId, slots)
end

---@param playerId integer the server id of the player
---@param targetId integer the server id of the other player
---@param name string the name of the outfit
Config.Hooks.Sent = function(playerId, targetId, name)
end

---@param staffId integer the server id of the staff member
---@param lock table { id, sex, part, piece, colour, who }
Config.Hooks.Locked = function(staffId, lock)
end

---@param staffId integer the server id of the staff member
---@param lock table { id, sex, part, piece, colour, who }
Config.Hooks.Unlocked = function(staffId, lock)
end

--@ True when the player is dead
---@param playerId integer the server id of the player
---@return boolean true when the player is down
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end
