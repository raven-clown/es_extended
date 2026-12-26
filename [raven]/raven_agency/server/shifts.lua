AgencyShifts = {}

--@ Who is on duty since when, and how long it counts. The time is always the time of the server. A shift is one line in the table, or several
--@ when somebody stood still in between. All that run are written down with one command again and again, so a crash loses only what came after
--@ the last one

local Shifts, People, Writer, Span = AgencyShifts, AgencyPeople, AgencyWriter, AgencySpan

local settings <const>, features <const> = People.book.settings, People.book.features
local write <const> = features.shifts and true or false
--@ ms the hours wait for what is not in the table yet
local SETTLE <const> = 5000
--@ How often hours are read when somebody leaves duty in the middle of it
local TRIES <const> = 3

--@ { [identifier] = { shift, id, agency, identifier, playerId, name, grade, since, from, counted } } from and id are nil while it does not count
local open = {}
local last, listeners, seeing = nil, {}, false

---@param name string "started", "ended", "paused" or "resumed"
function Shifts.on(name, run)
    listeners[name] = listeners[name] or {}
    table.insert(listeners[name], run)
end

local function tell(name, ...)
    for _, run in ipairs(listeners[name] or {}) do
        run(...)
    end
end

local function begin(shift, now)
    last = last + 1
    shift.id, shift.from = last, now
    shift.shift = shift.shift or last
    if write then
        local line = { id = shift.id, shift = shift.shift, agency = shift.agency, identifier = shift.identifier, grade = shift.grade, from = now }
        Writer.push(function()
            Config.DatabaseShiftOpen(line)
        end)
    end
end

local function finish(shift, till)
    local id = shift.id
    till = math.max(shift.from, till)
    shift.counted = shift.counted + till - shift.from
    shift.id, shift.from = nil, nil
    if write then
        Writer.push(function()
            Config.DatabaseShiftEnd(id, till)
        end)
    end
end

--@ They are on duty. When they already were nothing starts again
---@param person table of AgencyPeople
function Shifts.start(person)
    if not last then
        return
    end
    local shift = open[person.identifier]
    if shift and shift.agency ~= person.agency then
        Shifts.stop(person.identifier, "left")
        shift = nil
    end
    local now = os.time()
    if shift then
        --@ An hour is paid by the rank it was worked with, so another one begins a new line
        local cut = shift.grade ~= person.grade and shift.from ~= nil
        if cut then
            finish(shift, now)
            tell("paused", shift, now)
        end
        shift.playerId, shift.name, shift.grade = person.playerId, person.name, person.grade
        if cut then
            begin(shift, now)
            tell("resumed", shift)
        end
        return
    end
    shift = { agency = person.agency, identifier = person.identifier, playerId = person.playerId, name = person.name, grade = person.grade, since = now, counted = 0 }
    open[person.identifier] = shift
    begin(shift, now)
    tell("started", shift)
end

---@param why string of AgencyWire.WHYS
function Shifts.stop(identifier, why)
    local shift = open[identifier]
    if not shift then
        return
    end
    local now, from = os.time(), shift.from
    open[identifier] = nil
    if from then
        finish(shift, now)
    end
    tell("ended", shift, why, from, now)
end

--@ It stops counting, at a moment that may be over already
---@param till integer
function Shifts.pause(identifier, till)
    local shift = open[identifier]
    if shift and shift.from then
        finish(shift, till)
        tell("paused", shift, till)
    end
end

function Shifts.resume(identifier)
    local shift = open[identifier]
    if shift and not shift.from then
        begin(shift, os.time())
        tell("resumed", shift)
    end
end

---@return table|nil
function Shifts.of(identifier)
    return open[identifier]
end

---@return table<string, table>
function Shifts.all()
    return open
end

