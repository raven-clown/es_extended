Config = Config or {}
Config.Shops = {}

--@ Shop files under config/shops call this once per shop. Every field is explained at the top of config/shops/economy.lua
function AddShop(def)
    Config.Shops[#Config.Shops + 1] = def
end

--@ Key used at shop points (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_economy",
    key = "E",
}

--@ Price guide: every shop that is not hidden, its prices and where to find items, with a waypoint button
--@ key "" leaves it on the command only
Config.Guide = {
    enabled = true,
    command = "economy",
    key = "EQUALS",
    --@ Where an item is gathered. The guide shows a Find button that sets a waypoint there
    sources = {
        work_shellfish = vector3(1424.69, 1499.65, 113.81),
        work_shrimp = vector3(339.79, 2465.01, 48.24),
        work_seaweed = vector3(-625.36, 2801.06, 37.77),
        work_crab = vector3(-1385.59, 2389.24, 30.27),
        work_squid = vector3(-2761.05, 2438.31, 2.68),
    },
}

--@ Most times one offer can run in a single trade when the offer sets no max. Default | 100 @number
Config.MaxTimes = 100

--@ Offers that give tickets to the gang of the player, get = { { tickets = 3 } }. Only members with the right ticket_trade can use
--@ them. They need raven_gangsystem 1.6.0 or newer with tickets on there, without it these offers are hidden and refused.
--@ Another gang script goes into config/functions/config.gangs.server.lua
--@ enabled = false leaves them out of every shop
Config.GangTickets = {
    enabled = true,
}

--@ When daily and weekly limits, stock and rotations reset. Weekly resets on Monday
--@ at          "HH:MM". Offers can set their own resetAt
--@ utcOffset   hours ahead of UTC, for example 7 for Thailand. nil uses the server clock
Config.Reset = {
    at = "00:00",
    utcOffset = nil,
}

--@ Extra metres the server allows on top of a point radius, for lag. Default | 2.0 @number
Config.Slack = 2.0

--@ Trades and shop opens per player: burst at once, then one more every refill ms
--@ The automatic refresh after a reset has its own limit of one per second and does not use these
Config.RateLimit = {
    burst = 4,
    refill = 600,
}

--@ The UI closes when the player is this many metres past the point radius. Capped at Slack so the UI
--@ never stays open where the server refuses trades. Default | 2.0 @number
Config.CloseDistance = 2.0

--@ true lets a dead player use shops
Config.UseWhileDead = false

--@ Item pictures, <name>.png. The replicated convar raven_item_images overrides it
--@   setr raven_item_images "nui://my_images/items"
Config.ImagePath = GetConvar("raven_item_images", "nui://raven_inventory/html/img/items")

--@ How the UI names accounts. An account not listed shows its own name
Config.Accounts = {
    money = { label = "Cash", icon = "cash" },
    bank = { label = "Bank", icon = "bank" },
    black_money = { label = "Dirty money", icon = "dirty" },
}

--@ raven_logs category for trades. Empty turns raven_logs logging off
Config.LogCategory = "economy"

--@ Webhook name (config/server/logs.lua in raven_core) used for ESX.DiscordLog when raven_logs is not running.
--@ false turns it off
Config.DiscordLog = "default"

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    -- waypoint = false,
}

--@ Size and colours of the window. scale 1.0 is the normal size. A colour left out keeps its own value.
--@ Colours: accent, success, warning, danger, text, panel, window, backdrop, written like "#0aaffb" or "rgba(10, 12, 18, 0.72)"
Config.Look = {
    scale = 1.0,
    colors = {
        accent = "#0aaffb",
    },
}
