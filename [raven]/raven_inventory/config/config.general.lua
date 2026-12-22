Config = {}

--@ Key and command that open the inventory. Players can rebind the key in the game's key settings
Config.Open = {
    command = "inventory",
    key = "F2",
}

--@ true lets a dead player open the inventory and use the hotbar
Config.UseWhileDead = false

--@ Double click on an item: use it, or with a vault, trunk or search open move it to the other side
Config.DoubleClick = { use = true, move = true }

--@ The search box above the grid
Config.SearchBox = true

--@ Shortest time between two of the same action (ms). 0 is no limit here, the server has its own
Config.ActionCooldown = { use = 0, drop = 0, give = 0 }

--@ Sounds only the player hears, from the game's own sound sets. Leave one out for silence
Config.Sounds = {
    enabled = false,
    open = { name = "SELECT", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    close = { name = "BACK", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    use = { name = "NAV_UP_DOWN", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    drop = { name = "NAV_LEFT_RIGHT", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    give = { name = "NAV_LEFT_RIGHT", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    move = { name = "NAV_UP_DOWN", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    error = { name = "ERROR", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
}

--@ Animation of the player on foot when they give or drop something, duration in ms. false plays none
Config.Animations = {
    give = false, -- { dict = "mp_common", clip = "givetake1_a", duration = 1500, flag = 48 }
    drop = false, -- { dict = "random@domestic", clip = "pickup_low", duration = 1000, flag = 48 }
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

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- no_player_near = false,
}

--@ Size and colours of the window. scale 1.0 is the normal size. A colour left out keeps its own value.
--@ Colours: accent, success, warning, danger, text, panel, window, backdrop, written like "#0aaffb" or "rgba(10, 12, 18, 0.72)"
Config.Look = {
    scale = 1.0,
    colors = {
        accent = "#0aaffb",
    },
}

--@ Webhook name in the core's Config.DiscordLogs
Config.LogName = "Inventory"

--@ Turn one kind of log off with false, or give it a colour for Discord: "red", "green", "orange", ...
Config.Logs = {
    -- ["Search"] = false,
    -- ["Search move"] = false,
    -- ["Rob"] = false,
    -- ["Rob move"] = false,
}
