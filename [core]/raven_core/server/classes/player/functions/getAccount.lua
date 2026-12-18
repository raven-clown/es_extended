return function(self, account)
    account = string.lower(account)
    local index = ESX.AccountsIndex[account]
    if index and self.accounts[index] then
        return self.accounts[index]
    end
    return nil
end