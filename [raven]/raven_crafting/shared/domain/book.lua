CraftBook = {}

--@ Reads the tables of config/tables. The server and the client read the same files and get the same numbers for
--@ tables, recipes, methods, vaults and counters, so only numbers travel between them

local METHOD <const> = {
    "gives", "chance", "hideChance", "duration", "cost", "uses", "needs", "boost", "protect", "onFail", "guarantee", "limit",
    "most", "game", "act", "vaults", "hint", "require", "jobs", "verb", "open", "send",
    "free",
}
--@ What a table can set for all of its recipes
local TABLE <const> = { "duration", "most", "game", "act", "vaults", "verb" }
local LAYOUTS <const> = { auto = true, side = true, stage = true, grid = true }
local POSITIONS <const> = {
    right = true, left = true, center = true, ["top-right"] = true, ["bottom-right"] = true, ["top-left"] = true, ["bottom-left"] = true,
}
local DAYS <const> = { sun = 1, mon = 2, tue = 3, wed = 4, thu = 5, fri = 6, sat = 7 }
local PERIODS <const> = { hour = true, day = true, week = true, month = true }
local OWNERS <const> = { player = true, job = true, server = true }
local MOMENTS_SENT <const> = { success = true, failed = true, always = true }
local MOMENTS <const> = { "start", "work", "success", "guaranteed", "failed", "protected", "stop" }
--@ What a prop without an animation of its own can do, see client/effects.lua
local MOVES <const> = { shake = true, press = true, lift = true, spin = true, sway = true }
--@ What shows when a recipe has nothing for this moment
local FALLBACK <const> = { guaranteed = "success", protected = "failed" }
local COUNT_MOST <const> = 1000000000
local DURATION_LEAST <const> = 300
local IDLE_LEAST <const> = 5
--@ Seconds a table for a few people at once waits for something to happen when the config does not say
local IDLE_USUAL <const> = 60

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

--@ Config.Customs, set when a book is made
local customs = {}

--@ { item = "bread", count = 2 }, { weapon = "WEAPON_PISTOL", ammo = 24 }, { account = "money", count = 500 } or
--@ { custom = "exp", count = 50 }
local function thing(raw, say)
    if type(raw) ~= "table" then
        return say("has to look like { item = \"bread\", count = 1 }")
    end
    local kind = raw.item and "item" or raw.weapon and "weapon" or raw.account and "account" or raw.custom and "custom"
    local name = kind and raw[kind]
    if type(name) ~= "string" or name == "" then
        return say("names no item, weapon or account")
    end
    local out = { kind = kind, name = name, label = raw.label }
    if kind == "custom" then
        if type(customs[name]) ~= "table" then
            return say("there is no %s in Config.Customs of config.general.lua", name)
        end
        out.label = out.label or customs[name].label
    end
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

--@ A recipe that only sends something to another script gives nothing
local function readGives(raw, say, sends)
    local out = things(raw, say, "gives")
    local list = listOf(raw)
    if #list == 0 and not sends then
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

local function secondsOf(raw)
    return math.floor((tonumber(raw.days) or 0) * 86400 + (tonumber(raw.hours) or 0) * 3600 + (tonumber(raw.minutes) or 0) * 60 + (tonumber(raw.seconds) or 0))
end

--@ "18:30" as minutes of the day
local function clockOf(raw)
    local hour, minute = tostring(raw):match("^(%d%d?):(%d%d)$")
    hour, minute = tonumber(hour), tonumber(minute)
    return hour and minute < 60 and hour * 60 + minute <= 1440 and hour * 60 + minute or nil
end

