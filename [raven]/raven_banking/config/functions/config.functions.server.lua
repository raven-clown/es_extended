Config.Hooks = Config.Hooks or {}

--@ place = { name, channel, label, coords }, nil when a script opened the bank
--@ account = { id, number, kind, owner, name, balance }

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "no_access". The hooks without Will run after it happened

--@ Before the window opens. Example: nobody with a warrant uses a branch
--@   return not (place and place.channel == "branch" and exports.my_police:isWanted(playerId)), "no_access"
---@param playerId integer the server id of the player
---@param place table|nil { name, channel, label, coords }, nil when a script opens it
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillOpen = function(playerId, place)
    return true
end

--@ Before money moves. action is "deposit", "withdraw", "transfer", "envelope" or "bill", target is the account a transfer goes to.
--@ The default asks raven_billing, while it runs, whether somebody with open bills may send money out of their main account or their
--@ savings to others
---@param playerId integer the server id of the player
---@param action string "deposit", "withdraw", "transfer", "envelope" or "bill"
---@param account table { id, number, kind, owner, name, balance }
---@param amount integer how much
---@param target table|nil the account a transfer goes to, with the same fields
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillMove = function(playerId, action, account, amount, target)
    local sends = action == "envelope" or action == "transfer" and not (target and target.owner == account.owner)
    local act = account.kind == "main" and "bank" or account.kind == "personal" and "savings"
    if sends and act and GetResourceState("raven_billing") == "started" then
        local ok, blocked, why = pcall(function()
            return exports.raven_billing:isBlocked(playerId, act, amount)
        end)
        if ok and blocked then
            return false, why
        end
    end
    return true
end

--@ A transfer that repeats out of the main account only goes out while its player is here. Return true when one out of another account
--@ has to wait for the player as well. By default that is savings that go to somebody else while raven_billing runs, because
--@ WillMove can only ask about open bills of somebody who is here
---@param account table { id, number, kind, owner, name, balance }
---@param target table the account it goes to, with the same fields
---@return boolean true lets it wait
Config.Hooks.WaitsForOwner = function(account, target)
    return account.kind == "personal" and target.owner ~= account.owner and GetResourceState("raven_billing") == "started"
end

--@ Before a new account of the kind is opened
---@param playerId integer the server id of the player
---@param kind string the name of the kind of account
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCreate = function(playerId, kind)
    return true
end

--@ Before an account is closed
---@param playerId integer the server id of the player
---@param account string the account: "money", "bank" or "black_money"
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillClose = function(playerId, account)
    return true
end

--@ Before somebody is invited to an account. rights is a list of names, see config.rights.lua
---@param playerId integer the server id of the player
---@param account table { id, number, kind, owner, name, balance }
---@param identifier string the identifier of the character
---@param rights string[] the names from config.rights.lua
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillInvite = function(playerId, account, identifier, rights)
    return true
end

--@ Before a receipt is printed as an item. Example: it costs a sheet of paper
--@   return exports.my_shop:takePaper(playerId), "refused"
---@param playerId integer the server id of the player
---@param account string the account: "money", "bank" or "black_money"
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillPrint = function(playerId, account)
    return true
end

--@ What an action costs, on top of the amount. fee is what the config says. Example: VIPs pay nothing
--@   return exports.raven_core:getGroup(playerId) == "vip" and 0 or fee
---@param playerId integer the server id of the player
---@param action string "deposit", "withdraw", "transfer", "envelope" or "bill"
---@param account table { id, number, kind, owner, name, balance }
---@param amount integer how much
---@param fee integer what the config says
---@return integer what is taken on top
Config.Hooks.Fee = function(playerId, action, account, amount, fee)
    return fee
end

--@ Whether a player shows up in the list of people close by, for example not with a mask on or as staff nobody sees
---@param playerId integer the server id of the player
---@param otherId integer the server id of the other player
---@return boolean|nil false refuses it
Config.Hooks.CanBeSeen = function(playerId, otherId)
    return true
end

---@param playerId integer the server id of the player
---@param place table|nil { name, channel, label, coords }, nil when a script opened it
Config.Hooks.Opened = function(playerId, place)
end

---@param playerId integer the server id of the player
---@param place table|nil { name, channel, label, coords }, nil when a script opened it
Config.Hooks.Closed = function(playerId, place)
end

--@ A player moved money. target is only there for a transfer
---@param playerId integer the server id of the player
---@param action string "deposit", "withdraw", "transfer", "envelope" or "bill"
---@param account table { id, number, kind, owner, name, balance }
---@param amount integer how much
---@param fee integer what was taken on top
---@param target table|nil the account a transfer went to, with the same fields
Config.Hooks.Moved = function(playerId, action, account, amount, fee, target)
end

---@param playerId integer the server id of the player
---@param account string the account: "money", "bank" or "black_money"
Config.Hooks.Created = function(playerId, account)
end

---@param playerId integer the server id of the player
---@param account string the account: "money", "bank" or "black_money"
Config.Hooks.ClosedAccount = function(playerId, account)
end

--@ A player said yes to an invitation
---@param playerId integer the server id of the player
---@param account table { id, number, kind, owner, name, balance }
---@param rights string[] the names from config.rights.lua
Config.Hooks.Joined = function(playerId, account, rights)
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

--@ True while the player may not touch what they own, for example handcuffed or being robbed.
--@ The default asks raven_core's item guards
---@param playerId integer the server id of the player
---@return boolean true while the player may not use items
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end
