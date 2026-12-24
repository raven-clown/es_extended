RavenGames = {}

--@ Puts a game together from its defaults, a preset, the difficulty and what the script asks for, and knows how long it takes

--@ Why a game is over. Only add new ones at the end, the number travels
local REASONS <const> = { "won", "lost", "time", "cancel", "stopped", "refused" }

--@ ms of one pass at speed 1: from side to side, once round, from empty to full, one digit, across the screen
local PASS <const> = {
    bar = 1300, ring = 2200, hold = 1500, code = 280, pulse = 2600, stack = 1500, pins = 1600, print = 1600, dial = 5200, tension = 900,
}

--@ The zone of these never starts before this part of the way
local FIRST <const> = 0.35

--@ The least room between two beats of pulse, in parts of the way
local GAP <const> = 0.22

--@ ms between two rounds
local PAUSE <const> = 380

--@ A key press can not follow another one sooner, and what has to be found first takes longer
local PRESS_MS <const> = 20
local FIND_MS <const> = { wires = 100, targets = 120, breach = 60 }
--@ The least part of a pass every pin, slice and number needs, up to the near side of the zone
local FAR <const> = { pins = 0.35, print = 0.25, dial = 0.2 }
--@ The time a player gets is at least this much of the least time. How far pins, slices and numbers are is luck
local ROOM <const> = 1.4
local ROOM_FAR <const> = 6

--@ A bit has to last long enough to let go of the key, and to get cold again
local HOTTEST <const> = 70
local COLDEST <const> = 10
--@ How hard the plates are on average
local PLATE <const> = 1.1

--@ With more than this there is no room left for the zone or for the pieces
local WIDEST <const> = { pulse = 36, pins = 30, print = 30, dial = 10, tension = 30, signal = 30 }
local MOST_PIECES <const> = { pins = 8, print = 8, dial = 6, drill = 5 }
local MOST_WORDS <const> = 60

local NO_LIMIT_MS <const> = 600000

local LIMITS <const> = {
    rounds = { 1, 20 }, misses = { 0, 50 }, time = { 1000, 300000 }, delay = { 0, 10000 },
    speed = { 0.1, 5.0 }, faster = { 0.5, 2.0 }, zone = { 2, 60 }, perfect = { 0, 100 },
    length = { 1, 10 }, grow = { 0, 3 }, show = { 150, 3000 }, hold = { 500, 120000 },
    pull = { 0.0, 4.0 }, power = { 1, 100 }, drain = { 0, 200 },
    grid = { 3, 6 }, slack = { 200, 30000 }, choices = { 3, 12 },
}
local WHOLE <const> = { rounds = true, misses = true, time = true, delay = true, length = true, grow = true, show = true, hold = true, grid = true, slack = true, choices = true }
local MOST_LETTERS <const> = 10

local FLAGS <const> = { "restart", "reverse", "mouse" }
--@ What only makes sense for one game, next to its numbers
local OWN_FIELDS <const> = { keys = true, object = true, restart = true, reverse = true, mouse = true, left = true, hint = true, words = true }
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
    pins = { length = 5, zone = 14, keys = { "A", "D", "W" } },
    tension = { zone = 8, slack = 1100, keys = { "D" } },
    dial = { length = 3, zone = 4, keys = { "A", "D" } },
    drill = { length = 3, hold = 9000, power = 26, drain = 45, keys = { "W" } },
    terminal = { length = 5, choices = 8, keys = { "W", "S", "E" } },
    breach = { grid = 5, length = 4, keys = { "W", "A", "S", "D", "SPACE" } },
    signal = { zone = 12, hold = 900, pull = 0.5, keys = { "A", "D", "W", "S" } },
    print = { length = 4, zone = 12, keys = { "A", "D" } },
}

--@ For terminal while the config has none
local WORDS <const> = { "LOCAL", "LABEL", "LEVEL", "LEVER", "RIVER", "ROUTE", "REMOTE", "RESET" }

--@ How a game is drawn: straight on the picture of the game, or on a card
local LOOKS <const> = { "scene", "card" }

--@ What the scene of a game shows, for games with more than one. The first one is the usual
local OBJECTS <const> = { twobuttons = { "jack", "reel" } }

--@ What can be left out around a game
local PARTS <const> = { "title", "hint", "rounds", "misses", "time", "cancel" }

--@ More of these needs more time
local LONGER <const> = { "rounds", "length", "hold" }

