--@ Accounts that never show in the inventory and can never be searched
Config.HiddenAccounts = {
    bank = true,
}

--@ Category of each account, anything not listed is "accounts"
Config.AccountCategory = {}

--@ Which buttons accounts get in the UI, same format as Config.ItemActions
--@ Accounts in the core's Config.NonTransferableAccounts are refused by the server whatever this says
Config.AccountActions = {
    shortcut = { type = "blacklist", list = { "money", "black_money" } },
    use = { type = "whitelist", list = {} },
    drop = { type = "blacklist", list = { "money", "black_money" } },
    give = { type = "whitelist", list = { "money", "black_money" } },
}
