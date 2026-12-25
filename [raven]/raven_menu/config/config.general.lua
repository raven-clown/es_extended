Config = {}

--@ Where the rows show when a script names no place: "top-left", "top", "top-right", "left", "center", "right",
--@ "bottom-left", "bottom" or "bottom-right". A script asks for one with align
Config.Position = "top-left"

--@ true puts every menu at Config.Position, whatever the scripts ask for
Config.ForcePosition = false

--@ Room to the edges of the screen, in pixels of a 1080p screen. A position can have its own, for example to stay clear of the minimap
Config.Margin = {
    x = 44,
    y = 44,
    ["bottom-left"] = { x = 44, y = 260 },
}

--@ How wide each kind is, in pixels of a 1080p screen
Config.Width = {
    default = 430,
    dialog = 520,
    list = 1240,
}

--@ Rows that show at once. More of them scroll, and a screen that is too low for this many shows fewer
Config.Rows = {
    default = 10,
    list = 10,
}

--@ 1.0 is the normal size
Config.Scale = 1.0

--@ 1.0 is the normal speed of the motion, 0.5 twice as fast, 0.0 turns it off
Config.Motion = 1.0

--@ The most letters a player can type, in a field of one line and in a big one
Config.Letters = {
    line = 1000,
    big = 10000,
}

--@ Sounds of the game, false leaves one out. A text plays a sound of raven_notify by its name: enter = "click"
Config.Sounds = {
    move = { name = "NAV_UP_DOWN", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    turn = { name = "NAV_LEFT_RIGHT", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    enter = { name = "SELECT", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    back = { name = "BACK", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
    --@ Something was typed that is not possible
    refuse = { name = "ERROR", set = "HUD_FRONTEND_DEFAULT_SOUNDSET" },
}
