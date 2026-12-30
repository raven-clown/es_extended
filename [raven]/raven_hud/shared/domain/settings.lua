HudSettings = {}

--@ Everything of the config except the switches, with a default for each value

local Settings, Check = HudSettings, HudCheck
local number <const>, flag <const>, text <const>, choice <const> = Check.number, Check.flag, Check.text, Check.choice

local COLOR <const> = "^#%x%x%x%x%x%x$"

local function color(default)
    return text(default, COLOR, "a color like #0aaffb")
end

local function key(command, usual)
    return Check.own({ command = command, key = usual }, "false or { command, key }", function(value)
        return value == false or type(value) == "table" and type(value.command) == "string" and value.command:find("^%S+$") ~= nil
            and (value.key == nil or type(value.key) == "string")
    end)
end

local function places(default)
    return Check.own(default, "a list of positions with { x, y }", function(value)
        if type(value) ~= "table" then
            return false
        end
        for position, at in pairs(value) do
            if type(position) ~= "string" or type(at) ~= "table" or type(at[1]) ~= "number" or type(at[2]) ~= "number" then
                return false
            end
        end
        return true
    end)
end

local KINDS <const> = { car = true, bike = true, boat = true, plane = true, slow = true }

local PLAN <const> = {
    Units = choice("kmh", { "kmh", "mph" }),
    FuelScale = choice("percent", { "percent", "tank" }),
    EngineDead = number(0, 0, 900),
    DateFormat = text("dd/mm/yyyy"),
    Clock12 = flag(false),
    Mode = { default = choice("corner", { "corner", "middle" }), lock = flag(false), remember = flag(true), command = text("hud", "^%S+$", "a command without spaces") },
    Keys = { panel = key("carpanel", "M"), belt = key("belt", "B") },
    Update = { foot = number(250, 100, 2000), vehicle = number(100, 50, 1000), panel = number(250, 100, 2000) },
    Belt = {
        moving = number(5, 1, 50),
        speed = number(40, 5, 500),
        times = number(3, 1, 20),
        every = number(1000, 300, 10000),
        throwSpeed = number(70, 10, 500),
        throwForce = number(500, 1, 10000),
    },
    Panel = {
        reach = choice("side", { "side", "door" }),
        seatSpeed = number(30, 0, 500),
        standing = number(3, 0, 50),
        pause = number(400, 250, 5000),
    },
    Duty = { police = Check.names({ "police" }), medics = Check.names({ "ambulance" }) },
    DutyEvery = number(2000, 500, 60000),
    Sounds = { volume = number(0.5, 0, 1) },
    RateLimit = { burst = number(6, 1, 60), refill = number(400, 50, 10000) },
    Look = {
        scale = number(1.0, 0.5, 2.0),
        emblem = text("", nil, "a path of a picture, or empty for ours"),
        status = { left = number(30, 0, 2000), bottom = number(30, 0, 1000), scale = number(1.0, 0.5, 2.0) },
        chips = { right = number(30, 0, 2000), bottom = number(30, 0, 1000), scale = number(1.0, 0.5, 2.0) },
        corner = { right = number(30, 0, 2000), bottom = number(74, 0, 1000), scale = number(1.0, 0.5, 2.0) },
        middle = { bottom = number(30, 0, 1000), scale = number(1.0, 0.5, 2.0) },
        panel = { scale = number(1.0, 0.5, 2.0) },
        colors = { accent = color("#0aaffb"), danger = color("#ff5d5d"), warning = color("#f5b545"), good = color("#7fe0a4") },
        limits = { health = number(25, 0, 100), needs = number(20, 0, 100), tyres = number(45, 0, 100), low = number(30, 0, 100), critical = number(15, 0, 100), revs = number(7, 1, 8) },
    },
    MoveNotify = {
        foot = places({ ["bottom-right"] = { 30, 70 } }),
        corner = places({ ["bottom-right"] = { 30, 302 } }),
        middle = places({ ["bottom-right"] = { 30, 70 }, ["bottom-center"] = { 0, 210 } }),
        map = places({ ["bottom-left"] = { 30, 280 } }),
    },
    Tops = { car = number(280, 40, 1000), bike = number(280, 40, 1000), boat = number(160, 40, 1000), plane = number(400, 40, 2000) },
    Models = Check.own({}, "a list of models with { kind, belt, top }", function(value)
        if type(value) ~= "table" then
            return false
        end
        for name, one in pairs(value) do
            if type(name) ~= "string" or type(one) ~= "table" or one.kind ~= nil and not KINDS[one.kind] or one.belt ~= nil and type(one.belt) ~= "boolean"
                or one.top ~= nil and type(one.top) ~= "number" then
                return false
            end
        end
        return true
    end),
}

---@param config table Config
---@param say fun(text: string, ...)
---@return table
function Settings.read(config, say)
    local raw = {}
    for name in pairs(PLAN) do
        raw[name] = config[name]
    end
    local all = Check.read(raw, PLAN, say, "")
    return {
        units = all.Units, fuel = all.FuelScale, engineDead = all.EngineDead, date = all.DateFormat, clock12 = all.Clock12, mode = all.Mode, keys = all.Keys, update = all.Update,
        belt = all.Belt, panel = all.Panel, duty = all.Duty, dutyEvery = all.DutyEvery, sounds = all.Sounds, look = all.Look, notify = all.MoveNotify,
        tops = all.Tops, models = all.Models, rate = all.RateLimit,
    }
end

return Settings
