--@ Places are in pixels of a 1080p screen and grow with it. scale 1.0 is the size it was drawn for
Config.Look = {
    scale = 1.0,

    --@ A picture instead of ours in the round one, for example "https://.../logo.png" or "nui://my_resource/logo.png"
    emblem = "",

    --@ The plate with the round ones. The map stands right above it and moves along
    status = { left = 30, bottom = 30, scale = 1.0 },
    --@ Voice and who is on duty
    chips = { right = 30, bottom = 30, scale = 1.0 },
    --@ The dials of both modes
    corner = { right = 30, bottom = 74, scale = 1.0 },
    middle = { bottom = 30, scale = 1.0 },
    --@ The car panel
    panel = { scale = 1.0 },

    colors = {
        accent = "#0aaffb",
        danger = "#ff5d5d",
        warning = "#f5b545",
        good = "#7fe0a4",
    },

    --@ From where a value changes its color, in percent
    limits = {
        --@ Below it the whole plate is red
        health = 25,
        needs = 20,
        tyres = 45,
        --@ Fuel and engine: the first color below low, red below critical
        low = 30,
        critical = 15,
        --@ Revs in thousands, up to 8
        revs = 7,
    },
}

--@ Where raven_notify puts its messages while something of ours stands there: { room to the side, room to the bottom }.
--@ foot, corner and middle are for what is on the right and in the middle, map counts on top of them while the map shows
Config.MoveNotify = {
    foot = { ["bottom-right"] = { 30, 70 } },
    corner = { ["bottom-right"] = { 30, 302 } },
    middle = { ["bottom-right"] = { 30, 70 }, ["bottom-center"] = { 0, 210 } },
    map = { ["bottom-left"] = { 30, 280 } },
}
