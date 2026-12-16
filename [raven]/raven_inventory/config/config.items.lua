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
