return function(self, accountName, money, reason)
    reason = reason or "unknown"

    local balance = Core.ToBalance(money)

    if not balance then
        ESX.Trace('error', ("Tried To Set Account ^5%s^1 For Player ^5%s^1 To An Invalid Number -> ^5%s^1"):format(accountName, self.playerId, money), true, "money")
        return false
    end

    local account = self.getAccount(accountName)

    if not account then
        ESX.Trace('error', ("Tried To Set Invalid Account ^5%s^1 For Player ^5%s^1!"):format(accountName, self.playerId), true, "money")
        return false
    end

    if balance < 0 and not Core.AccountAllowsNegative(account.name) then
        ESX.Trace('error', ("Tried To Set Account ^5%s^1 For Player ^5%s^1 To A Negative Value -> ^5%s^1"):format(accountName, self.playerId, money), true, "money")
        return false
    end

    balance = account.round and ESX.Math.Round(balance) or balance
    local before = self.accounts[account.index].money
    self.accounts[account.index].money = balance

    Core.MarkPlayerDirty(self.source)
    Core.Ledger(self, "account", account.name, balance - before, balance, reason)
    TriggerEvent("esx:playerDataChanged", self.source, "accounts")
    self.triggerEvent("esx:setAccountMoney", account)
    TriggerEvent("esx:setAccountMoney", self.source, accountName, balance, reason)

    return true
end
