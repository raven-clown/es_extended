GameshopBook = {}

--@ Reads the sets, lists and machines of the config. The server and the client read the same files and get the same numbers for
--@ sets, prizes and machines, so only numbers travel between them

local Things, Limits = RavenThings, RavenLimits
local listOf, whole, percent = Things.listOf, Things.whole, Things.percent

local FULL <const> = { over = true, wait = true, check = true }
local KINDS <const> = { all = true, pick = true, random = true }
--@ The first one is used when a set of that kind names none
local STYLES <const> = {
    all = { "panel", "box", "lootbox", "gate", "cards" },
    pick = { "panel", "choose", "shop", "market" },
    random = { "panel", "reel", "slot", "capsule", "wheel", "cards", "scratch", "sticks", "board", "box", "lootbox", "gate", "coin" },
}
--@ What a prize or a cost can name, only one of them at once
local THINGS <const> = { "item", "weapon", "account", "custom", "vehicle", "list", "nothing", "box" }
--@ Before the name of a set in Config.Customs, for the ones a player owns
local TOKEN <const> = "box_"
local WINDOW <const> = { "enable", "instant", "idle", "time", "speed", "each", "messages" }
--@ These show one prize, so one is all that comes out of an opening, however many of it
local ONE <const> = { reel = true, slot = true, capsule = true, wheel = true, scratch = true, sticks = true, coin = true, board = true }
--@ What a lootbox has room for
local STANDS <const> = 4
local GRID_MOST <const> = 60
local PRIZES_MOST <const> = 200
local OPEN_MOST <const> = 100
--@ Things that can come out of a list in a list in a list
local DEPTH_MOST <const> = 8
--@ Money, donate points, points: more ways to pay than that make a window nobody reads
local WAYS_MOST <const> = 5
local FREE <const> = "costs nothing and has no limit. Give it a cost or a limit, or write free = true when that is what you want"

---@return boolean
local function has(list, value)
    for i = 1, #list do
        if list[i] == value then
            return true
        end
    end
    return false
end

--@ A number of its own for a name, the same on every start. Fits in the column for points
function GameshopBook.hash(text)
    local out = 5381
    for i = 1, #text do
        out = (out * 33 + text:byte(i)) & 0xffffffff
    end
    return out == 0 and 1 or out
end

--@ 5, { 1, 5 } or { min = 1, max = 5 }
---@return integer|nil least, integer|nil most
local function range(raw)
    if type(raw) == "table" then
        local least, most = whole(raw.min or raw[1], 1), whole(raw.max or raw[2], 1)
        return least and most and least <= most and least or nil, most
    end
    local count = whole(raw == nil and 1 or raw, 1)
    return count, count
end

