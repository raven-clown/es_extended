return function(self, accountName, money, reason)
    reason = reason or "Unknown"
    local amount = Core.ToMoney(money, false, true)

    if not amount then
        return ESX.Trace('error', ("Invalid Input! Tried To Remove Invalid Number -> ^5%s^1 From Account ^5%s^1 For Player ^5%s^1"):format(money, accountName, self.playerId), true, "money")
    end

    if amount > 0 then
        local account = self.getAccount(accountName)
        if account then
            amount = account.round and ESX.Math.Round(amount) or amount
            
            local currentMoney = self.accounts[account.index].money
            if currentMoney - amount > currentMoney or not Core.ToBalance(currentMoney - amount) then
                return ESX.Trace('error', ("Underflow Detected! Tried To Underflow Account ^5%s^1 For Player ^5%s^1!"):format(accountName, self.playerId), true, "money")
            end

            if currentMoney - amount < 0 and not Core.AccountAllowsNegative(account.name) then
                ESX.Trace('error', ("Account ^5%s^1 Of Player ^5%s^1 Cannot Go Below Zero, Removal Of ^5%s^1 Refused"):format(accountName, self.playerId, amount), true, "money")
                return false
            end

            self.accounts[account.index].money = currentMoney - amount

            Core.MarkPlayerDirty(self.source)
            Core.Ledger(self, "account", account.name, -amount, currentMoney - amount, reason)
            TriggerEvent("esx:playerDataChanged", self.source, "accounts")
            self.triggerEvent("esx:setAccountMoney", account)
            TriggerEvent("esx:removeAccountMoney", self.source, accountName, amount, reason)

            return true
        else
            ESX.Trace('error', ("Account Not Found! Tried To Remove Money From Invalid Account ^5%s^1 For Player ^5%s^1!"):format(accountName, self.playerId), true, "money")
        end
    else
        ESX.Trace('error', ("Invalid Amount! Money Must Be Greater Than 0. Received: ^5%s^1 For Account ^5%s^1 (Player: ^5%s^1)"):format(amount, accountName, self.playerId), true, "money")
    end
end