Config.Hooks = Config.Hooks or {}

--@ bill is a table like the export getBills gives: { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note, ... }

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "no_access". The other hooks run after it happened

--@ Before a player writes a bill. data = { kind, agency, amount, reasons, note }
--@ Example: no fines for somebody in jail
--@   return not exports.my_jail:isInside(targetId)
Config.Hooks.WillIssue = function(playerId, targetId, data)
    return true
end

--@ Before a player pays with the window or a command. The money that is taken by itself does not ask
Config.Hooks.WillPay = function(playerId, bill, amount)
    return true
end

--@ Before a bill is cancelled. playerId is nil when a script or the console does it
Config.Hooks.WillCancel = function(playerId, bill, reason)
    return true
end

--@ Whether the money of a player can be taken by itself right now. Return false to wait, it is tried again with the next look.
--@ Example: not during an event of yours
Config.Hooks.CanCollect = function(playerId)
    return true
end

--@ Whether somebody shows up in the pad of a player, for example not with a mask on or as staff nobody sees
Config.Hooks.CanBeSeen = function(playerId, otherId)
    return true
end

Config.Hooks.Issued = function(playerId, bill)
end

--@ byItself is true when the money was taken because the time was over
Config.Hooks.Paid = function(bill, amount, byItself)
end

Config.Hooks.Cancelled = function(bill, reason, refund)
end

--@ True when the player is dead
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
---@param kinds table<string, boolean> The ones of Config.Collect.accounts
Config.Bank.accounts = function(playerId, kinds)
    local out = {}
    local list = bank() and bank():getAccounts(playerId)
    for _, account in ipairs(type(list) == "table" and list or {}) do
        if kinds[account.kind] and type(account.balance) == "number" then
            out[#out + 1] = { number = account.number, name = account.name ~= "" and account.name or account.label, balance = account.balance }
        end
    end
    return out
end

--@ Whether there is such an account, for example "job:police"
Config.Bank.has = function(account)
    return bank() ~= nil and type(bank():getAccount(account)) == "table"
end

--@ Changes an account. amount below zero takes. The same ref again has to do nothing and answer like the first time, that is how the
--@ money is safe when an answer gets lost.
--@ again is true when this ref may have been sent before. Then a no only counts when it is sure that the bank did nothing the first
--@ time either. raven_banking looks at the ref before it looks at the money, so that is no_money, and only that: an account that was
--@ closed meanwhile is a no as well, although it may have paid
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
