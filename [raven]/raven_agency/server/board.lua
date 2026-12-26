AgencyBoard = {}

--@ The window. Whoever opens it gets what the page shows once, and then only what changed, as long as it is open

local Board, People, Shifts, Roster, History = AgencyBoard, AgencyPeople, AgencyShifts, AgencyRoster, AgencyHistory
local Jobs, Duty, Invites, Span, Wire = AgencyJobs, AgencyDuty, AgencyInvites, AgencySpan, AgencyWire

local settings <const>, features <const> = People.book.settings, People.book.features
local DAYS <const>, LATEST <const> = 7, 5
--@ ms in which everything that happens goes out together
local TOGETHER <const> = 100
--@ How often a page is read when the rank changes in the middle of it
local TRIES <const> = 3

--@ { [playerId] = { agency, identifier, bits } } who has it open
local viewers = {}
--@ { [agency] = { members = { [identifier] = { gone, last } }, lines, count } } what they do not know yet
local news = {}

local function viewersOf(agency)
    for _, viewer in pairs(viewers) do
        if viewer.agency == agency then
            return true
        end
    end
    return false
end

--@ What is known about somebody without asking the database
---@param person table { identifier, name, grade, playerId }
local function rowOf(person, more)
    local shift = Shifts.of(person.identifier)
    local row = {
        n = People.number(person.identifier), name = person.name, grade = person.grade, id = person.playerId or 0, since = shift and shift.since or 0, from = shift and shift.from or 0,
    }
    for key, value in pairs(more or {}) do
        row[key] = value
    end
    return row
end

local function me(playerId)
    local person = People.of(playerId)
    return { People.number(person.identifier), person.grade, AgencyRules.bits(People.agency(person.agency), person.grade), playerId }
end

local function shut(playerId)
    if viewers[playerId] then
        viewers[playerId] = nil
        TriggerClientEvent("raven_agency:board", playerId, false)
    end
end

