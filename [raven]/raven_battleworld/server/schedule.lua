BattleSchedule = {}

--@ Matches for later: what the council planned, and what opens by itself on days and times of the config. Shortly before its time each one
--@ becomes a room. It is written down until that room started or was closed, so a server that starts again opens it once more

local Schedule, Book, State, Rooms, Sides, Records = BattleSchedule, BattleBook, BattleState, BattleRooms, BattleSides, BattleRecords
local Rules, Calendar, Wire = BattleRules, BattleCalendar, BattleWire

local features <const>, settings <const> = Book.features, Book.settings
local schedule <const> = settings.schedule
--@ ms between two looks at the clock
local LOOK <const> = 5000
--@ ms a list is good for everybody who asks
local KEEP <const> = 5000

--@ { id = nil for one of the config, at, terms = options by name, names of both sides, note, by, entry, code of its room, over }
local plans, loaded = {}, false
local kept = nil

local changed = function() end
---@param run fun()
function Schedule.whenChanged(run)
    changed = run
end

local function touch()
    kept = nil
    changed()
end

local function sort()
    table.sort(plans, function(a, b)
        if a.at ~= b.at then
            return a.at < b.at
        end
        return (a.id or 0) < (b.id or 0)
    end)
end

--@ What the config opens has a next time, everything else is done
local function finish(plan)
    plan.code, plan.why = nil, nil
    if plan.entry then
        plan.at = Calendar.next(plan.entry, math.max(plan.at + 60, os.time()))
    else
        plan.over = true
    end
    touch()
end

local function open(plan)
    local raw = Rules.raw(plan.terms, settings)
    --@ It waits for its time, not for a full room
    raw.auto = true
    plan.opening = true
    local code, why = Rooms.create(raw, plan.by, { at = plan.at, wait = schedule.wait, remind = schedule.remind })
    plan.opening = nil
    if code then
        plan.code = code
        touch()
    elseif plan.why ~= why then
        plan.why = why
        Console.warning("schedule", "%s: %s could not be opened yet (%s)", os.date("%Y-%m-%d %H:%M", plan.at), table.concat(plan.names, " : "), tostring(Config.Locale[why] or why))
    end
end

local function missed(plan)
    Console.warning("schedule", "%s: %s was not opened (%s)", os.date("%Y-%m-%d %H:%M", plan.at), table.concat(plan.names, " : "), tostring(plan.why and (Config.Locale[plan.why] or plan.why) or "the server was off"))
    Config.FrameworkLog("Schedule missed", table.concat(plan.names, " : "), plan.by.identifier, { { name = "Time", value = os.date("%Y-%m-%d %H:%M", plan.at) }, { name = "Reason", value = tostring(plan.why or "") } })
    finish(plan)
end

--@ Gone from the list once it is gone from the database
local function forget(plan)
    if Records.try("a planned match could not be deleted", Config.DatabasePlanDrop, plan.id) then
        for i = #plans, 1, -1 do
            if plans[i] == plan then
                table.remove(plans, i)
            end
        end
    end
end

local function look()
    for _, plan in ipairs({ table.unpack(plans) }) do
        local now = os.time()
        if plan.code then
            local room = State.rooms[plan.code]
            --@ A match that could not be written goes back to waiting, so running alone is not enough
            if not room or room.flow then
                finish(plan)
            end
        elseif not plan.over and now > plan.at + schedule.wait then
            missed(plan)
        elseif not plan.over and now >= plan.at - schedule.ahead then
            open(plan)
        end
        if plan.over then
            forget(plan)
        end
    end
    sort()
end

