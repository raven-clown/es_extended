--@ Category of each item, picks its filter tab and sort position. Anything not listed is "items"
Config.ItemCategory = {
    -- bread = "default",
    -- lockpick = "illegal",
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
    -- lockpick = 120,
}

--@ Close the inventory after using these items
Config.CloseOnUse = {
    -- phone = true,
}

--@ Text under the name when the mouse is over an item
Config.ItemDescription = {
    -- bread = "Fills you up a little",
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