local function readLimit(raw, say, own)
    local count = type(raw) == "table" and whole(raw.count == nil and 1 or raw.count, 1)
    local seconds = count and secondsOf(raw)
    if not count or seconds < 1 and not raw.every and raw.ever ~= true then
        return say("limit has to look like { count = 5, hours = 24 }")
    end
    local out = { name = "limit:" .. (raw.name or own), count = count, per = raw.per or "player", tries = raw.tries == true }
    counted(out.name, say)
    if not OWNERS[out.per] then
        return say("limit: per has to be \"player\", \"job\" or \"server\"")
    end
    if raw.ever == true then
        out.ever = true
    elseif raw.every then
        if not PERIODS[raw.every] then
            return say("limit: every has to be \"hour\", \"day\", \"week\" or \"month\"")
        end
        out.every, out.at = raw.every, clockOf(raw.at or "0:00")
        if not out.at or out.at == 1440 then
            return say("limit: at has to look like \"06:00\"")
        end
        out.on = raw.every == "week" and DAYS[raw.on or "mon"] or raw.every == "month" and whole(raw.on or 1, 1, 28) or nil
        if not out.on and (raw.every == "week" or raw.every == "month") then
            return say("limit: on has to be a day like \"mon\" for a week, 1 to 28 for a month")
        end
    else
        out.seconds = seconds
    end
    if (raw.whileJob or raw.owned) and out.per ~= "player" then
        return say("limit: whileJob and owned only work for a limit of each player")
    end
    out.whileJob, out.takeBack, out.owned = raw.whileJob, raw.takeBack == true, raw.owned == true
    return out
end

--@ The jobs a count belongs to, as a set. true takes the jobs that may use the recipe
local function jobsOf(raw, own)
    local out = {}
    if raw == true then
        for name in pairs(own or {}) do
            out[name] = true
        end
    else
        for _, name in ipairs(listOf(raw)) do
            out[name] = true
        end
    end
    return next(out) and out or nil
end

