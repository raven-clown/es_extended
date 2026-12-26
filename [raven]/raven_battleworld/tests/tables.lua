--@ What the queries of config.database.history.lua do, on the tables of tests/world.lua

local COUNTS <const> = { "matches", "wins", "losses", "mvps", "rounds", "kills", "deaths", "assists", "revives", "revived", "damage", "first", "clutch", "heads", "points" }

return function(W, step)
    local copy = W.copy

    local function has(list, value)
        for _, one in ipairs(list or {}) do
            if one == value then
                return true
            end
        end
        return false
    end

    local function within(scope, row)
        if row.state ~= 2 or scope.mode and scope.mode ~= row.mode or scope.arena and scope.arena ~= row.arena then
            return false
        end
        for _, day in ipairs(row.days) do
            if has(scope.days, day) then
                return true
            end
        end
        return false
    end

    ---@return table<string, table> sums of everybody
    local function sums(scope)
        local out = {}
        for id, row in ipairs(W.matches) do
            if within(scope, row) then
                for _, person in ipairs(W.people[id]) do
                    local sum = out[person.identifier]
                    if not sum then
                        sum = { identifier = person.identifier, best = 0 }
                        for _, name in ipairs(COUNTS) do
                            sum[name] = 0
                        end
                        out[person.identifier] = sum
                    end
                    sum.name = person.name
                    for _, name in ipairs(COUNTS) do
                        sum[name] = sum[name] + (tonumber(person[name]) or 0)
                    end
                    sum.matches, sum.best = sum.matches + 1, math.max(sum.best, person.best)
                    sum.wins, sum.losses, sum.mvps = sum.wins + (row.winner == person.side and 1 or 0), sum.losses + (row.winner == 3 - person.side and 1 or 0), sum.mvps + (person.mvp and 1 or 0)
                end
            end
        end
        return out
    end

    local function extra(stat, days, identifier)
        local sum = 0
        for _, line in ipairs(W.extra) do
            if line.stat == stat and line.identifier == identifier then
                for _, day in ipairs(line.days) do
                    sum = sum + (has(days, day) and line.amount or 0)
                end
            end
        end
        return sum
    end

    local function arms(scope, run)
        for id, row in ipairs(W.matches) do
            if within(scope, row) then
                for _, arm in ipairs(W.arms[id]) do
                    run(arm)
                end
            end
        end
    end

    local function sorted(map, key, most)
        local out = {}
        for _, row in pairs(map) do
            out[#out + 1] = row
        end
        table.sort(out, function(a, b)
            local x, y = key(a), key(b)
            return x > y or x == y and (a.identifier or a.weapon or a.gang) < (b.identifier or b.weapon or b.gang)
        end)
        return table.move(out, 1, math.min(#out, most or #out), 1, {})
    end

    local function short(row)
        local out = copy(row)
        out.people, out.arms = nil, nil
        return out
    end

    function Config.DatabaseHistory(filter, after, most)
        W.asked = (W.asked or 0) + 1
        return step(function()
            local out = {}
            for id = #W.matches, 1, -1 do
                local row, side = W.matches[id], nil
                for _, person in ipairs(filter.person and W.people[id] or {}) do
                    side = person.identifier == filter.person and person.side or side
                end
                if row.state == 2 and (not filter.person or side) and (not filter.gangs or has(filter.gangs, row.a) or has(filter.gangs, row.b))
                    and (not filter.with or has(filter.with, row.a) or has(filter.with, row.b)) and (not filter.code or row.code:sub(1, #filter.code) == filter.code)
                    and (not after or row.ended < after[1] or row.ended == after[1] and id < after[2]) and #out < most then
                    out[#out + 1] = short(row)
                    out[#out].side = side
                end
            end
            return out
        end)
    end

    function Config.DatabaseCount()
        return step(function()
            local count = 0
            for _, row in ipairs(W.matches) do
                count = count + (row.state == 2 and 1 or 0)
            end
            return count
        end)
    end

    function Config.DatabaseMatch(code)
        return step(function()
            for id, row in ipairs(W.matches) do
                if row.code == code and row.state == 2 then
                    local out = short(row)
                    out.creator, out.people, out.arms, out.fixes = row.creatorName, copy(W.people[id]), {}, {}
                    for _, arm in ipairs(W.arms[id]) do
                        if arm.kills > 0 then
                            out.arms[#out.arms + 1] = copy(arm)
                        end
                    end
                    for _, fix in ipairs(W.fixes) do
                        if fix.match == id then
                            out.fixes[#out.fixes + 1], out.waits = copy(fix), out.waits or fix.step == 1
                        end
                    end
                    return out
                end
            end
        end)
    end

    function Config.DatabaseAmend(match, change, by, reason, now)
        step(function()
            local row, turn = W.matches[match.id], #match.fixes + 1
            for _, fix in ipairs(W.fixes) do
                if fix.match == match.id and fix.turn == turn then
                    error("Duplicate entry", 0)
                end
            end
            if not row or row.scoreA ~= match.scoreA or row.scoreB ~= match.scoreB then
                error("the match changed", 0)
            end
            for _, name in ipairs({ "scoreA", "scoreB", "winner", "pointsA", "pointsB", "storyA", "storyB" }) do
                row[name] = change[name]
            end
            for _, person in ipairs(W.people[match.id]) do
                person.points = person.points + (person.side == 1 and change.moreA or change.moreB)
            end
            W.fixes[#W.fixes + 1] = {
                id = #W.fixes + 1, match = match.id, turn = turn, code = match.code, step = 1, identifier = by.identifier, name = by.name, reason = reason, beforeA = match.scoreA, beforeB = match.scoreB,
                a = change.scoreA, b = change.scoreB, moreA = change.moreA, moreB = change.moreB, storyMoreA = change.storyMoreA, storyMoreB = change.storyMoreB, at = now,
            }
        end)
    end

    function Config.DatabaseFixes()
        return step(function()
            local out = {}
            for _, fix in ipairs(W.fixes) do
                if fix.step == 1 and #out < 100 then
                    local row, one = W.matches[fix.match], copy(fix)
                    one.a, one.b, one.mode, one.story = row.a, row.b, row.mode, row.story
                    out[#out + 1] = one
                end
            end
            return out
        end)
    end

    function Config.DatabaseFixed(id, over)
        step(function()
            W.fixes[id].step, W.fixes[id].over = 0, copy(over or {})
        end)
    end

    function Config.DatabaseOver(id)
        return step(function()
            local out = {}
            for _, fix in ipairs(W.fixes) do
                if fix.match == id and fix.step == 0 then
                    out = copy(fix.over)
                end
            end
            return out
        end)
    end

    function Config.DatabaseSide(id, side)
        return step(function()
            local out = {}
            for _, person in ipairs(W.people[id]) do
                if person.side == side then
                    out[#out + 1] = person.identifier
                end
            end
            return out
        end)
    end

    function Config.DatabaseRanking(scope, by, least, more, most)
        W.asked = (W.asked or 0) + 1
        return step(function()
            local all, own = sums(scope), not BattleBoards.SORT[by]
            for who, sum in pairs(all) do
                sum.more = extra(own and by or more or "", scope.days, who)
                if sum.matches < least or own and sum.more == 0 then
                    all[who] = nil
                end
            end
            return sorted(all, function(sum)
                if own then
                    return sum.more
                elseif by == "points" then
                    return sum.points + sum.more
                elseif by == "kda" then
                    return (sum.kills + sum.assists) / math.max(1, sum.deaths)
                elseif by == "rate" then
                    return sum.wins / sum.matches
                end
                return sum[by]
            end, most)
        end)
    end

    function Config.DatabaseFavourites(who, scope)
        return step(function()
            local out, most = {}, {}
            arms(scope, function(arm)
                if has(who, arm.identifier) and arm.kills > (most[arm.identifier] or 0) then
                    most[arm.identifier], out[arm.identifier] = arm.kills, arm.weapon
                end
            end)
            return out
        end)
    end

    local function gangs(scope)
        local out = {}
        for _, row in ipairs(W.matches) do
            if within(scope, row) then
                for side, id in ipairs({ row.a, row.b }) do
                    if id > 0 then
                        local sum = out[id] or { gang = id, matches = 0, wins = 0, losses = 0, points = 0 }
                        out[id], sum.name = sum, side == 1 and row.nameA or row.nameB
                        sum.matches, sum.wins, sum.losses = sum.matches + 1, sum.wins + (row.winner == side and 1 or 0), sum.losses + (row.winner == 3 - side and 1 or 0)
                        sum.points = sum.points + (side == 1 and row.pointsA or row.pointsB)
                    end
                end
            end
        end
        return out
    end

    function Config.DatabaseGangs(scope, most)
        return step(function()
            return sorted(gangs(scope), function(sum)
                return sum.points
            end, most)
        end)
    end

    function Config.DatabaseGangSum(list)
        local sum = step(function()
            local out, all = { 0, 0, 0 }, gangs({ days = { 0 } })
            for _, id in ipairs(list) do
                if all[id] then
                    out = { out[1] + all[id].matches, out[2] + all[id].wins, out[3] + all[id].losses }
                end
            end
            return out
        end)
        return table.unpack(sum)
    end

    function Config.DatabaseWeapons(scope)
        return step(function()
            local out = {}
            arms(scope, function(arm)
                if arm.kills > 0 then
                    local sum = out[arm.weapon] or { weapon = arm.weapon, kills = 0, people = 0, seen = {} }
                    out[arm.weapon] = sum
                    sum.kills, sum.people, sum.seen[arm.identifier] = sum.kills + arm.kills, sum.people + (sum.seen[arm.identifier] and 0 or 1), true
                end
            end)
            return sorted(out, function(sum)
                return sum.kills
            end)
        end)
    end

    function Config.DatabaseWeapon(weapon, scope, only, most)
        return step(function()
            local out, all = {}, sums(scope)
            arms(scope, function(arm)
                if arm.weapon == weapon and (not only or has(only, arm.identifier)) then
                    local whole = all[arm.identifier]
                    local sum = out[arm.identifier] or { identifier = arm.identifier, name = whole.name, kills = 0, rounds = 0, deaths = 0, all = whole.kills }
                    out[arm.identifier] = sum
                    sum.kills, sum.rounds, sum.deaths = sum.kills + arm.kills, sum.rounds + arm.rounds, sum.deaths + arm.deaths
                end
            end)
            for who, sum in pairs(out) do
                if sum.kills == 0 then
                    out[who] = nil
                end
            end
            return sorted(out, function(sum)
                return sum.kills
            end, most)
        end)
    end

    function Config.DatabaseSum(identifier, scope)
        W.asked = (W.asked or 0) + 1
        return step(function()
            local out, people = { best = 0, name = "" }, 0
            for _, name in ipairs(COUNTS) do
                out[name] = 0
            end
            for who, sum in pairs(sums(scope)) do
                if not identifier or who == identifier then
                    people = people + 1
                    for _, name in ipairs(COUNTS) do
                        out[name] = out[name] + sum[name]
                    end
                    out.best, out.name = math.max(out.best, sum.best), sum.name
                end
            end
            out.people = people
            return out
        end)
    end

    function Config.DatabasePlaces(scope, least, more)
        W.placed = (W.placed or 0) + 1
        return step(function()
            local count, out = {}, {}
            for who, sum in pairs(sums(scope)) do
                if sum.matches >= least then
                    local points = sum.points + extra(more or "", scope.days, who)
                    count[points] = (count[points] or 0) + 1
                end
            end
            for points, people in pairs(count) do
                out[#out + 1] = { points, people }
            end
            return out
        end)
    end

    function Config.DatabaseLine(identifier, most)
        return step(function()
            local out = {}
            for id = #W.matches, 1, -1 do
                for _, person in ipairs(W.matches[id].state == 2 and #out < most and W.people[id] or {}) do
                    if person.identifier == identifier then
                        local row = short(W.matches[id])
                        for _, name in ipairs({ "side", "kills", "deaths", "assists", "revives", "damage", "mvp" }) do
                            row[name] = person[name]
                        end
                        row.arms = {}
                        for _, arm in ipairs(W.arms[id]) do
                            if arm.identifier == identifier and arm.kills > 0 then
                                row.arms[#row.arms + 1] = { arm.weapon, arm.kills }
                            end
                        end
                        out[#out + 1] = row
                    end
                end
            end
            return out
        end)
    end

    function Config.DatabaseFoes(identifier)
        return step(function()
            local out, names = {}, {}
            local counts = { killed = {}, by = {} }
            for id, row in ipairs(W.matches) do
                for _, person in ipairs(row.state == 2 and W.people[id] or {}) do
                    names[person.identifier] = person.name
                    if person.identifier == identifier and person.best > 0 and (not out.round or person.best >= out.round.kills) then
                        out.round = { kills = person.best, arena = row.arena, ended = row.ended }
                    end
                end
                for _, kill in ipairs(row.state == 2 and W.kills[id] or {}) do
                    if kill.killer == identifier then
                        counts.killed[kill.victim] = (counts.killed[kill.victim] or 0) + 1
                    elseif kill.victim == identifier and kill.killer then
                        counts.by[kill.killer] = (counts.by[kill.killer] or 0) + 1
                    end
                end
            end
            for name, list in pairs(counts) do
                for who, count in pairs(list) do
                    if not out[name] or count > out[name].count then
                        out[name] = { identifier = who, name = names[who] or "", count = count }
                    end
                end
            end
            return out
        end)
    end

    function Config.DatabaseArms(identifier, scope)
        return step(function()
            local out = {}
            arms(scope, function(arm)
                if arm.identifier == identifier then
                    local sum = out[arm.weapon] or { weapon = arm.weapon, matches = 0, rounds = 0, kills = 0, deaths = 0, damage = 0, heads = 0 }
                    out[arm.weapon], sum.matches = sum, sum.matches + 1
                    for _, name in ipairs({ "rounds", "kills", "deaths", "damage", "heads" }) do
                        sum[name] = sum[name] + arm[name]
                    end
                end
            end)
            return sorted(out, function(sum)
                return sum.kills
            end)
        end)
    end

    function Config.DatabaseCounted(stat, identifier, ref)
        return step(function()
            for _, line in ipairs(W.extra) do
                if line.stat == stat and line.identifier == identifier and line.ref == ref then
                    return true
                end
            end
            return false
        end)
    end

    function Config.DatabaseExtra(row)
        step(function()
            for _, line in ipairs(W.extra) do
                assert(not row.ref or line.ref ~= row.ref or line.stat ~= row.stat or line.identifier ~= row.identifier, "duplicate entry")
            end
            W.extra[#W.extra + 1] = copy(row)
        end)
    end

    function Config.DatabaseExtras(identifier, days)
        return step(function()
            local out = {}
            for _, line in ipairs(W.extra) do
                if line.identifier == identifier then
                    out[line.stat] = extra(line.stat, days, identifier)
                end
            end
            return out
        end)
    end
end