---@param config table { Sets, Lists, Machines, Customs, Rarities, Styles, Most }
function GameshopBook.new(config)
    local self = { sets = {}, lists = {}, machines = {}, prizes = {}, problems = {}, usable = {} }
    local setOf, listByName, machineOf, rankOf = {}, {}, {}, {}
    config.Customs = config.Customs or {}
    local customs = config.Customs
    local shared = {}

    local function reporter(where)
        return function(text, ...)
            self.problems[#self.problems + 1] = where .. ": " .. (select("#", ...) > 0 and text:format(...) or text)
            return nil
        end
    end

    for i, rarity in ipairs(config.Rarities or {}) do
        rankOf[rarity.name] = i
    end

    local function thing(raw, say)
        return Things.thing(raw, say, customs)
    end

    local shorts = { "points" }
    for name in pairs(customs) do
        shorts[#shorts + 1] = name ~= "points" and name or nil
    end

    --@ { points = 50 } is short for { custom = "points", count = 50 }, the same for every name in Config.Customs
    local function long(raw, say)
        if type(raw) ~= "table" then
            return raw
        end
        local named, full = {}, false
        for _, name in ipairs(THINGS) do
            named[#named + 1] = raw[name] and name or nil
            full = #named > 0
        end
        for _, name in ipairs(shorts) do
            named[#named + 1] = raw[name] and not has(THINGS, name) and name or nil
        end
        if #named > 1 then
            return say("%s are in one, a list of them names several things: { { ... }, { ... } }", table.concat(named, " and "))
        end
        if raw.box ~= nil then
            if type(customs[TOKEN .. tostring(raw.box)]) ~= "table" then
                return say("there is no set %s with token = true", tostring(raw.box))
            end
            local out = {}
            for key, value in pairs(raw) do
                out[key] = value
            end
            out.box, out.custom = nil, TOKEN .. tostring(raw.box)
            return out
        end
        if full then
            return raw
        end
        for _, name in ipairs(shorts) do
            if raw[name] ~= nil then
                local out = {}
                for key, value in pairs(raw) do
                    out[key] = value
                end
                out[name] = nil
                out.custom, out.count = name, raw[name]
                return out
            end
        end
        return raw
    end

    --@ A set with token = true is kept in the shop by the number, nobody needs an item for it. What a player has of it is counted like
    --@ points, and { box = "name" } is short for one
    local function token(raw)
        if type(raw) == "table" and raw.token == true and type(raw.name) == "string" and not customs[TOKEN .. raw.name] then
            customs[TOKEN .. raw.name] = { label = raw.label or raw.name, icon = raw.icon or "gift", image = raw.image, saved = true, box = raw.name }
        end
    end

    ---@return integer rank
    local function rank(name, say)
        if name == nil then
            return 1
        end
        if not rankOf[name] then
            say("there is no rarity %s in Config.Rarities", tostring(name))
        end
        return rankOf[name] or 1
    end

    local readPrize, readCost, readWays, clean

    local function readThing(raw, say)
        if type(raw) == "table" then
            raw = long(raw, say)
            if not raw then
                return nil
            end
        end
        if type(raw) ~= "table" then
            return say("has to look like { item = \"bread\", count = 1 }")
        end
        if raw.nothing then
            return { kind = "nothing", name = "nothing", label = type(raw.nothing) == "string" and raw.nothing or raw.label, count = 0, most = 0 }
        end
        if raw.list then
            return { kind = "list", name = tostring(raw.list), label = raw.label, count = 1, most = 1 }
        end
        if raw.vehicle then
            if type(raw.vehicle) ~= "string" or raw.vehicle == "" then
                return say("vehicle has to be the name of a model")
            end
            local days = raw.days and tonumber(raw.days)
            if raw.days and not (days and days > 0) then
                return say("%s: days has to be a number above 0", raw.vehicle)
            end
            return {
                kind = "vehicle", name = raw.vehicle:lower(), label = raw.label, count = 1, most = 1,
                vehicle = { type = raw.type or "car", garage = raw.garage, letters = raw.plate, days = days, props = raw.props },
            }
        end
        local least, most = range(raw.count)
        if not least then
            return say("%s: count has to be a whole number from 1, or two of them like { 1, 5 }", tostring(raw.item or raw.account or raw.custom or raw.weapon))
        end
        local out = thing({ item = raw.item, weapon = raw.weapon, account = raw.account, custom = raw.custom, count = least, ammo = raw.ammo, label = raw.label }, say)
        if out then
            out.most = out.kind == "weapon" and 1 or most
        end
        return out
    end

    --@ once = true, once = 50 or once = { points = 50, custom = "points", held = true }
    ---@return table|nil once { name, count, custom, held }
    local function readOnce(raw, prize, say)
        if prize.kind ~= "item" and prize.kind ~= "weapon" and prize.kind ~= "vehicle" then
            return say("%s: once is for an item, a weapon or a vehicle", prize.name)
        end
        local own, worth = type(raw) == "table" and raw or {}, config.Duplicates or {}
        local points = type(raw) == "number" and raw or own.points
        if points == nil then
            points = worth[(config.Rarities or {})[prize.rarity] and config.Rarities[prize.rarity].name] or 0
        end
        local out = { name = "once:" .. prize.key, count = whole(points, 0), custom = own.custom or worth.custom or "points", held = own.held == true }
        if not out.count then
            return say("%s: once has to be true or the points for a second one, 0 takes it out for who has it", prize.name)
        elseif out.count > 0 and type(customs[out.custom]) ~= "table" then
            return say("%s: once: there is no %s in Config.Customs of config.general.lua", prize.name, tostring(out.custom))
        elseif out.held and prize.kind == "vehicle" then
            return say("%s: once: held is for something a player carries", prize.name)
        end
        Limits.named(out.name, say)
        return out
    end

    --@ How often a player, or the whole server, gets this one
    ---@return table|nil caps
    local function readCaps(raw, say, own)
        local out = {}
        for i, entry in ipairs(listOf(raw)) do
            local cap = Limits.read(entry, say, i == 1 and own or own .. "#" .. i)
            --@ A name in the config shares a limit on purpose
            if cap and not entry.name then
                if shared[cap.name] then
                    say("limit: %s is there twice, give both a key of their own", own)
                end
                shared[cap.name] = true
            end
            if cap and cap.per == "job" then
                say("limit: per has to be \"player\" or \"server\" for a prize")
            end
            out[#out + 1] = cap
        end
        return out
    end

    --@ where names the set or list the prize is in, for the count of what the server still has
    function readPrize(raw, say, where, weighted)
        local out = readThing(raw, say)
        if not out then
            return nil
        end
        out.description, out.image = raw.description, raw.image
        out.rarity = rank(raw.rarity, say)
        out.announce = raw.announce == true
        out.key = tostring(raw.key or out.kind .. ":" .. out.name)
        if weighted then
            out.weight = tonumber(raw.weight == nil and 1 or raw.weight)
            if not out.weight or out.weight < 0 or out.weight ~= out.weight or out.weight == math.huge then
                say("%s: weight has to be a number from 0", out.name)
                out.weight = 0
            end
        end
        if raw.chance ~= nil then
            out.chance = percent(raw.chance)
            if weighted then
                say("%s: chance is for sets of the kind all, a prize that is drawn has a weight", out.name)
            elseif not out.chance then
                say("%s: chance has to be above 0 and up to 100", out.name)
                out.broken = true
            end
        end
        if raw.stock ~= nil then
            out.stock = whole(raw.stock, 0)
            if not out.stock then
                say("%s: stock has to be a whole number, 0 takes it out", out.name)
                out.broken = true
            elseif out.kind == "nothing" or out.kind == "list" then
                say("%s: stock is for something a player can get", out.name)
                out.stock = nil
            else
                out.stockName = ("stock:%s:%s"):format(where, out.key)
                Limits.named(out.stockName, say)
                if shared[out.stockName] then
                    say("%s is there twice with a stock, give both a key of their own", out.key)
                    out.broken = true
                end
                shared[out.stockName] = true
            end
        end
        if raw.once then
            out.once = readOnce(raw.once, out, say)
            out.broken = out.broken or not out.once
        end
        if raw.cost ~= nil or raw.ways ~= nil then
            local good
            out.ways, good = clean(readWays, raw, say)
            out.broken = out.broken or not good
        end
        out.fixed = raw.fixed == true
        if raw.open then
            local good
            out.open, good = clean(Things.readOpen, raw.open, say)
            out.broken = out.broken or not good
        end
        if raw.limit then
            local good
            out.caps, good = clean(readCaps, raw.limit, say, where .. ":" .. out.key)
            out.broken = out.broken or not good
        end
        if not weighted then
            out.share = tonumber(raw.weight == nil and 1 or raw.weight)
            if not out.share or out.share <= 0 or out.share == math.huge then
                say("%s: weight has to be a number above 0", out.name)
                out.share = 1
            end
        else
            out.share = 1
        end
        if raw.instead and out.once then
            say("%s: once says already what a second one is, leave instead out", out.name)
        elseif raw.instead then
            if out.kind ~= "weapon" then
                say("%s: instead is for weapons, a player can only carry one of each", out.name)
            else
                for _, name in ipairs({ "limit", "open", "cost", "ways", "chance" }) do
                    if type(raw.instead) == "table" and raw.instead[name] ~= nil then
                        say("%s: instead can not have %s of its own", out.name, name)
                    end
                end
                local instead = readPrize(raw.instead, function(text, ...)
                    say("instead " .. text, ...)
                end, where, false)
                if instead and (instead.kind == "weapon" or instead.kind == "list" or instead.stock or instead.once) then
                    say("%s: instead has to be an item, money or a vehicle", out.name)
                else
                    out.instead = instead
                end
            end
        end
        out.id = #self.prizes + 1
        self.prizes[out.id] = out
        return out
    end

    local function readPrizes(raw, say, what, where, weighted)
        local out = {}
        for i, entry in ipairs(listOf(raw)) do
            if i > PRIZES_MOST then
                say("%s: %d are too many, %d is the most", what, #raw, PRIZES_MOST)
                break
            end
            out[#out + 1] = readPrize(entry, function(text, ...)
                say(("%s %d "):format(what, i) .. text, ...)
            end, where, weighted)
        end
        return out
    end

    --@ A list that is not there, or that leads back to itself, takes its prize away
    local function link(prizes, say, path)
        for i = #prizes, 1, -1 do
            local prize = prizes[i]
            if prize.kind == "list" then
                local list = listByName[prize.name]
                if not list then
                    say("there is no list %s", prize.name)
                    table.remove(prizes, i)
                elseif path[prize.name] or path.depth >= DEPTH_MOST then
                    say("the list %s leads back to itself or is too deep", prize.name)
                    table.remove(prizes, i)
                else
                    prize.list, prize.label = list, prize.label or list.label
                    prize.image, prize.description = prize.image or list.image, prize.description or list.description
                    if prize.rarity == 1 then
                        prize.rarity = list.rarity
                    end
                    path[prize.name], path.depth = true, path.depth + 1
                    link(list.prizes, say, path)
                    path[prize.name], path.depth = nil, path.depth - 1
                end
            end
        end
    end

    --@ The prizes of a set that have something, those of its lists too. Both sides count them in this order
    ---@param idOf function (prize) nil for a prize without it. Two with the same id are one
    local function gather(set, idOf)
        local out, seen, been = {}, {}, {}
        local function look(prizes)
            for _, prize in ipairs(prizes) do
                local id = idOf(prize)
                if id and not seen[id] then
                    seen[id] = true
                    out[#out + 1] = prize
                end
                if prize.list and not been[prize.list] then
                    been[prize.list] = true
                    look(prize.list.prizes)
                end
            end
        end
        look(set.prizes)
        look(set.always)
        return out
    end

    --@ A stock or chance nobody can read would hand out more than the owner wants
    local function broken(prizes)
        for _, prize in ipairs(prizes) do
            if prize.broken or prize.instead and prize.instead.broken or prize.list and broken(prize.list.prizes) then
                return true
            end
        end
        return false
    end

    --@ Runs read and tells whether it had nothing to complain about
    function clean(read, ...)
        local before = #self.problems
        local out = read(...)
        return out, #self.problems == before
    end

    --@ What the player pays for one: { item = "coin" }, { account = "money", count = 500 } or a list of them
    function readCost(raw, say)
        if type(raw) == "number" then
            raw = { account = "money", count = raw }
        elseif type(raw) == "table" and raw[1] then
            local all = {}
            for i, entry in ipairs(raw) do
                all[i] = long(entry, say) or nil
            end
            raw = all
        elseif type(raw) == "table" then
            raw = long(raw, say) or {}
        end
        local out, seen = Things.things(raw, say, "cost", customs), {}
        for _, entry in ipairs(out) do
            local id = entry.kind .. ":" .. entry.name
            if seen[id] then
                say("cost: %s is there twice, write one with the count of both", entry.name)
            elseif entry.kind == "weapon" then
                say("cost: a weapon can not be paid with")
            end
            seen[id] = true
        end
        return out
    end

    --@ cost is the only way to pay. ways = { 1000, { donate = 50 }, { points = 120 } } lets the player choose one of them
    ---@return table ways { cost, ... }
    function readWays(raw, say)
        if raw.ways == nil then
            return { readCost(raw.cost, say) }
        end
        if raw.cost ~= nil then
            say("has cost and ways, write the cost as the first of the ways")
        end
        if type(raw.ways) ~= "table" or #raw.ways < 1 or #raw.ways > WAYS_MOST then
            say("ways has to be a list of 1 to %d costs", WAYS_MOST)
            return { {} }
        end
        local out = {}
        for i, entry in ipairs(raw.ways) do
            out[i] = readCost(entry, say)
            if #out[i] == 0 then
                say("ways %d has to cost something", i)
            end
        end
        return out
    end

    local function readFull(raw, say)
        if raw ~= nil and not FULL[raw] then
            say("full has to be \"over\", \"wait\" or \"check\"")
            return nil
        end
        return raw
    end

    local function readGuarantee(raw, say, set)
        if not raw then
            return nil
        end
        local after = type(raw) == "table" and whole(raw.after, 1)
        if not after or not raw.rarity and not raw.prizes then
            return say("guarantee has to look like { after = 50, rarity = \"legendary\" } or { after = 50, prizes = { \"adder\" } }")
        end
        if set.kind ~= "random" then
            return say("guarantee is for sets that draw a prize")
        end
        local out = { after = after, choose = raw.choose == true, reset = raw.reset ~= false, hide = raw.hide == true, name = "guarantee:" .. (raw.name or set.name), targets = {}, of = {} }
        out.lock = "lock:" .. (raw.name or set.name)
        Limits.named(out.name, say)
        local least = raw.rarity and rank(raw.rarity, say)
        local names = listOf(raw.prizes)
        for _, prize in ipairs(set.prizes) do
            if prize.kind ~= "nothing" and (least and prize.rarity >= least or has(names, prize.name) or has(names, prize.key)) then
                out.targets[#out.targets + 1] = prize
                out.of[prize.id] = true
            end
        end
        if #out.targets == 0 then
            return say("guarantee: none of the prizes is one of these")
        end
        if raw.soft then
            local from, add = type(raw.soft) == "table" and whole(raw.soft.from, 1), type(raw.soft) == "table" and tonumber(raw.soft.add)
            if not from or not add or add <= 0 or from >= after then
                say("guarantee: soft has to look like { from = 40, add = 5 }, with from below after")
            else
                out.soft = { from = from, add = add }
            end
        end
        return out
    end

    local function readPool(raw, say, set)
        if not raw then
            return nil
        end
        if set.kind ~= "random" then
            return say("pool is for sets that draw a prize")
        end
        raw = type(raw) == "table" and raw or {}
        for _, prize in ipairs(set.prizes) do
            if not prize.stock then
                say("pool: %s needs a stock, how many of it are in there", prize.name)
                return nil
            elseif prize.open or prize.caps then
                say("pool: %s can not have open or limit, everything in a pool comes out in the end", prize.name)
                return nil
            end
        end
        local out = { refill = raw.refill == true }
        out.last = raw.last and readPrize(raw.last, function(text, ...)
            say("pool last " .. text, ...)
        end, set.name, false)
        if out.last and (out.last.stock or out.last.once or out.last.kind == "list") then
            say("pool: last has to be one thing without a stock and without once")
            out.last = nil
        end
        return out
    end

    --@ In a set to choose from every prize can have a price of its own
    local function priced(set, say)
        set.priced, set.extra = set.kind == "pick", {}
        for _, prize in ipairs(set.prizes) do
            if prize.ways and set.kind ~= "pick" then
                say("%s: a prize has a cost only in a set of the kind pick", prize.name)
                prize.ways = nil
            end
            set.priced = set.priced and prize.ways ~= nil and #prize.ways[1] > 0
            for _, cost in ipairs(prize.ways or {}) do
                for _, thing in ipairs(cost) do
                    set.extra[#set.extra + 1] = thing
                end
            end
        end
        for _, prize in ipairs(set.onced) do
            if prize.once.count > 0 then
                set.extra[#set.extra + 1] = { kind = "custom", name = prize.once.custom, label = customs[prize.once.custom].label, count = 0 }
            end
        end
    end

    local function readStyle(raw, say, set, pool)
        local styles = STYLES[set.kind]
        local style = raw or config.Styles and config.Styles[set.kind] or styles[1]
        if not has(styles, style) then
            say("style %s does not go with the kind %s, use %s", tostring(style), set.kind, table.concat(styles, ", "))
            style = styles[1]
        end
        if style == "board" and not pool then
            say("the style board needs pool = true, it shows what is left")
            style = styles[1]
        end
        return style
    end

    local function readSet(raw, say)
        if type(raw.name) ~= "string" or raw.name == "" then
            return say("needs a name")
        end
        if not KINDS[raw.kind] then
            return say("kind has to be \"all\", \"pick\" or \"random\"")
        end
        local set = {
            name = raw.name, label = raw.label or raw.name, kind = raw.kind, description = raw.description, icon = raw.icon, image = raw.image,
            color = raw.color, theme = raw.theme, hideChances = raw.hideChances == true, hidePrizes = raw.hidePrizes == true,
            require = raw.require, jobs = raw.jobs, log = raw.log ~= false, unique = raw.unique == true, skip = raw.skip ~= false,
            sound = raw.sound, limits = {}, look = raw.look, atMachine = raw.atMachine == true, token = raw.token == true and TOKEN .. raw.name or nil, store = raw.store,
        }
        set.prizes = readPrizes(raw.prizes, say, "prizes", set.name, set.kind == "random")
        if raw.list then
            local list = listByName[raw.list]
            if not list then
                say("there is no list %s", tostring(raw.list))
            elseif set.kind ~= "random" then
                say("list is for sets that draw a prize")
            else
                for _, prize in ipairs(list.prizes) do
                    set.prizes[#set.prizes + 1] = prize
                end
            end
        end
        set.style = readStyle(raw.style, say, set, raw.pool)
        set.always = readPrizes(raw.always, say, "always", set.name, false)
        if ONE[set.style] and #set.always > 0 then
            say("always: the look %s gives one thing, use panel, box, cards, gate or lootbox for more than one", set.style)
            set.always = {}
        end
        link(set.prizes, say, { depth = 0 })
        link(set.always, say, { depth = 0 })
        if #set.prizes == 0 then
            return say("has no prizes")
        end
        set.pool = readPool(raw.pool, say, set)
        --@ A mistake in what keeps a set from being free or endless turns it off, half a set is worse than none
        local sound = (set.pool ~= nil or not raw.pool) and not broken(set.prizes) and not broken(set.always)
        set.guarantee = readGuarantee(raw.guarantee, say, set)
        --@ Everything the server has only some of, what a player can win only once, and what is only there for some time
        set.stocked = gather(set, function(prize)
            return prize.stock and prize.id
        end)
        set.onced = gather(set, function(prize)
            return prize.once and prize.once.name
        end)
        set.timed = gather(set, function(prize)
            return prize.open and prize.id
        end)
        if raw.rotate then
            local good
            set.rotate, good = clean(GameshopShelf.read, raw.rotate, say, set)
            sound = sound and good
        end
        if set.rotate and set.rotate.buy then
            local keys = {}
            for _, prize in ipairs(set.rotate.prizes) do
                if keys[prize.key] then
                    say("rotate: %s is there twice, give both a key of their own", prize.key)
                    sound = false
                end
                keys[prize.key], prize.caps = true, prize.caps or {}
                prize.caps[#prize.caps + 1] = { name = ("buy:%s:%s"):format(set.name, prize.key), count = set.rotate.buy, per = "player", term = true }
                Limits.named(prize.caps[#prize.caps].name, say)
            end
        end
        set.capped = gather(set, function(prize)
            return prize.caps and prize.id
        end)
        set.common = #set.stocked > 0
        for _, prize in ipairs(set.capped) do
            for _, cap in ipairs(prize.caps) do
                set.common = set.common or cap.per == "server"
            end
        end
        priced(set, say)
        if set.style == "market" and not set.rotate then
            say("the style market needs rotate, it shows what changes")
            set.style = STYLES.pick[1]
        end
        if set.style == "board" and not set.pool then
            set.style = STYLES.random[1]
        end
        if set.style == "slot" then
            local slot = type(raw.slot) == "table" and raw.slot or {}
            set.slot = { reels = whole(slot.reels or 3, 3, 5), rows = whole(slot.rows or 1, 1, 3) }
            if not set.slot.reels or not set.slot.rows or set.slot.rows == 2 then
                say("slot has to look like { reels = 3, rows = 1 }, with 3 to 5 reels and 1 or 3 rows")
                set.slot = { reels = 3, rows = 1 }
            end
        end
        local stands = set.style == "lootbox"
        set.rolls = whole(raw.rolls or stands and set.kind == "random" and math.max(1, STANDS - #set.always) or 1, 1, GRID_MOST)
        set.pick = whole(raw.pick or 1, 1, #set.prizes)
        set.most = whole(raw.most or (ONE[set.style] or stands) and 1 or config.Most or 10, 1, OPEN_MOST)
        if not set.rolls or not set.pick or not set.most then
            say("rolls (up to %d), pick (up to the number of prizes) and most (up to %d) have to be whole numbers from 1", GRID_MOST, OPEN_MOST)
            set.rolls, set.pick, set.most = set.rolls or 1, set.pick or 1, set.most or 1
        end
        if set.kind == "pick" and set.rotate and set.pick > math.min(set.rotate.show, #set.rotate.prizes) + #set.prizes - #set.rotate.prizes - #set.timed then
            say("pick is %d, rotate does not show that many", set.pick)
            sound = false
        end
        if ONE[set.style] and set.rolls > 1 then
            say("rolls: the look %s gives one thing, count = { 1, 3 } in a prize gives more of it", set.style)
            set.rolls = 1
        end
        if stands and #set.always + (set.kind == "all" and #set.prizes or set.rolls) > STANDS then
            say("a lootbox has %d stands, that is the most that can come out of one", STANDS)
            set.rolls = math.max(1, math.min(set.rolls, STANDS - #set.always))
        end
        if set.kind == "random" and not set.pool then
            local sum = 0
            for _, prize in ipairs(set.prizes) do
                sum = sum + prize.weight
            end
            if sum <= 0 then
                return say("no prize has a weight, so nothing can come out")
            end
        end
        local unpriced = raw.cost == nil and raw.ways == nil
        if raw.item == nil and unpriced and not set.token or raw.item == true then
            set.item = set.name
        elseif raw.item then
            set.item = tostring(raw.item)
        end
        if unpriced then
            set.ways = { set.item and not raw.free and { { kind = "item", name = set.item, count = 1 } } or nil }
            if #set.ways == 0 and not set.token then
                set.ways[1] = {}
            end
        else
            local good
            set.ways, good = clean(readWays, raw, say)
            sound = sound and good
        end
        --@ One the player has goes first, a price is for who has none
        if set.token then
            if #set.ways == WAYS_MOST or #set.ways == 1 and #set.ways[1] == 0 then
                say("token: takes one of the ways, so there can be %d more and none of them is free", WAYS_MOST - 1)
                sound = false
            end
            table.insert(set.ways, 1, { { kind = "custom", name = set.token, count = 1, label = set.label } })
        end
        local before = #self.problems
        for i, entry in ipairs(listOf(raw.limit)) do
            set.limits[#set.limits + 1] = Limits.read(entry, say, i == 1 and set.name or set.name .. "#" .. i)
        end
        set.open = Things.readOpen(raw.open, say)
        sound = sound and #self.problems == before
        set.free = raw.free == true
        set.full = readFull(raw.full, say)
        if raw.announce then
            set.announce = raw.announce == true and 1 or rank(raw.announce, say)
        end
        set.window = Things.over(config.Window, raw.window, WINDOW, say, "window")
        set.ownWindow = type(raw.window) == "table" and raw.window or {}
        Things.readPlace(set, { idle = raw.idle, time = raw.time }, say, nil, set.window)
        if not sound then
            for _, prize in ipairs(set.stocked) do
                shared[prize.stockName] = nil
            end
            return say("is off until this is right")
        end
        return set
    end

    --@ Written in the config or added by another script while the server runs. owner is that script
    ---@return table|nil set
    function self.add(raw, owner)
        token(raw)
        local name = type(raw) == "table" and tostring(raw.name) or "?"
        local say = reporter("set " .. name)
        if setOf[name] then
            return say("there are two sets with this name")
        end
        local set = type(raw) == "table" and readSet(raw, say)
        if not set then
            return nil
        end
        set.index, set.owner = #self.sets + 1, owner
        self.sets[set.index], setOf[name] = set, set
        if set.item then
            if self.usable[set.item] then
                say("the item %s opens %s already", set.item, self.usable[set.item].name)
            else
                self.usable[set.item] = set
            end
        end
        return set
    end

    --@ The numbers of the others stay the same
    function self.remove(set)
        set.gone = true
        if setOf[set.name] == set then
            setOf[set.name] = nil
        end
        if set.item and self.usable[set.item] == set then
            self.usable[set.item] = nil
        end
        for _, prize in ipairs(set.stocked) do
            shared[prize.stockName] = nil
        end
    end

    --@ The ways to pay for an opening. A machine can have prices of its own
    ---@return table ways { cost, ... }
    function self.ways(set, machine)
        return machine and machine.ways or set.ways
    end

    --@ Something with a single price takes it whatever way the player chose for the rest
    local function wayOf(ways, way)
        return ways[#ways == 1 and 1 or way]
    end

    --@ What one opening costs, the chosen prizes with it
    ---@param way integer|nil Which of the ways
    ---@param off table|nil { [prize id] = percent }
    ---@return table|nil cost nil when there is no such way
    function self.cost(set, machine, way, picks, off)
        local own, most = self.ways(set, machine), 1
        way = way or 1
        local parts = { { cost = wayOf(own, way) } }
        most = #own
        for _, place in ipairs(picks or {}) do
            local prize = set.prizes[place]
            if prize.ways then
                most = math.max(most, #prize.ways)
                parts[#parts + 1] = { cost = wayOf(prize.ways, way), off = off and off[prize.id] or 0 }
                if not parts[#parts].cost then
                    return nil
                end
            end
        end
        if way < 1 or way > most or not parts[1].cost then
            return nil
        end
        return GameshopRules.bill(parts)
    end

    --@ "over", "wait" or "check", see Config.WhenFull
    function self.full(set, machine)
        return set.full or machine and machine.full or FULL[config.WhenFull] and config.WhenFull or "over"
    end

    --@ The options of the window: what the set says comes before the machine, and both before the config
    function self.window(set, machine)
        local out = {}
        for name, value in pairs(machine and machine.window or set.window) do
            out[name] = value
        end
        for name, value in pairs(set.ownWindow) do
            out[name] = value
        end
        return out
    end

    --@ Something without a price and without a limit is never handed out by accident
    function self.pays(set, machine)
        return set.free or set.priced or #set.limits > 0 or #self.ways(set, machine)[1] > 0
    end

    --@ Everything the window counts for the player: the cost, what single prizes cost, and the points for a second one
    ---@return table things Each of them once
    function self.purse(set, machine)
        local out, seen, lists = {}, {}, { set.extra }
        for i, cost in ipairs(self.ways(set, machine)) do
            table.insert(lists, i, cost)
        end
        for _, list in ipairs(lists) do
            for _, thing in ipairs(list) do
                local id = thing.kind .. ":" .. thing.name
                if not seen[id] then
                    seen[id] = true
                    out[#out + 1] = thing
                end
            end
        end
        return out
    end

    function self.set(name)
        return setOf[name]
    end

    function self.machine(name)
        return machineOf[name]
    end

    local function readMachine(raw, say)
        if type(raw.name) ~= "string" or raw.name == "" then
            return say("needs a name")
        end
        local out = {
            name = raw.name, label = raw.label or raw.name, sets = {}, points = {}, jobs = raw.jobs, require = raw.require, bucket = raw.bucket,
            marker = raw.marker, blip = raw.blip, title = raw.title, object = raw.object, ped = raw.ped, hide = type(raw.hide) == "table" and raw.hide or {},
            effects = {}, text = raw.text, color = raw.color, look = raw.look, whileDead = raw.whileDead == true, nearby = raw.nearby ~= false,
        }
        for _, name in ipairs(listOf(raw.sets or raw.set)) do
            if setOf[name] then
                out.sets[#out.sets + 1] = setOf[name]
            else
                say("there is no set %s", tostring(name))
            end
        end
        out.store = raw.store == true
        if #out.sets == 0 and not out.store then
            return say("has no set")
        end
        local good, right = true, true
        if raw.cost ~= nil or raw.ways ~= nil then
            out.ways, good = clean(readWays, raw, say)
        end
        for i, point in ipairs(listOf(raw.points)) do
            local coords = type(point) == "table" and point.coords or point
            local ok, x = pcall(function()
                return coords.x + coords.y + coords.z
            end)
            if not ok or x ~= x then
                say("point %d needs coords = vector3(x, y, z)", i)
            else
                local set = type(point) == "table" and point.coords and point or {}
                out.points[#out.points + 1] = { index = #out.points + 1, coords = coords, radius = tonumber(set.radius) or tonumber(raw.radius) or 1.5, heading = set.heading }
            end
        end
        for moment, value in pairs(raw.effects or {}) do
            if moment ~= "start" and moment ~= "work" and moment ~= "won" and moment ~= "rare" then
                say("effects: there is no moment %s, use start, work, won or rare", tostring(moment))
            else
                out.effects[moment] = Things.named(value, config.Effects, say, "effects " .. moment, true)
            end
        end
        out.full = readFull(raw.full, say)
        out.window = Things.over(config.Window, raw.window, WINDOW, say, "window")
        out.ownWindow = type(raw.window) == "table" and raw.window or {}
        Things.readPlace(out, raw, say, config.Queue, out.window)
        out.act = Things.named(raw.act, config.Acts, say, "act")
        out.open, right = clean(Things.readOpen, raw.open, say)
        if not good or not right then
            return say("is off until this is right")
        end
        out.roam = Things.readRoam(raw.roam, out.points, say)
        return out
    end

    for _, raw in ipairs(config.Sets or {}) do
        token(raw)
    end

    --@ What a package gives, read like the prizes of a set
    local function readGives(raw, say, where)
        local out = readPrizes(raw, say, "gives", where, false)
        link(out, say, { depth = 0 })
        return out
    end

    --@ Lists by name first, sets need them
    for _, raw in ipairs(config.Lists or {}) do
        local say = reporter("list " .. tostring(raw.name))
        if type(raw.name) ~= "string" or listByName[raw.name] then
            say("needs a name of its own")
        else
            local list = { name = raw.name, label = raw.label or raw.name, description = raw.description, image = raw.image, rarity = rank(raw.rarity, say) }
            list.prizes = readPrizes(raw.prizes, say, "prizes", "list." .. raw.name, true)
            for _, prize in ipairs(list.prizes) do
                if prize.ways then
                    say("%s: a prize has a cost only in a set of the kind pick", prize.name)
                    prize.ways = nil
                end
            end
            listByName[raw.name] = list
            self.lists[#self.lists + 1] = list
        end
    end
    for _, list in ipairs(self.lists) do
        link(list.prizes, reporter("list " .. list.name), { [list.name] = true, depth = 1 })
        if #list.prizes == 0 then
            reporter("list " .. list.name)("has no prizes")
        end
    end

    --@ Files are loaded in an order that can differ between server and player, the numbers may not
    local function sorted(raw)
        local out = {}
        for i, entry in ipairs(raw or {}) do
            out[i] = entry
        end
        table.sort(out, function(a, b)
            return Things.before(tostring(a.name), tostring(b.name))
        end)
        return out
    end

    for _, raw in ipairs(sorted(config.Sets)) do
        self.add(raw)
    end
    for _, set in ipairs(self.sets) do
        if set.item and not self.pays(set) then
            reporter("set " .. set.name)(FREE)
        end
    end
    for _, raw in ipairs(sorted(config.Machines)) do
        local say = reporter("machine " .. tostring(raw.name))
        if machineOf[raw.name] then
            say("there are two machines with this name")
        else
            local machine = readMachine(raw, say)
            if machine then
                machine.index = #self.machines + 1
                self.machines[machine.index], machineOf[machine.name] = machine, machine
                for _, set in ipairs(machine.sets) do
                    set.found = set.found or machine
                    if not self.pays(set, machine) then
                        say(set.name .. " " .. FREE)
                    end
                end
            end
        end
    end
    if GameshopTopup then
        self.topup = GameshopTopup.read(config, reporter, readGives)
        self.store = GameshopStore and GameshopStore.read(config, reporter, self, readGives) or nil
    end
    for _, set in ipairs(self.sets) do
        if set.atMachine and not set.found then
            reporter("set " .. set.name)("atMachine is set, but no machine has it in its sets")
        end
    end
    for name, effect in pairs(config.Effects or {}) do
        Things.checkEffect(name, effect, reporter("effects"))
    end
    return self
end

return GameshopBook
