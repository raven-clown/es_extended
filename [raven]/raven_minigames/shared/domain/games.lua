RavenGames = {}

--@ Puts a game together from its defaults, a preset, the difficulty and what the script asks for, and knows how long it takes

--@ Why a game is over. Only add new ones at the end, the number travels
local REASONS <const> = { "won", "lost", "time", "cancel", "stopped", "refused" }

--@ ms of one pass at speed 1: from side to side, once round, from empty to full, one digit, across the screen
local PASS <const> = { bar = 1300, ring = 2200, hold = 1500, code = 280, pulse = 2600, stack = 1500 }

--@ The zone of these never starts before this part of the way
local FIRST <const> = 0.35

--@ The least room between two beats of pulse, in parts of the way
local GAP <const> = 0.22

--@ ms between two rounds
local PAUSE <const> = 380

--@ A key press can not follow another one sooner, and what has to be found first takes longer
local PRESS_MS <const> = 20
local FIND_MS <const> = { wires = 100, targets = 120 }

--@ A wider mark would reach over the end of the line
local PULSE_ZONE <const> = 36

local NO_LIMIT_MS <const> = 600000

local LIMITS <const> = {
    rounds = { 1, 20 }, misses = { 0, 50 }, time = { 1000, 300000 }, delay = { 0, 10000 },
    speed = { 0.1, 5.0 }, faster = { 0.5, 2.0 }, zone = { 2, 60 }, perfect = { 0, 100 },
    length = { 1, 10 }, grow = { 0, 3 }, show = { 150, 3000 }, hold = { 500, 120000 },
    pull = { 0.0, 4.0 }, power = { 1, 100 }, drain = { 0, 200 },
    grid = { 3, 6 }, slack = { 200, 30000 },
}
local WHOLE <const> = { rounds = true, misses = true, time = true, delay = true, length = true, grow = true, show = true, hold = true, grid = true, slack = true }
local MOST_LETTERS <const> = 10

local FLAGS <const> = { "restart", "reverse", "mouse" }
--@ One of these takes the place of the others
local POSES <const> = { "anim", "animation", "scenario" }

--@ What every game needs, for a line that is missing in the config
local ALL_NEED <const> = { rounds = 1, misses = 0, time = 30000, speed = 1.0, faster = 1.0 }
local NEEDS <const> = {
    bar = { zone = 18, perfect = 0, keys = { "E" } },
    ring = { zone = 14, perfect = 0, keys = { "E" } },
    twobuttons = { power = 5, drain = 12, keys = { "A", "D" } },
    keys = { length = 6, keys = { "W", "A", "S", "D" } },
    hold = { zone = 16, perfect = 0, keys = { "SPACE" } },
    balance = { zone = 34, hold = 6000, pull = 1.0, keys = { "A", "D" } },
    memory = { length = 4, show = 550, keys = { "UP", "LEFT", "DOWN", "RIGHT" } },
    code = { length = 4, keys = { "E" } },
    pulse = { length = 8, zone = 11, keys = { "SPACE" } },
    stack = { length = 6, keys = { "SPACE" } },
    weld = { zone = 22, hold = 8000, slack = 1800, keys = { "W", "S" } },
    align = { zone = 26, perfect = 0, hold = 900, pull = 1.0, keys = { "A", "D" } },
    pressure = { length = 4, power = 55, hold = 14000, keys = { "1", "2", "3", "4" } },
    route = { grid = 4, keys = { "W", "A", "S", "D", "SPACE" } },
    wires = { length = 5, keys = { "1", "2", "3", "4", "5", "6" } },
    targets = { length = 10, show = 1300, zone = 20, keys = {} },
}

--@ More of these needs more time
local LONGER <const> = { "rounds", "length", "hold" }

--@ What travels from the server. Only add new ones at the end
local FIELDS <const> = {
    "difficulty", "rounds", "misses", "time", "speed", "faster", "zone", "perfect", "length", "grow", "show", "hold", "pull",
    "power", "drain", "keys", "label", "hint", "icon", "color", "position", "delay", "cancel", "move", "sound", "restart", "reverse",
    "anim", "animation", "scenario", "prop", "freeze", "grid", "slack", "mouse",
}

