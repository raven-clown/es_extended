--@ Player money accounts. round = false to allow decimals
--@ negative = true  the balance may go below 0 (fines, debt, fees) through removeAccountMoney and setAccountMoney
--@ negative = false the balance cannot go below 0, a removal that would go negative is refused and returns false
--@ Left out = may go negative. Giving or dropping money between players always needs enough balance
Config.Accounts = {
    { name = 'bank', label = TranslateCap("account_bank"), negative = true },
    { name = 'black_money', label = TranslateCap("account_black_money"), negative = true },
    { name = 'money', label = TranslateCap("account_money"), negative = true },
}

--@ Starting money for new players
Config.StartingAccountMoney = {
    bank = 5000,
    money = 5000,
    black_money = 0,
}

--@ Accounts that cannot be given or dropped through esx:giveInventoryItem / esx:removeInventoryItem
Config.NonTransferableAccounts = {
    bank = true,
}

--@ Spawn points for new players, one is picked at random
Config.DefaultSpawns = {
    { x = 222.2027, y = -864.0162, z = 30.2922, heading = 1.0 },
}

--@ Most weight a player can carry. -1 turns the weight system off. Default | 30 @number
Config.MaxWeight = 30

--@ Groups that count as admins (skip anti-cheat checks, can use admin commands)
Config.AdminGroups = {
    admin = true,
    superadmin = true,
}
