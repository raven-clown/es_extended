GangRankings = {}

--@ Points of the gangs and the citizens, their boards, and the end of a month. Points wait in a line of their own, so scripts that give
--@ many of them hold up nobody else

local Rankings = GangRankings
local State, Views, Ranking = GangState, GangViews, GangRanking
local book, kinds = State.book, State.kinds
local PEOPLE <const>, EVER <const> = Ranking.PEOPLE, Ranking.EVER
--@ What a board shows, how many months can be looked at, and how old an order may be: with and without a change since
local TOP <const>, MONTHS <const> = 100, 24
local FRESH_MS <const>, OLD_MS <const> = 1000, 30000

Rankings.inTurn = State.line()

local rules = Ranking.read(Config.Ranking, function(text, ...)
    State.problems[#State.problems + 1] = text:format(...)
end)

--@ { [month or EVER] = { [type] = { [holder] = { points = { [group] = n }, at = { [group] = time } } } } }. The group "" is the sum
local ranks = { [EVER] = {} }
--@ { [identifier] = { id, identifier, name } }, and the same by id
local people, byId = {}, {}
--@ The month that runs, when it is over, and the closed ones, the newest first
local current, till, months = nil, 0, {}
--@ Months that are not told yet: { [month] = { winners, done } }. behind: something of the last end of a month is still to do
local ended, behind = {}, false
--@ { [span:type:group] = { rows, at, old } }, and the months that are over by month and type
local boards, closed = {}, {}

local function entryOf(span, type, holder)
    local list = ranks[span] and ranks[span][type]
    return list and list[holder]
end

local function have(span, type, holder, group)
    local entry = entryOf(span, type, holder)
    return entry and entry.points[group] or 0
end

local function put(span, type, holder, group, points, at)
    ranks[span] = ranks[span] or {}
    local list = ranks[span][type] or {}
    ranks[span][type] = list
    local entry = list[holder] or { points = {}, at = {} }
    list[holder] = entry
    entry.points[group], entry.at[group] = points > 0 and points or nil, at
    if not next(entry.points) then
        list[holder] = nil
    end
end

--@ There is a board of this type
function Rankings.on(type)
    if type == PEOPLE then
        return State.on("rankPeople")
    end
    return kinds.of[type] ~= nil and State.on("ranking", { type = type })
end

---@return table|nil holder The gang or citizen, nil for one that is not on the board now
local function live(type, id)
    if type == PEOPLE then
        local someone = byId[id]
        return someone and #book:of(someone.identifier) == 0 and someone or nil
    end
    local gang = book.gangs[id]
    return gang and gang.type == type and State.on("ranking", gang) and gang or nil
end
Rankings.live = live

--@ The name and badge a board shows
function Rankings.face(type, id)
    if type == PEOPLE then
        return { id = id, name = byId[id] and byId[id].name or "-" }
    end
    local gang = State.known(id)
    return { id = id, name = gang.name, tag = gang.tag, color = gang.color, shape = gang.shape, logo = kinds.of[gang.type] and Views.logo(gang) or nil }
end

---@return table|nil someone { id, identifier, name } A citizen who has points or won something
function Rankings.citizen(identifier)
    return people[identifier]
end

local function keep(row)
    people[row.identifier], byId[row.id] = row, row
    return row
end

--@ Only in turn, so nobody is there twice
function Rankings.settle(identifier, name)
    local someone = people[identifier]
    if someone then
        return someone
    end
    name = GangText.clean(name or "", 1, 80) or "-"
    local id = Config.DatabaseAddPerson(identifier, name)
    return id and keep({ id = id, identifier = identifier, name = name }) or nil
end

--@ A citizen came with another name
function Rankings.arrive(person)
    local someone = people[person.identifier]
    local name = someone and GangText.clean(person.name, 1, 80)
    if name and name ~= someone.name then
        someone.name = name
        Config.DatabasePersonName(someone.id, name)
    end
end

local function changed(type)
    for _, board in pairs(boards) do
        if board.type == type then
            board.old = true
        end
    end
    Views.rank(type)
end

---@return table[] rows { id, points, at, place }, all of them
local function boardOf(type, span, group)
    local key = ("%d:%s:%s"):format(span, type, group)
    local board, now = boards[key], GetGameTimer()
    if board and now - board.made < (board.old and FRESH_MS or OLD_MS) then
        return board.rows
    end
    local rows = {}
    for id, entry in pairs(ranks[span] and ranks[span][type] or {}) do
        if entry.points[group] and live(type, id) then
            rows[#rows + 1] = { id = id, points = entry.points[group], at = entry.at[group] }
        end
    end
    boards[key] = { type = type, rows = Ranking.order(rows), made = now }
    return rows
end

--@ A month that is over, as it was then
local function pastOf(type, month, group)
    local key = ("%d:%s"):format(month, type)
    if not closed[key] then
        local list = {}
        for _, row in ipairs(Config.DatabaseRankMonth(type, month)) do
            local entry = list[row.holder] or { place = row.place, points = {}, at = {} }
            list[row.holder] = entry
            entry.points[row.group], entry.at[row.group] = row.points, row.at
            entry.face = entry.face or {
                id = row.holder, name = row.name or "-", tag = row.tag, color = row.color, shape = row.shape,
                logo = type ~= PEOPLE and kinds.of[type] and Views.logo({ type = type, logo = row.logo }) or nil,
            }
        end
        closed[key] = list
    end
    local rows = {}
    for id, entry in pairs(closed[key]) do
        if entry.points[group] then
            local here = type == PEOPLE and byId[id] or type ~= PEOPLE and book.gangs[id]
            rows[#rows + 1] = { id = id, points = entry.points[group], at = entry.at[group], face = not here and entry.face or nil, was = entry.place }
        end
    end
    if group ~= "" then
        return Ranking.order(rows)
    end
    for _, row in ipairs(rows) do
        row.place = row.was
    end
    table.sort(rows, function(a, b)
        return a.place < b.place
    end)
    return rows
end

--@ The holder a person is on this board, nil when they are not on it
---@return integer|nil id
function Rankings.mine(identifier, type)
    if type == PEOPLE then
        return #book:of(identifier) == 0 and people[identifier] and people[identifier].id or nil
    end
    for _, member in ipairs(book:of(identifier)) do
        if member.type == type then
            return member.gang
        end
    end
end

---@param span integer|nil A month, 0 for all of them together, nil for the one the board starts with
---@param group string|nil Nothing for all of them together
---@return table|nil page { type, span, month, till, months, rows, own, count }
function Rankings.page(identifier, type, span, group)
    if not Rankings.on(type) then
        return nil, "cannot"
    end
    group = group and rules.of[group] and group or ""
    span = span or Ranking.span(rules, os.time())
    local over = span ~= EVER and span ~= current
    if over then
        local known = false
        for _, month in ipairs(months) do
            known = known or month == span
        end
        if not known then
            return nil, "no_month"
        end
    end
    local rows = over and pastOf(type, span, group) or boardOf(type, span, group)
    local out = { type = type, span = span, month = current, till = till, months = months, rows = {}, count = #rows }
    local own = Rankings.mine(identifier, type)
    for i, row in ipairs(rows) do
        if i <= TOP or row.id == own then
            local line = {}
            for key, value in pairs(row.face or Rankings.face(type, row.id)) do
                line[key] = value
            end
            line.points, line.place = row.points, row.place
            if i <= TOP then
                out.rows[i] = line
            end
            if row.id == own then
                out.own = line
            end
        end
    end
    return out
end

--@ For scripts
---@return integer points, integer|nil place
function Rankings.points(type, id, group, span)
    group, span = group or "", span or Ranking.span(rules, os.time())
    for _, row in ipairs(id and Rankings.on(type) and boardOf(type, span, group) or {}) do
        if row.id == id then
            return row.points, row.place
        end
    end
    return 0
end

---@param full boolean With the names of who did it by hand
function Rankings.log(type, before, full)
    if not Rankings.on(type) then
        return nil, "cannot"
    end
    if not before then
        return Views.first(type, full and "log_full" or "log", function()
            return Rankings.log(type, 0, full)
        end)
    end
    local size = Config.Ranking.page
    local rows, out = Config.DatabaseRankLog(type, before > 0 and before or nil, size + 1), {}
    for i = 1, math.min(size, #rows) do
        local row = rows[i]
        out[i] = {
            id = row.id, at = row.at, what = row.what, month = row.month, group = row.group, points = row.points, who = row.who, reason = row.reason,
            by = full and row.who ~= Ranking.SCRIPT and row.by_name or nil,
            holder = row.holder > 0 and { id = row.holder, name = row.name or "-", tag = row.tag, color = row.color, shape = row.shape } or nil,
        }
    end
    return { rows = out, more = #rows > size and rows[size].id }
end

local function whoOf(actor)
    return actor.script and Ranking.SCRIPT or actor.admin and Ranking.ADMIN or Ranking.COUNCIL
end
Rankings.whoOf = whoOf

---@return table entry A line of the log
function Rankings.entry(actor, type, holder, what, more)
    local out = { type = type, holder = holder, at = os.time(), month = current, what = what, who = whoOf(actor), by = actor.name or actor.script }
    for key, value in pairs(more or {}) do
        out[key] = value
    end
    return out
end

--@ By hand there has to be one
---@return string|nil reason, string|nil why
function Rankings.reason(actor, given)
    local reason = GangText.clean(given or "", 1, Ranking.REASON)
    if not reason and not actor.script then
        return nil, "need_reason"
    end
    return reason
end

--@ Places and prizes of a month that is over. All of it is saved at once, so it can not happen twice
local function close(month, now)
    local lists = {}
    for _, row in ipairs(Config.DatabaseRankSums(month)) do
        if Rankings.on(row.type) and live(row.type, row.holder) then
            lists[row.type] = lists[row.type] or {}
            table.insert(lists[row.type], { id = row.holder, points = row.points, at = row.at })
        end
    end
    local places, rewards, winners = {}, {}, {}
    for type, rows in pairs(lists) do
        for i, row in ipairs(Ranking.order(rows)) do
            if i > Ranking.KEPT then
                break
            end
            places[#places + 1] = { type, row.id, row.place }
            local goods = GangRewards.wins(type, row.id, row.place)
            for _, good in ipairs(goods) do
                rewards[#rewards + 1] = GangRewards.entry(type, row.id, good, now, { month = month, place = row.place })
            end
            if #goods > 0 then
                winners[#winners + 1] = { type = type, id = row.id, place = row.place }
            end
        end
    end
    --@ Kept before it is saved. When the answer gets lost, the list of the months says that it was closed
    ended[month] = { winners = winners }
    if not Config.DatabaseCloseMonth(month, now, places, rewards) then
        error("it was not saved")
    end
    ended[month].done = true
    Console.info("ranking", "the month %d is over: %d places, %d prizes", month, #places, #rewards)
end

local function announce(month, winners)
    for _, winner in ipairs(winners) do
        if winner.type == PEOPLE then
            local person = State.personOf(byId[winner.id].identifier)
            if person and Config.Tell.prizes then
                Config.FrameworkNotify(person.source, "month_won_own", "success", tostring(winner.place))
            end
            State.tell("market", false, "rewards", person and person.source or nil)
        else
            local gang = book.gangs[winner.id]
            if gang then
                State.write("month_won", gang, { script = GetCurrentResourceName() }, { before = tostring(month), after = tostring(winner.place), title = "Month won", log = "prizes" })
                for _, member in pairs(Config.Tell.prizes and gang.members or {}) do
                    if member.source then
                        Config.FrameworkNotify(member.source, "month_won", "success", tostring(winner.place))
                    end
                end
                State.tell("market", gang.id, "rewards")
            end
        end
    end
    State.tell("month", month, winners)
end

--@ One month that can not be closed holds up no other
---@return boolean done
local function finish()
    local done = true
    for _, old in ipairs(Config.DatabaseOpenMonths(current)) do
        local ok, err = pcall(close, old, os.time())
        if not ok then
            done = false
            Console.error("ranking", "the month %d could not be closed, it is tried again: %s", old, tostring(err))
        end
    end
    months = Config.DatabaseMonths(MONTHS)
    for _, month in ipairs(months) do
        if ended[month] then
            ended[month].done = true
        end
    end
    if not GangRewards.read() then
        return false
    end
    local tell = {}
    for month, entry in pairs(ended) do
        tell[#tell + 1] = entry.done and month or nil
    end
    table.sort(tell)
    for _, month in ipairs(tell) do
        local winners = ended[month].winners
        ended[month] = nil
        announce(month, winners)
    end
    for _, kind in ipairs(kinds.list) do
        Views.rank(kind.name)
    end
    Views.rank(PEOPLE)
    return done
end

--@ The next month starts, also when the ones before can not be closed now: that is tried again. Never back, when the clock was wrong.
--@ Only in turn
---@param again boolean|nil Tries what is still to do of the last end of a month
---@return boolean done false when something is still to do
local function roll(again)
    local month, ends = Ranking.month(os.time())
    if not current or month > current then
        if current then
            ranks[current] = nil
        end
        ranks[month] = {}
        current, till, boards, behind, again = month, ends, {}, true, true
    end
    if behind and again then
        local ok, done = pcall(finish)
        if not ok then
            Console.error("ranking", "the end of the month is not done yet, it is tried again: %s", tostring(done))
        end
        behind = not ok or not done
    end
    return not behind
end
Rankings.roll = roll

function Rankings.load()
    if not State.on("ranking") then
        return
    end
    for _, row in ipairs(Config.DatabaseLoadPeople()) do
        keep({ id = row.id, identifier = row.identifier, name = row.name })
    end
    roll()
    for _, row in ipairs(Config.DatabaseLoadRanks(current)) do
        put(row.month, row.type, row.holder, row.group, row.points, row.at)
    end
end

---@return integer at When the clock has to look again
function Rankings.look()
    if behind or Ranking.month(os.time()) > current then
        Rankings.inTurn(roll, true)
    end
    return not behind and till > os.time() and till or os.time() + 60
end

---@param find fun(): integer|nil, string|nil The holder, or why not. Asked in turn
---@param change integer Below 0 takes them away, never more than there are
---@param ref string|nil The same one for the same holder does not count twice
---@return integer|true|nil by How many counted, true for one that was in already
function Rankings.add(actor, type, find, change, group, reason, ref)
    if math.type(change) ~= "integer" or change == 0 or math.abs(change) > Config.Ranking.most then
        return nil, "bad_points"
    end
    if not rules.of[group or ""] then
        return nil, "no_group"
    end
    local why
    reason, why = Rankings.reason(actor, reason)
    if why then
        return nil, why
    end
    return Rankings.inTurn(function()
        local no = not Rankings.on(type) and "cannot" or actor.may and actor.may() or nil
        if no then
            return nil, no
        end
        local id
        id, no = find()
        if not id or not live(type, id) then
            return nil, no or type == PEOPLE and "in_gang" or "no_gang"
        end
        roll()
        if ref and Config.DatabaseRanked(type, id, ref) then
            return true, "counted"
        end
        --@ It can be disbanded while the database answers, before this and while the points are saved
        local holder = live(type, id)
        if not holder then
            return nil, type == PEOPLE and "in_gang" or "no_gang"
        end
        local gang = type ~= PEOPLE and holder
        local entry = Rankings.entry(actor, type, id, Ranking.POINTS, { group = group, reason = reason, ref = ref })
        local board = Ranking.span(rules, entry.at)
        entry.points = Ranking.by(have(board, type, id, group), change)
        if entry.points == 0 then
            return nil, "no_points"
        end
        local lines = {}
        for _, span in ipairs({ current, EVER }) do
            local has = have(span, type, id, group)
            local by = Ranking.by(has, entry.points)
            if by ~= 0 then
                lines[#lines + 1] = { span, group, has + by }
                lines[#lines + 1] = { span, "", math.max(0, have(span, type, id, "") + by) }
            end
        end
        if not Config.DatabaseRank(entry, lines) then
            return nil, "failed"
        end
        for _, line in ipairs(lines) do
            put(line[1], type, id, line[2], line[3], entry.at)
        end
        changed(type)
        if gang and not actor.script then
            State.write("points", gang, actor, { note = reason, after = ("%+d"):format(entry.points), title = "Points changed", log = "points" })
        elseif not actor.script then
            Config.FrameworkLog("points", "Points changed", ("%s: %+d for %s, %s"):format(actor.name, entry.points, holder.name, reason), actor.identifier)
        end
        if gang then
            State.tell("points", State.info(gang), entry.points, group, reason)
        else
            State.tell("citizenPoints", holder.identifier, entry.points, group, reason)
        end
        return entry.points
    end)
end

--@ Back to zero. What was saved of the months before stays, and so does every line of the log
---@param id integer 0 is the whole board
---@param group string|nil Every one without it
---@param ever boolean All months together instead of this one
function Rankings.reset(actor, type, id, group, ever, reason)
    if group and not rules.of[group] then
        return nil, "no_group"
    end
    local why
    reason, why = Rankings.reason(actor, reason)
    if why then
        return nil, why
    end
    return Rankings.inTurn(function()
        local no = not Rankings.on(type) and "cannot" or actor.may and actor.may() or nil
        if no then
            return nil, no
        end
        local gang = id > 0 and type ~= PEOPLE and book.gangs[id]
        roll()
        local span, list = ever and EVER or current, {}
        for holder in pairs(ranks[span][type] or {}) do
            if (id == 0 or holder == id) and have(span, type, holder, group or "") > 0 then
                list[#list + 1] = holder
            end
        end
        if #list == 0 then
            return nil, "no_points"
        end
        local entry = Rankings.entry(actor, type, id, Ranking.RESET, { month = span, group = group, reason = reason })
        entry.points = id > 0 and -have(span, type, id, group or "") or 0
        if not Config.DatabaseRankReset(entry) then
            return nil, "failed"
        end
        for _, holder in ipairs(list) do
            if group then
                local left = math.max(0, have(span, type, holder, "") - have(span, type, holder, group))
                put(span, type, holder, "", left, entryOf(span, type, holder).at[""])
                put(span, type, holder, group, 0)
            else
                ranks[span][type][holder] = nil
            end
        end
        changed(type)
        if gang then
            State.write("points_reset", gang, actor, { note = reason, before = tostring(-entry.points), title = "Points reset", log = "points" })
        else
            Config.FrameworkLog("points", "Points reset", ("%s: %s, %d on the board, %s"):format(actor.name or actor.script, type == PEOPLE and "citizens" or type, #list, reason or ""), actor.identifier)
        end
        State.tell("pointsReset", type, id > 0 and id or nil, group, ever == true)
        return true
    end)
end

--@ Lines of the log that are old enough
function Rankings.clean(rows)
    local days = Config.Ranking.days
    return days > 0 and Config.DatabaseCleanRankLog(os.time() - math.floor(days * 86400), rows) or 0
end

return Rankings
