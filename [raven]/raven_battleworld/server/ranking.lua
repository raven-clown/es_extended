BattleRanking = {}

--@ Rankings of gangs, players and weapons, and the page of one person

local Ranking, Book, Records, Lookup, Extra, Wire = BattleRanking, BattleBook, BattleRecords, BattleLookup, BattleExtra, BattleWire
local Boards, Sides = BattleBoards, BattleSides

local features <const>, settings <const>, memory <const> = Book.features, Book.settings, Book.settings.memory
local EVER <const> = Boards.PERIOD.ever
--@ Matches the first line of a page looks at
local STREAK <const> = 10

--@ The days, the mode and the arena a question is about, and a name for it
---@param filter table from Boards.read
local function scopeOf(filter)
    local days = Boards.keys(filter.period, Book.day(os.time()), memory.ranking.season)
    local arena = filter.arena and Book.arena(filter.arena) or nil
    return { days = days, mode = filter.mode, arena = arena }, ("%s:%s:%s"):format(table.concat(days, "+"), filter.mode or "", arena or "")
end

---@param raw any what the page sent
function Ranking.read(raw)
    return Boards.read(raw, #settings.arenas, Extra.known)
end

---@return boolean ok, table[]|nil rows { gang, name, matches, wins, losses, points }
function Ranking.gangs(filter)
    local scope, key = scopeOf(filter)
    return Lookup.keep("ranking of gangs " .. key, function()
        return Config.DatabaseGangs(scope, memory.ranking.rows)
    end)
end

--@ Points of other scripts belong to no mode and no arena
local function extraOf(scope)
    return memory.ranking.extra and not scope.mode and not scope.arena and "points" or nil
end

---@return boolean ok, table[]|nil rows
function Ranking.players(filter)
    local scope, key = scopeOf(filter)
    return Lookup.keep(("ranking of players %s %s"):format(filter.sort, key), function()
        local rows, who = Config.DatabaseRanking(scope, filter.sort, memory.ranking.least, extraOf(scope), memory.ranking.rows), {}
        for i, row in ipairs(rows) do
            who[i] = row.identifier
        end
        local arms = Config.DatabaseFavourites(who, scope)
        for _, row in ipairs(rows) do
            row.weapon = arms[row.identifier]
        end
        return rows
    end)
end

---@return boolean ok, table[]|nil rows { weapon, kills, people }
function Ranking.weapons(filter)
    local scope, key = scopeOf(filter)
    return Lookup.keep("ranking of weapons " .. key, function()
        return Config.DatabaseWeapons(scope)
    end)
end

---@param weapon string
---@param gangs integer[]|nil only their members
---@return boolean ok, table[]|nil rows { identifier, name, kills, rounds, deaths, all }
function Ranking.weapon(weapon, filter, gangs)
    local scope, key = scopeOf(filter)
    if gangs then
        table.sort(gangs)
    end
    return Lookup.keep(("people of %s %s %s"):format(weapon, key, gangs and table.concat(gangs, "+") or "all"), function()
        local only = nil
        if gangs then
            only = {}
            for _, gang in ipairs(gangs) do
                table.move(Config.Gang.members(gang), 1, 1000, #only + 1, only)
            end
        end
        return Config.DatabaseWeapon(weapon, scope, only, memory.ranking.rows)
    end)
end

--@ Numbers of one person in a time
---@param period integer of Boards.PERIOD
---@return boolean ok, table|nil sum
function Ranking.sum(identifier, period)
    local scope, key = scopeOf({ period = period })
    return Lookup.keep(("numbers of %s %s"):format(identifier or "everybody", key), function()
        local sum = Config.DatabaseSum(identifier, scope)
        sum.kda, sum.rate = Boards.kda(sum.kills, sum.assists, sum.deaths), math.floor(sum.wins / math.max(1, sum.matches) * 100 + 0.5)
        sum.more = identifier and features.extra and Config.DatabaseExtras(identifier, scope.days) or {}
        return sum
    end)
end

---@return boolean ok, table[]|nil rows { weapon, rounds, kills, deaths, damage, heads, matches }
function Ranking.arms(identifier, period)
    local scope, key = scopeOf({ period = period })
    return Lookup.keep(("weapons of %s %s"):format(identifier, key), function()
        return Config.DatabaseArms(identifier, scope)
    end)
end

---@return boolean ok, table[]|nil matches newest first
function Ranking.line(identifier, most)
    return Lookup.keep(("matches of %s %d"):format(identifier, most), function()
        return Config.DatabaseLine(identifier, most)
    end)
end

local function wonOf(match)
    return match.winner == 0 and 0 or match.winner == match.side and 1 or 2
end

--@ Everything the page of a person shows. All of it is remembered for a while, so opening it again asks nothing
---@return table|nil
local function person(identifier)
    local ok, sum = Ranking.sum(identifier, EVER)
    local fine, all = Ranking.sum(nil, EVER)
    local got, line = Ranking.line(identifier, memory.stats.line)
    local armed, arms = Ranking.arms(identifier, EVER)
    if not ok or not fine or not got or not armed then
        return nil
    end
    local found, foes = Lookup.keep("rivals of " .. identifier, function()
        return Config.DatabaseFoes(identifier)
    end)
    local placed, places = Lookup.keep("places", function()
        return Config.DatabasePlaces({ days = { 0 } }, memory.ranking.least, memory.ranking.extra and "points" or nil)
    end)
    if not found or not placed then
        return nil
    end
    local place, own = { 1, 0 }, sum.points + (memory.ranking.extra and sum.more.points or 0)
    for _, entry in ipairs(places) do
        place[1], place[2] = place[1] + (entry[1] > own and entry[2] or 0), place[2] + entry[2]
    end
    local results, points, ids = {}, {}, {}
    for i, match in ipairs(line) do
        results[i] = i <= STREAK and wonOf(match) or nil
        local weapons = {}
        for k, arm in ipairs(match.arms) do
            weapons[k] = { Lookup.weapon(arm[1]), arm[2] }
        end
        local own = match.side == 1
        points[i] = Wire.point.pack({
            code = match.code, arena = Lookup.arena(match.arena), other = own and Lookup.side(match.b, match.nameB, 2) or Lookup.side(match.a, match.nameA, 1), won = wonOf(match),
            scoreA = own and match.scoreA or match.scoreB, scoreB = own and match.scoreB or match.scoreA, kills = match.kills, deaths = match.deaths, assists = match.assists,
            damage = match.damage, mvp = match.mvp or nil, ended = match.ended, arms = weapons,
        })
    end
    local used, worst = {}, nil
    for _, arm in ipairs(arms) do
        if arm.deaths > 0 and (not worst or arm.deaths > worst.deaths) then
            worst = arm
        end
        if arm.kills > 0 or arm.damage > 0 or arm.rounds > 0 then
            used[#used + 1] = Wire.arm.pack({ weapon = Lookup.weapon(arm.weapon), kills = arm.kills, rounds = arm.rounds, damage = arm.damage, deaths = arm.deaths, heads = arm.heads })
        end
    end
    local function foe(entry)
        return entry and { Lookup.number(entry.identifier), entry.name, entry.count } or false
    end
    local gang = Lookup.gang(identifier)
    ids[gang] = true
    local more = {}
    for _, stat in ipairs(Extra.stats()) do
        more[#more + 1] = { stat[2], sum.more[stat[1]] or 0 }
    end
    local streak, result = Boards.streak(results)
    return {
        number = Lookup.number(identifier), name = sum.name, gang = Lookup.sides(ids)[1] or false,
        sum = { sum.matches, sum.wins, sum.losses, sum.kills, sum.deaths, sum.assists, sum.revives, sum.revived, sum.damage, sum.rounds, sum.first, sum.clutch, sum.mvps, sum.points, sum.best },
        added = sum.more.points or 0, more = more, averages = Boards.averages(sum), all = Boards.averages(all), people = all.people,
        place = sum.matches >= memory.ranking.least and place or false, streak = { streak, result }, line = points, arms = used,
        foes = { killed = foe(foes.killed), by = foe(foes.by), round = foes.round and { foes.round.kills, Lookup.arena(foes.round.arena), foes.round.ended } or false, weapon = worst and { Lookup.weapon(worst.weapon), worst.deaths } or false },
    }
end

--@ What the page asks for

---@return table|false, string|nil why
function Ranking.showGangs(_, raw)
    local ok, rows = Ranking.gangs(Ranking.read(raw))
    if not ok then
        return false, "not_now"
    end
    local out, ids, names = {}, {}, {}
    for i, row in ipairs(rows) do
        out[i], ids[row.gang], names[row.gang] = Wire.gang.pack(row), true, row.name
    end
    return { rows = out, gangs = Lookup.sides(ids, names) }
end

function Ranking.showPlayers(_, raw)
    local filter = Ranking.read(raw)
    local ok, rows = Ranking.players(filter)
    if not ok then
        return false, "not_now"
    end
    local own, out, ids = not Boards.SORT[filter.sort], {}, {}
    for i, row in ipairs(rows) do
        local gang = Lookup.gang(row.identifier)
        ids[gang] = true
        out[i] = Wire.ranked.pack({
            number = Lookup.number(row.identifier), name = row.name, gang = gang, matches = row.matches, wins = row.wins, losses = row.losses, kills = row.kills, deaths = row.deaths,
            assists = row.assists, revives = row.revives, mvps = row.mvps, points = row.points, more = not own and row.more ~= 0 and row.more or nil, weapon = row.weapon and Lookup.weapon(row.weapon) or nil,
            value = own and row.more or nil,
        })
    end
    return { rows = out, gangs = Lookup.sides(ids), least = memory.ranking.least }
end

function Ranking.showWeapons(_, raw)
    local ok, rows = Ranking.weapons(Ranking.read(raw))
    if not ok then
        return false, "not_now"
    end
    local out, sum = {}, 0
    for i, row in ipairs(rows) do
        out[i], sum = { Lookup.weapon(row.weapon), row.kills, row.people }, sum + row.kills
    end
    return { rows = out, kills = sum }
end

---@param which integer|string place in the config, or a name
---@param scope integer of Boards.SCOPE
function Ranking.showWeapon(playerId, raw, which, scope)
    local weapon, gangs = Lookup.weaponName(which), nil
    if not weapon then
        return false
    end
    if scope == Boards.SCOPE.gang then
        gangs = {}
        for id in pairs(Config.Gang.of(playerId).gangs) do
            gangs[#gangs + 1] = id
        end
    end
    local ok, rows = Ranking.weapon(weapon, Ranking.read(raw), gangs)
    if not ok then
        return false, "not_now"
    end
    local out, ids = {}, {}
    for i, row in ipairs(rows) do
        local gang = Lookup.gang(row.identifier)
        ids[gang] = true
        out[i] = Wire.user.pack({ number = Lookup.number(row.identifier), name = row.name, gang = gang, kills = row.kills, all = row.all, rounds = row.rounds, deaths = row.deaths })
    end
    return { weapon = which, scope = scope == Boards.SCOPE.gang and scope or Boards.SCOPE.all, rows = out, gangs = Lookup.sides(ids) }
end

---@param number integer 0 is the own page
function Ranking.showPerson(playerId, number)
    local player = Config.FrameworkPlayer(playerId)
    local identifier = player and (number == 0 and player.identifier or Lookup.who(math.tointeger(number) or 0))
    if not identifier then
        return false, "not_now"
    elseif identifier ~= player.identifier and memory.stats.open == 2 and not Sides.council(playerId) then
        return false, "no_right"
    end
    local out = person(identifier)
    if not out then
        return false, "not_now"
    end
    if identifier == player.identifier and out.name == "" then
        out.name = player.name()
    end
    return out
end

--@ For other scripts

---@param name string of Boards.PERIODS, or nil for ever
---@return integer|nil
function Ranking.period(name)
    return name == nil and EVER or Boards.PERIOD[name]
end

---@return integer
function Ranking.count(limit)
    return math.max(1, math.min(memory.ranking.rows, math.tointeger(tonumber(limit)) or 10))
end

return Ranking
