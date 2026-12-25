--@ Server-only file
--@ Resources asked before a player uses, gives or drops anything with the core events
--@ (esx:useItem, esx:giveInventoryItem for the giver, esx:removeInventoryItem): items, money, weapons and ammo
--@ Each entry calls exports[resource][export](playerId). Returning true refuses the action and shows the inventory_locked notice
--@ Only resources whose state is 'started' are asked. A guard that errors never blocks
--@ raven_inventory isLocked = hands up, being searched or being robbed. Default | { { resource = 'raven_inventory', export = 'isLocked' } }
Config.ItemGuards = {
    { resource = 'raven_inventory', export = 'isLocked' },
}

--@ Resources asked before a player gives or drops money, with who, which account, how much and for whom
--@ Each entry calls exports[resource][export](playerId, account, amount, target), target is nil when the money is dropped
--@ Returning true refuses it, a second value is the text the player sees. A guard that is stopped or errors never blocks
--@ A resource can ask for it itself with the export setMoneyGuard, then it is not needed here. false asks nobody. Default | {} @table | boolean
Config.MoneyGuards = {}
