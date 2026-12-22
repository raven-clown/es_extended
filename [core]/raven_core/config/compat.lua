--@ Switches for scripts written for older cores or other frameworks built on ESX
--@ Switches that only add something new are on by default, switches that change how the core behaves are off
Config.Compat = {
    --@ xPlayer.getBank(), xPlayer.addBank(amount, reason) and xPlayer.removeBank(amount, reason) on the 'bank' account
    --@ Needed by paid inventory, vault, garage and crafting resources whose framework config calls xPlayer.getBank(). Default | true @boolean
    BankMethods = true,

    --@ Server event nc:setPlayerName (playerId, name) when a player loads and on xPlayer.setName
    --@ Server event nc:setPlayerGroup (playerId, group, lastGroup) when a player loads (lastGroup nil) and on xPlayer.setGroup
    --@ Needed by vault and name list resources that cache player names from these events. Default | true @boolean
    NameGroupEvents = true,

    --@ esx_skin:save sent from a client with no edit session and outside every edit zone is accepted for clothes and accessories only
    --@ Face, hair, sex and model keys in it are dropped without a word, and the player is never flagged for it
    --@ Needed by inventories that put on and take off accessories by sending esx_skin:save. false = such saves are refused and flagged as before. Default | false @boolean
    LegacySkinSave = false,

    --@ The inventory resource owns weapon ammo: the core stops sending esx:updateWeaponAmmo from the client
    --@ and the server ignores that event. The inventory writes ammo on the server with xPlayer.updateWeaponAmmo
    --@ Needed by inventories that report ammo themselves (they ask the framework's own ammo sync to be turned off). Default | false @boolean
    InventoryOwnsAmmo = false,

    --@ Every item change is also sent to the client as the net events esx:addInventoryItem / esx:removeInventoryItem (name, countAfterChange)
    --@ Needed by client scripts that listen through ESX.SecureNetEvent, which ignores the local events the core fires after esx:inventorySync
    --@ One more packet per change. While on, the client no longer fires those two as local events after esx:inventorySync. Default | false @boolean
    ItemNetEvents = false,

    --@ The client fires a local esx:onAddInventoryItem (playerId, name, countAfterChange) when an item count goes up, the same arguments as the server event
    --@ Needed by client scripts written against cores that fired it on the client. Default | false @boolean
    ClientOnAddItem = false,

    --@ Where ESX.ShowNotification, xPlayer.showNotification and the client export Notify(notifyType, length, message, title, position) go
    --@   resource  a started resource whose export takes the same arguments, nil = automatic: raven_notify when it runs, then esx_notify, else the game's own feed
    --@   export    export name on that resource. Default | 'Notify' @string
    --@   alias     answer exports.esx_notify:Notify while esx_notify is not installed, so old scripts calling it still show something. Default | true @boolean
    --@   items     items the player gets and loses go to raven_notify while it runs. false keeps them as plain text. Default | true @boolean
    Notify = {
        resource = nil,
        export = 'Notify',
        alias = true,
        items = true,
    },
}
