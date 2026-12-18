return function()
    local index = {}

    for i = 1, #Config.Accounts do
        local account = Config.Accounts[i]
        account.round = account.round or account.round == nil
        index[account.name] = i
    end

    ESX.AccountsIndex = index
end
