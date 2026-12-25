Config = Config or {}
Config.Tables = {}

--@ The files in config/tables call this. Every .lua file in that folder is loaded, so a table can have a file of its own
function AddTable(def)
    Config.Tables[#Config.Tables + 1] = def
end

--@ Key that opens the table you stand at (players can rebind it in the game settings)
Config.Interact = {
    command = "raven_crafting",
    key = "E",
}

--@ /craft bread 5 crafts at the table you stand at, /craft alone opens it. false turns it off
Config.Command = "craft"

--@ /craftreset all bench starts the limits of the table bench over for everybody, /craftreset 12 bench bread only for the player
--@ with id 12 and one recipe. For the console and whoever has the ace command.craftreset. false turns it off
Config.ResetCommand = "craftreset"

--@ What another script keeps for a player and a recipe can take, need or give: { custom = "exp", count = 50 }. label is what
--@ players read, icon a name of the icons in the README, exp.png in Config.ImagePath is used when it is there. How to read, take and
--@ give it is in config.custom.server.lua
Config.Customs = {
    -- exp = { label = "Experience", icon = "star" },
}

--@ The window of a table. enable = false turns it off, players then use the command or a window of your own.
--@ A table can have every one of these for itself: window = { stay = false, search = false }
Config.Window = {
    enable = true,
    --@ false closes it when a craft starts, the bar of raven_notify shows the rest. A recipe with a game always hides it meanwhile
    stay = true,
    --@ true closes it once something was made
    closeWhenDone = false,
    --@ true sends everything the window says to your notification script as well
    messages = false,
    --@ Opens on the recipe the player looked at last
    remember = true,
    --@ The search shows from this many recipes on. 0 always shows it, false never
    search = 8,
    --@ The shape: "side" is a narrow panel at the edge of the screen, "stage" shows the picked recipe large in the middle, "grid" is
    --@ the big window with every recipe. "auto" takes the one that fits how many recipes the player sees. A table can set its own
    --@ with layout = "side"
    layout = "auto",
    --@ With "auto": side up to this many recipes, stage up to this many, grid above that. 0 never uses it
    side = 3,
    stage = 8,
    --@ Where "side" stands: "right", "left", "center", "top-right", "bottom-right", "top-left" or "bottom-left". A table can set
    --@ its own with position = "left"
    position = "right",
    --@ Seconds without a click, a key or a move of the mouse until the window closes by itself. A craft that runs never counts.
    --@ false leaves it open. A table can set its own with idle = 60, one with people uses 60 when it says nothing
    idle = false,
    --@ Seconds until the window closes even when the player is busy with it. A craft that runs is finished first. false has no end.
    --@ { seconds = 120, waiting = true } only counts while somebody waits. A table can set its own with time = 120
    time = false,
}

--@ Tables with people = 2 in their file let that many players use them at once. A table can have its own: queue = { turn = 30 },
--@ or queue = false for no line
Config.Queue = {
    --@ The others wait in line and are told when it is their turn. false only tells them that the table is in use
    enable = true,
    --@ Seconds the place is kept for the next player
    turn = 15,
    --@ true opens the window for them at once, false waits until they press the key
    open = false,
}

--@ Size and colours of the window. scale 1.0 is the normal size. A colour left out keeps its own value.
--@ Colours: accent, success, warning, danger, text, panel, window, backdrop, written like "#0aaffb" or "rgba(10, 12, 18, 0.72)".
--@ A table can have its own: look = { colors = { accent = "#ffb340" } }. For more than that write CSS in html/custom.css, theme = "name" in a table puts that class on its window
Config.Look = {
    scale = 1.0,
    colors = {
        accent = "#0aaffb",
    },
}

--@ The folder with the pictures of items and weapons, bread.png for the item bread. An item without one shows its first letter
Config.ImagePath = GetConvar("raven_item_images", "nui://raven_inventory/html/img/items")

--@ The icon of an account: "cash", "bank" or "dirty". An account that is not here shows "cash"
Config.AccountIcons = {
    money = "cash",
    bank = "bank",
    black_money = "dirty",
}

--@ ms one craft takes when the recipe and its table do not say. 300 is the least
Config.Duration = 3000

--@ The most a player can craft in a row when the recipe and its table do not say
Config.Most = 100

--@ true lets a dead player craft everywhere. whileDead = true in a table does it for that table
Config.UseWhileDead = false

--@ Extra metres the server allows on top of the radius of a point before it stops the craft
Config.DistanceSlack = 1.5

--@ A start from further away than this many metres past the radius is reported to the anti-cheat of the core
Config.CheatDistance = 15.0

--@ How often the server looks whether the player is still at the table, alive and in the job (ms)
Config.CheckEvery = 1000

--@ Requests of one player: burst at once, then one more every refill ms
Config.RateLimit = { burst = 4, refill = 500 }

--@ How often counted failures and limits are written to the database (ms). Everything that changed goes in one query.
--@ Only what changed since the last time is lost when the server crashes
Config.SaveInterval = 15000

--@ Show the particles and sounds of a craft to players close by as well
Config.Nearby = {
    enable = true,
    --@ Metres. A sound has a distance of its own on top of it
    distance = 25.0,
    --@ The most players that get them, the closest first
    most = 32,
    --@ How long the list of players at a point is used before it is made again (ms)
    refresh = 3000,
}

--@ The resource that runs the game of a recipe. When it stops, crafts that wait for a game end without a cost. To use another
--@ one change PlayGame and StopGame in config.functions.server.lua as well
Config.GameResource = "raven_minigames"

--@ Show the progress of every craft with raven_notify. Your own bar goes in Config.Hooks.Progress
Config.Progress = true

--@ The category of raven_logs, or the name in Config.DiscordLogs of the core without raven_logs. "" turns the logs off
Config.LogCategory = "crafting"

--@ Turn one kind of log off with false, or give it a color for the Discord logs of the core. log = false in a table turns off
--@ everything of that table
Config.Logs = {
    -- ["Crafted"] = false,
    -- ["Counter changed"] = "orange",
    --@ Asked for a table from far away
    -- ["Suspicious"] = false,
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    --@ The items a player gets are shown by raven_notify or the core already
    crafted = false,
    --@ It worked and gave no item: something was handed in, or another script gives what the player gets
    sent = { duration = 5000 },
    guaranteed = { duration = 5000 },
    failed = { duration = 4000 },
    protected = { duration = 4000 },
}
