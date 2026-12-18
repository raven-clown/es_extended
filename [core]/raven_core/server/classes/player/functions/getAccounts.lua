return function(self, minimal)
    if not minimal then
        return self.accounts
    end

    local minimalAccounts = {}

    for i = 1, #self.accounts do
        minimalAccounts[self.accounts[i].name] = self.accounts[i].money
    end

    return minimalAccounts
end