local function send(agency)
    local entry = news[agency]
    news[agency] = nil
    local count = entry.count and Roster.count(agency) or nil
    local rows, gone = {}, {}
    for identifier, what in pairs(entry.members) do
        if what.gone then
            gone[#gone + 1] = People.number(identifier)
        else
            local person = People.find(identifier)
            rows[#rows + 1] = Wire.member.pack(rowOf(person and person.agency == agency and person or what.person, { last = what.last }))
        end
    end
    for playerId, viewer in pairs(viewers) do
        if viewer.agency == agency then
            local person = People.of(playerId)
            if not person or person.identifier ~= viewer.identifier or person.agency ~= agency or not People.may(playerId, "see") then
                shut(playerId)
            else
                local mine, lines, all = me(playerId), {}, People.may(playerId, "log")
                for _, line in ipairs(entry.lines) do
                    if all or line.about == viewer.identifier then
                        lines[#lines + 1] = History.pack(line)
                    end
                end
                local message = {
                    rows = #rows > 0 and rows or nil, gone = #gone > 0 and gone or nil, lines = #lines > 0 and lines or nil, count = count,
                    me = (mine[2] ~= viewer.grade or mine[3] ~= viewer.bits) and mine or nil,
                }
                viewer.grade, viewer.bits = mine[2], mine[3]
                if next(message) then
                    TriggerClientEvent("raven_agency:board", playerId, message)
                end
            end
        end
    end
end

local function newsOf(agency)
    if not viewersOf(agency) then
        return nil
    end
    if not news[agency] then
        news[agency] = { members = {}, lines = {}, count = false }
        SetTimeout(TOGETHER, function()
            send(agency)
        end)
    end
    return news[agency]
end

---@param last integer|nil when a part of their time on duty ended
local function changed(agency, person, last)
    local entry = newsOf(agency)
    if entry then
        local before = entry.members[person.identifier]
        entry.members[person.identifier] = { person = person, last = last or before and before.last }
    end
end

--@ What the rank they had when they asked may do
local function may(person, right)
    return AgencyRules.has(People.agency(person.agency), person.grade, right)
end

--@ What was counted on the last days, of everybody or only their own
local function hours(person)
    if not features.shifts then
        return nil
    end
    local all, now = may(person, "hours"), os.time()
    local days, spans, out = Span.days(now, DAYS), {}, {}
    for i = 1, DAYS do
        spans[i], out[i] = { days[i], days[i + 1] }, 0
    end
    local sums = Shifts.closed({ agency = person.agency, identifier = not all and person.identifier or nil }, spans)
    if not sums then
        return { days = days, all = all }
    end
    for _, seconds in pairs(sums) do
        for i = 1, DAYS do
            out[i] = out[i] + seconds[i]
        end
    end
    return { days = days, sums = out, all = all }
end

local function lines(rows)
    local out = {}
    for i, line in ipairs(rows or {}) do
        out[i] = History.pack(line)
    end
    return out
end

--@ READS wait for the database and ask may() for the rights. See reading() for who gets what they read. The ones of the pay are in
--@ server/paydesk.lua
local READS, ASKS = {}, {}
Board.reads, Board.asks, Board.may = READS, ASKS, may

function READS.open(person)
    local agency = People.agency(person.agency)
    local out = {}
    if features.bank and agency.account and may(person, "money") then
        out.money = Config.Bank.balance(person.playerId, agency.account)
    end
    if features.history then
        local rows = History.page(agency.name, {}, not may(person, "log") and person.identifier or nil, LATEST)
        out.latest = rows and lines(rows) or nil
    end
    out.count = Roster.count(agency.name)
    --@ The last one that waits: who is on duty is added right after it, so no hour is missing or there twice
    out.hours = hours(person)
    return out
end

--@ Nothing waits in here, so whatever changes from now on is sent and nothing is missed
local function opened(playerId, person, out, options)
    local agency, job = People.agency(person.agency)
    local mark = ("%s %d"):format(agency.name, People.revision)
    if options.have ~= mark then
        out.setup = { mark = mark, label = People.label(agency.name), grades = job.grades, duty = job.duty, most = agency.most }
    end
    out.me = me(playerId)
    viewers[playerId] = { agency = agency.name, identifier = person.identifier, grade = out.me[2], bits = out.me[3] }
    out.crew = {}
    for _, member in pairs(People.crew(agency.name)) do
        if Shifts.of(member.identifier) then
            out.crew[#out.crew + 1] = Wire.member.pack(rowOf(member))
        end
    end
    out.phone = Roster.phone() or nil
    out.now = os.time()
end

function READS.members(person)
    local page = Roster.page(person.agency)
    local phones = page and Roster.phones(person.agency, page.rows) or {}
    --@ Somebody may have come or gone while the phones were asked. Without a change this is what was read before
    page = page and Roster.page(person.agency)
    if not page then
        return nil, "no_data"
    end
    local all, rows = may(person, "hours"), {}
    for i, member in ipairs(page.rows) do
        local sees = all or member.identifier == person.identifier
        local row = rowOf(member, { last = page.seen[member.identifier], phone = phones[member.identifier] })
        if sees and page.week then
            row.week = (page.week[member.identifier] or { 0 })[1]
        end
        rows[i] = Wire.member.pack(row)
    end
    return { rows = rows, week = Span.week(os.time(), settings.week), now = os.time() }
end

--@ One member, more than the list says
function READS.member(person, options)
    local identifier = People.who(options.n)
    if not identifier then
        return nil, "not_here"
    end
    local out = {}
    out.joined, out.rank = History.dates(person.agency, identifier)
    if features.shifts and (identifier == person.identifier or may(person, "hours")) then
        local now = os.time()
        local sums = Shifts.hours({ agency = person.agency, identifier = identifier }, { { Span.month(now), now + 1 }, { 0, now + 1 } })
        if sums then
            out.month, out.total = table.unpack(sums[identifier] or { 0, 0 })
        end
    end
    return out
end

function READS.log(person, options)
    if not features.history then
        return nil, "not_now"
    end
    local rows, more = History.page(person.agency, options, not may(person, "log") and person.identifier or nil)
    if not rows then
        return nil, "no_data"
    end
    return { rows = lines(rows), more = more }
end

--@ Somebody can be thrown out or lose their rank while it is read. Then nobody gets it, or it is read again with the rights they have now
local function reading(name, playerId, person, options)
    for _ = 1, TRIES do
        if not may(person, "see") then
            return nil, "no_right"
        end
        local out, why = READS[name](person, options)
        local now = People.of(playerId)
        if not now or now.identifier ~= person.identifier or now.agency ~= person.agency then
            return nil, "not_now"
        elseif now.grade == person.grade then
            if out and name == "open" then
                opened(playerId, person, out, options)
            end
            return out, why
        end
        person = now
    end
    return nil, "not_now"
end

function ASKS.near(playerId, _, options)
    return { rows = Invites.near(playerId, options.ids) }
end

function ASKS.invite(playerId, person, options)
    local ok, why, value = Invites.ask(playerId, person.agency, options.id)
    if ok then
        Config.FrameworkNotify(playerId, "invited", "success")
    end
    return ok and {} or nil, why, value
end

function ASKS.rank(playerId, person, options)
    local identifier = People.who(options.n)
    if not identifier then
        return nil, "not_here"
    elseif identifier == person.identifier then
        Config.FrameworkFlag(playerId, "tried to change their own rank")
        return nil, "not_self"
    end
    local ok, why = Jobs.rank(playerId, person.agency, identifier, options.grade)
    return ok and {} or nil, why
end

function ASKS.kick(playerId, person, options)
    local identifier = People.who(options.n)
    if not identifier then
        return nil, "not_here"
    end
    local ok, why = Jobs.kick(playerId, person.agency, identifier, options.reason)
    return ok and {} or nil, why
end

function ASKS.quit(playerId, person)
    local name = person.agency
    local ok, why = Jobs.quit(playerId)
    if ok then
        Config.FrameworkNotify(playerId, "you_left", "success", People.label(name))
    end
    return ok and {} or nil, why
end

function ASKS.duty(playerId, _, options)
    local ok, why, value = Duty.set(playerId, options.on == true)
    return ok and {} or nil, why, value
end

function ASKS.bank(playerId, person)
    local agency = People.agency(person.agency)
    if not features.bank or not agency.account or not People.may(playerId, "money") then
        return nil, "no_right"
    elseif not Config.Bank.open(playerId) then
        return nil, "no_bank"
    end
    return {}
end

--@ Everything the window asks for. Waits for the database
---@param code integer a place in AgencyWire.ASKS
---@return table|nil answer, string|nil why, any value
function Board.ask(playerId, code, options)
    local name, person = Wire.ASKS[math.tointeger(code) or 0], People.of(playerId)
    if not name or type(options) ~= "table" then
        Config.FrameworkFlag(playerId, "asked for something the agency window does not have")
        return nil, "not_now"
    elseif not person or not person.agency then
        if person and not person.ever then
            Config.FrameworkFlag(playerId, "asked for something only members of an agency do")
        end
        return nil, "no_agency"
    elseif not features.window or not People.agency(person.agency) then
        return nil, "not_now"
    elseif READS[name] then
        return reading(name, playerId, person, options)
    end
    return ASKS[name](playerId, person, options)
end

function Board.close(playerId)
    viewers[playerId] = nil
end

--@ Nobody keeps old ranks in their window
function Board.closeAll()
    for playerId in pairs(viewers) do
        shut(playerId)
    end
end

Shifts.on("started", function(shift)
    changed(shift.agency, shift)
end)
Shifts.on("resumed", function(shift)
    changed(shift.agency, shift)
end)
Shifts.on("paused", function(shift, till)
    changed(shift.agency, shift, till)
end)
Shifts.on("ended", function(shift, _, _, now)
    changed(shift.agency, shift, now)
end)

Jobs.on(function(event, person)
    local entry = newsOf(person.agency)
    if entry then
        entry.count = entry.count or event ~= "rankChanged"
        if event == "left" then
            entry.members[person.identifier] = { gone = true }
        else
            changed(person.agency, person)
        end
    end
end)

for _, name in ipairs({ "here", "gone" }) do
    People.on(name, function(person)
        changed(person.agency, { identifier = person.identifier, name = person.name, grade = person.grade })
    end)
end

History.on(function(line)
    local entry = newsOf(line.agency)
    if entry then
        entry.lines[#entry.lines + 1] = line
    end
end)

return Board