--@ What the council planned comes back, whatever is wrong with it now is said when its time comes
local function load()
    local ok, rows = Records.try("the schedule could not be read", Config.DatabasePlans)
    if not ok then
        return
    end
    loaded = true
    for _, row in ipairs(rows) do
        plans[#plans + 1] = { id = row.id, at = row.at, terms = row.terms, names = row.names, note = row.note, by = { identifier = row.by, name = row.name } }
    end
    sort()
    touch()
end

function Schedule.start()
    if not features.schedule then
        return
    end
    for _, entry in ipairs(schedule.every) do
        local terms, why = Rules.read(Rules.raw(entry.options, settings), settings, features)
        if terms then
            local options = Rules.named(terms, settings)
            local sides = Sides.make(terms)
            plans[#plans + 1] = { at = Calendar.next(entry, os.time() - schedule.wait), entry = entry, terms = options, names = sides and { sides[1].name, sides[2].name } or { tostring(terms.a), tostring(terms.b or "?") }, note = entry.note, by = { identifier = "", name = "Schedule" } }
        else
            Console.warning("config", "the entry %d of Config.Schedule.every can not be opened: %s", entry.place, tostring(Config.Locale[why] or why))
        end
    end
    sort()
    CreateThread(function()
        while true do
            if not loaded then
                load()
            end
            look()
            Wait(LOOK)
        end
    end)
end

---@param text any
---@return string
local function noteOf(text)
    if type(text) ~= "string" or not utf8.len(text) then
        return ""
    end
    text = text:gsub("%c", " "):match("^%s*(.-)%s*$")
    local stop = utf8.offset(text, schedule.note + 1)
    return stop and text:sub(1, stop - 1) or text
end

---@return integer how many the council planned
local function planned()
    local count = 0
    for _, plan in ipairs(plans) do
        count = count + (plan.id and not plan.over and 1 or 0)
    end
    return count
end

--@ A match for later
---@param raw table the same as for BattleRooms.create
---@param at integer|nil seconds since 1970
---@param creator table { identifier, name, id }
---@return integer|nil id, string|nil why
function Schedule.add(raw, at, note, creator)
    if not features.schedule then
        return nil, "not_now"
    elseif not Book.ready or not loaded then
        return nil, "not_ready"
    end
    local now = os.time()
    if not at then
        return nil, "bad_time"
    elseif at <= now then
        return nil, "time_over"
    elseif at > now + schedule.days * 86400 then
        return nil, "time_far"
    elseif planned() >= schedule.most then
        return nil, "plans_full"
    end
    local terms, why = Rules.read(raw, settings, features)
    if not terms then
        return nil, why
    elseif terms.mode ~= Rules.MODE.open and not Config.Gang.here() then
        return nil, "no_mode"
    end
    if creator.id and Rules.priced(terms, settings) then
        local neutral
        neutral, why = Sides.neutral(creator.id, terms)
        if not neutral then
            return nil, why == "own_match" and "own_points" or why
        end
    end
    local sides
    sides, why = Sides.make(terms)
    if not sides then
        return nil, why
    end
    local plan = { at = at, terms = Rules.named(terms, settings), names = { sides[1].name, sides[2].name }, note = noteOf(note), by = { identifier = creator.identifier, name = creator.name } }
    local allowed
    allowed, why = RavenHooks.allow("WillPlan", creator.id, Schedule.brief(plan))
    if not allowed then
        return nil, why or "not_now"
    end
    local ok, id = Records.try("a planned match could not be saved", Config.DatabasePlanSave, { at = at, terms = plan.terms, names = plan.names, note = plan.note, by = creator.identifier, name = Records.cut(creator.name), made = now })
    if not ok then
        return nil, "not_now"
    end
    plan.id = id
    plans[#plans + 1] = plan
    sort()
    touch()
    RavenHooks.run("Planned", creator.id, Schedule.brief(plan))
    Config.FrameworkLog("Schedule", table.concat(plan.names, " : "), creator.id or creator.identifier, { { name = "Time", value = os.date("%Y-%m-%d %H:%M", at) }, { name = "Arena", value = plan.terms.arena }, { name = "Note", value = plan.note } })
    return id
end

--@ Whoever planned it, and everybody whose gang is not in it
local function may(playerId, plan)
    local player = Config.FrameworkPlayer(playerId)
    if player and plan.by.identifier == player.identifier then
        return true
    end
    return Sides.neutral(playerId, Rules.raw(plan.terms, settings))
end

---@param by table { identifier, name, id }
---@return boolean ok, string|nil why
function Schedule.drop(id, by)
    local plan = nil
    for _, one in ipairs(plans) do
        plan = one.id and one.id == id and not one.over and one or plan
    end
    if not plan then
        return false, "no_plan"
    elseif plan.code or plan.opening then
        return false, "plan_open"
    end
    if by.id then
        local ok, why = may(by.id, plan)
        if not ok then
            return false, why
        end
    end
    --@ Its time can come while the database answers
    plan.over = true
    touch()
    forget(plan)
    Config.FrameworkLog("Schedule", table.concat(plan.names, " : "), by.id or by.identifier, { { name = "Time", value = os.date("%Y-%m-%d %H:%M", plan.at) }, { name = "Deleted", value = by.name } })
    return true
end

---@return table { id, at, mode, arena, size, a, b, note, code, every }
function Schedule.brief(plan)
    local terms = plan.terms
    return { id = plan.id, at = plan.at, mode = terms.mode, arena = terms.arena, size = terms.size, a = terms.a, b = terms.b, note = plan.note, code = plan.code, every = plan.entry ~= nil }
end

function Schedule.all()
    local out = {}
    for _, plan in ipairs(plans) do
        if not plan.over then
            out[#out + 1] = Schedule.brief(plan)
        end
    end
    return out
end

local function row(plan, now)
    local terms = Rules.raw(plan.terms, settings)
    local sides = Sides.make(terms) or { { id = 0, name = plan.names[1], tag = "" }, { id = 0, name = plan.names[2], tag = "" } }
    local story = terms.story and Config.Gang.story(terms.a, terms.b)
    local day, minute = Calendar.parts(plan.at)
    return Wire.plan.pack({
        id = plan.id or 0, day = day, minute = minute, left = math.max(0, plan.at - now), mode = terms.mode, arena = terms.arena, size = terms.size, a = Wire.side.pack(sides[1]), b = Wire.side.pack(sides[2]),
        story = story and story.name or nil, win = terms.rank and terms.win or nil, every = plan.entry and (plan.entry.days and 2 or 1) or nil, note = plan.note ~= "" and plan.note or nil, code = plan.code,
    })
end

--@ The page. What somebody may delete is on top of the list that is the same for everybody
---@return table { rows, today, minute, may }
function Schedule.page(playerId, council)
    local ticks = GetGameTimer()
    if not kept or ticks - kept.at > KEEP then
        local now, rows = os.time(), {}
        for _, plan in ipairs(plans) do
            if not plan.over then
                rows[#rows + 1] = row(plan, now)
            end
        end
        local day, minute = Calendar.parts(now)
        kept = { at = ticks, rows = rows, day = day, minute = minute }
    end
    local mine = nil
    if council then
        mine = {}
        for _, plan in ipairs(plans) do
            if plan.id and not plan.over and not plan.code and may(playerId, plan) then
                mine[#mine + 1] = plan.id
            end
        end
    end
    return { kept.rows, kept.day, kept.minute, mine }
end

return Schedule
