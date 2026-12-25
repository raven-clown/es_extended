BillOffice = {}

--@ What the leaders of an agency see: disputes, who does not pay, what came in and who writes the bills. Only of their own agency

local Office, Debtors, Court, Issue, People, Wire = BillOffice, BillDebtors, BillCourt, BillIssue, BillPeople, BillWire

local book <const> = Debtors.book
local features <const> = book.features
local PAGE <const> = 30
local DISPUTES_MOST <const>, WRITERS_MOST <const> = 60, 50
local INCOME_DAYS <const>, WRITER_DAYS <const>, DAY <const> = 14, 30, 86400
--@ Sums over many bills are read at most once in so many seconds for each agency
local KEEP <const> = 45

--@ { [agency] = { at, ... } }, and the first page of who does not pay the same way
local sums, firsts = {}, {}

---@return table|nil who { player, person, agency, grade }, string|nil why
function Office.reader(playerId)
    local player = Config.FrameworkPlayer(playerId)
    local agency = player and player.job and book.agency(player.job)
    if not features.office or not agency or not Issue.reaches(agency.office, player.grade) then
        return nil, "no_access"
    elseif agency.duty and not player.duty then
        return nil, "off_duty"
    end
    return { player = player, agency = agency, grade = player.grade }
end

---@return table[]|false rows false without the feature
function Office.disputes(agency)
    return features.dispute and Config.DatabaseDisputes(agency.name, DISPUTES_MOST) or false
end

---@param rows table[]|false of Office.disputes
---@param uid integer who reads it
function Office.packDisputes(rows, agency, uid)
    if not rows then
        return false
    end
    local out = {}
    for i, bill in ipairs(rows) do
        local lines = {}
        for n, line in ipairs(bill.lines) do
            local template = line[1] and agency.byCode[line[1]]
            lines[n] = { template and template.index or line[1] or line[3], line[2] }
        end
        out[i] = Wire.disputes.pack({
            id = bill.id, kind = bill.kind, amount = bill.amount, paid = bill.paid, issuer = bill.issuer_name, name = bill.name, asked = bill.asked, text = bill.text, lines = lines,
            note = bill.note ~= "" and bill.note or nil, x = bill.x ~= 0 and bill.x or nil, y = bill.y ~= 0 and bill.y or nil, created = bill.created,
            mine = (bill.issuer == uid or bill.uid == uid) or nil, passed = bill.passed or nil,
        })
    end
    return out
end

---@param from integer
---@return table[]|false rows, boolean more
function Office.debtors(agency, from)
    local rule = features.debtors
    if not rule then
        return false, false
    end
    local known, rows = firsts[agency.name], nil
    if from == 0 and known and os.time() - known.at < KEEP then
        rows = known.rows
    else
        rows = Config.DatabaseDebtors(agency.name, rule.days, rule.amount, from, PAGE + 1)
        if from == 0 then
            firsts[agency.name] = { at = os.time(), rows = rows }
        end
    end
    local more = #rows > PAGE
    rows = table.move(rows, 1, math.min(#rows, PAGE), 1, {})
    for _, row in ipairs(rows) do
        row.here = Debtors.ofPerson(row.uid) and true or nil
    end
    return Wire.debtors.packAll(rows), more
end

--@ The first second of the day so many days ago
local function dayStart(ago)
    local now = os.date("*t")
    return os.time({ year = now.year, month = now.month, day = now.day - ago, hour = 0 })
end

local function sumsOf(agency)
    local known = sums[agency.name]
    if known and os.time() - known.at < KEEP then
        return known
    end
    local out = { at = os.time(), income = false, writers = false, held = 0, open = 0 }
    if features.office.income then
        local since, days = dayStart(INCOME_DAYS - 1), {}
        local pieces = Config.DatabaseIncome(agency.name, since, DAY)
        for i = 1, INCOME_DAYS do
            days[i] = pieces[i - 1] or 0
        end
        --@ The hour a clock is moved in autumn belongs to the last day
        days[INCOME_DAYS] = days[INCOME_DAYS] + (pieces[INCOME_DAYS] or 0)
        out.income, out.since = days, since
        out.held, out.open = Config.DatabaseWaiting(agency.name)
    end
    if features.office.writers then
        out.writers = Wire.writers.packAll(Config.DatabaseWriters({ agency.name }, os.time() - WRITER_DAYS * DAY, WRITERS_MOST))
    end
    sums[agency.name] = out
    return out
end

--@ Everything the window shows when it opens
function Office.open(playerId)
    local who, why = Office.reader(playerId)
    if not who then
        return false, why
    end
    local agency, person = who.agency, People.here(who.player)
    local all = sumsOf(agency)
    local debtors, more = Office.debtors(agency, 0)
    return true, {
        agency.index, Office.packDisputes(Office.disputes(agency), agency, person.uid), debtors, more, all.income, all.since or 0, all.held, all.open, all.writers,
        Issue.reaches(agency.judge, who.grade),
    }
end

---@param verdict integer a place of BillDispute.VERDICTS
---@return boolean ok, integer|string back or why
function Office.judge(playerId, id, verdict, amount, text)
    local who, why = Office.reader(playerId)
    if not who then
        return false, why
    end
    local person = People.here(who.player)
    return Court.judge(id, BillDispute.VERDICTS[verdict], amount, text, {
        playerId = playerId, person = person, name = ("%s, %s"):format(person.name, person.identifier), agency = who.agency.name, grade = who.grade,
    })
end

return Office
