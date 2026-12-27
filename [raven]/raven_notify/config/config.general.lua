Config = {}

--@ The raven and the versions in the server console when raven_core is not on the server. With raven_core its config/console.lua decides
--@   Mark       the small raven in front of the start report. Scripts that start together share one report, it is there while one of them has it on
--@   Updates    whether a newer version of this script is out, one question to the release page for all of them. Nothing is downloaded
--@ false instead of the table leaves this script out of the report
Config.StartReport = { Mark = true, Updates = true }

--@ Where messages show when a script does not say: "top-left", "top-center", "top-right", "middle-left", "middle-right",
--@ "bottom-left", "bottom-center" or "bottom-right"
Config.Position = "top-right"

--@ Room between the messages and the edge of the screen, in pixels of a 1080p screen.
--@ A position can have its own, for example to stay clear of the minimap
Config.Margin = {
    x = 24,
    y = 24,
    ["bottom-left"] = { x = 24, y = 240 },
    ["bottom-center"] = { x = 24, y = 64 },
}

--@ Other margins while the player sits in a vehicle, to make room for a speedometer. Only the positions in the list move:
--@ ["bottom-right"] = { x = 24, y = 260 }. A script can move one itself with exports.raven_notify:move("bottom-right", 24, 260)
Config.MarginInVehicle = {}

--@ true puts the newest message at the edge of the screen and moves the others away from it.
--@ false adds it at the free end, so the ones already there stay where they are
Config.NewestAtEdge = false

--@ How long a message stays, in ms
Config.Duration = {
    default = 5000,
    --@ Added for every letter when the script gives no time, so long texts stay longer. 0 turns it off
    perLetter = 0,
    --@ Any time a script asks for is kept between these two
    min = 1000,
    max = 60000,
}

--@ Letters a text and a title may have, the rest is cut off
Config.MaxLetters = { text = 400, title = 80 }

--@ Messages on screen at once in each position. Messages that stay until they are removed have the same limit of their own,
--@ and the oldest of those closes when there is one too many
Config.Max = 5

--@ What happens to the next message when that many are on screen: "wait" shows it as soon as there is room,
--@ "replace" closes the oldest one for it
Config.WhenFull = "wait"

--@ Messages that may wait in each position. The oldest waiting one is dropped when there are more
Config.MaxWaiting = 20

--@ The same message again adds to a counter on the one that is showing and starts its time over
Config.Group = true

--@ The thin line that shows how much time is left
Config.TimeLine = true

--@ Hide everything while the pause menu and its map are open. The time stands still meanwhile
Config.HideInPause = true

--@ The looks a script can ask for by name. color is accent, success, warning, danger, text, or your own like "#b48cff".
--@ icon is a name from the list in the README or the address of a picture, for example "nui://my_images/bell.png".
--@ title and duration are used when the script gives none.
--@ sound is a name of config.sounds.lua: info = { icon = "info", color = "accent", sound = "click" }.
--@ Add your own the same way and call it by its name
Config.Kinds = {
    info = { icon = "info", color = "accent" },
    success = { icon = "check", color = "success" },
    warning = { icon = "warning", color = "warning" },
    error = { icon = "error", color = "danger" },
    -- police = { icon = "shield", color = "#6f8dff", title = "Police", duration = 8000 },
}

--@ The kind of a message without one, or with a name that is not in the list
Config.DefaultKind = "info"

--@ Other names scripts use for the same kinds
Config.KindNames = {
    inform = "info",
    primary = "info",
    warn = "warning",
    danger = "error",
    fail = "error",
}

--@ false turns off every sound of this resource, also those a script plays with the export. Nothing makes one until you give
--@ it a name of config.sounds.lua: a kind above, the items below, and the announcements, countdowns, prompts and bars in
--@ config.panels.lua. A script can give one message a sound of its own, or sound = false
Config.Sounds = true

--@ Items the player gets or loses
Config.Items = {
    --@ false leaves them to raven_core, which writes them as plain text
    enable = true,
    position = "bottom-right",
    duration = 3000,
    max = 6,
    --@ The same item again adds to the amount that is showing
    merge = true,
    -- sound = "click",
    --@ Folder and file type of the item pictures. The convar is shared with the other raven resources
    images = GetConvar("raven_item_images", "nui://raven_inventory/html/img/items"),
    ext = "png",
}

--@ A command that shows one message of every kind, to look at your colours. false turns it off
Config.TestCommand = false

--@ How everything looks. The designs:
--@   "medal"  a round medal with the icon, the time runs around it
--@   "float"  only the icon and the text, a thin line under them for the time
--@   "rail"   messages hang on a line at the edge of the screen, the time runs along it
--@   "type"   large letters without icons, the time and progress run through the letters
--@   "shade"  a soft shade that comes from the edge of the screen, progress along the whole edge
--@   "card"   a panel with a frame behind everything
Config.Look = {
    design = "medal",
    --@ A part can have a design of its own, the others keep the one above
    designs = {
        -- messages = "rail",
        -- items = "medal",
        -- announce = "type",
        -- countdown = "medal",
        -- prompt = "float",
        -- progress = "shade",
    },
    --@ How dark the edge around texts without a panel is, 0.0 to 1.5. More makes them easier to read on a bright day
    outline = 1.0,
    --@ 1.0 is the normal size
    scale = 1.0,
    --@ accent, success, warning, danger, text and panel, written like "#0aaffb" or "rgba(12, 15, 23, 0.86)".
    --@ A colour left out keeps its own value. panel is only behind the design "card"
    colors = {
        accent = "#0aaffb",
    },
}
