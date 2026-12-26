BattleFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features = BattleFeatures

--@ What a feature has when the config says only true
local OPTIONS <const> = {
    gangs = {}, citizens = {}, open = {}, password = {}, call = { "citizens" }, rates = {}, council = {},
    locker = {}, lock = { "sets" }, revive = {}, friendly = {}, surrender = {}, ring = {}, shrink = {}, back = {}, substitutes = {}, ready = {},
    bar = { "faces" }, table = {}, feed = {}, buffs = {}, round = {}, result = {}, winner = {}, victory = {}, summary = {}, sounds = {}, slow = {},
    points = {}, story = {}, mvp = {}, awards = {},
    watch = {}, correct = {}, chat = {}, reports = {}, unstuck = {}, agree = {},
    history = {}, ranking = { "gangs", "players", "weapons" }, stats = {}, results = {}, play = {}, announce = {}, extra = {},
    kits = {}, schedule = {}, spectate = {}, prizes = {}, challenge = {}, custody = {},
}

--@ Off until somebody turns them on
local OFF <const> = { shrink = true, prizes = true, challenge = true }

local function has(list, value)
    for _, entry in ipairs(list) do
        if entry == value then
            return true
        end
    end
    return false
end

---@param raw table|nil
---@param say fun(text: string, ...: any)
---@return table<string, table|false>
function Features.read(raw, say)
    local out, broken = {}, raw ~= nil and type(raw) ~= "table"
    if broken then
        say("Config.Features has to be a table, everything is turned off until it is")
    end
    raw = type(raw) == "table" and raw or {}
    for name in pairs(raw) do
        if not OPTIONS[name] then
            say("Config.Features does not know %s", tostring(name))
        end
    end
    for name, options in pairs(OPTIONS) do
        local value = raw[name]
        if value == nil then
            value = not broken and not OFF[name]
        elseif type(value) ~= "boolean" and type(value) ~= "table" then
            say("Config.Features.%s has to be true, false or a table, it is turned off", name)
            value = false
        end
        if value == false then
            out[name] = false
        else
            local given, entry = type(value) == "table" and value or {}, {}
            for option in pairs(given) do
                if not has(options, option) then
                    say("Config.Features.%s does not know %s", name, tostring(option))
                end
            end
            for _, option in ipairs(options) do
                local one = given[option]
                if one ~= nil and type(one) ~= "boolean" then
                    say("Config.Features.%s.%s has to be true or false, it is turned off", name, option)
                    one = false
                end
                entry[option] = one ~= false
            end
            out[name] = entry
        end
    end
    if out.reports and not out.watch then
        say("Config.Features.reports needs watch, reports are turned off")
        out.reports = false
    end
    if out.challenge and not out.gangs then
        say("Config.Features.challenge needs gangs, challenges are turned off")
        out.challenge = false
    end
    if out.results and not out.history then
        say("Config.Features.results needs history, results are turned off")
        out.results = false
    end
    return out
end

return Features
