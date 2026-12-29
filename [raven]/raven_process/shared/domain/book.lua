ProcessBook = {}

--@ Turns the files in config/places into places the server and the client read the same way. No natives and no framework

local Things <const> = RavenThings

--@ The place in this list travels instead of the name
ProcessBook.WAYS = { "hand", "steady", "batch", "furnace", "chain" }

local DURATION_LEAST <const>, DURATION_MOST <const> = 500, 86400000
local ROUNDS_MOST <const> = 1000
local STATIONS_MOST <const> = 5
ProcessBook.FURNACES_MOST = 6

--@ What a recipe, its place and Config.Defaults can all say. The closest one counts
local SHARED <const> = { "duration", "most", "tools", "boosts", "skill", "game", "extra", "act", "effects", "fuel" }

local function set(list)
    local out = {}
    for i = 1, #list do
        out[list[i]] = true
    end
    return out
end

local PLACE <const> = set({
    "name", "label", "way", "points", "stations", "recipes", "jobs", "gang", "require", "bucket", "open", "police", "people", "helpers", "furnaces",
    "radius", "blip", "marker", "object", "ped", "text", "log", "enable", table.unpack(SHARED),
})
local RECIPE <const> = set({ "name", "label", "takes", "gives", "jobs", "require", table.unpack(SHARED) })
local STATION <const> = set({ "label", "icon", "points", "radius", "duration", "game", "act", "effects", "object", "ped", "marker", "text" })
local SKILL <const> = set({ "name", "level", "xp", "faster", "extra" })
local TOOL <const> = set({ "item", "breaks", "label" })
local BOOST <const> = set({ "item", "breaks", "label", "faster" })
local FUEL <const> = set({ "item", "count", "every", "label" })

ProcessBook.ICONS = { "water", "flame", "mould", "cut", "press", "mix", "dry", "pack" }
local ICONS <const> = set(ProcessBook.ICONS)

local function isPoint(value)
    local kind = type(value)
    return (kind == "table" or kind == "vector3" or kind == "vector4" or kind == "userdata") and tonumber(value.x) and tonumber(value.y) and tonumber(value.z) and true or false
end

local function know(raw, names, say)
    for key in pairs(raw) do
        if not names[key] then
            say("there is no option %s", tostring(key))
        end
    end
end