--@ One limit or several, all of them have to allow the craft
local function readLimits(raw, say, own)
    local out = {}
    for i, entry in ipairs(listOf(raw)) do
        out[#out + 1] = readLimit(entry, say, i == 1 and own or own .. "#" .. i)
    end
    return out
end

--@ "2026-12-24" or "2026-12-24 18:00"
local function dateOf(raw)
    local year, month, day, clock = tostring(raw):match("^(%d%d%d%d)%-(%d%d)%-(%d%d) ?(.*)$")
    local at = year and clockOf(clock == "" and "0:00" or clock)
    month, day = tonumber(month), tonumber(day)
    if not at or month < 1 or month > 12 or day < 1 or day > 31 then
        return nil
    end
    return { year = tonumber(year), month = month, day = day, hour = at // 60, min = at % 60 }
end

--@ { from = "20:00", to = "23:00", days = { "fri", "sat" }, after = "2026-12-24", before = "2027-01-01" } or a list of them
local function readOpen(raw, say)
    if not raw then
        return nil
    end
    local out = {}
    for i, entry in ipairs(listOf(raw)) do
        local from, to = type(entry) == "table" and clockOf(entry.from or "0:00"), type(entry) == "table" and clockOf(entry.to or "24:00")
        local slot = { from = from, to = to }
        if not from or not to or from == to then
            return say("open %d has to look like { from = \"20:00\", to = \"23:00\" }", i)
        end
        if entry.days then
            slot.days = {}
            for _, day in ipairs(listOf(entry.days)) do
                if not DAYS[day] then
                    return say("open %d: %s is no day, write sun, mon, tue, wed, thu, fri or sat", i, tostring(day))
                end
                slot.days[DAYS[day]] = true
            end
        end
        for _, edge in ipairs({ "after", "before" }) do
            slot[edge] = entry[edge] and dateOf(entry[edge])
            if entry[edge] and not slot[edge] then
                return say("open %d: %s has to look like \"2026-12-24\" or \"2026-12-24 18:00\"", i, edge)
            end
        end
        out[i] = slot
    end
    return #out > 0 and out or nil
end

--@ What another script is told: { export = "my_exp:add", args = { 50 }, on = "success" }, { event = "name" } or
--@ { clientEvent = "name" }. must = true asks the export: false gives everything back
local function readSend(raw, say)
    local out, asks = {}, 0
    for i, entry in ipairs(listOf(raw)) do
        if type(entry) == "string" then
            entry = { export = entry }
        end
        local on = type(entry) == "table" and (entry.on or "success")
        local resource, name
        if type(entry) == "table" and type(entry.export) == "string" then
            resource, name = entry.export:match("^([^:]+):([%w_]+)$")
        end
        local event = type(entry) == "table" and (entry.event or entry.clientEvent)
        if not name and type(event) ~= "string" then
            say("send %d has to look like { export = \"my_exp:add\", args = { 50 } } or { event = \"my_exp:add\" }", i)
        elseif not MOMENTS_SENT[on] then
            say("send %d: on has to be \"success\", \"failed\" or \"always\"", i)
        elseif entry.args ~= nil and type(entry.args) ~= "table" then
            say("send %d: args has to be a list", i)
        elseif entry.must and not name then
            say("send %d: must = true needs an export, an event can not answer", i)
        else
            out[#out + 1] = { resource = resource, export = name, event = not name and entry.event or nil, clientEvent = not name and entry.clientEvent or nil,
                args = entry.args or {}, on = on, must = name ~= nil and entry.must == true }
            asks = asks + (out[#out].must and 1 or 0)
            if asks > 1 then
                say("send %d: only one of them can have must = true, a yes of the first can not be taken back", i)
            end
        end
    end
    return out
end

--@ Which of the points are there, and for how long
local function readRoam(raw, points, say)
    if not raw then
        return nil
    end
    local seconds = type(raw) == "table" and secondsOf(raw) or 0
    local show = type(raw) == "table" and whole(raw.show == nil and 1 or raw.show, 1)
    if not show or seconds < 60 then
        return say("roam has to look like { show = 1, minutes = 30 }, a minute is the least")
    end
    if #points <= show then
        return say("roam shows %d points, it needs more points than that to move between", show)
    end
    return { show = show, seconds = seconds, tell = raw.tell == true }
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

--@ A name is an entry of the config, a table is written down on the spot. many = true also takes a list of them
local function named(raw, set, say, what, many)
    if not raw then
        return nil
    end
    if many and type(raw) == "table" and raw[1] ~= nil then
        local out = {}
        for i = 1, #raw do
            out[#out + 1] = named(raw[i], set, say, what)
        end
        return out[1] and out or nil
    end
    if type(raw) == "string" then
        if type(set) ~= "table" or type(set[raw]) ~= "table" then
            return say("%s: there is no %s in config.effects.lua", what, raw)
        end
        return set[raw]
    end
    return type(raw) == "table" and raw or say("%s has to be a name or a table", what)
end

--@ The parts of an effect that would do nothing without a word
local function checkEffect(name, effect, say)
    if type(effect) ~= "table" then
        return say("effect %s has to be a table", name)
    end
    for _, part in ipairs({ "object", "ped", "anim", "light", "particles" }) do
        if effect[part] and type(effect[part]) ~= "table" then
            say("effect %s: %s has to be a table", name, part)
            effect[part] = nil
        end
    end
    local object, ped = effect.object, effect.ped
    if object and not MOVES[object.move] and not (object.dict and object.clip) then
        say("effect %s: object needs move = \"shake\", \"press\", \"lift\", \"spin\" or \"sway\", or dict and clip", name)
    end
    if ped and not ped.scenario and not (ped.dict and ped.clip) then
        say("effect %s: ped needs a scenario, or dict and clip", name)
    end
    if effect.anim and not (effect.anim.dict and effect.anim.clip) then
        say("effect %s: anim needs dict and clip", name)
    end
    if effect.every and not tonumber(effect.every) then
        say("effect %s: every has to be a number of ms", name)
    end
end

--@ Whether a method can be done without end for nothing. A tool that stays with the player is no price
---@return string|nil "won" when it works, "lost" when it fails
local function freeWays(method)
    local won, lost, tries = #method.uses == 0, #method.uses == 0, false
    for _, need in ipairs(method.needs) do
        won, lost = won and not need.onSuccess, lost and not need.onFail
    end
    for _, limit in ipairs(method.limits) do
        tries = tries or limit.tries
    end
    if won and #method.limits == 0 then
        return "won"
    end
    local gives = #method.onFail > 0
    for _, send in ipairs(method.send) do
        gives = gives or send.on ~= "success"
    end
    return lost and gives and not tries and (method.chance and method.chance < 100 or method.game ~= nil) and "lost" or nil
end

---@param config table { Tables, Customs, Acts, Effects, Duration, Most }
---@return table { tables, vaults, counters, problems, count, table(name), recipe(table, name), method(recipe, name) }
function CraftBook.new(config)
    local self = { tables = {}, vaults = {}, counters = {}, problems = {}, jobLimits = {}, backs = {} }
    local backOf = {}
    local byName = {}
    local counterOf, vaultOf = {}, {}
    local shared = {}
    customs = config.Customs or {}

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

    --@ Recipes that share a limit count together, so its time has to be the same for all of them
    local function limitCounter(limit, say)
        local key = limit.per == "player" and limit.name or limit.per .. ":" .. limit.name
        local time = table.concat({ limit.seconds or 0, limit.every or "", limit.at or 0, limit.on or 0, tostring(limit.ever) }, "|")
        shared[key] = shared[key] or time
        if shared[key] ~= time then
            say("%s is shared with another recipe that has another time, give both the same", limit.name)
        end
        return counter(key)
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
            self.vaults[vaultOf[id]] = { index = vaultOf[id], source = raw.source, label = raw.label, group = raw.group, jobs = raw.jobs, spec = raw }
        end
        return vaultOf[id]
    end

    --@ What a player made of a thing in a job, apart from the limits: those also count failures and start over with the time
    local function back(limit, def, say)
        local thing, jobs = limit.thing, {}
        for job in pairs(limit.whileJob) do
            jobs[#jobs + 1] = job
        end
        table.sort(jobs)
        local name = ("back:%s:%s:%s"):format(def.name, thing.kind, thing.name)
        counted(name, say)
        local out, same = backOf[name], table.concat(jobs, "|")
        if not out then
            out = { name = name, kind = thing.kind, thing = thing.name, jobs = limit.whileJob, same = same, limits = {} }
            backOf[name] = out
            self.backs[#self.backs + 1] = out
        elseif out.same ~= same then
            say("limit: takeBack of %s names other jobs in another recipe, give both the same", thing.name)
        end
        out.limits[limit.name] = math.min(out.limits[limit.name] or thing.count, thing.count)
        return out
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
                    out[moment] = named(set[moment], config.Effects, say, "effects " .. moment, true) or false
                    for _, one in ipairs(listOf(set[moment])) do
                        if type(one) == "table" then
                            checkEffect(moment, one, say)
                        end
                    end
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

        local sends = readSend(got.send, say)
        local method = {
            index = index,
            name = tostring(raw.name or index),
            label = raw.label,
            hint = got.hint or nil,
            hideChance = got.hideChance == true,
            jobs = got.jobs or nil,
            require = got.require or nil,
            verb = type(got.verb) == "string" and got.verb or nil,
            open = readOpen(got.open, say),
            send = sends,
            gives = readGives(got.gives, say, #sends > 0),
            uses = readUses(got.uses, got.cost, say),
            needs = readNeeds(got.needs, say),
            onFail = things(got.onFail, say, "onFail"),
            guarantee = readGuarantee(got.guarantee, say),
            limits = readLimits(got.limit, say, own),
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

        if #method.gives == 0 and #sends > 0 and not recipe.label then
            say("gives nothing, so it needs a label")
        end
        if got.free ~= true then
            local free = freeWays(method)
            if free == "won" then
                say("takes nothing and has no limit, anybody could make it without end. Give it one, or free = true when that is meant")
            elseif free == "lost" then
                say("a failure takes nothing and gives something, anybody could do that without end. Give the limit tries = true, or free = true when that is meant")
            end
        end
        roles(method, say)

        for _, entry in ipairs(listOf(got.vaults)) do
            method.vaults[#method.vaults + 1] = vault(entry, say)
        end
        if method.guarantee then
            method.guarantee.counter = counter(method.guarantee.name)
        end
        local counts = {}
        for _, limit in ipairs(method.limits) do
            limit.counter = limitCounter(limit, say)
            if counts[limit.counter] then
                say("%s is in this recipe twice", limit.name)
            end
            counts[limit.counter] = true
            if limit.whileJob then
                limit.whileJob = jobsOf(limit.whileJob, got.jobs or def.jobs) or say("limit: whileJob = true needs jobs in the recipe or the table")
            end
            local first = method.gives[1]
            if (limit.owned or limit.takeBack) and not (first and (first.kind == "item" or first.kind == "weapon")) then
                say("limit: owned and takeBack need an item or a weapon in gives")
            elseif limit.takeBack and not limit.whileJob then
                say("limit: takeBack needs whileJob")
            end
            limit.thing = first
            if limit.takeBack and limit.whileJob and first and (first.kind == "item" or first.kind == "weapon") then
                method.back = back(limit, def, say)
            end
        end
        return method
    end

    local function readRecipe(raw, def, index, where)
        local gives = listOf(raw.gives)[1] or type(raw.methods) == "table" and type(raw.methods[1]) == "table" and listOf(raw.methods[1].gives)[1]
        local makes = type(gives) == "table" and (gives.item or gives.weapon or gives.account or gives.custom) or nil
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

    --@ What a vault can give at this table, what is counted there and what other scripts keep for the player
    local function collect(out)
        local seen, counted, used, known = {}, {}, {}, {}
        out.things, out.counters, out.vaults, out.customs = {}, {}, {}, {}
        local function custom(list)
            for _, entry in ipairs(list or {}) do
                if entry.kind == "custom" and not known[entry.name] then
                    known[entry.name] = true
                    out.customs[#out.customs + 1] = entry.name
                end
                custom(entry.onSuccess)
                custom(entry.onFail)
            end
        end
        for _, recipe in ipairs(out.recipes) do
            for _, method in ipairs(recipe.methods) do
                for _, entry in ipairs(method.uses) do
                    local id = entry.kind .. ":" .. entry.name
                    if (entry.kind == "item" or entry.kind == "account") and not seen[id] then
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
                for _, rule in ipairs({ method.guarantee or false, table.unpack(method.limits) }) do
                    if rule and rule.whileJob then
                        self.jobLimits[#self.jobLimits + 1] = rule
                    end
                    out.needsPlayer = out.needsPlayer or rule and rule.owned or nil
                    if rule and not counted[rule.counter] then
                        counted[rule.counter] = true
                        out.counters[#out.counters + 1] = rule
                    end
                end
                for _, role in ipairs({ "uses", "needs", "boost", "protect", "gives", "onFail" }) do
                    custom(method[role])
                end
            end
        end
    end

    local function readTable(def)
        local where = def.name
        local say = reporter(where)
        local function oneOf(field, set)
            if def[field] ~= nil and not set[def[field]] then
                return say("there is no %s %s", field, tostring(def[field]))
            end
            return def[field]
        end
        local points = readPoints(def, say)
        local people = def.people and (whole(def.people, 1) or say("people has to be a whole number from 1")) or nil
        local idle = def.idle
        if idle then
            idle = whole(idle, IDLE_LEAST) or say("idle has to be a whole number of seconds from %d", IDLE_LEAST)
        elseif idle == nil and people then
            idle = IDLE_USUAL
        end
        local out = {
            people = people,
            --@ false never closes the window, nil is what Config.Window says
            idle = idle,
            name = def.name,
            label = def.label or def.name,
            theme = def.theme,
            icon = def.icon,
            hide = def.hide or {},
            layout = oneOf("layout", LAYOUTS),
            position = oneOf("position", POSITIONS),
            open = readOpen(def.open, say),
            roam = readRoam(def.roam, points, say),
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
            points = points,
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

    local names = {}
    for name in pairs(config.Effects or {}) do
        names[#names + 1] = name
    end
    table.sort(names, before)
    for _, name in ipairs(names) do
        checkEffect(name, config.Effects[name], reporter("config.effects.lua"))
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