local LEAST_KEYS <const> = { balance = 2, memory = 2, weld = 2, align = 2, pressure = 2, wires = 2, route = 5, targets = 0 }
local MOST_KEYS <const> = 8
local ONE_KEY_EACH <const> = { pressure = true, wires = true }
local KEYS <const> = {}
for i = 0, 25 do
    KEYS[string.char(65 + i)] = true
end
for i = 0, 9 do
    KEYS[tostring(i)] = true
end
for _, name in ipairs({ "SPACE", "ENTER", "TAB", "SHIFT", "UP", "DOWN", "LEFT", "RIGHT" }) do
    KEYS[name] = true
end
local CANCEL_KEYS <const> = { ESCAPE = true, BACK = true }
local OTHER_NAMES <const> = { SPACEBAR = "SPACE", RETURN = "ENTER", LSHIFT = "SHIFT", ESC = "ESCAPE", BACKSPACE = "BACK" }

local POSITIONS <const> = {}
for _, y in ipairs({ "top", "middle", "bottom" }) do
    for _, x in ipairs({ "left", "center", "right" }) do
        POSITIONS[y .. "-" .. x] = true
    end
end

local function number(value)
    value = tonumber(value)
    if not value or value ~= value or value == math.huge or value == -math.huge then
        return nil
    end
    return value
end

local function clamp(field, value)
    local limit = LIMITS[field]
    value = math.min(limit[2], math.max(limit[1], value))
    return WHOLE[field] and math.floor(value + 0.5) or value
end

local function cut(value, most)
    if type(value) ~= "string" and type(value) ~= "number" then
        return nil
    end
    value = tostring(value)
    if value == "" then
        return nil
    end
    local letters = utf8.len(value)
    if not letters then
        return value:gsub("[\128-\255]", ""):sub(1, most)
    end
    return letters > most and value:sub(1, utf8.offset(value, most + 1) - 1) or value
end

