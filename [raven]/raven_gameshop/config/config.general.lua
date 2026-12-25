Config = Config or {}
Config.Sets = {}
Config.Lists = {}
Config.Machines = {}

--@ The files in config/sets call this. Every .lua file in that folder is loaded, so a set can have a file of its own
function AddSet(def)
    Config.Sets[#Config.Sets + 1] = def
end

--@ A list of prizes by name, for sets that share them and for a prize that is a draw of its own, see config.lists.lua
function AddList(def)
    Config.Lists[#Config.Lists + 1] = def
end

--@ A machine or counter in the world, see config.machines.lua
function AddMachine(def)
    Config.Machines[#Config.Machines + 1] = def
end

--@ Key that uses the machine you stand at (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_gameshop",
    key = "E",
}

--@ /shopreset crown shows what the server still has of the set crown. /shopreset crown all starts its stock, guarantee and limits
--@ over for everybody, /shopreset crown 12 the guarantee and limits of the player with id 12. What is won once stays won, that counts
--@ in every set with the same prize: /shopreset crown all once starts it over as well.
--@ For the console and whoever has the ace command.shopreset. false turns it off
Config.ResetCommand = "shopreset"

--@ /shoppoints 12 donate 500 gives 500 donate points to the player with id 12, -500 takes them, without a number it shows how many
--@ there are. An identifier in place of the id works for somebody who is not here, so a web shop can run it in the console:
--@ shoppoints char1:abc donate 500. For the console and whoever has the ace command.shoppoints. false turns it off
Config.PointsCommand = "shoppoints"

--@ /shoporders shows the top ups that wait for the staff, /shoporders 12 ok says that the money of order 12 is there, /shoporders 12 ok 50
--@ that it was 50, /shoporders 12 no refuses it. For the console and whoever has the ace command.shoporders. false turns it off
Config.OrdersCommand = "shoporders"

--@ /shoppackage 12 starter_pack 8841 gives a package that was paid somewhere else. The number of the payment counts only once. An
--@ identifier in place of the id works for somebody who is not here. For the console of a web shop and whoever has the ace
--@ command.shoppackage. false turns it off
Config.PackageCommand = "shoppackage"

--@ How rare a prize is, from common to rare. A prize takes one with rarity = "epic", without one it is the first.
--@ color is the light behind the picture
Config.Rarities = {
    { name = "common", label = "Common", color = "#8b93a7" },
    { name = "rare", label = "Rare", color = "#3d9bff" },
    { name = "epic", label = "Epic", color = "#a76bff" },
    { name = "legendary", label = "Legendary", color = "#ffb340" },
    { name = "mythic", label = "Mythic", color = "#3fe0c5" },
}

--@ From this rarity on a prize counts as a big one: its own sound, effect and light
Config.BigFrom = "legendary"

--@ How a set looks when it does not say. panel is a small window that fits all three kinds.
--@ kind = "all": panel, box, lootbox, gate, cards. "pick": panel, choose, shop, market (needs rotate).
--@ "random": panel, cards, box, lootbox, gate, and those that always give one thing: reel, slot, capsule, wheel, scratch, sticks,
--@ coin, board (needs a pool)
Config.Styles = {
    all = "panel",
    pick = "panel",
    random = "panel",
}

--@ The most a player opens in one go when the set does not say, 100 is the limit. A lootbox and the looks that give one thing open one
--@ at a time until the set has most = 10
Config.Most = 10

--@ Something with once = true can be won once per player. Who gets it again gets these points instead, by its rarity. once = 80 in the
--@ prize is a number of its own, once = 0 takes it out of the draw for who has it. custom is the name in Config.Customs that counts them
Config.Duplicates = {
    custom = "points",
    common = 10,
    rare = 30,
    epic = 100,
    legendary = 300,
    mythic = 1000,
}

--@ What happens when a prize is heavier than the bag can take, or more than the limit of the item. A set or a machine can have its own
--@ with full = "check":
--@ "over"   the player gets it anyway, past the weight and the limit
--@ "wait"   what fits goes into the bag, the rest waits until there is room. Nothing else can be opened until then
--@ "check"  it only opens with room for everything that could come out, so nobody learns the prize and then says no
--@ A vehicle the garage refuses and a weapon the player has already always wait
Config.WhenFull = "over"

--@ The window. A set or a machine can have every one of these for itself: window = { enable = false }
Config.Window = {
    --@ false gives the prizes at once and shows them as messages
    enable = true,
    --@ true starts at once when a player uses an item with nothing to choose, false shows what is inside first
    instant = false,
    --@ Seconds without a click, a key or a move of the mouse until the window closes by itself. false leaves it open
    idle = false,
    --@ Seconds until the window closes even when the player is busy with it. What was paid for is shown first. false has no end.
    --@ { seconds = 120, waiting = true } only counts while somebody waits. A machine can set its own with time = 120
    time = false,
    --@ How fast the picture runs before the prize is there. 1.0 is normal, 2.0 takes half as long. Each look has its own length
    speed = 1.0,
    --@ true shows a set of several openings one after the other, false shows the best one and then all of them
    each = false,
    --@ true sends everything the window says to your notification script as well
    messages = false,
}

--@ Machines with people = 1 in their file let that many players use a point at once. A machine can have its own: queue = { turn = 30 },
--@ or queue = false for no line
Config.Queue = {
    --@ The others wait in line and are told when it is their turn. false only tells them that it is in use
    enable = true,
    --@ Seconds the place is kept for the next player
    turn = 15,
    --@ true opens the window for them at once, false waits until they press the key
    open = false,
}

--@ The prizes are drawn and paid for when the player opens. They reach the bag when the picture is over, or after this many seconds
--@ when the player leaves it there
Config.RevealMost = 25

--@ Size and colours of the window. scale 1.0 is the normal size. A colour left out keeps its own value.
--@ Colours: accent, success, warning, danger, text, panel, window, backdrop, written like "#0aaffb" or "rgba(10, 12, 18, 0.72)".
--@ color = "#ffb340" in a set or a machine changes the accent of its window, look = { scale = 1.1, colors = { ... } } all of it. For more than that write CSS in html/custom.css,
--@ theme = "name" in a set puts that class on its window
Config.Look = {
    scale = 1.0,
    colors = {
        accent = "#0aaffb",
    },
}

--@ The folder with the pictures of items and weapons, bread.png for the item bread. An item without one shows its first letter
Config.ImagePath = GetConvar("raven_item_images", "nui://raven_inventory/html/img/items")

--@ The folder with the pictures of vehicles, adder.png for the model adder
Config.VehicleImagePath = GetConvar("raven_vehicle_images", "nui://raven_garage/html/img/vehicles")

--@ The icon of an account: "cash", "bank" or "dirty". An account that is not here shows "cash"
Config.AccountIcons = {
    money = "cash",
    bank = "bank",
    black_money = "dirty",
}

--@ What another script keeps for a player and a set can give or cost: { custom = "exp", count = 50 }. label is what players read, icon
--@ a name of the icons in the README, exp.png in Config.ImagePath is used when it is there. How to read, take and give it is in
--@ config.custom.server.lua. saved = true needs none of that: raven_gameshop keeps it for every player, for example for points or tokens
Config.Customs = {
    --@ cost = { points = 50 } and { points = 50 } in a prize are short for this one
    points = { label = "Points", icon = "gem", saved = true },
    --@ What players get for a donation, the black market takes these. exports.raven_gameshop:addPoints(playerId, 500, "donate") gives
    --@ them, see the README. If your donations are counted somewhere else, take saved away and write get, take and give in
    --@ config.custom.server.lua
    donate = { label = "Donate points", icon = "star", saved = true },
    -- exp = { label = "Experience", icon = "star" },
}

--@ Where a vehicle goes: "auto" takes raven_garage when it runs, then nc_garage, then the table owned_vehicles.
--@ Or write "raven_garage", "nc_garage" or "owned_vehicles". The code is in config.vehicles.server.lua
Config.VehicleSystem = "auto"

--@ The garage a vehicle is parked in when the prize names none
Config.VehicleGarage = "main"

--@ Letters a number plate starts with when the prize does not say, 3 or 4 of them. nil makes them up
Config.VehiclePlate = nil

--@ Sounds of the window: a name in config.sounds.lua of raven_notify, a file like "nui://my_sounds/win.ogg", or a game sound
--@ { name, set }. A set can have its own with sound = { won = "..." }. false is silent
Config.Sounds = {
    open = "select",
    coin = "click",
    tick = "click",
    flip = "click",
    won = "success",
    rare = "announce",
    nothing = "error",
}

--@ Everybody hears about a prize with announce = true, and about the rarities a set names with announce = "legendary"
Config.Announce = {
    enable = true,
    --@ false leaves the name of the player out
    names = true,
}

--@ true lets a dead player open things
Config.UseWhileDead = false

--@ Extra metres the server allows on top of the radius of a machine
Config.DistanceSlack = 1.5

--@ An opening from further away than this many metres past the radius is reported to the anti-cheat of the core
Config.CheatDistance = 15.0

--@ Requests of one player: burst at once, then one more every refill ms
Config.RateLimit = { burst = 5, refill = 400 }

--@ How often counted openings are written to the database (ms). What the server has only a few of is written at once
Config.SaveInterval = 15000

--@ Show the effects of a machine to players close by as well
Config.Nearby = {
    enable = true,
    --@ Metres. A sound has a distance of its own on top of it
    distance = 25.0,
    --@ The most players that get them, the closest first
    most = 32,
    --@ How long the list of players at a point is used before it is made again (ms)
    refresh = 3000,
}

--@ The category of raven_logs, or the name in Config.DiscordLogs of the core without raven_logs. "" turns the logs off
Config.LogCategory = "gameshop"

--@ Turn one kind of log off with false, or give it a color for the Discord logs of the core. log = false in a set turns off everything
--@ of that set. An opening says where it was, what was paid and how much is left, every prize with its rarity, points for what the
--@ player had already, what was off the price, and how far the guarantee is.
--@   Opened, Big prize, Bought   an opening, one with a prize from Config.BigFrom on, something from a shop
--@   Waiting, Taken              prizes that did not fit, and when the player took them
--@   Points, Reset               points another script or the command gave or took, and counters that start over
--@   Order, Order cancelled      a top up that was started, and one the player gave up
--@   Top up                      money that arrived: how much, from whom, its number, the slip service, what it brought
--@   Slip refused                what was on it and why it does not count
--@   Review, Order refused       orders for the staff, and those they said no to
Config.Logs = {
    -- ["Opened"] = false,
    -- ["Big prize"] = "gold",
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    announce = { duration = 9000 },
    waiting = { duration = 8000 },
}
