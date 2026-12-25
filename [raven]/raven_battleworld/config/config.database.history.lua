--@ The questions about matches that are over: history, rankings, numbers of one person, corrected results, and what other scripts add.
--@ Change a query here to use other tables or columns

local tools <const> = Config.DatabaseTools
local ask <const>, int <const>, places <const>, many <const> = tools.ask, tools.int, tools.places, tools.many
local T <const> = tools.tables

local function text(value)
    return value ~= nil and tostring(value) or ""
end

--@ The days, the mode and the arena as a condition
---@param scope table { days = integer[], mode = integer|nil, arena = string|nil }
---@return string condition, any[] values
local function within(scope)
    local where, values = ("`day` IN (%s)"):format(places(scope.days)), table.move(scope.days, 1, #scope.days, 1, {})
    if scope.mode then
        where, values[#values + 1] = where .. " AND `mode` = ?", scope.mode
    end
    if scope.arena then
        where, values[#values + 1] = where .. " AND `arena` = ?", scope.arena
    end
    return where, values
end

local function append(values, list)
    for _, value in ipairs(list) do
        values[#values + 1] = value
    end
    return values
end

--@ History

local SHORT <const> = "m.`id`, m.`code`, m.`mode`, m.`arena`, m.`size`, m.`a`, m.`b`, m.`name_a`, m.`name_b`, m.`score_a`, m.`score_b`, m.`winner`, m.`started`, m.`ended`"

local function short(row)
    return {
        id = int(row.id), code = row.code, mode = int(row.mode), arena = row.arena, size = int(row.size), a = int(row.a), b = int(row.b), nameA = row.name_a, nameB = row.name_b,
        scoreA = int(row.score_a), scoreB = int(row.score_b), winner = int(row.winner), started = int(row.started), ended = int(row.ended),
    }
end

--@ Matches that are over, newest first
---@param filter table { person = identifier, gangs = integer[], with = integer[] one of these gangs as well, code = beginning of a code }, all of them have to fit. An empty list of gangs fits nothing
---@param after table|nil { ended, id } of the last one the page has
---@return table[] { id, code, mode, arena, size, a, b, nameA, nameB, scoreA, scoreB, winner, started, ended, side }, side only for a person
function Config.DatabaseHistory(filter, after, most)
    if filter.gangs and #filter.gangs == 0 then
        return {}
    end
    local function part(side)
        local from, where, values = ("`%s` m"):format(T.matches), { "m.`state` = 2" }, {}
        local ended = "m.`ended`"
        if filter.person then
            from = ("`%s` p JOIN `%s` m ON m.`id` = p.`match`"):format(T.people, T.matches)
            where[#where + 1], values[#values + 1] = "p.`identifier` = ?", filter.person
            ended = "p.`ended`"
        end
        if filter.code then
            where[#where + 1], values[#values + 1] = "m.`code` LIKE ?", filter.code .. "%"
        end
        if side then
            where[#where + 1] = ("m.`%s` IN (%s)"):format(side, places(filter.gangs))
            append(values, filter.gangs)
        end
        if filter.with then
            where[#where + 1] = ("(m.`a` IN (%s) OR m.`b` IN (%s))"):format(places(filter.with), places(filter.with))
            append(append(values, filter.with), filter.with)
        end
        if after then
            where[#where + 1] = ("(%s < ? OR %s = ? AND m.`id` < ?)"):format(ended, ended)
            append(values, { after[1], after[1], after[2] })
        end
        values[#values + 1] = most
        return ("SELECT %s, %s AS `side` FROM %s WHERE %s ORDER BY %s DESC, m.`id` DESC LIMIT ?"):format(SHORT, filter.person and "p.`side`" or "0", from, table.concat(where, " AND "), ended), values
    end
    local query, values
    if filter.gangs then
        --@ One after the other, so each half has its own index
        local first, one = part("a")
        local second, two = part("b")
        query, values = ("(%s) UNION (%s) ORDER BY `ended` DESC, `id` DESC LIMIT ?"):format(first, second), append(one, two)
        values[#values + 1] = most
    else
        query, values = part()
    end
    local out = {}
    for i, row in ipairs(ask("query", query, values) or {}) do
        out[i] = short(row)
        out[i].side = filter.person and int(row.side) or nil
    end
    return out
end

---@return integer how many matches are over
function Config.DatabaseCount()
    return int(ask("scalar", ("SELECT COUNT(*) FROM `%s` WHERE `state` = 2"):format(T.matches)))
end

--@ Everything about one match
---@return table|nil { ..., need, walkover, rounds, pointsA, pointsB, ranked, story, storyA, storyB, worth, step, creator, people = { ... }, arms = { ... }, fixes = { ... } }
function Config.DatabaseMatch(code)
    local row = ask("single", ("SELECT * FROM `%s` WHERE `code` = ? AND `state` = 2"):format(T.matches), { code })
    if not row then
        return nil
    end
    local out = short(row)
    local ok, rounds = pcall(json.decode, text(row.rounds))
    out.need, out.walkover, out.rounds, out.step = int(row.need), int(row.walkover) == 1, ok and type(rounds) == "table" and rounds or {}, int(row.step)
    out.pointsA, out.pointsB, out.ranked = int(row.points_a), int(row.points_b), int(row.ranked) == 1
    out.story, out.storyA, out.storyB, out.worth, out.creator = int(row.story), int(row.story_a), int(row.story_b), text(row.worth), row.creator_name
    out.people, out.arms, out.fixes = {}, {}, {}
    for i, p in ipairs(ask("query", ("SELECT * FROM `%s` WHERE `match` = ?"):format(T.people), { out.id }) or {}) do
        out.people[i] = {
            identifier = p.identifier, name = p.name, side = int(p.side), rounds = int(p.rounds), kills = int(p.kills), deaths = int(p.deaths), assists = int(p.assists), revives = int(p.revives),
            damage = int(p.damage), mvp = int(p.mvp) == 1, points = int(p.points),
        }
    end
    for i, w in ipairs(ask("query", ("SELECT `identifier`, `weapon`, `kills` FROM `%s` WHERE `match` = ? AND `kills` > 0 ORDER BY `kills` DESC, `weapon`"):format(T.arms), { out.id }) or {}) do
        out.arms[i] = { identifier = w.identifier, weapon = w.weapon, kills = int(w.kills) }
    end
    for i, f in ipairs(ask("query", ("SELECT * FROM `%s` WHERE `match` = ? ORDER BY `id`"):format(T.fixes), { out.id }) or {}) do
        --@ Its points are still on their way
        out.waits = out.waits or int(f.step) == 1
        out.fixes[i] = { name = f.name, reason = f.reason, beforeA = int(f.before_a), beforeB = int(f.before_b), a = int(f.score_a), b = int(f.score_b), at = int(f.at) }
    end
    return out
end

--@ Another result for a match that is over: the match, its people, and every sum it is part of. All of it or nothing. The points are
--@ still owed afterwards, see Config.DatabaseFixes. A match has each number of a correction once, so one that was already written under
--@ this number fails here and changes nothing
---@param match table from Config.DatabaseMatch, with days = numbers its sums are kept under
---@param change table from BattleBoards.amend
---@param by table { identifier, name }
function Config.DatabaseAmend(match, change, by, reason, now)
    local turn = #match.fixes + 1
    --@ Nothing is counted for a match that was deleted a moment ago
    local there = ("EXISTS (SELECT 1 FROM `%s` WHERE `match` = %d AND `turn` = %d)"):format(T.fixes, match.id, turn)
    local queries = {
        {
            query = ([[
                INSERT INTO `%s` (`match`, `code`, `turn`, `step`, `identifier`, `name`, `reason`, `before_a`, `before_b`, `score_a`, `score_b`, `points_a`, `points_b`, `story_a`, `story_b`, `at`)
                SELECT `id`, `code`, ?, 1, ?, ?, ?, `score_a`, `score_b`, ?, ?, ?, ?, ?, ?, ? FROM `%s` WHERE `id` = ? AND `score_a` = ? AND `score_b` = ?
            ]]):format(T.fixes, T.matches),
            values = {
                turn, by.identifier, by.name, reason, change.scoreA, change.scoreB, change.moreA, change.moreB, change.storyMoreA, change.storyMoreB, now, match.id, match.scoreA, match.scoreB,
            },
        },
        {
            query = ("UPDATE `%s` SET `score_a` = ?, `score_b` = ?, `winner` = ?, `points_a` = ?, `points_b` = ?, `story_a` = ?, `story_b` = ? WHERE `id` = ? AND %s"):format(T.matches, there),
            values = { change.scoreA, change.scoreB, change.winner, change.pointsA, change.pointsB, change.storyA, change.storyB, match.id },
        },
    }
    for side = 1, 2 do
        local more, wins, losses = side == 1 and change.moreA or change.moreB, change.wins[side], change.losses[side]
        local list, gang = {}, side == 1 and match.a or match.b
        for _, person in ipairs(match.people) do
            if person.side == side then
                list[#list + 1] = person.identifier
            end
        end
        if #list > 0 then
            if more ~= 0 then
                queries[#queries + 1] = { query = ("UPDATE `%s` SET `points` = `points` + ? WHERE `match` = ? AND `side` = ? AND %s"):format(T.people, there), values = { more, match.id, side } }
            end
            queries[#queries + 1] = {
                query = ([[
                    UPDATE `%s` SET `points` = `points` + ?, `wins` = GREATEST(0, CAST(`wins` AS SIGNED) + ?), `losses` = GREATEST(0, CAST(`losses` AS SIGNED) + ?)
                    WHERE `identifier` IN (%s) AND `day` IN (%s) AND `mode` = ? AND `arena` = ? AND %s
                ]]):format(T.days, places(list), places(match.days), there),
                values = append(append(append({ more, wins, losses }, list), match.days), { match.mode, match.arena }),
            }
        end
        if gang > 0 then
            queries[#queries + 1] = {
                query = ([[
                    UPDATE `%s` SET `points` = `points` + ?, `wins` = GREATEST(0, CAST(`wins` AS SIGNED) + ?), `losses` = GREATEST(0, CAST(`losses` AS SIGNED) + ?)
                    WHERE `gang` = ? AND `day` IN (%s) AND `mode` = ? AND `arena` = ? AND %s
                ]]):format(T.gangs, places(match.days), there),
                values = append(append({ more, wins, losses, gang }, match.days), { match.mode, match.arena }),
            }
        end
    end
    if ask("transaction", queries) ~= true then
        error("the result could not be corrected", 0)
    elseif not ask("scalar", ("SELECT 1 FROM `%s` WHERE `match` = ? AND `turn` = ?"):format(T.fixes), { match.id, turn }) then
        error("the match changed in the meantime", 0)
    end
end

--@ Corrected results whose points nobody got or lost yet, 100 at a time
---@return table[] { id, match, code, mode, a, b, moreA, moreB, story, storyMoreA, storyMoreB }
function Config.DatabaseFixes()
    local out = {}
    local rows = ask("query", ([[
        SELECT f.`id`, f.`match`, f.`code`, f.`points_a`, f.`points_b`, f.`story_a`, f.`story_b`, m.`mode`, m.`a`, m.`b`, m.`story` FROM `%s` f JOIN `%s` m ON m.`id` = f.`match`
        WHERE f.`step` = 1 ORDER BY f.`id` LIMIT 100
    ]]):format(T.fixes, T.matches))
    for i, row in ipairs(rows or {}) do
        out[i] = {
            id = int(row.id), match = int(row.match), code = row.code, mode = int(row.mode), a = int(row.a), b = int(row.b), moreA = int(row.points_a), moreB = int(row.points_b),
            story = int(row.story), storyMoreA = int(row.story_a), storyMoreB = int(row.story_b),
        }
    end
    return out
end

--@ A correction is paid
---@param over table<string, integer> what somebody still has too much of this match, because it could not be taken from them
function Config.DatabaseFixed(id, over)
    ask("update", ("UPDATE `%s` SET `step` = 0, `over` = ? WHERE `id` = ?"):format(T.fixes), { next(over) and json.encode(over) or "", id })
end

---@return table<string, integer> what the last paid correction of a match left
function Config.DatabaseOver(match)
    local raw = text(ask("scalar", ("SELECT `over` FROM `%s` WHERE `match` = ? AND `step` = 0 ORDER BY `turn` DESC LIMIT 1"):format(T.fixes), { match }))
    if raw == "" then
        return {}
    end
    local out = json.decode(raw)
    for who, amount in pairs(out) do
        out[who] = int(amount)
    end
    return out
end

---@return string[] identifiers of one side of a match
function Config.DatabaseSide(id, side)
    local out = {}
    for i, row in ipairs(ask("query", ("SELECT `identifier` FROM `%s` WHERE `match` = ? AND `side` = ?"):format(T.people), { id, side }) or {}) do
        out[i] = row.identifier
    end
    return out
end

--@ Rankings

local COUNTS <const> = { "matches", "wins", "losses", "mvps", "rounds", "kills", "deaths", "assists", "revives", "revived", "damage", "first", "clutch", "heads", "points" }
local SUMMED <const> = (function()
    local out = {}
    for i, name in ipairs(COUNTS) do
        out[i] = ("SUM(`%s`) AS `%s`"):format(name, name)
    end
    return table.concat(out, ", ")
end)()

local function counts(row)
    local out = {}
    for _, name in ipairs(COUNTS) do
        out[name] = int(row and row[name])
    end
    return out
end

--@ How players are sorted, everything else by the name of a number a script registered
local SORTED <const> = {
    points = "d.`points` + COALESCE(s.`amount`, 0) DESC, d.`wins` DESC",
    kda = "(d.`kills` + d.`assists`) / GREATEST(1, d.`deaths`) DESC, d.`kills` DESC",
    kills = "d.`kills` DESC, d.`deaths`",
    rate = "d.`wins` / GREATEST(1, d.`matches`) DESC, d.`wins` DESC",
    revives = "d.`revives` DESC, d.`matches`",
    mvps = "d.`mvps` DESC, d.`matches`",
}

---@param scope table { days, mode, arena }
---@param by string one of points, kda, kills, rate, revives, mvps, or a registered number
---@param least integer matches somebody needs
---@param extra string|nil the number of other scripts that is added to the points
---@return table[] { identifier, name, matches, wins, ..., points, more = what other scripts added }
function Config.DatabaseRanking(scope, by, least, extra, most)
    local where, values = within(scope)
    local own = SORTED[by] == nil
    values[#values + 1] = least
    values[#values + 1] = own and by or extra or ""
    append(values, scope.days)
    values[#values + 1] = most
    local rows = ask("query", ([[
        SELECT d.*, COALESCE(s.`amount`, 0) AS `more` FROM (SELECT `identifier`, MAX(`name`) AS `name`, %s FROM `%s` WHERE %s GROUP BY `identifier` HAVING SUM(`matches`) >= ?) d
        %s JOIN (SELECT `identifier`, SUM(`amount`) AS `amount` FROM `%s` WHERE `stat` = ? AND `day` IN (%s) GROUP BY `identifier`) s ON s.`identifier` = d.`identifier`
        ORDER BY %s, d.`identifier` LIMIT ?
    ]]):format(SUMMED, T.days, where, own and "INNER" or "LEFT", T.sums, places(scope.days), SORTED[by] or "s.`amount` DESC"), values)
    local out = {}
    for i, row in ipairs(rows or {}) do
        out[i] = counts(row)
        out[i].identifier, out[i].name, out[i].more = row.identifier, row.name, int(row.more)
    end
    return out
end

--@ The weapon each of them killed most with
---@param identifiers string[]
---@return table<string, string>
function Config.DatabaseFavourites(identifiers, scope)
    local out, most = {}, {}
    if #identifiers == 0 then
        return out
    end
    local where, values = within(scope)
    append(values, identifiers)
    local rows = ask("query", ("SELECT `identifier`, `weapon`, SUM(`kills`) AS `kills` FROM `%s` WHERE %s AND `identifier` IN (%s) GROUP BY `identifier`, `weapon` HAVING SUM(`kills`) > 0"):format(T.weapons, where, places(identifiers)), values)
    for _, row in ipairs(rows or {}) do
        local kills = int(row.kills)
        if kills > (most[row.identifier] or 0) then
            most[row.identifier], out[row.identifier] = kills, row.weapon
        end
    end
    return out
end

---@return table[] { gang, name, matches, wins, losses, points }
function Config.DatabaseGangs(scope, most)
    local where, values = within(scope)
    values[#values + 1] = most
    local out = {}
    local rows = ask("query", ([[
        SELECT `gang`, MAX(`name`) AS `name`, SUM(`matches`) AS `matches`, SUM(`wins`) AS `wins`, SUM(`losses`) AS `losses`, SUM(`points`) AS `points` FROM `%s` WHERE %s
        GROUP BY `gang` ORDER BY SUM(`points`) DESC, SUM(`wins`) DESC, `gang` LIMIT ?
    ]]):format(T.gangs, where), values)
    for i, row in ipairs(rows or {}) do
        out[i] = { gang = int(row.gang), name = row.name, matches = int(row.matches), wins = int(row.wins), losses = int(row.losses), points = int(row.points) }
    end
    return out
end

---@param gangs integer[]
---@return integer matches, integer wins, integer losses of them together
function Config.DatabaseGangSum(gangs)
    if #gangs == 0 then
        return 0, 0, 0
    end
    local row = ask("single", ("SELECT SUM(`matches`) AS `matches`, SUM(`wins`) AS `wins`, SUM(`losses`) AS `losses` FROM `%s` WHERE `day` = 0 AND `gang` IN (%s)"):format(T.gangs, places(gangs)), gangs)
    return int(row and row.matches), int(row and row.wins), int(row and row.losses)
end

--@ Every weapon somebody killed with, or was killed by
---@return table[] { weapon, kills, people } most kills first
function Config.DatabaseWeapons(scope)
    local where, values = within(scope)
    local out = {}
    local rows = ask("query", ("SELECT `weapon`, SUM(`kills`) AS `kills`, COUNT(DISTINCT `identifier`) AS `people` FROM `%s` WHERE %s AND `kills` > 0 GROUP BY `weapon` ORDER BY SUM(`kills`) DESC, `weapon` LIMIT 200"):format(T.weapons, where), values)
    for i, row in ipairs(rows or {}) do
        out[i] = { weapon = row.weapon, kills = int(row.kills), people = int(row.people) }
    end
    return out
end

--@ Who kills most with one weapon
---@param only string[]|nil only these people
---@return table[] { identifier, name, kills, rounds, deaths, all = kills with every weapon }
function Config.DatabaseWeapon(weapon, scope, only, most)
    if only and #only == 0 then
        return {}
    end
    local where, values = within(scope)
    table.insert(values, 1, weapon)
    local people = ""
    if only then
        people = (" AND `identifier` IN (%s)"):format(places(only))
        append(values, only)
    end
    values[#values + 1] = most
    local rows = ask("query", ([[
        SELECT `identifier`, SUM(`kills`) AS `kills`, SUM(`rounds`) AS `rounds`, SUM(`deaths`) AS `deaths` FROM `%s` WHERE `weapon` = ? AND %s%s
        GROUP BY `identifier` HAVING SUM(`kills`) > 0 ORDER BY SUM(`kills`) DESC, `identifier` LIMIT ?
    ]]):format(T.weapons, where, people), values) or {}
    if #rows == 0 then
        return {}
    end
    local names, list = {}, {}
    for i, row in ipairs(rows) do
        list[i] = row.identifier
    end
    where, values = within(scope)
    append(values, list)
    for _, row in ipairs(ask("query", ("SELECT `identifier`, MAX(`name`) AS `name`, SUM(`kills`) AS `kills` FROM `%s` WHERE %s AND `identifier` IN (%s) GROUP BY `identifier`"):format(T.days, where, places(list)), values) or {}) do
        names[row.identifier] = row
    end
    local out = {}
    for i, row in ipairs(rows) do
        local whole = names[row.identifier]
        out[i] = { identifier = row.identifier, name = whole and whole.name or "", kills = int(row.kills), rounds = int(row.rounds), deaths = int(row.deaths), all = int(whole and whole.kills) }
    end
    return out
end

--@ One person

---@param identifier string|nil nil for everybody together
---@return table { matches, wins, losses, mvps, rounds, kills, deaths, assists, revives, revived, damage, first, clutch, heads, points, best, people, name }
function Config.DatabaseSum(identifier, scope)
    local where, values = within(scope)
    if identifier then
        where, values[#values + 1] = where .. " AND `identifier` = ?", identifier
    end
    local row = ask("single", ("SELECT %s, MAX(`best`) AS `best`, MAX(`name`) AS `name`, COUNT(DISTINCT `identifier`) AS `people` FROM `%s` WHERE %s"):format(SUMMED, T.days, where), values)
    local out = counts(row)
    out.best, out.people, out.name = int(row and row.best), int(row and row.people), text(row and row.name)
    return out
end

--@ How many people of the ranking have how many points. One question for the places of everybody
---@param extra string|nil the number of other scripts that is added to the points
---@return table[] { points, people }
function Config.DatabasePlaces(scope, least, extra)
    local where, values = within(scope)
    values[#values + 1] = least
    values[#values + 1] = extra or ""
    append(values, scope.days)
    local out = {}
    local rows = ask("query", ([[
        SELECT d.`points` + COALESCE(s.`amount`, 0) AS `points`, COUNT(*) AS `people`
        FROM (SELECT `identifier`, SUM(`points`) AS `points` FROM `%s` WHERE %s GROUP BY `identifier` HAVING SUM(`matches`) >= ?) d
        LEFT JOIN (SELECT `identifier`, SUM(`amount`) AS `amount` FROM `%s` WHERE `stat` = ? AND `day` IN (%s) GROUP BY `identifier`) s ON s.`identifier` = d.`identifier` GROUP BY 1
    ]]):format(T.days, where, T.sums, places(scope.days)), values)
    for i, row in ipairs(rows or {}) do
        out[i] = { int(row.points), int(row.people) }
    end
    return out
end

--@ The last matches of somebody, newest first
---@return table[] { ..., side, kills, deaths, assists, revives, damage, mvp, arms = { { weapon, kills } } }
function Config.DatabaseLine(identifier, most)
    local rows = ask("query", ([[
        SELECT %s, p.`side`, p.`kills`, p.`deaths`, p.`assists`, p.`revives`, p.`damage`, p.`mvp` FROM `%s` p JOIN `%s` m ON m.`id` = p.`match` WHERE p.`identifier` = ?
        ORDER BY p.`ended` DESC, p.`match` DESC LIMIT ?
    ]]):format(SHORT, T.people, T.matches), { identifier, most }) or {}
    local out, byId, ids = {}, {}, {}
    for i, row in ipairs(rows) do
        out[i] = short(row)
        for _, name in ipairs({ "side", "kills", "deaths", "assists", "revives", "damage" }) do
            out[i][name] = int(row[name])
        end
        out[i].mvp, out[i].arms = int(row.mvp) == 1, {}
        byId[out[i].id], ids[i] = out[i], out[i].id
    end
    if #ids > 0 then
        local list = ask("query", ("SELECT `match`, `weapon`, `kills` FROM `%s` WHERE `match` IN (%s) AND `identifier` = ? AND `kills` > 0 ORDER BY `kills` DESC, `weapon`"):format(T.arms, places(ids)), append(append({}, ids), { identifier }))
        for _, row in ipairs(list or {}) do
            local arms = byId[int(row.match)].arms
            arms[#arms + 1] = { row.weapon, int(row.kills) }
        end
    end
    return out
end

--@ Whom somebody killed most, who killed them most, and their best round
---@return table { killed = { identifier, name, count }, by = the same, round = { kills, arena, ended } }, nil for what never happened
function Config.DatabaseFoes(identifier)
    local out = {}
    for name, pair in pairs({ killed = { "killer", "victim" }, by = { "victim", "killer" } }) do
        local row = ask("single", ("SELECT `%s` AS `other`, COUNT(*) AS `count` FROM `%s` WHERE `%s` = ? AND `%s` <> '' GROUP BY `%s` ORDER BY COUNT(*) DESC, `%s` LIMIT 1"):format(pair[2], T.kills, pair[1], pair[2], pair[2], pair[2]), { identifier })
        if row then
            local who = ask("scalar", ("SELECT `name` FROM `%s` WHERE `identifier` = ? AND `day` = 0 LIMIT 1"):format(T.days), { row.other })
            out[name] = { identifier = row.other, name = text(who), count = int(row.count) }
        end
    end
    local row = ask("single", ([[
        SELECT p.`best`, m.`arena`, m.`ended` FROM `%s` p JOIN `%s` m ON m.`id` = p.`match` WHERE p.`identifier` = ? AND p.`best` > 0 ORDER BY p.`best` DESC, p.`ended` DESC LIMIT 1
    ]]):format(T.people, T.matches), { identifier })
    out.round = row and { kills = int(row.best), arena = row.arena, ended = int(row.ended) } or nil
    return out
end

---@return table[] { weapon, rounds, kills, deaths, damage, heads, matches } most kills first
function Config.DatabaseArms(identifier, scope)
    local where, values = within(scope)
    values[#values + 1] = identifier
    local out = {}
    local rows = ask("query", ([[
        SELECT `weapon`, SUM(`matches`) AS `matches`, SUM(`rounds`) AS `rounds`, SUM(`kills`) AS `kills`, SUM(`deaths`) AS `deaths`, SUM(`damage`) AS `damage`, SUM(`heads`) AS `heads` FROM `%s`
        WHERE %s AND `identifier` = ? GROUP BY `weapon` ORDER BY SUM(`kills`) DESC, SUM(`damage`) DESC, `weapon`
    ]]):format(T.weapons, where), values)
    for i, row in ipairs(rows or {}) do
        out[i] = {
            weapon = row.weapon, matches = int(row.matches), rounds = int(row.rounds), kills = int(row.kills), deaths = int(row.deaths), damage = int(row.damage), heads = int(row.heads),
        }
    end
    return out
end

--@ What other scripts add

---@return boolean
function Config.DatabaseCounted(stat, identifier, ref)
    return ask("scalar", ("SELECT 1 FROM `%s` WHERE `stat` = ? AND `identifier` = ? AND `ref` = ?"):format(T.extra), { stat, identifier, ref }) ~= nil
end

--@ The same ref for the same person and number a second time fails, and nothing of it is written
---@param row table { stat, identifier, amount, reason, ref, by, at, days }
function Config.DatabaseExtra(row)
    local queries = {
        {
            query = ("INSERT INTO `%s` (`stat`, `identifier`, `amount`, `reason`, `ref`, `by`, `at`) VALUES (?, ?, ?, ?, ?, ?, ?)"):format(T.extra),
            values = { row.stat, row.identifier, row.amount, row.reason, row.ref, row.by, row.at },
        },
    }
    --@ A NULL in the middle of a list is easy to lose, so a row without a number of its own does not name the column
    if not row.ref then
        queries[1] = {
            query = ("INSERT INTO `%s` (`stat`, `identifier`, `amount`, `reason`, `by`, `at`) VALUES (?, ?, ?, ?, ?, ?)"):format(T.extra),
            values = { row.stat, row.identifier, row.amount, row.reason, row.by, row.at },
        }
    end
    local rows = {}
    for i, day in ipairs(row.days) do
        rows[i] = { row.stat, day, row.identifier, row.amount }
    end
    local marks, values = many(rows, 4)
    queries[2] = { query = ("INSERT INTO `%s` (`stat`, `day`, `identifier`, `amount`) VALUES %s ON DUPLICATE KEY UPDATE `amount` = `amount` + VALUES(`amount`)"):format(T.sums, marks), values = values }
    if ask("transaction", queries) ~= true then
        error("the points could not be written", 0)
    end
end

---@return table<string, integer> by the name of the number
function Config.DatabaseExtras(identifier, days)
    local out = {}
    for _, row in ipairs(ask("query", ("SELECT `stat`, SUM(`amount`) AS `amount` FROM `%s` WHERE `identifier` = ? AND `day` IN (%s) GROUP BY `stat`"):format(T.sums, places(days)), append({ identifier }, days)) or {}) do
        out[row.stat] = int(row.amount)
    end
    return out
end
