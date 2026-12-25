GangRanking = {}

--@ Points of the gangs and the citizens, the order they are in, and what the places win. Points are kept twice: for the month, and all
--@ of them together

local Ranking, Goods = GangRanking, GangGoods
--@ The number the points of all months are saved under. A month is 202612
Ranking.EVER = 0
--@ The board of the citizens, where the others have the type of the gangs. No type can be called this
Ranking.PEOPLE = "*"
Ranking.PLACES, Ranking.THINGS = 100, 10
--@ Things all places of a board can win together, when it is set in the game
Ranking.TOGETHER = 60
--@ The longest reason, in letters
Ranking.REASON = 120
--@ The most places of a month that is over
Ranking.KEPT = 500
local MOST <const> = 1000000000
--@ What the log says. The number is saved, so new ones go to the end
Ranking.POINTS, Ranking.RESET, Ranking.PRIZES = 1, 2, 3
--@ Who did it
Ranking.SCRIPT, Ranking.COUNCIL, Ranking.ADMIN = 0, 1, 2
local LIMITS <const> = { "item", "account", "weapon", "vehicle" }

local function named(value)
    return type(value) == "string" and #value > 0 and #value <= 20 and not value:find("[^%w_%-]")
end

---@param given any Config.Ranking
---@param say fun(text: string, ...): nil
---@return table rules { groups = { { name, label } }, of = { [name] = index }, reset, most, page }
function Ranking.read(given, say)
    given = type(given) == "table" and given or {}
    local out = { groups = {}, of = {}, reset = given.reset, most = given.most, page = given.page }
    for i, group in ipairs(type(given.groups) == "table" and given.groups or {}) do
        local name = type(group) == "table" and group.name
        if not named(name) or out.of[name] then
            say("Config.Ranking.groups, entry %d has no name of its own", i)
        else
            out.groups[#out.groups + 1] = { name = name, label = type(group.label) == "string" and group.label or name }
            out.of[name] = #out.groups
        end
    end
    if #out.groups == 0 then
        out.groups[1], out.of.points = { name = "points", label = "Points" }, 1
    end
    return out
end

--@ What a month is called here, and when it is over
---@return integer month, integer till
function Ranking.month(now)
    return GangWelfare.round("month", now)
end

--@ The number whose points decide the board
function Ranking.span(rules, now)
    return rules.reset == "month" and (Ranking.month(now)) or Ranking.EVER
end

--@ How much of a change counts: nothing goes below 0
---@param have integer
---@param change integer
---@return integer by
function Ranking.by(have, change)
    return math.max(math.min(change, MOST - have), -have)
end

--@ The most points first. With the same points the one that had them earlier is in front
---@param rows table[] { id, points, at }, sorted and numbered here. Without points there is no place
function Ranking.order(rows)
    table.sort(rows, function(a, b)
        if a.points ~= b.points then
            return a.points > b.points
        elseif a.at ~= b.at then
            return a.at < b.at
        end
        return a.id < b.id
    end)
    for i, row in ipairs(rows) do
        row.place = row.points > 0 and i or nil
    end
    return rows
end

--@ What the places win, from the config or set in the game
---@param list any { { place = 1, goods = {} }, { place = { 3, 5 }, goods = {} } }
---@param garage string|table|nil As in Goods.garageFor
---@return table[] prizes { from, to, goods }, from the first place on
function Ranking.prizes(list, say, where, garage)
    local out = {}
    if list ~= nil and type(list) ~= "table" then
        say("%s has to be a list", where)
        return out
    end
    for i, given in ipairs(list or {}) do
        local spot = ("%s, entry %d"):format(where, i)
        local place = type(given) == "table" and given.place
        local from, to = place, place
        if type(place) == "table" then
            from, to = place[1], place[2]
        end
        if not Goods.whole(from, 1, Ranking.PLACES) or not Goods.whole(to, from, Ranking.PLACES) then
            say("%s: place has to be a number from 1 to %d, or two of them like { 3, 5 }", spot, Ranking.PLACES)
        else
            local goods = Goods.prizes(given.goods, say, spot, garage)
            for n = #goods, Ranking.THINGS + 1, -1 do
                goods[n] = nil
            end
            if #goods > 0 then
                out[#out + 1] = { from = from, to = to, goods = goods }
            end
        end
    end
    table.sort(out, function(a, b)
        return a.from < b.from
    end)
    for i = #out, 2, -1 do
        if out[i].from <= out[i - 1].to then
            say("%s has two prizes for place %d, only the first one counts", where, out[i].from)
            table.remove(out, i)
        end
    end
    return out
end

--@ The way prizes are saved and sent, and the way back into the words of the config
function Ranking.unwrap(prizes)
    local out = {}
    for i, entry in ipairs(type(prizes) == "table" and prizes or {}) do
        local goods = {}
        for n, good in ipairs(type(entry) == "table" and type(entry.goods) == "table" and entry.goods or {}) do
            goods[n] = Goods.wrap(good)
        end
        out[i] = { place = type(entry) == "table" and { entry.from, entry.to } or nil, goods = goods }
    end
    return out
end

---@return table[] goods What this place wins
function Ranking.wins(prizes, place)
    for _, entry in ipairs(prizes) do
        if place >= entry.from and place <= entry.to then
            return entry.goods
        end
    end
    return {}
end

--@ The most the council may set, { item = 50, account = 100000, weapon = 1, vehicle = 0 }. Without a number it is none
---@return table|nil limits nil: only admins set prizes
function Ranking.limits(given, say)
    if given == nil or given == false then
        return nil
    end
    local out = {}
    for _, key in ipairs(LIMITS) do
        local value = type(given) == "table" and given[key] or nil
        out[key] = Goods.whole(value, 0) or 0
        if value ~= nil and out[key] ~= value then
            say("Config.Prizes.council.%s has to be a whole number, none is allowed until it is", key)
        end
    end
    if type(given) ~= "table" then
        say("Config.Prizes.council has to be false or a table like { account = 100000 }, only admins set prizes until it is")
        return nil
    end
    return out
end

---@param goods table[]
---@param limits table From Ranking.limits
---@param had table|nil What was given already
function Ranking.within(goods, limits, had)
    for key, count in pairs(Goods.sums(goods, had)) do
        if count > (limits[key] or 0) then
            return false
        end
    end
    return true
end

return Ranking