---@return string[] keys, string[] unknown
local function keysOf(value)
    local keys, unknown, seen = {}, {}, {}
    for _, name in ipairs(type(value) == "table" and value or { value }) do
        local key = tostring(name):upper()
        key = OTHER_NAMES[key] or key
        if not KEYS[key] then
            unknown[#unknown + 1] = tostring(name)
        elseif not seen[key] and #keys < MOST_KEYS then
            seen[key] = true
            keys[#keys + 1] = key
        end
    end
    return keys, unknown
end

---@param config table
---@return table
function RavenGames.new(config)
    local defaults = type(config.Games) == "table" and config.Games or {}
    local presets = type(config.Presets) == "table" and config.Presets or {}
    local levels = type(config.Difficulties) == "table" and config.Difficulties or {}
    local row = RavenRow.new(FIELDS)

    local names = {}
    for name in pairs(presets) do
        names[name] = name
    end
    for name in pairs(defaults) do
        names[name] = name
    end
    local places = RavenNotice.new(names)

    local self = { reasons = REASONS }

    local function pick(name)
        if type(name) == "table" then
            name = #name > 0 and name[math.random(#name)] or nil
        end
        return name ~= nil and names[name] and name or nil
    end

    local function position(value)
        if value == "random" then
            local list = type(config.RandomPositions) == "table" and config.RandomPositions or {}
            value = #list > 0 and list[math.random(#list)] or nil
        end
        return POSITIONS[value] and value or nil
    end

    ---@param name string | string[] A game or a preset, one of a list is picked
    ---@param options? table
    ---@return table? note nil when there is no such game
    ---@return table? act What the ped does meanwhile, for RavenAct
    function self.read(name, options)
        name = pick(name)
        if not name then
            return nil
        end
        local preset = not defaults[name] and presets[name] or {}
        local game = defaults[name] and name or preset.game
        local base, needs = defaults[game], NEEDS[game]
        if type(base) ~= "table" or not needs then
            return nil
        end
        options = type(options) == "table" and options or {}

        local function ask(field)
            if options[field] ~= nil then
                return options[field]
            end
            if preset[field] ~= nil then
                return preset[field]
            end
            return base[field]
        end
        local function flag(field, fallback)
            local value = ask(field)
            if value == nil then
                value = fallback
            end
            return value and value ~= 0 and true or false
        end

        local level = levels[ask("difficulty") or config.Difficulty] or levels[config.Difficulty] or {}
        local note = {
            name = name, game = game,
            label = cut(ask("label"), 60), hint = cut(ask("hint"), 120), icon = cut(ask("icon"), 300), color = cut(ask("color"), 40) or "accent",
            position = position(ask("position")) or position(config.Position) or "bottom-center",
            cancel = flag("cancel", config.Cancel), move = flag("move", config.Move),
            sound = ask("sound") ~= false and config.Sounds ~= false,
        }

        for field in pairs(LIMITS) do
            local least = needs[field] or ALL_NEED[field]
            if base[field] ~= nil or least or field == "delay" then
                local value = ask(field)
                if field == "time" and (value == false or value == 0) then
                    note.time = 0
                else
                    value = number(value) or number(base[field]) or least or field == "delay" and number(config.Delay) or LIMITS[field][1]
                    note[field] = clamp(field, value * (number(level[field]) or 1))
                end
            end
        end
        for i = 1, #FLAGS do
            if base[FLAGS[i]] ~= nil then
                note[FLAGS[i]] = flag(FLAGS[i])
            end
        end

        note.keys = keysOf(ask("keys"))
        if #note.keys < (LEAST_KEYS[game] or 1) then
            note.keys = keysOf(base.keys)
        end
        if #note.keys < (LEAST_KEYS[game] or 1) then
            note.keys = keysOf(needs.keys)
        end
        if game == "targets" then
            note.mouse = true
        end
        if note.length then
            note.length = math.min(note.length, ONE_KEY_EACH[game] and #note.keys or MOST_LETTERS)
        end
        note.pause = PAUSE
        if PASS[game] then
            note.pass = math.max(40, math.floor(PASS[game] / note.speed + 0.5))
        end
        if game == "ring" or game == "hold" then
            note.first = FIRST
        end
        if game == "pulse" then
            note.gap = GAP
            note.zone = math.min(note.zone, PULSE_ZONE)
        end
        if note.show then
            note.show = math.max(100, math.floor(note.show / note.speed + 0.5))
        end
        if note.drain then
            note.drain = note.drain * note.speed
        end

        if note.time > 0 then
            --@ A script that asks for more and says nothing about the time gets more of it
            if options.time == nil then
                for i = 1, #LONGER do
                    local field = LONGER[i]
                    local usual = number(preset[field]) or number(base[field])
                    if note[field] and usual and usual > 0 and note[field] > usual then
                        note.time = note.time * note[field] / usual
                    end
                end
            end
            --@ Never less than it takes to win
            note.time = math.floor(math.max(note.time, (self.fastest(note) - note.delay) * 1.4))
        end

        local act = { prop = ask("prop"), freeze = ask("freeze") }
        for _, from in ipairs({ options, preset, base }) do
            local found = false
            for i = 1, #POSES do
                act[POSES[i]] = from[POSES[i]]
                found = found or from[POSES[i]] ~= nil
            end
            if found then
                break
            end
        end
        return note, act
    end

    --@ ms nobody can win it in. Only a lower bound: chance can make a round short
    function self.fastest(note)
        local ms, faster = 0, 1.0
        for round = 1, note.rounds do
            local letters = note.length and math.min(MOST_LETTERS, note.length + (note.grow or 0) * (round - 1)) or 0
            if note.first then
                ms = ms + note.pass / faster * note.first
            elseif note.game == "twobuttons" then
                ms = ms + math.ceil(100 / note.power) * PRESS_MS
            elseif note.hold then
                ms = ms + note.hold
            elseif note.gap then
                ms = ms + note.pass / faster * (0.8 + GAP * (letters - 1) - note.zone / 200)
            elseif note.game == "memory" then
                ms = ms + letters * (note.show / faster + PRESS_MS)
            elseif note.game == "code" then
                --@ A digit begins at least two away from the right one
                ms = ms + letters * 2 * note.pass / faster
            elseif note.game == "stack" then
                ms = ms + letters * 0.1 * note.pass / faster
            else
                ms = ms + letters * (FIND_MS[note.game] or PRESS_MS)
            end
            faster = faster * note.faster
        end
        return math.floor(note.delay + (ms + (note.rounds - 1) * PAUSE) * 0.9)
    end

    --@ ms after which it is over for certain
    function self.longest(note)
        return note.delay + (note.time > 0 and note.time or math.max(NO_LIMIT_MS, self.fastest(note) * 2))
    end

    ---@return string key, boolean known
    function self.cancelKey()
        local key = tostring(config.CancelKey):upper()
        key = OTHER_NAMES[key] or key
        if KEYS[key] or CANCEL_KEYS[key] then
            return key, true
        end
        return "ESCAPE", false
    end

    --@ Server: the name as a number and the options as a short list, without anything a client can not read
    function self.pack(name, options)
        local own = {}
        for field, value in pairs(type(options) == "table" and options or {}) do
            if type(value) ~= "function" then
                own[field] = value
            end
        end
        return places.id(name), row.pack(own)
    end

    function self.unpack(place, packed)
        return places.key(place), type(packed) == "table" and row.unpack(packed) or nil
    end

    self.pick = pick

    --@ The arguments older scripts use: { text, speed, success, failed, position, sound }. success is how often it has to work,
    --@ failed the mistake that loses
    function self.old(options)
        local own = {}
        for key, value in pairs(type(options) == "table" and options or {}) do
            own[key] = value
        end
        own.label = own.label or own.text
        own.rounds = own.rounds or number(own.success)
        if own.misses == nil and number(own.failed) then
            own.misses = number(own.failed) - 1
        end
        if type(own.position) == "string" and not own.position:find("-", 1, true) and own.position ~= "random" then
            local side = own.position == "left" or own.position == "right"
            own.position = side and "middle-" .. own.position or (own.position == "center" and "middle" or own.position) .. "-center"
        end
        return own
    end

    --@ What is wrong in the config, a line for each
    ---@return string[]
    function self.problems()
        local lines = {}
        local function check(where, entry)
            if entry.difficulty ~= nil and not levels[entry.difficulty] then
                lines[#lines + 1] = ("%s: the difficulty %s is not in Config.Difficulties"):format(where, tostring(entry.difficulty))
            end
            if entry.position ~= nil and entry.position ~= "random" and not POSITIONS[entry.position] then
                lines[#lines + 1] = ("%s: there is no position %s"):format(where, tostring(entry.position))
            end
            if entry.keys ~= nil then
                local _, unknown = keysOf(entry.keys)
                if #unknown > 0 then
                    lines[#lines + 1] = ("%s: these keys can not be used: %s"):format(where, table.concat(unknown, ", "))
                end
            end
            for field, limit in pairs(LIMITS) do
                local value = entry[field]
                if value ~= nil and not (field == "time" and (value == false or value == 0)) then
                    local n = number(value)
                    if not n or n < limit[1] or n > limit[2] then
                        lines[#lines + 1] = ("%s: %s has to be a number from %s to %s"):format(where, field, limit[1], limit[2])
                    end
                end
            end
        end

        for name, entry in pairs(defaults) do
            check(tostring(name), entry)
            if not NEEDS[name] then
                lines[#lines + 1] = ("%s: there is no such game, use config.presets.lua for your own names"):format(tostring(name))
            else
                for _, needs in ipairs({ ALL_NEED, NEEDS[name] }) do
                    for field in pairs(needs) do
                        if entry[field] == nil then
                            lines[#lines + 1] = ("%s: %s is missing"):format(name, field)
                        end
                    end
                end
            end
        end
        for name, entry in pairs(presets) do
            if defaults[name] then
                lines[#lines + 1] = ("preset %s has the name of a game and is not used"):format(name)
            elseif not defaults[entry.game] then
                lines[#lines + 1] = ("preset %s: there is no game %s"):format(name, tostring(entry.game))
            end
            check(("preset %s"):format(name), entry)
        end
        if not select(2, self.cancelKey()) then
            lines[#lines + 1] = ("Config.CancelKey: %s can not be used, it is ESCAPE now"):format(tostring(config.CancelKey))
        end
        if not levels[config.Difficulty] then
            lines[#lines + 1] = ("Config.Difficulty: %s is not in Config.Difficulties"):format(tostring(config.Difficulty))
        end
        table.sort(lines)
        return lines
    end

    function self.count()
        local games, own = 0, 0
        for _ in pairs(defaults) do
            games = games + 1
        end
        for name in pairs(presets) do
            own = own + (defaults[name] and 0 or 1)
        end
        return games, own
    end

    return self
end

return RavenGames
