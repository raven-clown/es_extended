--@ Server-only file
--@ Resources asked before a player uses, gives or drops anything with the core events
--@ (esx:useItem, esx:giveInventoryItem for the giver, esx:removeInventoryItem): items, money, weapons and ammo
--@ Each entry calls exports[resource][export](playerId). Returning true refuses the action and shows the inventory_locked notice
--@ Only resources whose state is 'started' are asked. A guard that errors never blocks
--@ raven_inventory isLocked = hands up, being searched or being robbed. Default | { { resource = 'raven_inventory', export = 'isLocked' } }
Config.ItemGuards = {
    { resource = 'raven_inventory', export = 'isLocked' },
}
