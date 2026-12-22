return function(self, accountName, money, reason)
    reason = reason or "Unknown"
    local amount = Core.ToMoney(money, false, true)

    if not amount then
        return ESX.Trace('error', ("Invalid Input! Tried To Add Invalid Number -> ^5%s^1 To Account ^5%s^1 For Player ^5%s^1"):format(money, accountName, self.playerId), true, "money")
    end

    if amount > 0 then
        local account = self.getAccount(accountName)
        if account then
            amount = account.round and ESX.Math.Round(amount) or amount

            local total = Core.ToBalance(self.accounts[account.index].money + amount)

            if not total then
                ESX.Trace('error', ("Overflow Detected! Tried To Overflow Account ^5%s^1 For Player ^5%s^1!"):format(accountName, self.playerId), true, "money")
                return false
            end

            self.accounts[account.index].money = total

            Core.MarkPlayerDirty(self.source)
            Core.Ledger(self, "account", account.name, amount, total, reason)
            TriggerEvent("esx:playerDataChanged", self.source, "accounts")
            self.triggerEvent("esx:setAccountMoney", account)
            TriggerEvent("esx:addAccountMoney", self.source, accountName, amount, reason)

            return true
        else
            ESX.Trace('error', ("Account Not Found! Tried To Add Money To Invalid Account ^5%s^1 For Player ^5%s^1!"):format(accountName, self.playerId), true, "money")
        end
    else
        ESX.Trace('error', ("Invalid Amount! Money Must Be Greater Than 0. Received: ^5%s^1 For Account ^5%s^1 (Player: ^5%s^1)"):format(amount, accountName, self.playerId), true, "money")
    end
end