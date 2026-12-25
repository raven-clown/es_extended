BattleArchive = {}

--@ Matches that are over: the list, one of them with everything, and putting a result right

local Archive, Book, Records, Lookup, Points, Wire = BattleArchive, BattleBook, BattleRecords, BattleLookup, BattlePoints, BattleWire
local Boards, Sides, Rules = BattleBoards, BattleSides, BattleRules

local features <const>, settings <const>, memory <const> = Book.features, Book.settings, Book.settings.memory
--@ Weapons of one person in the detail of a match
local ARMS <const> = 4

--@ { [code] = true } while a result is being put right
local fixing = {}

local function pastOf(match)
    return Wire.past.pack({
        code = match.code, mode = match.mode, arena = Lookup.arena(match.arena), size = match.size, a = Lookup.side(match.a, match.nameA, 1), b = Lookup.side(match.b, match.nameB, 2),
        scoreA = match.scoreA, scoreB = match.scoreB, winner = match.winner, ended = match.ended, side = match.side, id = match.id,
    })
end

---@return integer[] ids of gangs with this in their name
local function named(name)
    local out = {}
    for id, gang in pairs(Lookup.gangs()) do
        if gang.name:lower():find(name, 1, true) or gang.tag:lower() == name then
            out[#out + 1] = id
        end
    end
    return out
end

local function newer(a, b)
    return a.ended ~= b.ended and a.ended > b.ended or a.ended == b.ended and a.id > b.id
end

--@ A search is a code or a name, whatever finds something
local function search(filter, text, after, most)
    local code, name = Boards.search(text)
    if not name then
        return Config.DatabaseHistory(filter, after, most)
    end
    local lists, gangs = {}, named(name)
    if #gangs > 0 then
        lists[1] = Config.DatabaseHistory({ person = filter.person, gangs = filter.gangs or not filter.person and gangs or nil, with = (filter.gangs or filter.person) and gangs or nil }, after, most)
    end
    if code then
        lists[#lists + 1] = Config.DatabaseHistory({ person = filter.person, gangs = filter.gangs, code = code }, after, most)
    end
    local out, seen = {}, {}
    for _, list in ipairs(lists) do
        for _, match in ipairs(list) do
            if not seen[match.id] then
                seen[match.id], out[#out + 1] = true, match
            end
        end
    end
    table.sort(out, newer)
    return table.move(out, 1, math.min(#out, most), 1, {})
end

--@ The list of the page
---@param scope integer of Boards.SCOPE
---@param text string|nil what they search for
---@param after table|nil { ended, id } of the last one they have
function Archive.show(playerId, scope, text, after)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false
    end
    local filter, gangs = {}, nil
    if scope == Boards.SCOPE.own then
        filter.person = player.identifier
    elseif scope == Boards.SCOPE.gang then
        gangs = {}
        for id in pairs(Config.Gang.of(playerId).gangs) do
            gangs[#gangs + 1] = id
        end
        filter.gangs = gangs
    end
    after = type(after) == "table" and math.tointeger(after[1]) and math.tointeger(after[2]) and { math.tointeger(after[1]), math.tointeger(after[2]) } or nil
    local ok, list = Records.try("the history could not be read", search, filter, text, after, memory.page + 1)
    if not ok then
        return false, "not_now"
    end
    local out = { scope = scope, rows = {}, more = #list > memory.page, next = after ~= nil }
    for i = 1, math.min(#list, memory.page) do
        out.rows[i] = pastOf(list[i])
    end
    if not after then
        if filter.person then
            local fine, sum = BattleRanking.sum(filter.person, Boards.PERIOD.ever)
            out.matches, out.wins, out.losses = fine and sum.matches or 0, fine and sum.wins or 0, fine and sum.losses or 0
        elseif gangs then
            table.sort(gangs)
            local fine, sum = Lookup.keep("sum of gangs " .. table.concat(gangs, "+"), function()
                return { Config.DatabaseGangSum(gangs) }
            end)
            out.matches, out.wins, out.losses = fine and sum[1] or 0, fine and sum[2] or 0, fine and sum[3] or 0
        else
            local fine, count = Lookup.keep("all matches", Config.DatabaseCount)
            out.matches = fine and count or 0
        end
    end
    return out
end

--@ May they put the result of this match right
---@return boolean may, string|nil why
local function decides(playerId, match)
    if not features.results or not Sides.council(playerId) then
        return false, "no_right"
    end
    local player = Config.FrameworkPlayer(playerId)
    for _, person in ipairs(match.people) do
        if player and person.identifier == player.identifier and not Sides.above(playerId) then
            return false, "own_match"
        end
    end
    return Sides.neutral(playerId, { mode = match.mode, a = match.a, b = match.b })
end

local function read(code)
    code = BattleCode.read(code)
    if not code then
        return nil, "no_match"
    end
    local ok, match = Records.try("a match could not be read", Config.DatabaseMatch, code)
    return ok and match or nil, ok and "no_match" or "not_now"
end

--@ One match with everything
function Archive.showMatch(playerId, code)
    local match, why = read(code)
    if not match then
        return false, why
    end
    local arms, people = {}, {}
    for _, arm in ipairs(match.arms) do
        local list = arms[arm.identifier] or {}
        arms[arm.identifier] = list
        if #list < ARMS then
            list[#list + 1] = { Lookup.weapon(arm.weapon), arm.kills }
        end
    end
    table.sort(match.people, function(a, b)
        if a.kills ~= b.kills then
            return a.kills > b.kills
        elseif a.deaths ~= b.deaths then
            return a.deaths < b.deaths
        end
        return a.identifier < b.identifier
    end)
    for i, person in ipairs(match.people) do
        people[i] = Wire.played.pack({
            number = Lookup.number(person.identifier), side = person.side, name = person.name, kills = person.kills, deaths = person.deaths, assists = person.assists, revives = person.revives,
            mvp = person.mvp or nil, arms = arms[person.identifier],
        })
    end
    local fixes = {}
    for i, fix in ipairs(match.fixes) do
        fixes[i] = { fix.name, fix.reason, fix.beforeA, fix.beforeB, fix.a, fix.b, fix.at }
    end
    return {
        match = pastOf(match), need = match.need, walkover = match.walkover, rounds = match.rounds, ranked = match.ranked, pointsA = match.pointsA, pointsB = match.pointsB, story = match.story > 0,
        storyA = match.storyA, storyB = match.storyB, creator = match.creator, people = people, fixes = fixes, may = decides(playerId, match) or nil,
    }
end

---@param match table from Config.DatabaseMatch
---@return boolean ok, string|nil why
local function amend(match, a, b, reason, by)
    if not a or not b or not Boards.ended(a, b, match.need) then
        return false, "bad_score"
    elseif match.waits or match.step == 1 then
        return false, "points_wait"
    end
    local usual = settings.points.modes[match.mode] or settings.points.modes[Rules.MODE.gangs]
    match.worth = Boards.worth(match.worth, usual)
    local change = Boards.amend(match, a, b, settings.story)
    if not change then
        return false, "same_score"
    end
    local shown = { code = match.code, mode = Rules.MODES[match.mode], arena = match.arena, scoreA = match.scoreA, scoreB = match.scoreB }
    local ok, why = RavenHooks.allow("WillAmend", by.id, shown, a, b, reason)
    if not ok then
        return false, why or "not_now"
    end
    match.days = Boards.written(Book.day(match.started))
    ok = Records.try(("the result of %s could not be corrected"):format(match.code), Config.DatabaseAmend, match, change, by, reason, os.time())
    --@ Also when the answer got lost: whatever is written down is paid
    Points.mend(not ok)
    Lookup.forget()
    for _, person in ipairs(match.people) do
        Records.forget(person.identifier)
    end
    if not ok then
        return false, "not_now"
    end
    local text = ("%d : %d"):format(a, b)
    Records.log({ code = match.code, kind = Wire.LOG.amend, identifier = by.identifier, name = by.name, what = ("%s, %s"):format(text, reason) })
    Config.FrameworkLog("Result corrected", ("%s, %s: %d : %d, now %s"):format(match.code, by.name, match.scoreA, match.scoreB, text), by.id or by.identifier, { { name = "Reason", value = reason } }, { code = match.code })
    TriggerEvent("raven_battleworld:amended", match.code, a, b, by.name, reason)
    RavenHooks.run("Amended", by.id, shown, a, b, reason)
    return true
end

--@ Puts the result of a match right that is over
---@param by table { identifier, name, id }, id only for a player, whose rights are looked at
---@return boolean ok, string|nil why
function Archive.amend(code, a, b, reason, by)
    reason = Records.reason(reason)
    if not features.results then
        return false, "off"
    elseif not Book.ready then
        return false, "not_ready"
    elseif by.id and not Sides.council(by.id) then
        return false, "no_right"
    elseif not reason then
        return false, "no_reason"
    end
    code = BattleCode.read(code)
    if not code or fixing[code] then
        return false, code and "not_now" or "no_match"
    end
    fixing[code] = true
    local match, why = read(code)
    local ok = match ~= nil
    if ok and by.id then
        ok, why = decides(by.id, match)
    end
    if ok then
        local fine
        fine, ok, why = pcall(amend, match, math.tointeger(tonumber(a)), math.tointeger(tonumber(b)), reason, by)
        if not fine then
            Console.error("match", "%s: %s", code, tostring(ok))
            ok, why = false, "not_now"
        end
    end
    fixing[code] = nil
    return ok, why
end

--@ A match for other scripts
---@return table|nil
function Archive.get(code)
    local match = read(code)
    if not match then
        return nil
    end
    local people = {}
    for i, person in ipairs(match.people) do
        people[i] = {
            identifier = person.identifier, name = person.name, side = person.side, rounds = person.rounds, kills = person.kills, deaths = person.deaths, assists = person.assists,
            revives = person.revives, damage = person.damage, mvp = person.mvp, points = person.points,
        }
    end
    local rounds = {}
    for i, round in ipairs(match.rounds) do
        rounds[i] = { winner = round[1], seconds = round[3] }
    end
    return {
        code = match.code, mode = Rules.MODES[match.mode], arena = match.arena, size = match.size, need = match.need, a = { id = match.a, name = match.nameA }, b = { id = match.b, name = match.nameB },
        scoreA = match.scoreA, scoreB = match.scoreB, winner = match.winner, started = match.started, ended = match.ended, rounds = rounds, people = people, corrected = #match.fixes > 0,
    }
end

return Archive
