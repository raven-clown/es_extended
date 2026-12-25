--@ Shops of players: the code of an account, pinned to a place. Whoever scans there sees a small dot, comes closer and pays, also while the
--@ owner is away or not in the game. Turned on with shops in config.features.lua, it needs transfer and the bank app
Config.Shops = {
    --@ How many one character can have at a time. 0 with lines in more: only for those
    most = 1,
    --@ How many hours a shop can stay, one of these is chosen. It is gone after that, and is still there after a restart of the server
    hours = { 1, 3, 6, 12, 24 },
    --@ More for a job from a grade up, or for a group. Every line that fits counts, the highest most and all hours together
    more = {
        --{ job = "mechanic", grade = 2, most = 3, hours = { 48 } },
        --{ group = "admin", most = 5 },
    },
    --@ How often one character can pin, move or change a shop within an hour
    changes = 20,
    --@ Letters of the name
    name = 24,

    --@ Metres: how far from the player a shop can be pinned, from where its dot is seen, and from where it is paid
    reach = 3.0,
    see = 25.0,
    pay = 3.0,
    --@ How many dots one player sees at once, the closest ones
    dots = 20,

    --@ Metres between two shops
    apart = 1.5,
    --@ true: where a sign of the bank can be paid nobody pins a shop or pays one, so nobody takes the money of a real shop
    signs = true,
    --@ Where nobody can pin
    closed = {
        --{ x = 149.0, y = -1040.0, z = 29.0, radius = 20.0 },
    },

    --@ The dots, red, green and blue, and how large they are in metres
    color = { 10, 175, 251 },
    size = 0.055,
    --@ While choosing the place: the controls of the game, their names are shop_key_pin and shop_key_cancel in config.locale.lua, and the
    --@ seconds until it is given up
    keys = { pin = 24, cancel = 177 },
    seconds = 60,
}
