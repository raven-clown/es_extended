--@ Announcements, countdowns, key prompts and progress bars. They use the colours and icons of Config.Kinds

--@ raven_logs category for the announcements of players and the console. "" writes nothing down
Config.LogCategory = "announce"

--@ A wide message for everyone
Config.Announce = {
    --@ "top-center" or any other position of config.general.lua
    position = "top-center",
    --@ "card" has a line for the sender above the text, "line" puts everything on one line
    style = "card",
    --@ Seconds it stays, and the seconds the form offers
    seconds = 10,
    choices = { 5, 10, 20, 30 },
    maxLetters = 300,
    --@ On screen at once, the next ones wait
    max = 2,

    --@ Opens the form. "/announce text" sends the text at once as the first sender the player may use.
    --@ From the server console: announce text. false turns the command off
    command = "announce",
    --@ Who an announcement can be from, in the order of the form. Everyone who may use one needs its ace:
    --@   add_ace group.admin raven_notify.announce allow          every sender
    --@   add_ace group.mod raven_notify.announce.staff allow      only this one
    --@ require also lets in everyone who meets it, a job from a grade up for example. It is the same table raven_core uses
    --@ everywhere (jobs, duty, groups, ranks, items). Another rule goes in the hook CanAnnounce.
    --@ kind is a name in Config.Kinds, icon and style are optional, icon can be a picture.
    --@ The console and scripts without a sender use the first one
    senders = {
        { name = "system", label = "System", kind = "info", icon = "megaphone" },
        { name = "admin", label = "Admin", kind = "warning", icon = "shield" },
        { name = "staff", label = "Staff", kind = "success", icon = "users" },
        -- { name = "police", label = "Police", kind = "info", icon = "shield", require = { jobs = { police = 3 }, duty = true } },
        -- { name = "ambulance", label = "Hospital", kind = "error", icon = "heart", require = { jobs = { ambulance = 3 } } },
        --@ to sends it only to one job: { job = "police", grade = 0 }. A sender can have its own sound too
        -- { name = "radio", label = "Police radio", kind = "info", icon = "radio", require = { jobs = { police = 0 } }, to = { job = "police" } },
    },
    --@ Announcements the server sends by itself. every is minutes, at is a list of times on the server's clock,
    --@ one message can have both. sender is a name of the list above, seconds is optional
    auto = {
        -- { text = "Read the rules with /rules", every = 30 },
        -- { text = "The race starts at the airport", sender = "staff", at = { "20:45", "21:00" }, seconds = 20 },
    },
    --@ The form can show an announcement more than once: this many times at most, this many seconds apart.
    --@ A new announcement from the same player ends the repeats of the last one
    maxTimes = 5,
    repeatEvery = 60,
    --@ Seconds a player waits between two announcements
    cooldown = 5,
    --@ Write the name of the player next to the sender
    showName = false,
    --@ A name of config.sounds.lua, "announce" for example. The same everywhere in this file
    sound = false,
}

--@ Time that runs out, for a restart or an event. Everyone who joins later sees the time that is left
Config.Countdown = {
    position = "top-center",
    --@ "bar" or "ring", only in the design "card"
    style = "bar",
    kind = "warning",
    icon = "clock",
    --@ The colour changes to this kind for the last seconds. 0 turns it off
    lastKind = "error",
    lastSeconds = 10,
    --@ When it starts
    sound = false,
    --@ With this many seconds left the hook OnCountdownMark runs and the sound of the mark plays, a voice for example:
    --@ marks = { { at = 300 }, { at = 60, sound = "one_minute" } }
    marks = {},
    --@ A sound for every one of the last seconds, "beep" for example
    tick = false,
    max = 3,
}

--@ Countdowns by the id a script gives them. Everything above can be different here, with a title and a text of its own.
--@ The server then sends only the id and the seconds
Config.Countdowns = {
    --@ raven_admin counts down to a restart with this one
    restart = {
        title = "Server restart",
        text = "Park your vehicle and get somewhere safe",
        kind = "error",
        icon = "clock",
    },
    -- vehicles = { title = "Vehicle clean-up", text = "Stay in your vehicle to keep it", icon = "car", style = "ring" },
}

--@ "Press E to open". A key in square brackets, [E], becomes a key cap
Config.Prompt = {
    position = "bottom-center",
    kind = "info",
    sound = false,
    --@ "screen" shows it at position, "world" lets it float over the place it belongs to. That is for every script that says where
    --@ it is, like all raven resources with points. A script can choose for its own prompt with place = "world"
    place = "screen",
    --@ In the design "card": "card" has a panel behind the text, "plain" is only the text and its key
    style = "card",
    --@ In the world: metres above the place, and how far away it can still be seen
    offset = 0.3,
    distance = 8.0,
    --@ The export hold: ms the key has to be held when the script does not say, and the key. Players change it in the game settings,
    --@ false turns the export off
    hold = 1000,
    holdKey = "E",
}

--@ The bar while the player does something
Config.Progress = {
    position = "bottom-center",
    --@ "bar" or "ring", only in the design "card"
    style = "bar",
    kind = "info",
    icon = "clock",
    sound = false,
    --@ The player can stop it with this key, a script can turn that off for its own bar. Players change the key in the game settings
    cancel = true,
    cancelKey = "BACK",
    --@ Stops by itself when the player dies or falls over
    stopWhenDead = true,
    stopWhenRagdoll = false,
    --@ Controls that are off while a bar asks for it: disable = { move = true, car = true, combat = true, mouse = true }
    controls = {
        move = { 21, 22, 30, 31, 36 },
        car = { 59, 60, 63, 64, 71, 72, 75 },
        combat = { 24, 25, 37, 44, 45, 47, 58, 140, 141, 142, 143, 257, 263, 264 },
        mouse = { 1, 2, 106 },
    },
}

--@ The texts of the form, the bars and the answers of the server
Config.Texts = {
    title = "Announcement",
    placeholder = "Write what everyone should read",
    from = "From",
    seconds = "Time",
    times = "Times",
    send = "Announce",
    close = "Close",
    second = "s",
    preview = "Preview",
    cancel = "Cancel",
    done = "Done",
    stopped = "Stopped",
    --@ Under a prompt whose key has to be held. false shows nothing
    hold = "Hold",
    holdKey = "Hold to use",
    sent = "The announcement was sent",
    denied = "You may not announce",
    slow = "Wait a moment before the next announcement",
    empty = "Write something first",
}
