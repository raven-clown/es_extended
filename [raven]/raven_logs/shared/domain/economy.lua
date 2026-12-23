local Economy = {}
LogEconomy = Economy

--@ Hours and days are counted on the clock of the server: hour = (time + offset) // 3600, day = hour // 24

local HOUR <const> = 3600
local DAY <const> = 86400

--@ What a record was: a script made or used something up, two players handed something over, a player moved it between their own
--@ wallets, or put it into or took it out of a vault or a trunk
Economy.SCRIPT, Economy.PLAYER, Economy.OWN, Economy.STORE = 0, 1, 2, 3

Economy.KINDS = { money = "account", item = "item", weapon = "weapon" }

local PARTS <const> = {
    [0] = { "made", "used" },
    [1] = { "got", "gave" },
    [3] = { "took", "put" },
}
Economy.MEASURES = { "made", "used", "got", "gave", "took", "put" }

local function whole(value)
    local n = tonumber(value)
    return n and math.tointeger(math.floor(n)) or nil
end

---Seconds the clock of the server is ahead of UTC
---@param hours number|false|nil a set number of hours, else the clock of the machine
function Economy.offset(now, hours)
    if tonumber(hours) then
        return math.floor(tonumber(hours) * HOUR + 0.5)
    end
    local here, utc = os.date("*t", now), os.date("!*t", now)
    local days = here.yday - utc.yday
    if here.year ~= utc.year then
        days = here.year > utc.year and 1 or -1
    end
    return days * DAY + (here.hour - utc.hour) * HOUR + (here.min - utc.min) * 60
end

function Economy.hour(time, offset)
    return (time + offset) // HOUR
end

function Economy.day(time, offset)
    return (time + offset) // DAY
end

---@return integer from, integer to first and last day, both included
function Economy.range(f, today, default, most)
    local to = math.min(whole(f.to) or today, today)
    local from = whole(f.from) or to - default + 1
    if from > to then
        from = to
    end
    return math.max(from, to - most + 1, 0), math.max(to, 0)
end

local function blank()
    return { made = 0, used = 0, got = 0, gave = 0, took = 0, put = 0, n = 0 }
end

local function add(to, r)
    local part = PARTS[whole(r.flow) or -1]
    if part then
        to[part[1]] = to[part[1]] + (tonumber(r.got) or 0)
        to[part[2]] = to[part[2]] + (tonumber(r.gave) or 0)
        to.n = to.n + (tonumber(r.n) or 0)
    end
    return part ~= nil
end

---@param rows table[] flow, got, gave, n
---@param running table[]? the rows of an hour of which only a part counts
---@param part number? 0 to 1
function Economy.sum(rows, running, part)
    local out = blank()
    for i = 1, #rows do
        add(out, rows[i])
    end
    if running then
        for name, value in pairs(Economy.sum(running)) do
            out[name] = out[name] + math.floor(value * part + 0.5)
        end
    end
    return out
end

local function weight(x)
    return x.made + x.used + (x.got + x.gave + x.took + x.put) / 1000
end

local function ranked(list, most)
    table.sort(list, function(a, b)
        local x, y = weight(a), weight(b)
        if x ~= y then
            return x > y
        end
        return (a.name or a.resource) .. (a.resource or "") < (b.name or b.resource) .. (b.resource or "")
    end)
    for i = #list, most + 1, -1 do
        list[i] = nil
    end
    return list
end

---One row per script and thing, added up for the totals, the scripts, the things and the pairs
---@param rows table[] name, resource, flow, got, gave, n
---@param most table total number of lines kept: scripts, names, pairs
function Economy.shape(rows, most)
    local total, count = blank(), { scripts = 0, names = 0, pairs = 0 }
    local lists = { scripts = {}, names = {}, pairs = {} }
    local seen = { scripts = {}, names = {}, pairs = {} }
    local function into(list, key, r, name, resource)
        local entry = seen[list][key]
        if not entry then
            entry = blank()
            entry.name, entry.resource = name, resource
            seen[list][key] = entry
            count[list] = count[list] + 1
            lists[list][count[list]] = entry
        end
        add(entry, r)
    end
    for i = 1, #rows do
        local r = rows[i]
        if add(total, r) then
            into("scripts", r.resource, r, nil, r.resource)
            into("names", r.name, r, r.name, nil)
            into("pairs", r.resource .. "\0" .. r.name, r, r.name, r.resource)
        end
    end
    return {
        total = total,
        count = count,
        scripts = ranked(lists.scripts, most.scripts),
        names = ranked(lists.names, most.names),
        pairs = ranked(lists.pairs, most.pairs),
    }
