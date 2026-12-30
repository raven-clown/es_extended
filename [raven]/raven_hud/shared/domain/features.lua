HudFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features, Check = HudFeatures, HudCheck
local flag <const> = Check.flag

--@ What a feature has when the config says only true, or nothing
local OPTIONS <const> = {
    status = { health = flag(true), armour = flag(true), stamina = flag(true), id = flag(true), date = flag(true), clock = flag(true) },
    needs = { food = flag(true), water = flag(true), air = flag(true) },
    voice = {},
    duty = { police = flag(true), medics = flag(true) },
    dials = {
        tyres = flag(true), flat = flag(true), doors = flag(true), lamps = flag(true), signals = flag(true),
        handbrake = flag(true), lock = flag(true), fuel = flag(true), engine = flag(true),
    },
    panel = {
        doors = flag(true), hood = flag(true), trunk = flag(true), windows = flag(true),
        seats = flag(true), engine = flag(true), hazard = flag(true),
    },
    belt = { warning = flag(true), throw = flag(true), keep = flag(false) },
    sounds = { belt = flag(true), warning = flag(true) },
    map = { show = Check.choice("vehicle", { "always", "vehicle", "never" }), place = flag(true), bars = flag(true) },
    notify = {},
    hide = { pause = flag(true), down = flag(true), fade = flag(true) },
}

---@param raw any Config.Features
---@param say fun(text: string, ...)
---@return table<string, table|false>
function Features.read(raw, say)
    local out = {}
    local broken = raw ~= nil and type(raw) ~= "table"
    if broken then
        say("has to be a table, everything is turned off until it is")
    end
    raw = not broken and raw or {}
    for name in pairs(raw) do
        if not OPTIONS[name] then
            say("does not know %s", tostring(name))
        end
    end
    for name, options in pairs(OPTIONS) do
        local value = raw[name]
        if value == nil then
            value = not broken
        elseif type(value) ~= "boolean" and type(value) ~= "table" then
            say("%s has to be true, false or a table, it is turned off", name)
            value = false
        end
        out[name] = value ~= false and Check.read(type(value) == "table" and value or nil, options, say, name .. ".")
    end
    return out
end

return Features
