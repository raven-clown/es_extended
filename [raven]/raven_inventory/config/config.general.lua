Config = {}

--@ Key and command that open the inventory. Players can rebind the key in the game's key settings
Config.Open = {
    command = "inventory",
    key = "F2",
}

--@ Hotbar: two rows of slots, drag items onto them and press 1-7 to use
--@ toggleKey: tap shows the active row, double tap switches rows
--@ blockWeaponWheel: the game opens the weapon wheel on TAB, keep this on when toggleKey is TAB
Config.Shortcuts = {
    enabled = true,
    slots = 7,
    delay = 500,
    toggleKey = "TAB",
    blockWeaponWheel = true,
}

--@ What the inventory header shows next to the title
--@ id: the player's server id, name: the character name
--@ weight: carried weight against the limit. Players without a limit never see it; with it off the header shows the item count
Config.Header = {
    id = true,
    name = true,
    weight = true,
}

--@ Where item pictures are loaded from, <name>.png
--@ Point it at another resource to share one picture folder, for example "nui://my_images/items"
--@ The replicated convar raven_item_images overrides it (setr raven_item_images "nui://my_images/items")
Config.ImagePath = GetConvar("raven_item_images", "img/items")

--@ Pictures that are not png
Config.ImageExtension = {
    -- id_card = "webp",
}

--@ Longest distance to the target player when giving from the UI, meters. The core checks its own Config.DistanceGive
Config.GiveDistance = 3.0

--@ Vehicle keys tab: lists owned and rented vehicles from the garage resource, give, rent out and see rental history from the inventory
Config.Keys = {
    enabled = true,
    resource = "raven_garage",
}