--@ vector3, vector4 or { coords = vector3(...), radius = 2.0, heading = 90.0 }, one of them or a list
local function readPoints(raw, radius, say)
    local out = {}
    local list = isPoint(raw) and { raw } or type(raw) == "table" and raw.coords and { raw } or type(raw) == "table" and raw or {}
    for i = 1, #list do
        local entry = list[i]
        local coords = isPoint(entry) and entry or type(entry) == "table" and entry.coords
        if not isPoint(coords) then
            say("point %d needs coords = vector3(x, y, z)", i)
        else
            local own = type(entry) == "table" and entry.coords and entry or {}
            local reach = tonumber(own.radius) or radius
            local heading = tonumber(own.heading) or type(coords) ~= "vector3" and tonumber(type(coords) == "vector4" and coords.w or type(coords) == "table" and rawget(coords, "w") or nil) or nil
            out[#out + 1] = { index = #out + 1, coords = vector3(coords.x + 0.0, coords.y + 0.0, coords.z + 0.0), radius = reach > 0 and reach or radius, heading = heading }
        end
    end
    return out
end

--@ An item or an account. Weapons are made in raven_crafting
local function thing(raw, say)
    if type(raw) == "table" and raw.weapon then
        return say("%s is a weapon, only items and accounts can be processed", tostring(raw.weapon))
    end
    return Things.thing(raw, say)
end

local function readTakes(raw, say)
    local out = {}
    for i, entry in ipairs(Things.listOf(raw)) do
        out[#out + 1] = thing(entry, function(text, ...)
            say(("takes %d "):format(i) .. text, ...)
        end)
    end
    return out
end

--@ count = 2 or count = { 1, 3 }, chance = 80 out of 100
local function readGives(raw, say)
    local out = {}
    for i, entry in ipairs(Things.listOf(raw)) do
        local function tell(text, ...)
            say(("gives %d "):format(i) .. text, ...)
        end
        local range = type(entry) == "table" and type(entry.count) == "table" and entry.count or nil
        local least, most = range and Things.whole(range[1], 0), range and Things.whole(range[2], 1)
        if range and (not least or not most or least > most) then
            tell("count has to look like 2 or { 1, 3 }")
        elseif type(entry) == "table" and entry.chance ~= nil and not Things.percent(entry.chance) then
            tell("chance has to be from 1 to 100")
        else
            local copy = entry
            if range then
                copy = { item = entry.item, account = entry.account, weapon = entry.weapon, label = entry.label, count = most }
            end
            local read = thing(copy, tell)
            if read then
                read.least, read.most, read.count = least or read.count, most or read.count, nil
                read.chance = Things.percent(entry.chance) or 100
                out[#out + 1] = read
            end
        end
    end
    return out
end

--@ "tool_hammer", { item = "tool_hammer", breaks = 2 } or a list of them
local function readTools(raw, names, say, what)
    local out = {}
    for i, entry in ipairs(Things.listOf(raw)) do
        entry = type(entry) == "string" and { item = entry } or entry
        if type(entry) ~= "table" or type(entry.item) ~= "string" then
            say("%s %d has to look like { item = \"tool_hammer\" }", what, i)
        else
            know(entry, names, function(text, ...)
                say(("%s %d: "):format(what, i) .. text, ...)
            end)
            local faster = names.faster and Things.percent(entry.faster)
            if names.faster and not faster then
                say("%s %d: faster has to be from 1 to 100", what, i)
            elseif entry.breaks and not Things.percent(entry.breaks) then
                say("%s %d: breaks has to be from 1 to 100", what, i)
            else
                out[#out + 1] = { name = entry.item, label = entry.label, breaks = Things.percent(entry.breaks), faster = faster }
            end
        end
    end
    return out
end

local function positive(value)
    value = tonumber(value)
    return value and value > 0 and value or nil
end

local function readSkill(raw, say)
    if not raw then
        return nil
    end
    raw = type(raw) == "string" and { name = raw } or raw
    if type(raw) ~= "table" or type(raw.name) ~= "string" then
        return say("skill has to look like { name = \"mining\", xp = 2 }")
    end
    know(raw, SKILL, function(text, ...)
        say("skill: " .. text, ...)
    end)
    return { name = raw.name, level = Things.whole(raw.level or 0, 0) or 0, xp = positive(raw.xp), faster = positive(raw.faster), extra = positive(raw.extra) }
end

--@ One of it lasts for every rounds
local function readFuel(raw, say)
    if not raw then
        return nil
    end
    raw = type(raw) == "string" and { item = raw } or raw
    local count = type(raw) == "table" and Things.whole(raw.count or 1, 1)
    local every = type(raw) == "table" and Things.whole(raw.every or 1, 1)
    if not count or not every or type(raw.item) ~= "string" then
        return say("fuel has to look like { item = \"mat_wood\", count = 1, every = 5 }")
    end
    know(raw, FUEL, function(text, ...)
        say("fuel: " .. text, ...)
    end)
    return { kind = "item", name = raw.item, label = raw.label, count = count, every = every }
end

local function readDuration(value, say)
    local out = Things.whole(value, DURATION_LEAST, DURATION_MOST)
    return out or say("duration has to be a whole number of ms from %d to %d", DURATION_LEAST, DURATION_MOST)
end

--@ effects = { start, work, round, lucky, stop }, names of config.effects.lua or tables written on the spot
local MOMENTS <const> = { "start", "work", "round", "lucky", "stop" }

local function readEffects(raw, config, say)
    local out = {}
    if raw == nil or raw == false then
        return out
    end
    if type(raw) ~= "table" then
        say("effects has to look like { work = \"grinding\" }")
        return out
    end
    know(raw, set(MOMENTS), function(text, ...)
        say("effects: " .. text, ...)
    end)
    for _, moment in ipairs(MOMENTS) do
        out[moment] = Things.named(raw[moment], config.Effects, say, "effect", true)
    end
    return out
end

--@ jobs = "miner", { "miner", "police" } or { miner = 0, police = { 1, 3 } }. A rule nobody can read closes it for everybody
local function readJobs(raw, say)
    if raw == nil or raw == false then
        return nil
    end
    if type(raw) ~= "string" and type(raw) ~= "table" then
        say("jobs has to look like { miner = 0 }")
        return {}
    end
    local out = {}
    for key, value in pairs(type(raw) == "string" and { raw } or raw) do
        if type(key) == "number" then
            out[tostring(value)] = true
        else
            out[key] = value
        end
    end
    return out
end

---@param on table The switches as ProcessBook.features made them
local function readRecipe(raw, place, config, on, say)
    local defaults = type(config.Defaults) == "table" and config.Defaults or {}
    local function own(name)
        for _, from in ipairs({ raw, place.raw, defaults }) do
            if from[name] ~= nil then
                return from[name]
            end
        end
    end
    know(raw, RECIPE, say)
    local out = {
        name = raw.name, label = raw.label, jobs = readJobs(raw.jobs, say), require = raw.require or nil,
        takes = readTakes(raw.takes, say), gives = readGives(raw.gives, say),
        duration = readDuration(own("duration") or 4000, say),
        most = Things.whole(own("most") or 50, 1, ROUNDS_MOST),
        tools = on.tools and readTools(own("tools"), TOOL, say, "tool") or {},
        boosts = on.boosts and readTools(own("boosts"), BOOST, say, "boost") or {},
        skill = on.levels and readSkill(own("skill"), say) or nil,
        game = on.games and Things.readGame(own("game"), say) or nil,
        extra = on.extras and Things.percent(own("extra")) or 0,
        act = Things.named(own("act"), config.Acts, say, "act"),
        effects = on.effects and readEffects(own("effects"), config, say) or {},
        fuel = place.way == "furnace" and on.fuel and readFuel(own("fuel"), say) or nil,
    }
    if not out.most then
        say("most has to be a whole number from 1 to %d", ROUNDS_MOST)
    end
    if #out.takes == 0 or #out.takes ~= #Things.listOf(raw.takes) then
        return say("needs takes = { { item = \"mat_iron\", count = 2 } }")
    end
    if #out.gives == 0 or #out.gives ~= #Things.listOf(raw.gives) then
        return say("needs gives = { { item = \"mat_parts\", count = 1 } }")
    end
    return out.duration and out.most and out or nil
end

local function readStations(raw, place, config, on, say)
    local out = {}
    for i, entry in ipairs(Things.listOf(raw)) do
        local function tell(text, ...)
            say(("station %d: "):format(i) .. text, ...)
        end
        if type(entry) ~= "table" then
            return tell("has to be a table")
        end
        know(entry, STATION, tell)
        local points = readPoints(entry.points, tonumber(entry.radius) or place.radius, tell)
        if #points == 0 then
            return tell("needs points")
        end
        if entry.icon and not ICONS[entry.icon] then
            tell("there is no icon %s", tostring(entry.icon))
        end
        out[i] = {
            index = i, label = entry.label or ("%d"):format(i), icon = ICONS[entry.icon] and entry.icon or "press", points = points,
            duration = entry.duration and readDuration(entry.duration, tell) or nil,
            game = on.games and Things.readGame(entry.game, tell) or nil,
            act = Things.named(entry.act, config.Acts, tell, "act"),
            effects = on.effects and entry.effects and readEffects(entry.effects, config, tell) or nil,
            object = entry.object, ped = entry.ped, marker = entry.marker, text = entry.text,
        }
    end
    if #out < 2 or #out > STATIONS_MOST then
        return say("a chain needs 2 to %d stations", STATIONS_MOST)
    end
    return out
end

--@ helpers = 10 or { faster = 10, most = 30 }
local function readHelpers(raw, say)
    if not raw then
        return nil
    end
    raw = type(raw) == "table" and raw or { faster = raw }
    local faster, most = Things.percent(raw.faster), Things.percent(raw.most or 30)
    if not faster or not most then
        return say("helpers has to look like { faster = 10, most = 30 }")
    end
    return { faster = faster, most = most }
end

--@ police = 2 or { count = 2, jobs = { "police" }, duty = true }
local function readPolice(raw, config, say)
    if not raw then
        return nil
    end
    raw = type(raw) == "table" and raw or { count = raw }
    local usual = type(config.Police) == "table" and config.Police or {}
    local count = Things.whole(raw.count, 1)
    if not count then
        return say("police has to be a whole number from 1")
    end
    local duty = raw.duty
    if duty == nil then
        duty = usual.duty ~= false
    end
    return { count = count, jobs = Things.listOf(raw.jobs or usual.jobs or "police"), duty = duty }
end

--@ gang = true is every gang, "family" one kind of it, { kind = "family", names = { "Vagos" } } only these
local function readGang(raw, say)
    if not raw then
        return nil
    end
    raw = raw == true and {} or type(raw) == "string" and { kind = raw } or raw
    if type(raw) ~= "table" then
        return say("gang has to be true, a kind or { names = { \"Vagos\" } }")
    end
    local names
    if raw.names then
        names = {}
        for _, name in ipairs(Things.listOf(raw.names)) do
            names[tostring(name):lower()] = true
        end
    end
    return { kind = raw.kind, names = names }
end

local function readPlace(raw, config, on, say)
    know(raw, PLACE, say)
    local way
    for i = 1, #ProcessBook.WAYS do
        way = way or ProcessBook.WAYS[i] == raw.way and raw.way or nil
    end
    if not way then
        return say("way has to be hand, steady, batch, furnace or chain")
    end
    --@ A rule that can not be asked must not open the place for everybody
    if raw.enable == false or not on[way] or raw.gang and not on.gangs then
        return nil
    end
    local radius = tonumber(raw.radius) or tonumber(config.Radius) or 2.0
    local out = {
        name = raw.name, label = raw.label or raw.name, way = way, raw = raw, radius = radius,
        jobs = readJobs(raw.jobs, say), require = raw.require or nil, bucket = Things.whole(raw.bucket, 0),
        gang = readGang(raw.gang, say), open = on.hours and Things.readOpen(raw.open, say) or nil,
        police = on.police and readPolice(raw.police, config, say) or nil,
        people = raw.people and (Things.whole(raw.people, 1) or say("people has to be a whole number from 1")) or nil,
        blip = on.blips and raw.blip or nil, marker = raw.marker, object = raw.object, ped = raw.ped, text = raw.text, log = raw.log ~= false,
    }
    if on.helpers and way ~= "furnace" then
        local helpers = raw.helpers
        if helpers == nil then
            helpers = config.Helpers
        end
        out.helpers = readHelpers(helpers, say)
    end
    if way == "furnace" then
        out.furnaces = Things.whole(raw.furnaces or 1, 1, ProcessBook.FURNACES_MOST)
        if not out.furnaces then
            say("furnaces has to be a whole number from 1 to %d", ProcessBook.FURNACES_MOST)
            out.furnaces = 1
        end
    end
    if way == "chain" then
        out.stations = readStations(raw.stations, out, config, on, say)
        if not out.stations then
            return nil
        end
        out.points = out.stations[1].points
    else
        out.points = readPoints(raw.points, radius, say)
    end
    if #out.points == 0 then
        return say("needs points = { vector3(x, y, z) }")
    end
    out.recipes = {}
    local names = {}
    for i, entry in ipairs(Things.listOf(raw.recipes)) do
        local function tell(text, ...)
            say(("recipe %s: "):format(type(entry) == "table" and entry.name or i) .. text, ...)
        end
        if type(entry) ~= "table" or type(entry.name) ~= "string" or #entry.name > 40 then
            tell("needs a name of up to 40 letters")
        elseif names[entry.name] then
            tell("there are two with this name")
        else
            local recipe = readRecipe(entry, out, config, on, tell)
            if recipe then
                names[entry.name] = recipe
                recipe.index = #out.recipes + 1
                out.recipes[recipe.index] = recipe
            end
        end
    end
    if #out.recipes == 0 then
        return say("has no recipe that works")
    end
    out.raw, out.byName = nil, names
    return out
end

--@ Only false turns something off
function ProcessBook.features(raw)
    raw = type(raw) == "table" and raw or {}
    local out = {}
    for _, name in ipairs({
        "hand", "steady", "batch", "furnace", "chain", "helpers", "tools", "boosts", "fuel", "extras", "games", "levels", "gangs", "police", "hours",
        "arrows", "stop", "effects", "blips", "hud", "output",
    }) do
        out[name] = raw[name] ~= false
    end
    return out
end

---@param config table Config with Places, Features, Defaults, Effects and Acts
---@return table book { places, on, problems, place(name) }
function ProcessBook.new(config)
    local book = { places = {}, problems = {}, on = ProcessBook.features(config.Features) }
    local byName, list = {}, {}
    local function note(what, text, ...)
        book.problems[#book.problems + 1] = what .. ": " .. (select("#", ...) > 0 and text:format(...) or text)
    end
    for i, raw in ipairs(config.Places or {}) do
        if type(raw) ~= "table" or type(raw.name) ~= "string" or raw.name == "" or #raw.name > 40 then
            note(("place %d"):format(i), "needs a name of up to 40 letters")
        elseif byName[raw.name] then
            note("place " .. raw.name, "there are two with this name")
        else
            byName[raw.name] = true
            list[#list + 1] = raw
        end
    end
    table.sort(list, function(a, b)
        return Things.before(a.name, b.name)
    end)
    byName = {}
    for _, raw in ipairs(list) do
        local place = readPlace(raw, config, book.on, function(text, ...)
            note("place " .. raw.name, text, ...)
        end)
        if place then
            place.index = #book.places + 1
            book.places[place.index], byName[place.name] = place, place
        end
    end
    for name, effect in pairs(type(config.Effects) == "table" and config.Effects or {}) do
        Things.checkEffect(name, effect, function(text, ...)
            note("config.effects.lua", text, ...)
        end)
    end

    ---@return table|nil place
    function book.place(name)
        return byName[name]
    end

    return book
end

return ProcessBook
