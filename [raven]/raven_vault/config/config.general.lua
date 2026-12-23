Config = Config or {}

--@ Key that opens the vault you stand at (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_vault",
    key = "E",
}

--@ How vault capacity is counted when a vault does not set its own mode
--@ "count": every item counts as 1 | "weight": uses the item weight from the raven_core items table
Config.Mode = "count"

--@ How often changed vaults are written to the database (ms). Writes are batched into one query
Config.FlushInterval = 5000

--@ Unused vaults are dropped from memory after this long (ms)
Config.IdleUnload = 600000

--@ Extra distance the server allows on top of a location radius before it closes the vault
Config.DistanceSlack = 1.5

--@ Two vaults open next to each other with the bag beside them. A place can say otherwise with two = true or false
Config.Two = true

--@ What vaults can do. false turns it off for all of them, and its buttons and pages are gone from the screen. Nothing is deleted:
--@ after true it is all there again. For one kind of vault only, leave the setting of that name out in config.vaults.lua.
--@ History, two vaults at once and moving everything have their own settings below
Config.Features = {
    --@ Getting new vaults. The ones players have already stay theirs
    create = true,
    --@ Letting others in. Off, only the owner gets into a vault
    share = true,
    --@ Upgrades. Off, every vault has the capacity and slots it starts with
    levels = true,
    --@ Giving a vault a name. Names they have already stay
    names = true,
    --@ Using what is in a vault at a crafting table
    craft = true,
    --@ Deleting a vault that was created
    delete = true,
    --@ The limit for how many use a vault at the same time (`users`)
    users = true,
}

--@ Moving everything at once and moving what fits of a stack. false leaves one item at a time
Config.MoveAll = true

--@ Names players give their vaults, in letters. blocked is a list of words no name may have in it
Config.Names = { least = 2, most = 24, blocked = {} }

--@ How close a player has to be to be added to a vault, meters
Config.ShareDistance = 5.0

--@ Most vaults of other people in the list of one place. Their own are always all in it
Config.SharedListed = 100

--@ Someone who is added to a vault says yes first, by this key or command, within so many seconds. key = "" leaves the command only.
--@ How they are asked is Config.Hooks.Invited in config.functions.client.lua. share = { ask = false } on a vault adds them right away
Config.Invite = { seconds = 20, command = "vaultaccept", key = "Y" }

--@ Who took what and when, read in the vault itself. A vault can turn it off with history = false
--@ days: older lines are deleted, 0 keeps all of them | page: lines loaded at a time
--@ staff: what an admin moves with the admin command is in it too, as "Staff"
Config.History = {
    enabled = true,
    days = 14,
    page = 30,
    staff = true,
}

--@ Admin command that opens another player's personal vault. Leave empty to disable
Config.AdminCommand = "vaultinspect"

--@ The lowest group that can use the admin command
Config.AdminGroup = "admin"

--@ true lets a dead player open vaults and keeps an open one open
Config.UseWhileDead = false

--@ Log moves to the raven_core Discord log under this name (see Config.DiscordLogs in the core)
Config.LogName = "Vault"

--@ Turn one kind of log off with false
Config.Logs = {
    --@ Who looked into a shared vault or into one of somebody else, also when nothing was moved. Kept by raven_logs only,
    --@ never sent to Discord
    -- ["Vault open"] = false,
    -- ["Vault put"] = false,
    -- ["Vault take"] = false,
    -- ["Vault inspect"] = false,
    -- ["Vault purge"] = false,
    -- ["Vault wipe"] = false,
    -- ["Vault create"] = false,
    -- ["Vault upgrade"] = false,
    -- ["Vault share"] = false,
    -- ["Vault rename"] = false,
    -- ["Vault delete"] = false,
    -- ["Vault move"] = false,
    --@ Taken and put back by a script for a player. Scripts that write a log of their own, like raven_crafting, leave no line here
    -- ["Vault script take"] = false,
    -- ["Vault script put"] = false,
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- too_far = false,
}