--@ The seconds everybody was on duty in each span, up to now and to the second. Spans next to each other never count a second twice.
--@ Waits for the database
---@param filter table { agency, identifier } one of them or both
---@param spans table[] { { from, to }, ... }
---@return table<string, integer[]>|nil hours nil when nobody knows, then it is asked again
function Shifts.hours(filter, spans)
    local sums, runs, now = Shifts.closed(filter, spans, true)
    if not sums then
        return nil
    end
    for identifier, from in pairs(runs) do
        local seconds = sums[identifier] or {}
        for i, span in ipairs(spans) do
            seconds[i] = (seconds[i] or 0) + Span.within(from, now, span[1], span[2])
        end
        sums[identifier] = seconds
    end
    return sums
end

--@ Reads what is in the table while everything that runs stays the same, and says what runs
---@param read fun(skip: integer[]): any gets the lines that still run
---@param exact boolean|nil true answers nothing rather than leaving out a shift that ended at the wrong moment
---@return any what read answered, nil when nobody knows
---@return table<string, table> runs { [identifier] = { from, grade } } since when it counts for whoever is on duty
---@return integer now the moment both of them were true
local function steady(filter, read, exact)
    for try = 1, TRIES do
        if not write or not last or not Writer.settled(SETTLE) then
            break
        end
        local now, skip, runs, ids = os.time(), {}, {}, {}
        for identifier, shift in pairs(open) do
            if shift.from and (not filter.agency or filter.agency == shift.agency) and (not filter.identifier or filter.identifier == identifier) then
                skip[#skip + 1] = shift.id
                runs[identifier], ids[identifier] = { from = shift.from, grade = shift.grade }, shift.id
            end
        end
        local ok, sums = pcall(read, skip)
        --@ What ended while it was read is in neither of the two, so it is read again
        local whole = true
        for identifier, id in pairs(ids) do
            whole = whole and open[identifier] ~= nil and open[identifier].id == id
        end
        if not ok or whole or try == TRIES then
            return ok and (whole or not exact) and sums or nil, runs, now
        end
    end
    return nil, {}, os.time()
end

--@ The same as Shifts.hours without what runs right now, for a window that lets the time go on by itself
---@return table<string, integer[]>|nil hours
---@return table<string, integer> runs since when it counts for whoever is on duty
---@return integer now the moment both of them were true
function Shifts.closed(filter, spans, exact)
    local sums, runs, now = steady(filter, function(skip)
        return Config.DatabaseHours(filter, spans, skip)
    end, exact)
    for identifier, run in pairs(runs) do
        runs[identifier] = run.from
    end
    return sums, runs, now
end

--@ What everybody worked between two moments, each grade on its own. Waits for the database
---@return table[]|nil { { member, grade, seconds }, ... } nil when nobody knows
function Shifts.worked(agency, from, to)
    if not write then
        return {}
    end
    local rows, runs, now = steady({ agency = agency }, function(skip)
        return Config.DatabaseWorked(agency, from, to, skip)
    end, true)
    for identifier, run in pairs(rows and runs or {}) do
        local seconds = Span.within(run.from, now, from, to)
        if seconds > 0 then
            rows[#rows + 1] = { member = identifier, grade = run.grade, seconds = seconds }
        end
    end
    return rows
end

--@ Everything that runs is written down as it is now
function Shifts.see()
    if seeing or not write or not next(open) then
        return
    end
    seeing = true
    local now = os.time()
    Writer.push(function()
        seeing = false
        Config.DatabaseShiftsSeen(now)
    end)
end

---@param from integer the highest number in the table
function Shifts.begin(from)
    last = from
    for _, person in pairs(People.all()) do
        if person.agency and person.duty then
            Shifts.start(person)
        end
    end
    while write do
        Wait(settings.save * 1000)
        Shifts.see()
    end
end

--@ The resource stops. The shifts are closed by the next start
function Shifts.halt()
    if write and next(open) then
        local now = os.time()
        Citizen.CreateThreadNow(function()
            pcall(Config.DatabaseShiftsSeen, now)
        end)
    end
end

People.on("started", Shifts.start)
People.on("stopped", Shifts.stop)

return Shifts
