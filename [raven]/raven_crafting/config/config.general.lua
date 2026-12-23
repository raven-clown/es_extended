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

--@ The window of a table. enable = false turns it off, players then use the command or a window of your own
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
}

--@ Size and colours of the window. scale 1.0 is the normal size. A colour left out keeps its own value.
--@ Colours: accent, success, warning, danger, text, panel, window, backdrop, written like "#0aaffb" or "rgba(10, 12, 18, 0.72)".
--@ For more than that write CSS in html/custom.css, theme = "name" in a table puts that class on its window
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

--@ A start from further away than this many metres past the radius is printed in the console as a cheat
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
}

--@ How the messages look. default is for all of them; a key of config.locale.lua sets one message on its own, false hides it.
--@ duration is in ms, title is optional
Config.Notify = {
    default = { title = nil, duration = 5000 },
    --@ The items a player gets are shown by raven_notify or the core already
    crafted = false,
    guaranteed = { duration = 5000 },
    failed = { duration = 4000 },
    protected = { duration = 4000 },
}
