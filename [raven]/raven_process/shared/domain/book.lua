ProcessBook = {}

--@ Turns the files in config/places into places the server and the client read the same way. No natives and no framework

local Things <const> = RavenThings

--@ The place in this list travels instead of the name
ProcessBook.WAYS = { "hand", "steady", "batch", "furnace", "chain" }

local DURATION_LEAST <const>, DURATION_MOST <const> = 500, 86400000
local ROUNDS_MOST <const> = 1000
local NAME_MOST <const> = 40
local STATIONS_MOST <const> = 5
ProcessBook.FURNACES_MOST = 6

--@ What a recipe, its place and Config.Defaults can all say. The closest one counts
local SHARED <const> = { "duration", "most", "tools", "boosts", "skill", "game", "extra", "bonusFull", "act", "effects", "fuel" }

local function set(list)
    local out = {}
    for i = 1, #list do
        out[list[i]] = true
    end
    return out
end

local PLACE <const> = set({
    "name", "label", "way", "points", "stations", "recipes", "jobs", "gang", "require", "bucket", "open", "police", "people", "helpers", "furnaces",
    "radius", "blip", "marker", "object", "ped", "text", "log", "enable", "file", table.unpack(SHARED),
})
local RECIPE <const> = set({ "name", "label", "takes", "gives", "bonus", "choices", "rates", "jobs", "require", table.unpack(SHARED) })
local RATE <const> = set({ "name", "label", "takes", "gives", "bonus", "choices", table.unpack(SHARED) })
local CHOICE <const> = set({ "name", "label", "gives" })
local GIVE <const> = set({ "item", "account", "weapon", "label", "count", "chance" })
local ONE <const> = set({ "oneOf", "chance" })
local PART <const> = set({ "item", "account", "weapon", "label", "count", "weight", "nothing" })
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

--@ A thing with count = 2 or count = { 1, 3 }
local function readAmount(entry, say)
    local range = type(entry) == "table" and type(entry.count) == "table" and entry.count or nil
    local least, most = range and Things.whole(range[1], 0), range and Things.whole(range[2], 1)
    if range and (not least or not most or least > most) then
        return say("count has to look like 2 or { 1, 3 }")
    end
    local copy = entry
    if range then
        copy = { item = entry.item, account = entry.account, weapon = entry.weapon, label = entry.label, count = most }
    end
    local out = thing(copy, say)
    if out then
        out.least, out.most, out.count = least or out.count, most or out.count, nil
    end
    return out
end

