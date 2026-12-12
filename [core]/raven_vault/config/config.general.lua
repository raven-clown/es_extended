Config = Config or {}

--@ Key that opens the vault you stand at (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_vault",
    key = "E",
}

--@ How vault capacity is counted when a vault does not set its own mode
--@ "count": every item counts as 1 | "weight": uses the item weight from the es_extended items table
Config.Mode = "count"

--@ How often changed vaults are written to the database (ms). Writes are batched into one query
Config.FlushInterval = 5000

--@ Unused vaults are dropped from memory after this long (ms)
Config.IdleUnload = 600000

--@ Extra distance the server allows on top of a location radius before it closes the vault
Config.DistanceSlack = 1.5

--@ Admin command that opens another player's personal vault. Leave empty to disable
Config.AdminCommand = "vaultinspect"

--@ Log moves to the es_extended Discord log under this name (see Config.DiscordLogs in the core)
Config.LogName = "Vault"
