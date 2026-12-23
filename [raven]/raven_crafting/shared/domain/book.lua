CraftBook = {}

--@ Reads the tables of config/tables. The server and the client read the same files and get the same numbers for
--@ tables, recipes, methods, vaults and counters, so only numbers travel between them

local METHOD <const> = {
    "gives", "chance", "hideChance", "duration", "cost", "uses", "needs", "boost", "protect", "onFail", "guarantee", "limit",
    "most", "game", "act", "vaults", "hint", "require", "jobs",
}
--@ What a table can set for all of its recipes
local TABLE <const> = { "duration", "most", "game", "act", "vaults" }
local MOMENTS <const> = { "start", "success", "guaranteed", "failed", "protected", "stop" }
--@ What shows when a recipe has nothing for this moment
local FALLBACK <const> = { guaranteed = "success", protected = "failed" }
local COUNT_MOST <const> = 1000000000
local DURATION_LEAST <const> = 300

local function isList(value)
    return type(value) == "table" and (value[1] ~= nil or next(value) == nil)
end

--@ Plain byte order. The < operator follows the language of the machine, which can differ between server and player
local function before(a, b)
    for i = 1, math.min(#a, #b) do
        local x, y = a:byte(i), b:byte(i)
        if x ~= y then
            return x < y
        end
    end
    return #a < #b
end

--@ One entry or a list of them
local function listOf(value)
    if value == nil or value == false then
        return {}
    end
    return isList(value) and value or { value }
end

local function whole(value, least, most)
    value = math.tointeger(tonumber(value))
    return value and value >= least and value <= (most or COUNT_MOST) and value or nil
end

--@ The first of the values that is written down. false is written down: it turns off what the table or recipe set
local function first(field, ...)
    local places = table.pack(...)
    for i = 1, places.n do
        if places[i][field] ~= nil then
            return places[i][field]
        end
    end
    return nil
end

--@ { item = "bread", count = 2 }, { weapon = "WEAPON_PISTOL", ammo = 24 } or { account = "money", count = 500 }
local function thing(raw, say)
    if type(raw) ~= "table" then
        return say("has to look like { item = \"bread\", count = 1 }")
    end
    local kind = raw.item and "item" or raw.weapon and "weapon" or raw.account and "account"
    local name = kind and raw[kind]
    if type(name) ~= "string" or name == "" then
        return say("names no item, weapon or account")
    end
    local out = { kind = kind, name = name, label = raw.label }
    if kind == "weapon" then
        out.name, out.count, out.ammo = name:upper(), 1, whole(raw.ammo or 0, 0)
        if not out.ammo then
            return say("%s: ammo has to be 0 or more", out.name)
        end
        return out
    end
    out.count = whole(raw.count == nil and 1 or raw.count, 1)
    if not out.count then
        return say("%s: count has to be a whole number from 1", name)
    end
    return out
end

local function things(raw, say, what)
    local out = {}
    for i, entry in ipairs(listOf(raw)) do
        out[#out + 1] = thing(entry, function(text, ...)
            say(("%s %d "):format(what, i) .. text, ...)
        end)
    end
    return out
end

local function percent(value)
    value = tonumber(value)
    return value and value > 0 and value <= 100 and value or nil
end

--@ What becomes of a needed item: nil keeps it, "break" takes it, anything else is what it turns into
local function becomes(raw, say, what)
    if raw == nil or raw == false then
        return nil
    end
    return raw == "break" and {} or things(raw, say, what)
end

local function readGives(raw, say)
    local out = things(raw, say, "gives")
    local list = listOf(raw)
    if #list == 0 then
        say("gives nothing")
    end
    for i = 1, #out == #list and #list or 0 do
        if list[i].chance ~= nil then
            out[i].chance = percent(list[i].chance)
            if i == 1 then
                say("gives 1 is what the recipe makes, its chance is the chance of the recipe")
            elseif not out[i].chance then
                say("gives %d: chance has to be above 0 and up to 100", i)
            end
        end
    end
    return out
end

--@ Money of the cost and of uses in the same account is one sum
local function readUses(raw, cost, say)
    local out = things(raw, say, "uses")
    if cost then
        if type(cost) == "number" then
            cost = { account = "money", count = cost }
        end
        local price = thing(cost, function(text, ...)
            say("cost " .. text, ...)
        end)
        if price and price.kind ~= "account" then
            say("cost has to be money, put %s in uses", price.name)
        elseif price then
            for i = 1, #out do
                if out[i].kind == "account" and out[i].name == price.name then
                    out[i].count = out[i].count + price.count
                    return out
                end
            end
            table.insert(out, 1, price)
        end
    end
    return out
end

local function readNeeds(raw, say)
    local out, list = things(raw, say, "needs"), listOf(raw)
    if #out ~= #list then
        return out
    end
    for i = 1, #out do
        out[i].onSuccess = becomes(list[i].onSuccess, say, ("needs %d onSuccess"):format(i))
        out[i].onFail = becomes(list[i].onFail, say, ("needs %d onFail"):format(i))
        if out[i].kind == "account" and (out[i].onSuccess or out[i].onFail) then
            say("needs %d: money that is taken belongs in cost", i)
        end
    end
    return out
end

local function readHelp(raw, say, what, each)
    local out, list = things(raw, say, what), listOf(raw)
    if #out ~= #list then
        return out
    end
    for i = 1, #out do
        if out[i].kind == "weapon" then
            say("%s %d: a weapon can not be used for this", what, i)
        end
        each(out[i], list[i], i)
    end
    return out
end

--@ The size of the column in the database
local NAME_MOST <const> = 100

local function counted(name, say)
    return #name <= NAME_MOST or say("%s is too long to be saved, %d characters is the most", name, NAME_MOST)
end

local function readGuarantee(raw, say)
    if not raw then
        return nil
    end
    local after = type(raw) == "table" and whole(raw.after, 1)
    if not after or type(raw.name) ~= "string" or raw.name == "" then
        return say("guarantee has to look like { name = \"rifles\", after = 10 }")
    end
    counted(raw.name, say)
    return { name = raw.name, after = after, reset = raw.reset == true }
end

local function readLimit(raw, say, own)
    if not raw then
        return nil
    end
    local count = type(raw) == "table" and whole(raw.count == nil and 1 or raw.count, 1)
    local seconds = count and math.floor((tonumber(raw.days) or 0) * 86400 + (tonumber(raw.hours) or 0) * 3600
        + (tonumber(raw.minutes) or 0) * 60 + (tonumber(raw.seconds) or 0))
    if not count or seconds < 1 then
        return say("limit has to look like { count = 5, hours = 24 }")
    end
    local name = "limit:" .. (raw.name or own)
    counted(name, say)
    return { name = name, count = count, seconds = seconds, tries = raw.tries == true }
end

local function readGame(raw, say)
    if not raw then
        return nil
    end
    if type(raw) == "string" then
        raw = { name = raw }
    end
    if type(raw) ~= "table" or type(raw.name) ~= "string" then
        return say("game has to be the name of a game or { name = \"ring\", difficulty = \"hard\" }")
    end
    if raw.lost ~= nil and raw.lost ~= "fail" and raw.lost ~= "stop" then
        say("game: lost has to be \"fail\" or \"stop\"")
    end
    local options = {}
    for key, value in pairs(raw) do
        if key ~= "name" and key ~= "lost" then
            options[key] = value
        end
    end
    return { name = raw.name, options = options, lost = raw.lost or "fail" }
end

--@ A name is an entry of the config, a table is written down on the spot
local function named(raw, set, say, what)
    if not raw then
        return nil
    end
    if type(raw) == "string" then
        if type(set) ~= "table" or type(set[raw]) ~= "table" then
            return say("%s: there is no %s in config.effects.lua", what, raw)
        end
        return set[raw]
    end
    return type(raw) == "table" and raw or say("%s has to be a name or a table", what)
end

---@param config table { Tables, Acts, Effects, Duration, Most, Vaults }
---@return table { tables, vaults, counters, problems, count, table(name), recipe(table, name), method(recipe, name) }
function CraftBook.new(config)
    local self = { tables = {}, vaults = {}, counters = {}, problems = {} }
    local byName = {}
    local counterOf, vaultOf = {}, {}

    local function reporter(where)
        return function(text, ...)
            self.problems[#self.problems + 1] = where .. ": " .. (select("#", ...) > 0 and text:format(...) or text)
            return nil
        end
    end

    local function counter(name)
        if not counterOf[name] then
            counterOf[name] = #self.counters + 1
            self.counters[counterOf[name]] = name
        end
        return counterOf[name]
    end

    --@ The same entry in two recipes is one vault
    local function vault(raw, say)
        if type(raw) ~= "table" or type(raw.source) ~= "string" then
            return say("vaults has to look like { source = \"raven_vault\", vault = \"personal\" }")
        end
        local keys = {}
        for key, value in pairs(raw) do
            if type(value) ~= "table" and type(value) ~= "function" then
                keys[#keys + 1] = tostring(key) .. "=" .. tostring(value)
            elseif key == "jobs" and type(value) == "table" then
                for job, grade in pairs(value) do
                    keys[#keys + 1] = "job " .. tostring(job) .. "=" .. (type(grade) == "table" and table.concat(grade, "/") or tostring(grade))
                end
            end
        end
        table.sort(keys)
        local id = table.concat(keys, "|")
        if not vaultOf[id] then
            vaultOf[id] = #self.vaults + 1
            self.vaults[vaultOf[id]] = { index = vaultOf[id], source = raw.source, label = raw.label, jobs = raw.jobs, spec = raw }
        end
        return vaultOf[id]
    end

    --@ Every item has one role in a method, otherwise one of them would be counted twice
    local function roles(method, say)
        local seen = {}
        for _, role in ipairs({ "uses", "needs", "boost", "protect" }) do
            for i = 1, #method[role] do
                local entry = method[role][i]
                local id = entry.kind .. ":" .. entry.name
                if seen[id] then
                    say("%s is in %s and in %s, it can only be in one of them once", entry.name, seen[id], role)
                end
                seen[id] = seen[id] or role
            end
        end
    end

    local function effects(moments, places, say)
        local out = {}
        for i = 1, #moments do
            local moment = moments[i]
            for p = 1, #places do
                local set = places[p].effects
                if set == false then
                    out[moment] = false
                    break
                end
                if type(set) == "table" and set[moment] ~= nil then
                    out[moment] = named(set[moment], config.Effects, say, "effects " .. moment) or false
                    break
                end
            end
        end
        for moment, other in pairs(FALLBACK) do
            if out[moment] == nil then
                out[moment] = out[other]
            end
        end
        return out
    end

    local function readMethod(raw, recipe, def, index, own, where)
        local say = reporter(where)
        local places = { raw, recipe }
        local function pick(field)
            return first(field, table.unpack(places))
        end
        local got = {}
        for i = 1, #METHOD do
            got[METHOD[i]] = pick(METHOD[i])
        end
        for i = 1, #TABLE do
            local field = TABLE[i]
            if got[field] == nil then
                got[field] = def[field]
            end
        end

        local method = {
            index = index,
            name = tostring(raw.name or index),
            label = raw.label,
            hint = got.hint or nil,
            hideChance = got.hideChance == true,
            jobs = got.jobs or nil,
            require = got.require or nil,
            gives = readGives(got.gives, say),
            uses = readUses(got.uses, got.cost, say),
            needs = readNeeds(got.needs, say),
            onFail = things(got.onFail, say, "onFail"),
            guarantee = readGuarantee(got.guarantee, say),
            limit = readLimit(got.limit, say, own),
            game = readGame(got.game, say),
            act = named(got.act, config.Acts, say, "act"),
            effects = effects(MOMENTS, { raw, recipe, def }, say),
            vaults = {},
        }

        method.chance = percent(got.chance or 100)
        if not method.chance then
            say("chance has to be above 0 and up to 100")
        end
        local duration = tonumber(got.duration or config.Duration or DURATION_LEAST)
        method.duration = duration and math.max(DURATION_LEAST, math.floor(duration)) or say("duration has to be a number of ms")
        method.most = whole(got.most or config.Most or 100, 1) or say("most has to be a whole number from 1")

        method.boost = readHelp(got.boost, say, "boost", function(out, entry, i)
            out.chance = percent(entry.chance) or say("boost %d: chance has to be above 0 and up to 100", i)
            out.most = entry.most and whole(entry.most, 1)
            if entry.most and not out.most then
                say("boost %d: most has to be a whole number from 1", i)
            end
        end)
        method.protect = readHelp(got.protect, say, "protect", function(out, entry)
            out.savesUses = entry.savesUses == true
        end)

        if #method.uses == 0 and #method.needs == 0 then
            say("takes nothing, it needs at least one entry in uses, needs or cost")
        end
        roles(method, say)

        for _, entry in ipairs(listOf(got.vaults)) do
            method.vaults[#method.vaults + 1] = vault(entry, say)
        end
        if method.guarantee then
            method.guarantee.counter = counter(method.guarantee.name)
        end
        if method.limit then
            method.limit.counter = counter(method.limit.name)
        end
        return method
    end

    local function readRecipe(raw, def, index, where)
        local gives = listOf(raw.gives)[1] or type(raw.methods) == "table" and type(raw.methods[1]) == "table" and listOf(raw.methods[1].gives)[1]
        local makes = type(gives) == "table" and (gives.item or gives.weapon or gives.account) or nil
        local name = raw.name or makes
        if type(name) ~= "string" or name == "" then
            return reporter(("%s > recipe %d"):format(where, index))("has no name")
        end
        where = where .. " > " .. name
        local recipe = {
            name = name,
            makes = makes,
            label = raw.label,
            description = raw.description,
            image = raw.image,
            jobs = raw.jobs or nil,
            require = raw.require or nil,
            methods = {},
        }
        local known = #self.problems
        local methods = isList(raw.methods) and raw.methods[1] and raw.methods or { {} }
        local seen = {}
        for i = 1, #methods do
            if type(methods[i]) ~= "table" then
                reporter(where)("method %d has to be a table", i)
            else
                local own = def.name .. ":" .. name .. (methods[i].limit and ":" .. tostring(methods[i].name or i) or "")
                local label = #methods > 1 and ("%s > method %s"):format(where, tostring(methods[i].name or i)) or where
                local method = readMethod(methods[i], raw, def, i, own, label)
                if seen[method.name] then
                    reporter(where)("two methods have the name %s", method.name)
                end
                seen[method.name] = true
                recipe.methods[i] = method
            end
        end
        --@ A recipe with a mistake in it is left out instead of doing something nobody asked for
        return #self.problems == known and recipe or nil
    end

    local function readCategories(def, out, where)
        local seen = {}
        for i, raw in ipairs(listOf(def.categories)) do
            local say = reporter(("%s > category %s"):format(where, tostring(type(raw) == "table" and raw.name or i)))
            if type(raw) ~= "table" or type(raw.name) ~= "string" then
                say("needs a name")
            elseif seen[raw.name] then
                say("the name is taken")
            else
                seen[raw.name] = true
                local category = { name = raw.name, label = raw.label or raw.name, icon = raw.icon, recipes = {} }
                for _, wanted in ipairs(listOf(raw.recipes)) do
                    local found = false
                    for _, recipe in ipairs(out.recipes) do
                        if recipe.name == wanted or recipe.makes == wanted then
                            category.recipes[#category.recipes + 1] = recipe.index
                            found = true
                        end
                    end
                    if not found then
                        say("there is no recipe %s", tostring(wanted))
                    end
                end
                out.categories[#out.categories + 1] = category
            end
        end
    end

    local function readPoints(def, say)
        local out = {}
        for i, raw in ipairs(listOf(def.points)) do
            local coords = type(raw) == "table" and raw.coords
            if not coords or not coords.x then
                say("point %d has no coords", i)
            elseif raw.radius ~= nil and not (tonumber(raw.radius) and raw.radius > 0) then
                say("point %d: radius has to be above 0", i)
            else
                out[#out + 1] = { index = #out + 1, coords = coords, radius = raw.radius or 1.5, heading = raw.heading }
            end
        end
        return out
    end

    --@ What a vault can give at this table, and what is counted there
    local function collect(out)
        local seen, counted, used = {}, {}, {}
        out.things, out.counters, out.vaults = {}, {}, {}
        for _, recipe in ipairs(out.recipes) do
            for _, method in ipairs(recipe.methods) do
                for _, entry in ipairs(method.uses) do
                    local id = entry.kind .. ":" .. entry.name
                    if entry.kind ~= "weapon" and not seen[id] then
                        seen[id] = true
                        out.things[#out.things + 1] = { kind = entry.kind, name = entry.name }
                    end
                end
                for _, index in ipairs(method.vaults) do
                    if not used[index] then
                        used[index] = true
                        out.vaults[#out.vaults + 1] = index
                    end
                end
                for _, rule in ipairs({ method.guarantee or false, method.limit or false }) do
                    if rule and not counted[rule.counter] then
                        counted[rule.counter] = true
                        out.counters[#out.counters + 1] = rule
                    end
                end
            end
        end
    end

    local function readTable(def)
        local where = def.name
        local out = {
            name = def.name,
            label = def.label or def.name,
            theme = def.theme,
            hide = def.hide or {},
            jobs = def.jobs or nil,
            require = def.require or nil,
            bucket = def.bucket,
            whileDead = def.whileDead == true,
            log = def.log ~= false,
            marker = def.marker,
            blip = def.blip,
            title = def.title,
            object = def.object,
            ped = def.ped,
            points = readPoints(def, reporter(where)),
            recipes = {},
            categories = {},
            byName = {},
        }
        for i, raw in ipairs(listOf(def.recipes)) do
            local recipe = type(raw) == "table" and readRecipe(raw, def, i, where) or nil
            if type(raw) ~= "table" then
                reporter(where)("recipe %d has to be a table", i)
            elseif recipe and out.byName[recipe.name] then
                reporter(where)("two recipes have the name %s, give one of them its own name", recipe.name)
            elseif recipe then
                recipe.index = #out.recipes + 1
                out.recipes[recipe.index] = recipe
                out.byName[recipe.name] = recipe
            end
        end
        if #out.recipes == 0 then
            reporter(where)("has no recipe that can be used")
        end
        collect(out)
        readCategories(def, out, where)
        return out
    end

    local defs = {}
    for i, def in ipairs(config.Tables or {}) do
        if type(def) ~= "table" or type(def.name) ~= "string" or def.name == "" then
            reporter("table " .. i)("has no name")
        elseif byName[def.name] then
            reporter(def.name)("two tables have this name, the second one is left out")
        else
            byName[def.name] = true
            defs[#defs + 1] = def
        end
    end
    --@ The files may load in another order on the client
    table.sort(defs, function(a, b)
        return before(a.name, b.name)
    end)
    self.count = 0
    for i = 1, #defs do
        local entry = readTable(defs[i])
        entry.index = i
        self.tables[i] = entry
        byName[entry.name] = entry
        self.count = self.count + #entry.recipes
    end

    function self.table(name)
        return byName[name] or self.tables[name]
    end

    function self.recipe(entry, name)
        return entry.byName[name] or entry.recipes[name]
    end

    function self.method(recipe, name)
        if name == nil then
            return recipe.methods[1]
        end
        for i = 1, #recipe.methods do
            if recipe.methods[i].name == name then
                return recipe.methods[i]
            end
        end
        return recipe.methods[name]
    end

    return self
end

return CraftBook
