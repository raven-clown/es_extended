--@ Vaults of a gang, with raven_vault 2.13.0 or newer. vault = true in Config.Features turns them on, and each part has a switch there
--@ too. Where they stand, their size and what may go in is in config/config.vaults.lua of raven_vault, for every vault with
--@ group = true. Which gangs have which one is `vaults` in config/config.types.lua, how big it is `vault` of a tier
Config.Vault = {
    --@ The resource with the vaults. For another one also change config/functions/config.vault.server.lua and the rights
    resource = "raven_vault",

    --@ Lines of the history of a vault at a time, 29 at most. raven_vault keeps them, Config.History there says how long
    rows = 20,

    --@ With vaultLimit = true: how much a member takes out by hand in a day of the server, all vaults of the gang together.
    --@ The name is a rank of config/types, or reserve. items and accounts count pieces and money, weapons count each one.
    --@ What is left out has no limit
    perDay = {
        -- member = { items = 50, weapons = 2, accounts = 10000 },
        -- reserve = { items = 10, weapons = 0, accounts = 0 },
    },

    --@ With vaultAnywhere = true: where the button in the window does not work
    blocked = {
        -- { coords = vector3(1690.0, 2590.0, 45.0), radius = 200.0 },
    },

    --@ Pictures of the items in the history, the same as in raven_inventory. One without a picture shows a sign for its kind
    images = GetConvar("raven_item_images", "nui://raven_inventory/html/img/items/"),
    ext = ".png",
}