--@ What travels from the server. Only add new ones at the end
local FIELDS <const> = {
    "difficulty", "rounds", "misses", "time", "speed", "faster", "zone", "perfect", "length", "grow", "show", "hold", "pull",
    "power", "drain", "keys", "label", "hint", "icon", "color", "position", "delay", "cancel", "move", "sound", "restart", "reverse",
    "anim", "animation", "scenario", "prop", "freeze", "grid", "slack", "mouse", "look", "object", "parts", "left",
    "choices", "words",
}

local LEAST_KEYS <const> = {
    balance = 2, memory = 2, weld = 2, align = 2, pressure = 2, wires = 2, route = 5, targets = 0,
    pins = 3, dial = 2, terminal = 3, breach = 5, signal = 4, print = 2,
}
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

local function has(list, value)
    for i = 1, #list do
        if list[i] == value then
            return true
        end
    end
    return false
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

--@ Letters and digits only, every word once
---@return string[] words, string[] unknown
local function wordsOf(value)
    local words, unknown, seen = {}, {}, {}
    for _, word in ipairs(type(value) == "table" and value or {}) do
        local letters = tostring(word):upper()
        if not letters:find("^%w+$") or #letters < 3 or #letters > MOST_LETTERS then
            unknown[#unknown + 1] = tostring(word)
        elseif not seen[letters] and #words < MOST_WORDS then
            seen[letters] = true
            words[#words + 1] = letters
        end
    end
    return words, unknown
end

--@ The words as long as asked, or the length there are the most of. nil with less than two
local function sameLength(words, length)
    local groups, most = {}, nil
    for i = 1, #words do
        local group = groups[#words[i]] or {}
        groups[#words[i]] = group
        group[#group + 1] = words[i]
        if not most or #group > #most then
            most = group
        end
    end
    local wanted = groups[length]
    wanted = wanted and #wanted > 1 and wanted or most
    return wanted and #wanted > 1 and wanted or nil
end

---@param config table
---@return table
function RavenGames.new(config)
    local defaults = type(config.Games) == "table" and config.Games or {}
    local presets = type(config.Presets) == "table" and config.Presets or {}
    local levels = type(config.Difficulties) == "table" and config.Difficulties or {}
    local features = type(config.Features) == "table" and config.Features or {}
    local style = type(config.Look) == "table" and config.Look or {}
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

    --@ The game behind a name, or the one instead of it while that is off. nil when nothing is left
    local function gameOf(name)
        if defaults[name] then
            return features[name] ~= false and name or nil
        end
        local preset = presets[name] or {}
        for _, game in ipairs({ preset.game or false, preset.instead or false }) do
            if game and defaults[game] and features[game] ~= false then
                return game
            end
        end
    end

    local function pick(name)
        if type(name) == "table" then
            local on = {}
            for i = 1, #name do
                if names[name[i]] and gameOf(name[i]) then
                    on[#on + 1] = name[i]
                end
            end
            return on[1] and on[math.random(#on)] or nil
        end
        return name ~= nil and names[name] and gameOf(name) and name or nil
    end

    --@ The first look that is there and on
    local function lookOf(...)
        for _, look in ipairs({ ... }) do
            if has(LOOKS, look) and features[look] ~= false then
                return look
            end
        end
        return LOOKS[1]
    end

    local function position(value)
        if value == "random" then
            local list = type(config.RandomPositions) == "table" and config.RandomPositions or {}
            value = #list > 0 and list[math.random(#list)] or nil
        end
        return POSITIONS[value] and value or nil
    end

    --@ What means the same in every game
    local function shared(entry)
        local rest = {}
        for field, value in pairs(entry) do
            if field == "delay" or not (LIMITS[field] or OWN_FIELDS[field]) then
                rest[field] = value
            end
        end
        return rest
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
        local game = gameOf(name)
        local base, needs = defaults[game], NEEDS[game]
        if type(base) ~= "table" or not needs then
            return nil
        end
        options = type(options) == "table" and options or {}
        --@ The numbers and keys that were set for one game do not fit the other
        if preset.game and preset.game ~= game then
            preset, options = shared(preset), shared(options)
        end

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
            look = lookOf(ask("look") or false, style.style or false, "scene", "card"), left = cut(ask("left"), 40), parts = {},
        }
        local objects = OBJECTS[game]
        if objects then
            local object = options.object or preset.object
            --@ Presets from before there were objects
            if object == nil and note.icon == "fish" then
                object = "reel"
            end
            object = object or base.object
            note.object = has(objects, object) and object or objects[1]
        end
        for i = 1, #PARTS do
            local part = PARTS[i]
            note.parts[part] = true
            for _, from in ipairs({ options, preset, base, style }) do
                if type(from.parts) == "table" and from.parts[part] ~= nil then
                    note.parts[part] = from.parts[part] and true or false
                    break
                end
            end
        end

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
        if game == "targets" or game == "tension" then
            note.mouse = true
        end
        if note.length then
            note.length = math.min(note.length, ONE_KEY_EACH[game] and #note.keys or MOST_PIECES[game] or MOST_LETTERS)
        end
        if game == "breach" then
            note.length = math.min(note.length, note.grid + 2)
        elseif game == "terminal" then
            note.words = sameLength(wordsOf(ask("words")), note.length) or sameLength(wordsOf(base.words), note.length) or sameLength(WORDS, note.length)
            note.length = #note.words[1]
            note.choices = math.min(note.choices, #note.words)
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
        end
        if WIDEST[game] then
            note.zone = math.min(note.zone, WIDEST[game])
        end
        if note.show then
            note.show = math.max(100, math.floor(note.show / note.speed + 0.5))
        end
        --@ The bit cools down at its own pace
        if game == "drill" then
            note.power = math.min(note.power, HOTTEST / note.speed)
            note.drain = math.max(note.drain, COLDEST)
        elseif note.drain then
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
            local room = FAR[game] and ROOM_FAR or ROOM
            if game == "drill" then
                room = room * (1 + PLATE * note.power * note.speed / note.drain)
            end
            note.time = math.floor(math.max(note.time, (self.fastest(note) - note.delay) * room))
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
            elseif FAR[note.game] then
                ms = ms + letters * note.pass / faster * (FAR[note.game] - note.zone / 200)
            elseif note.game == "tension" then
                ms = ms + note.pass / faster
            elseif note.game == "terminal" then
                --@ The first word can be the right one
                ms = ms + 0
            elseif note.game == "breach" then
                ms = ms + (letters - 1) * FIND_MS.breach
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

    --@ In the config, but switched off. A list when that goes for all that are known
    function self.off(name)
        local list, known = type(name) == "table" and name or { name }, false
        for i = 1, #list do
            known = known or names[list[i]] ~= nil
        end
        return known and not pick(name)
    end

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
            if entry.words ~= nil then
                local words, unknown = wordsOf(entry.words)
                if #unknown > 0 then
                    lines[#lines + 1] = ("%s: a word has 3 to %d letters and digits, these are left out: %s"):format(where, MOST_LETTERS, table.concat(unknown, ", "))
                elseif not sameLength(words, 0) then
                    lines[#lines + 1] = ("%s: words needs at least two of the same length"):format(where)
                end
            end
            if entry.look ~= nil and not has(LOOKS, entry.look) then
                lines[#lines + 1] = ("%s: there is no look %s"):format(where, tostring(entry.look))
            end
            local objects = OBJECTS[defaults[entry.game] and entry.game or where]
            if entry.object ~= nil and not (objects and has(objects, entry.object)) then
                lines[#lines + 1] = ("%s: there is no object %s"):format(where, tostring(entry.object))
            end
            for part in pairs(type(entry.parts) == "table" and entry.parts or {}) do
                if not has(PARTS, part) then
                    lines[#lines + 1] = ("%s: there is no part %s"):format(where, tostring(part))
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
            if entry.instead ~= nil and not defaults[entry.instead] then
                lines[#lines + 1] = ("preset %s: there is no game %s for instead"):format(name, tostring(entry.instead))
            end
            check(("preset %s"):format(name), entry)
        end
        for name in pairs(features) do
            if not NEEDS[name] and not has(LOOKS, name) then
                lines[#lines + 1] = ("Config.Features: there is no game or look %s"):format(tostring(name))
            end
        end
        if features.scene == false and features.card == false then
            lines[#lines + 1] = "Config.Features: both looks are off, the scene is used"
        end
        check("Config.Look", { look = style.style, parts = style.parts })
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
        for name in pairs(defaults) do
            games = games + (gameOf(name) and 1 or 0)
        end
        for name in pairs(presets) do
            own = own + (not defaults[name] and gameOf(name) and 1 or 0)
        end
        return games, own
    end

    return self
end

return RavenGames
