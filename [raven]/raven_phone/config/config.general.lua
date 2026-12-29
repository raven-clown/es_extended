Config = Config or {}

--@ The key that takes the phone out and puts it away. Players change it in the FiveM key bindings. command = false registers none
Config.Open = { command = "phone", key = "F1" }

--@ true: a player needs one of the items of config.models.lua. false: everybody has a phone
Config.NeedItem = true

--@ Walking and driving with the phone in the hand. Typing always stops the character
Config.Walk = true
--@ The camera follows the mouse only while the right mouse button is held
Config.LookWithMouse = true
--@ Taking the phone out while driving
Config.WhileDriving = true
Config.WhileSwimming = false
--@ Config.Hooks.IsDead of config.functions.server.lua decides who is dead
Config.WhileDead = false

--@ # is a random digit. Everything else is shown but never saved, except digits
Config.Number = {
    pattern = "08#-###-####",
    --@ Numbers nobody gets by chance, digits only
    reserved = { "0800000000", "0888888888", "0899999999" },
}

--@ What a new phone starts with. Players change all of it in Settings
Config.Defaults = {
    theme = "dark",
    --@ The big clock: "real" is the time where the player lives, "game" the time in the city. The other one is shown below it
    clock = "real",
    hour24 = true,
    --@ Names of the pictures in html/img without wall- and the ending
    lock = "wine",
    home = "wine",
    --@ Alarms and timers, calls, and notifications
    ring = "drift",
    call = "harbor",
    ping = "drop",
    --@ Percent
    volume = 60,
    brightness = 100,
    --@ Size of the phone in percent and where it is: "right", "center" or "left"
    size = 100,
    side = "right",
    text = 1,
    silent = false,
    --@ "always", "silent" (only while the phone is silent) or "never"
    vibrate = "silent",
    --@ People nearby hear this phone
    around = true,
    --@ The edge of the phone comes up for something new, clock and weather are on the home screen
    peek = true,
    widgets = true,
    --@ Calls go out without the number
    hide = false,
    --@ Without movements
    still = false,
    --@ Do not disturb: who still rings, 0 nobody, 1 favourites, 2 contacts, 3 everybody, and whether a second call does
    quietCalls = 1,
    quietAgain = true,
}

--@ Wallpapers that come with the phone, see html/img
Config.Wallpapers = { "wine", "dawn", "forest", "violet", "sand", "graphite" }

--@ Most of what one character keeps
Config.Limits = {
    contacts = 200,
    contactName = 40,
    contactNote = 200,
    notes = 100,
    noteTitle = 80,
    noteBody = 2000,
    profileName = 30,
    profileAbout = 120,
    alarms = 20,
    timers = 5,
}

--@ Hours before somebody can change the name others see again. 0 = always
Config.ProfileNameHours = 24

--@ Seconds the phone may be put away before it shows the lock screen again
Config.LockAfter = 60

--@ A passcode on the lock screen: wrong tries before it waits, and how many seconds
Config.Passcode = { tries = 5, wait = 60 }

--@ Notifications of exports.raven_phone:notify
Config.Notices = {
    --@ How long a banner stays, in ms
    duration = 5000,
    --@ How many the lock screen keeps
    keep = 30,
    --@ Shows the top of the phone at the edge of the screen while it is put away
    peek = true,
    title = 60,
    text = 200,
}

--@ Calls in a row and the ms until one comes back, for each player and event
Config.Rates = {
    open = { burst = 6, refill = 500 },
    self = { burst = 10, refill = 500 },
    picture = { burst = 14, refill = 1000 },
    app = { burst = 6, refill = 1000 },
    chat = { burst = 8, refill = 700 },
    call = { burst = 5, refill = 1500 },
    desk = { burst = 10, refill = 600 },
    plan = { burst = 5, refill = 1000 },
    bank = { burst = 6, refill = 1000 },
    bill = { burst = 8, refill = 800 },
    envelope = { burst = 8, refill = 800 },
    billing = { burst = 8, refill = 800 },
    share = { burst = 10, refill = 700 },
    shop = { burst = 8, refill = 800 },
    feed = { burst = 10, refill = 500 },
    story = { burst = 12, refill = 500 },
    music = { burst = 10, refill = 500 },
    around = { burst = 12, refill = 300 },
}

--@ A category of raven_logs, or false for no logs. Config.Logs turns single ones off: ["New picture"] = false
Config.LogCategory = "phone"
Config.Logs = {
    ["New picture"] = true,
    ["Picture removed"] = true,
    ["Profile changed"] = true,
    ["Number changed"] = true,
    ["Message reported"] = true,
    ["Post reported"] = true,
    ["Post removed"] = true,
    ["Story reported"] = true,
    ["Story removed"] = true,
    ["Listened in"] = true,
    ["Shop pinned"] = true,
    ["Shop changed"] = true,
    ["Shop removed"] = true,
}
