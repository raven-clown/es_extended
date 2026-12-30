--@ Category of the items by the first word of their name, so mat_iron and mat_wood are "work". Picks the filter tab and the sort position
Config.PrefixCategory = {
    mat = "work",
    farm = "work",
    sea = "work",
    ammo = "combat",
    drug = "illegal",
    wear = "fashion",
}

--@ Category of a single item, comes before the one of its first word. Anything in neither list is "items"
Config.ItemCategory = {
    tool_lockpick = "illegal",
    -- food_bread = "default",
}

--@ Items that show no count (ID cards and similar)
Config.ItemsNoCount = {
    -- id_card = true,
}

--@ Which buttons items get in the UI
--@ type = "blacklist": every item except the list, type = "whitelist": only the list
--@ The core still checks every give and drop on the server (Config.DistanceGive, rate limits)
Config.ItemActions = {
    shortcut = { type = "blacklist", list = {} },
    use = { type = "blacklist", list = {} },
    drop = { type = "blacklist", list = {} },
    give = { type = "blacklist", list = {} },
}

--@ Seconds a drop waits before it happens, the player can cancel during the countdown. Items not listed drop at once
Config.DropCountdown = {
    -- tool_lockpick = 120,
}

--@ Close the inventory after using these items
Config.CloseOnUse = {
    -- tool_phone = true,
}

--@ Text under the name when the mouse is over an item
Config.ItemDescription = {
    -- food_bread = "Fills you up a little",
}

--@ Rare items get a coloured line and their level in the tooltip
Config.Rarity = {
    levels = {
        uncommon = { label = "Uncommon", color = "#4ade80" },
        rare = { label = "Rare", color = "#38bdf8" },
        epic = { label = "Epic", color = "#a78bfa" },
        legendary = { label = "Legendary", color = "#fbbf24" },
    },
    --@ The level of each item or weapon
    items = {
        -- WEAPON_MACHETE = "rare",
    },
}

--@ Items with a number of uses, which are set up in config/itemuses.lua of raven_core. false instead of the table turns all of it off here
--@ bar                      a bar on the item with what is left
--@ number                   the number next to the bar
--@ refill, repair, upgrade  the entries in the menu of an item, for those that can do it
--@ Everywhere in this file such an item goes by its main name, for example tool_can
Config.ItemUses = {
    bar = true,
    number = true,
    refill = true,
    repair = true,
    upgrade = true,
}

--@ Entries that are not items of the server, for example a button that shows the player's ID card.
--@ They cannot be given, dropped or stored
--@ name         unique name, also the name of the picture
--@ label        text on the tile
--@ category     filter tab, default "items"
--@ description  text in the tooltip
--@ image        address of a picture somewhere else
--@ visible      function() that returns false to hide it, default always shown
--@ use          function() that runs on the player when it is used
Config.CustomItems = {
    -- {
    --     name = "my_id_card", label = "ID card", description = "Show your own card",
    --     use = function() ExecuteCommand("showid") end,
    -- },
}