end

---@param rows table[] slot, flow, got, gave
---@return table[] list { slot, made, used, got, gave, took, put }, oldest first and without the empty ones
function Economy.series(rows)
    local by, slots = {}, {}
    for i = 1, #rows do
        local slot = whole(rows[i].slot)
        if slot and PARTS[whole(rows[i].flow) or -1] then
            if not by[slot] then
                by[slot] = blank()
                slots[#slots + 1] = slot
            end
            add(by[slot], rows[i])
        end
    end
    table.sort(slots)
    local out = {}
    for i, slot in ipairs(slots) do
        local x = by[slot]
        out[i] = { slot, x.made, x.used, x.got, x.gave, x.took, x.put }
    end
    return out
end

---What an hour of a weekday sees on average. Monday is 0
---@param series table[] hour lines of Economy.series
---@param first integer first hour
---@param last integer last hour, the running one
---@return table[] list { weekday, hour, made, used }
function Economy.week(series, first, last)
    local made, used = {}, {}
    local function place(slot)
        --@ The first of January 1970 was a Thursday
        return ((slot // 24 + 3) % 7) * 24 + slot % 24
    end
    for i = 1, #series do
        local s = series[i]
        if s[1] >= first and s[1] <= last then
            local at = place(s[1])
            made[at] = (made[at] or 0) + s[2]
            used[at] = (used[at] or 0) + s[3]
        end
    end
    local hours = last - first + 1
    local out = {}
    for at = 0, 167 do
        if made[at] or used[at] then
            local ahead = (at - place(first)) % 168
            local times = math.max(1, (hours - ahead + 167) // 168)
            out[#out + 1] = { at // 24, at % 24, made[at] / times, used[at] / times }
        end
    end
    return out
end

---What somebody had over time, from the last record of every slot. A slot without a record keeps what was there before
---@param rows table[] slot, identifier, name, after, delta, oldest first
---@return table { names, rows = { { slot, amount of names[1], ... }, ... } }
function Economy.balance(rows, first, last)
    local names, known, wallets, order = {}, {}, {}, {}
    local at = {}
    for i = 1, #rows do
        local r = rows[i]
        local key = r.identifier .. "\0" .. r.name
        if not known[r.name] then
            known[r.name] = true
            names[#names + 1] = r.name
        end
        if not wallets[key] then
            --@ The first record says what was there before it
            wallets[key] = { name = r.name, amount = (tonumber(r.after) or 0) - (tonumber(r.delta) or 0) }
            order[#order + 1] = key
        end
        local slot = whole(r.slot) or first
        at[slot] = at[slot] or {}
        table.insert(at[slot], { key = key, after = tonumber(r.after) or 0 })
    end
    table.sort(names)
    local out = {}
    if #names > 0 then
        for slot = first, last do
            for _, r in ipairs(at[slot] or {}) do
                wallets[r.key].amount = r.after
            end
            local sums = {}
            for _, key in ipairs(order) do
                local w = wallets[key]
                sums[w.name] = (sums[w.name] or 0) + w.amount
            end
            local line = { slot }
            for i, name in ipairs(names) do
                line[i + 1] = sums[name]
            end
            out[#out + 1] = line
        end
    end
    return { names = names, rows = out }
end

---@param rows table[] slot, name, amount
---@param counted table[]? every slot something was counted in. A thing without a row in it was gone
function Economy.lines(rows, counted)
    local names, known, by, slots = {}, {}, {}, {}
    local function open(slot)
        if not by[slot] then
            by[slot] = {}
            slots[#slots + 1] = slot
        end
    end
    for i = 1, #rows > 0 and counted and #counted or 0 do
        open(whole(counted[i].slot))
    end
    for i = 1, #rows do
        local r = rows[i]
        local slot = whole(r.slot)
        if not known[r.name] then
            known[r.name] = true
            names[#names + 1] = r.name
        end
        open(slot)
        by[slot][r.name] = (by[slot][r.name] or 0) + (tonumber(r.amount) or 0)
    end
    table.sort(names)
    table.sort(slots)
    local out = {}
    for i, slot in ipairs(slots) do
        out[i] = { slot }
        for j, name in ipairs(names) do
            out[i][j + 1] = by[slot][name] or 0
        end
    end
    return { names = names, rows = out }
end

local Held = {}
Held.__index = Held

---Counts what players and storages have right now
---@param top integer how many of the biggest holders are kept for every thing
---@param money string[] accounts that are added up for the richest
function Economy.held(top, money)
    local self = setmetatable({ top = top, money = {}, kinds = { account = {}, item = {}, weapon = {} }, rich = {} }, Held)
    for _, name in ipairs(money) do
        self.money[name] = true
    end
    return self
end

local function keep(list, most, entry)
    if #list >= most and entry.amount <= list[#list].amount then
        return
    end
    local i = #list
    while i > 0 and list[i].amount < entry.amount do
        i = i - 1
    end
    table.insert(list, i + 1, entry)
    list[most + 1] = nil
end

function Held:count(kind, name, amount, place, key)
    amount = tonumber(amount) or 0
    if type(name) ~= "string" or amount <= 0 then
        return
    end
    local names = self.kinds[kind]
    local entry = names[name]
    if not entry then
        entry = { amount = 0, holders = 0, places = {}, top = {} }
        names[name] = entry
    end
    entry.amount, entry.holders = entry.amount + amount, entry.holders + 1
    local spot = entry.places[place]
    if not spot then
        spot = { place = place, amount = 0, holders = 0 }
        entry.places[place] = spot
    end
    spot.amount, spot.holders = spot.amount + amount, spot.holders + 1
    keep(entry.top, self.top, { key = key, place = place, amount = amount })
end

---@param have table items, accounts, weapons, each name to amount. A weapon can be a list with every copy of it
function Held:add(place, key, have)
    for name, amount in pairs(type(have.items) == "table" and have.items or {}) do
        self:count("item", name, amount, place, key)
    end
    local sum = 0
    for name, amount in pairs(type(have.accounts) == "table" and have.accounts or {}) do
        self:count("account", name, amount, place, key)
        if self.money[name] then
            sum = sum + (tonumber(amount) or 0)
        end
    end
    if sum > 0 then
        keep(self.rich, self.top, { key = key, place = place, amount = sum })
    end
    for name, weapon in pairs(type(have.weapons) == "table" and have.weapons or {}) do
        self:count("weapon", name, type(weapon) == "table" and #weapon > 0 and #weapon or 1, place, key)
    end
end

---@return table[] rows { kind, name, amount, holders }
function Held:rows()
    local out = {}
    for kind, names in pairs(self.kinds) do
        for name, entry in pairs(names) do
            out[#out + 1] = { kind, name, entry.amount, entry.holders }
        end
    end
    return out
end

---@param names string[]|nil only these, nil for all of the kind
function Held:now(kind, names)
    local all = self.kinds[kind]
    local out = { amount = 0, holders = 0, places = {}, names = {} }
    local spots = {}
    local function take(name)
        local entry = all[name]
        if not entry then
            return
        end
        out.amount = out.amount + entry.amount
        out.names[name] = { entry.amount, entry.holders }
        for place, spot in pairs(entry.places) do
            local to = spots[place]
            if not to then
                to = { place = place, amount = 0, holders = 0 }
                spots[place] = to
                out.places[#out.places + 1] = to
            end
            to.amount, to.holders = to.amount + spot.amount, math.max(to.holders, spot.holders)
        end
    end
    if names then
        for _, name in ipairs(names) do
            take(name)
        end
    else
        for name in pairs(all) do
            take(name)
        end
    end
    table.sort(out.places, function(a, b)
        return a.amount > b.amount
    end)
    for _, spot in ipairs(out.places) do
        out.holders = out.holders + spot.holders
    end
    if names and #names == 1 then
        out.top = all[names[1]] and all[names[1]].top or {}
    elseif kind == "account" then
        out.top = self.rich
    end
    return out
end

return Economy
