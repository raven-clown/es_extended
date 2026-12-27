Config.Hooks = Config.Hooks or {}

--@ bill is a table like the export getBills gives: { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note, ... }

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "no_access". The other hooks run after it happened

--@ Before a player writes a bill. data = { kind, agency, amount, reasons, note }
--@ Example: no fines for somebody in jail
--@   return not exports.my_jail:isInside(targetId)
---@param playerId integer the server id of the player
---@param targetId integer the server id of the other player
---@param data table { kind, agency, amount, reasons, note }
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillIssue = function(playerId, targetId, data)
    return true
end

--@ Before a player pays, their own bill or the one of somebody else, see player in it. The money that is taken by itself does not ask
---@param playerId integer the server id of the player
---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
---@param amount integer how much
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillPay = function(playerId, bill, amount)
    return true
end

--@ Before a bill is cancelled. playerId is nil when a script or the console does it
---@param playerId integer|nil the server id of who does it, nil for a script or the console
---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
---@param reason string what they wrote
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCancel = function(playerId, bill, reason)
    return true
end

--@ Before staff or a script gives a bill another amount. playerId is nil when a script does it
---@param playerId integer|nil the server id of who does it, nil for a script
---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
---@param amount integer the new amount
---@param reason string what they wrote
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillChange = function(playerId, bill, amount, reason)
    return true
end

--@ Before a player disputes a bill, text is what they wrote
---@param playerId integer the server id of the player
---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
---@param text string what the player wrote
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillDispute = function(playerId, bill, text)
    return true
end

--@ Before somebody decides about it. verdict is "keep", "lower" or "cancel", amount what the bill would cost with "lower".
--@ playerId is nil when a script or the console does it
---@param playerId integer|nil the server id of who does it, nil for a script or the console
---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
---@param verdict string "keep", "lower" or "cancel"
---@param amount integer how much
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillJudge = function(playerId, bill, verdict, amount)
    return true
end

--@ Before a player pays the first of several instalments. bills is a list of them, amount the first instalment
---@param playerId integer the server id of the player
---@param bills table[] the bills that are paid together
---@param count integer how many instalments
---@param amount integer the first instalment
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillPlan = function(playerId, bills, count, amount)
    return true
end

--@ Whether the money of a player can be taken by itself right now. Return false to wait, it is tried again with the next look.
--@ Example: not during an event of yours
---@param playerId integer the server id of the player
---@return boolean|nil false refuses it
Config.Hooks.CanCollect = function(playerId)
    return true
end

--@ Whether somebody shows up in the pad of a player, for example not with a mask on or as staff nobody sees
---@param playerId integer the server id of the player
---@param otherId integer the server id of the other player
---@return boolean|nil false refuses it
Config.Hooks.CanBeSeen = function(playerId, otherId)
    return true
end

---@param playerId integer|nil the server id of who wrote it, nil for a script
---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
Config.Hooks.Issued = function(playerId, bill)
end

--@ byItself is true when the money was taken because the time was over. payer is an identifier when somebody else paid
---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
---@param amount integer how much
---@param byItself boolean true when it was taken because the time was over
---@param payer string|nil the identifier of somebody else who paid
Config.Hooks.Paid = function(bill, amount, byItself, payer)
end

---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
---@param reason string|nil what they wrote
---@param refund integer what goes back to the player
Config.Hooks.Cancelled = function(bill, reason, refund)
end

--@ was is what it cost before, refund what goes back to the player
---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
---@param was integer what it cost before
---@param reason string|nil what they wrote
---@param refund integer what goes back to the player
Config.Hooks.Changed = function(bill, was, reason, refund)
end

---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
---@param text string what the player wrote
Config.Hooks.Disputed = function(bill, text)
end

--@ refund is what goes back to the player
---@param bill table { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note and so on }
---@param verdict string "keep", "lower" or "cancel"
---@param text string|nil what the judge wrote
---@param refund integer what goes back to the player
Config.Hooks.Judged = function(bill, verdict, text, refund)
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

--@ The bank. Change these three functions to use another one. Without a bank the money of an agency waits in raven_billing, and
--@ players pay with cash and their main account
Config.Bank = {}

local function bank()
    return GetResourceState("raven_banking") == "started" and exports.raven_banking or nil
end

--@ The accounts a player owns next to the main account: { { number, name, balance }, ... }
---@param playerId integer the server id of the player
---@param kinds table<string, boolean> The ones of Config.Collect.accounts
---@return table[]|nil accounts nil when the bank can not say it right now
Config.Bank.accounts = function(playerId, kinds)
    local out = {}
    if GetResourceState("raven_banking") == "missing" then
        return out
    end
    local list = bank() and bank():getAccounts(playerId)
    if type(list) ~= "table" then
        return nil
    end
    for _, account in ipairs(list) do
        if kinds[account.kind] and type(account.balance) == "number" then
            out[#out + 1] = { number = account.number, name = account.name ~= "" and account.name or account.label, balance = account.balance }
        end
    end
    return out
end

--@ Whether there is such an account, for example "job:police"
---@param account string the name of the account, for example "job:police"
---@return boolean
Config.Bank.has = function(account)
    return bank() ~= nil and type(bank():getAccount(account)) == "table"
end

--@ Changes an account. amount below zero takes. The same ref again has to do nothing and answer like the first time, that is how the
--@ money is safe when an answer gets lost.
--@ again is true when this ref may have been sent before. Then a no only counts when it is sure that the bank did nothing the first
--@ time either. raven_banking looks at the ref before it looks at the money, so that is no_money, and only that: an account that was
--@ closed meanwhile is a no as well, although it may have paid
---@param account string the name of the account, for example "job:police"
---@param amount integer how much, below zero takes
---@param ref string the same one never counts twice
---@param note string what the history says
---@param again boolean true when this ref may have been sent before
---@return boolean|nil ok nil when nobody knows, then it is asked again with the same ref
Config.Bank.change = function(account, amount, ref, note, again)
    if not bank() then
        return nil
    end
    local ok, why
    if amount < 0 then
        ok, why = bank():remove(account, -amount, { ref = ref, note = note })
    else
        ok, why = bank():add(account, amount, { ref = ref, note = note })
    end
    if ok then
        return true
    end
    if why == "database" or why == "not_ready" or why == nil or again and why ~= "no_money" then
        return nil
    end
    return false
end