--@ { { item = "mat_copper", weight = 60 }, { item = "mat_gold", weight = 30 }, { nothing = true, weight = 10 } }
---@return table|nil parts, number total of the weights
local function readParts(raw, say)
    local out, total, fine = {}, 0, true
    for i, entry in ipairs(Things.listOf(raw)) do
        local function tell(text, ...)
            fine = false
            say(("part %d: "):format(i) .. text, ...)
        end
        local weight = type(entry) == "table" and tonumber(entry.weight) or nil
        if type(entry) ~= "table" then
            tell("has to be a table")
        elseif not weight or weight <= 0 or weight == math.huge then
            tell("weight has to be a number above 0")
        else
            know(entry, PART, tell)
            local part = entry.nothing and { nothing = true } or readAmount(entry, tell)
            if part then
                part.weight, total = weight, total + weight
                out[#out + 1] = part
            end
        end
    end
    if fine and #out < 2 then
        return say("oneOf needs two parts or more")
    end
    return fine and out or nil, total
end

--@ chance = 80 out of 100. { oneOf = { ... } } gives one of several by weight
---@return table list, boolean fine false when an entry was left out
local function readGives(raw, what, say)
    local out, fine = {}, true
    for i, entry in ipairs(Things.listOf(raw)) do
        local function tell(text, ...)
            say(("%s %d "):format(what, i) .. text, ...)
        end
        local read
        if type(entry) == "table" and entry.chance ~= nil and not Things.percent(entry.chance) then
            tell("chance has to be above 0 and up to 100")
        elseif type(entry) == "table" and entry.oneOf ~= nil then
            know(entry, ONE, tell)
            local parts, total = readParts(entry.oneOf, tell)
            read = parts and { oneOf = parts, total = total }
        else
            if type(entry) == "table" then
                know(entry, GIVE, tell)
            end
            read = readAmount(entry, tell)
        end
        if read then
            read.chance = Things.percent(entry.chance) or 100
            out[#out + 1] = read
        else
            fine = false
        end
    end
    return out, fine
end

--@ Everything a round can give, each thing once and in the order of the config. This order is also the one that travels.
--@ least is what comes when it comes, chance how often that is
local function outsOf(gives, bonus)
    local out, at = {}, {}
    local function add(entry, extra)
        local own = {}
        for _, part in ipairs(entry.oneOf or { entry }) do
            if part.name then
                local key = part.kind .. ":" .. part.name
                local share = entry.oneOf and entry.chance * part.weight / entry.total or entry.chance
                local mine = own[key]
                if not mine then
                    mine = { key = key, part = part, least = part.least, most = part.most, chance = 0 }
                    own[key], own[#own + 1] = mine, mine
                end
                mine.least, mine.most, mine.chance = math.min(mine.least, part.least), math.max(mine.most, part.most), mine.chance + share
            end
        end
        for _, mine in ipairs(own) do
            local all = at[mine.key]
            --@ Shares of a hundred do not always add up to exactly that
            local sure = mine.chance > 99.9999
            if not all then
                all = { kind = mine.part.kind, name = mine.part.name, label = mine.part.label, least = mine.least, most = mine.most, chance = sure and 100 or mine.chance, bonus = extra }
                at[mine.key], out[#out + 1] = all, all
            else
                local before = all.chance == 100
                all.least = before and sure and all.least + mine.least or before and all.least or sure and mine.least or math.min(all.least, mine.least)
                all.most = all.most + mine.most
                all.chance = (before or sure) and 100 or 100 - (100 - all.chance) * (100 - mine.chance) / 100
                all.bonus = all.bonus and extra
            end
        end
    end
    for i = 1, #gives do
        add(gives[i])
    end
    for i = 1, #bonus do
        add(bonus[i], true)
    end
    return out
end

--@ "tool_hammer", { item = "tool_hammer", breaks = 2 } or a list of them
---@param wrong function|nil hears of an entry nobody can read, say without it
local function readTools(raw, names, say, what, wrong)
    local out = {}
    wrong = wrong or say
    for i, entry in ipairs(Things.listOf(raw)) do
        entry = type(entry) == "string" and { item = entry } or entry
        if type(entry) ~= "table" or type(entry.item) ~= "string" then
            wrong("%s %d has to look like { item = \"tool_hammer\" }", what, i)
        else
            know(entry, names, function(text, ...)
                say(("%s %d: "):format(what, i) .. text, ...)
            end)
            local faster = names.faster and Things.percent(entry.faster)
            if names.faster and not faster then
                wrong("%s %d: faster has to be from 1 to 100", what, i)
            elseif entry.breaks and not Things.percent(entry.breaks) then
                wrong("%s %d: breaks has to be from 1 to 100", what, i)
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

local function readSkill(raw, say, wrong)
    if not raw then
        return nil
    end
    raw = type(raw) == "string" and { name = raw } or raw
    if type(raw) ~= "table" or type(raw.name) ~= "string" then
        return wrong("skill has to look like { name = \"mining\", xp = 2 }")
    end
    local level = Things.whole(raw.level or 0, 0)
    if not level then
        return wrong("skill: level has to be a whole number from 0")
    end
    know(raw, SKILL, function(text, ...)
        say("skill: " .. text, ...)
    end)
    return { name = raw.name, level = level, xp = positive(raw.xp), faster = positive(raw.faster), extra = positive(raw.extra) }
end

--@ One of it lasts for every rounds
local function readFuel(raw, say, wrong)
    if not raw then
        return nil
    end
    raw = type(raw) == "string" and { item = raw } or raw
    local count = type(raw) == "table" and Things.whole(raw.count or 1, 1)
    local every = type(raw) == "table" and Things.whole(raw.every or 1, 1)
    if not count or not every or type(raw.item) ~= "string" then
        return wrong("fuel has to look like { item = \"mat_wood\", count = 1, every = 5 }")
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

--@ A say that remembers that something was wrong. For what somebody has to have or be: left out, it would open to everybody
local function strictly(say)
    local rules = { fine = true }
    function rules.say(...)
        rules.fine = false
        return say(...)
    end
    return rules
end

--@ One rate of a recipe, once for everything the player can choose to get. The server and the client number them the same way
---@param rate table raw itself when it has only one
---@param on table The switches as ProcessBook.features made them
---@return table[]|nil
local function readRate(raw, rate, place, config, on, say)
    local defaults = type(config.Defaults) == "table" and config.Defaults or {}
    local function own(name)
        for _, from in ipairs({ rate, raw, place.raw, defaults }) do
            if from[name] ~= nil then
                return from[name]
            end
        end
    end
    local function near(name)
        if rate[name] ~= nil then
            return rate[name]
        end
        return raw[name]
    end
    local full = own("bonusFull")
    if full ~= nil and full ~= "skip" and full ~= "stop" then
        say("bonusFull has to be \"skip\" or \"stop\"")
    end
    local gives, fine = readGives(near("gives"), "gives", say)
    local bonus, bonusFine = readGives(on.bonus and near("bonus") or nil, "bonus", say)
    local choices = Things.listOf(near("choices"))
    local rules, extra = strictly(say), on.extras and Things.percent(own("extra")) or 0
    if extra > ProcessRules.EXTRA_MOST then
        say("extra ends at %d", ProcessRules.EXTRA_MOST)
        extra = ProcessRules.EXTRA_MOST
    end
    local out = {
        jobs = readJobs(raw.jobs, say), require = raw.require or nil, takes = readTakes(near("takes"), say), bonus = bonus, bonusFull = full == "stop" and "stop" or "skip",
        duration = readDuration(own("duration") or 4000, say),
        most = Things.whole(own("most") or 50, 1, ROUNDS_MOST),
        tools = on.tools and readTools(own("tools"), TOOL, say, "tool", rules.say) or {},
        boosts = on.boosts and readTools(own("boosts"), BOOST, say, "boost") or {},
        skill = on.levels and readSkill(own("skill"), say, rules.say) or nil,
        game = on.games and Things.readGame(own("game"), say) or nil,
        extra = extra,
        act = Things.named(own("act"), config.Acts, say, "act"),
        effects = on.effects and readEffects(own("effects"), config, say) or {},
        fuel = place.way == "furnace" and on.fuel and readFuel(own("fuel"), say, rules.say) or nil,
    }
    if not rules.fine then
        return nil
    end
    if out.skill and not on.extras then
        out.skill.extra = nil
    end
    if not out.most then
        say("most has to be a whole number from 1 to %d", ROUNDS_MOST)
    end
    if #out.takes == 0 or #out.takes ~= #Things.listOf(near("takes")) then
        return say("needs takes = { { item = \"mat_iron\", count = 2 } }")
    end
    if not fine or not bonusFine or #gives == 0 and #choices == 0 then
        return say("needs gives = { { item = \"mat_parts\", count = 1 } }")
    end
    if not out.duration or not out.most then
        return nil
    end
    if #choices == 0 then
        out.gives, out.outs, out.label = gives, outsOf(gives, bonus), raw.label
        return { out }
    end
    local list = {}
    for i, entry in ipairs(choices) do
        local function tell(text, ...)
            say(("choice %d: "):format(i) .. text, ...)
        end
        if type(entry) ~= "table" then
            tell("has to be a table")
        else
            know(entry, CHOICE, tell)
            local mine, whole = readGives(entry.gives, "gives", tell)
            local key = entry.name or mine[1] and (mine[1].name or mine[1].oneOf[1].name)
            if not whole or #mine == 0 then
                tell("needs gives = { { item = \"mat_parts\", count = 1 } }")
            elseif type(key) ~= "string" or #key > NAME_MOST then
                tell("needs a name of up to %d letters", NAME_MOST)
            else
                local copy = {}
                for name, value in pairs(out) do
                    copy[name] = value
                end
                copy.choice, copy.label = key, entry.label
                copy.gives = table.move(gives, 1, #gives, #mine + 1, mine)
                copy.outs = outsOf(copy.gives, bonus)
                list[#list + 1] = copy
            end
        end
        if not on.choices then
            break
        end
    end
    return list
end

--@ A recipe with rates or choices becomes several, called stone/25/gold: the recipe, the rate and what comes out. What belongs
--@ together has the same number in product
---@return table[]
local function readRecipe(raw, place, config, on, say)
    know(raw, RECIPE, say)
    local out, rates = {}, Things.listOf(raw.rates)
    for i, rate in ipairs(#rates > 0 and rates or { raw }) do
        local tell = rate == raw and say or function(text, ...)
            say(("rate %d: "):format(i) .. text, ...)
        end
        if type(rate) ~= "table" then
            tell("has to be a table")
        else
            if rate ~= raw then
                know(rate, RATE, tell)
            end
            local list = readRate(raw, rate, place, config, on, tell) or {}
            local key
            if rate ~= raw and list[1] then
                local counts = {}
                for j, entry in ipairs(list[1].takes) do
                    counts[j] = ("%d"):format(entry.count)
                end
                key = rate.name or table.concat(counts, "-")
                if type(key) ~= "string" or key == "" or #key > NAME_MOST then
                    tell("needs a name of up to %d letters", NAME_MOST)
                    list = {}
                end
            end
            for _, entry in ipairs(list) do
                entry.rate, entry.rateLabel = key, rate ~= raw and rate.label or nil
                entry.name = raw.name .. (key and "/" .. key or "") .. (entry.choice and "/" .. entry.choice or "")
                out[#out + 1] = entry
            end
        end
        if not on.rates then
            break
        end
    end
    return out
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
    local rules = strictly(say)
    local out = {
        name = raw.name, file = raw.file, label = raw.label or raw.name, way = way, raw = raw, radius = radius,
        jobs = readJobs(raw.jobs, say), require = raw.require or nil, bucket = raw.bucket and (Things.whole(raw.bucket, 0) or rules.say("bucket has to be a whole number from 0")) or nil,
        gang = readGang(raw.gang, rules.say), open = on.hours and Things.readOpen(raw.open, rules.say) or nil,
        police = on.police and readPolice(raw.police, config, rules.say) or nil,
        people = raw.people and (Things.whole(raw.people, 1) or rules.say("people has to be a whole number from 1")) or nil,
        blip = on.blips and raw.blip or nil, marker = raw.marker, object = raw.object, ped = raw.ped, text = raw.text, log = raw.log ~= false,
    }
    if not rules.fine then
        return nil
    end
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
    out.recipes, out.products = {}, {}
    local names = {}
    for i, entry in ipairs(Things.listOf(raw.recipes)) do
        local function tell(text, ...)
            say(("recipe %s: "):format(type(entry) == "table" and entry.name or i) .. text, ...)
        end
        if type(entry) ~= "table" or type(entry.name) ~= "string" or #entry.name > NAME_MOST then
            tell("needs a name of up to %d letters", NAME_MOST)
        elseif names[entry.name] then
            tell("there are two with this name")
        else
            local first, products = nil, {}
            for _, recipe in ipairs(readRecipe(entry, out, config, on, tell)) do
                if names[recipe.name] then
                    tell("there are two called %s, give one of them a name", recipe.name)
                else
                    local key = recipe.choice or ""
                    if not products[key] then
                        products[key] = #out.products + 1
                        out.products[products[key]] = {}
                    end
                    first, names[recipe.name] = first or recipe, recipe
                    recipe.product, recipe.index = products[key], #out.recipes + 1
                    out.recipes[recipe.index] = recipe
                    table.insert(out.products[recipe.product], recipe)
                end
            end
            --@ The short name is the first rate and the first choice
            names[entry.name] = names[entry.name] or first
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
        "rates", "choices", "bonus", "arrows", "stop", "effects", "blips", "hud", "offer", "chances", "output",
    }) do
        out[name] = raw[name] ~= false
    end
    return out
end

--@ How the console names a place, with the file it is in
function ProcessBook.title(place)
    return (place.file and place.file .. ": " or "") .. "place " .. place.name
end

--@ What somebody with this job can choose from. Without the arrow keys it is the first thing they may make
---@return table[]
function ProcessBook.choices(on, place, job, grade)
    local out = {}
    for _, recipe in ipairs(place.recipes) do
        if Things.jobOk(recipe.jobs, job, grade) and (on.arrows or not out[1] or out[1].product == recipe.product) then
            out[#out + 1] = recipe
        end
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
            note(ProcessBook.title(raw), "there are two with this name")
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
            note(ProcessBook.title(raw), text, ...)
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
