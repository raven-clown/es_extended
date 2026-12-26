PoliceRecords = {}

--@ Looking people up, and the prisoners. Nothing here can delete a line, and whatever changes somebody's time leaves one with a name

local Records, Officers, Numbers, Jail, Wanted, Charge, Charges = PoliceRecords, PoliceOfficers, PoliceNumbers, PoliceJail, PoliceWanted, PoliceCharge, PoliceCharges
local Wire, Writer = PoliceWire, PoliceWriter

local settings <const> = Officers.book.settings
local rule <const> = settings.records
--@ ms that is waited for what still has to be written
local SETTLE <const> = 5000
--@ Letters of a name that are needed to look for it
local LETTERS <const> = 2

---@param officerId integer
---@return table officer { identifier, name, source }
local function officerOf(officerId)
    local player = Config.FrameworkPlayer(officerId)
    return { identifier = player.identifier, name = player.name(), source = officerId }
end

local function foundRow(person)
    local wanted, player = Wanted.of(person.identifier), Config.FrameworkPlayerOf(person.identifier)
    return Wire.found.pack({
        who = Numbers.of(person.identifier), id = player and player.source or nil, name = PoliceBook.line(player and player.name() or person.name, 60), kind = wanted and wanted.kind or nil,
        reason = wanted and wanted.reason or nil, till = wanted and wanted.till > 0 and wanted.till or nil,
    })
end

--@ Names for the list on the left: whom officers look for, then who was charged last, or whatever was searched for
---@param ask table { text, kind = 1 or 2 of Wire.WANTED or nothing }
---@return table { rows, counts, more }
function Records.people(ask)
    local text, kind = PoliceBook.line(ask.text, 40), math.tointeger(ask.kind)
    kind = Wire.WANTED[kind or 0] and kind or nil
    local list, seen, rows = {}, {}, {}
    local function add(identifier, name)
        if identifier and not seen[identifier] then
            seen[identifier], list[#list + 1] = true, { identifier = identifier, name = name }
        end
    end
    local plain = text:lower()
    local wanted, counts = Wanted.list(kind, kind and text ~= "" and function(row)
        return row.name:lower():find(plain, 1, true) ~= nil
    end or nil)
    local number = text:find("^%d+$") and #text <= 5 and math.tointeger(tonumber(text)) or nil
    if text == "" or kind and not number then
        for _, row in ipairs(wanted) do
            add(row.who, row.name)
        end
    end
    if number then
        local player = Config.FrameworkPlayer(number)
        if player and (not kind or (Wanted.of(player.identifier) or {}).kind == kind) then
            add(player.identifier, player.name())
        end
    elseif not kind and text == "" and #list < rule.found then
        for _, row in ipairs(Config.DatabaseLately(rule.found)) do
            add(row.identifier, row.name)
        end
    elseif not kind and utf8.len(text) >= LETTERS then
        for _, row in ipairs(Config.DatabaseSearch(text, rule.found + 1)) do
            add(row.identifier, row.name)
        end
    end
    for i = 1, math.min(#list, rule.found) do
        rows[i] = foundRow(list[i])
    end
    return { rows = rows, counts = counts, more = #list > rule.found }
end

--@ { [playerId] = the newest search }, and { [playerId] = true } while one of theirs runs
local newest, searching = {}, {}

--@ A search by name reads every character, so an officer has one at a time. What was typed meanwhile waits, and only the last of it is looked up
---@return table|nil answer nil for one that a newer one replaced
function Records.search(playerId, ask)
    if PoliceBook.line(ask.text, 40) == "" then
        return Records.people(ask)
    end
    local mine = {}
    newest[playerId] = mine
    while searching[playerId] do
        Wait(50)
        if newest[playerId] ~= mine then
            return nil
        end
    end
    searching[playerId] = true
    local ok, answer = pcall(Records.people, ask)
    searching[playerId] = nil
    if newest[playerId] == mine then
        newest[playerId] = nil
    end
    if not ok then
        error(answer, 0)
    end
    return answer
end

local function recordRow(row)
    return Wire.record.pack({
        id = row.id, kind = row.kind, at = row.at, charges = Charges.wire(settings.chargeOf, row.charges), fine = row.fine > 0 and row.fine or nil, minutes = row.minutes > 0 and row.minutes or nil,
        place = row.place ~= "" and (settings.placeOf[row.place] or row.place) or nil, owed = row.owed > 0 and row.owed or nil, paid = row.paid > 0 and row.paid or nil, bill = row.bill > 0 and row.bill or nil,
        by = row.byName ~= "" and row.byName or nil, note = row.note ~= "" and row.note or nil,
    })
end

---@return table totals { times, jailed, fines, owed }
local function totalsOf(identifier)
    return Config.DatabaseTotals({ identifier })[identifier] or { times = 0, jailed = 0, fines = 0, owed = 0 }
end

--@ Everything of one person. With before only more of their records
---@param ask table { who, before }
---@return table|nil answer, string|nil why
function Records.person(ask)
    local identifier, before = Numbers.who(ask.who), math.tointeger(ask.before)
    if not identifier then
        return nil, "no_data"
    end
    if not before then
        Writer.settled(SETTLE)
    end
    local answer, found = { rows = {}, more = false }, Config.DatabaseRecords(identifier, before, rule.page + 1)
    if #found > rule.page then
        found[#found], answer.more = nil, true
    end
    for i, row in ipairs(found) do
        answer.rows[i] = recordRow(row)
    end
    if before then
        return answer
    end
    local player = Config.FrameworkPlayerOf(identifier)
    local about = player and player.card() or Config.DatabasePerson(identifier) or { name = found[1] and found[1].name or "?" }
    answer.person = {
        name = PoliceBook.line(about.name, 60), birth = about.birth, sex = about.sex, job = not settings.card.jobless[about.job or ""] and about.jobLabel or nil, phone = Config.Phone.number(identifier),
        id = player and player.source or nil, left = Jail.left(identifier) > 0 and Jail.left(identifier) or nil,
    }
    answer.totals, answer.wanted = totalsOf(identifier), {}
    for i, row in ipairs(Wanted.all(identifier)) do
        answer.wanted[i] = Wire.wanted.pack({ kind = row.kind, reason = row.reason, at = row.at, by = row.byName ~= "" and row.byName or nil, till = row.till > 0 and row.till or nil })
    end
    return answer
end

---@return table { rows }
function Records.prisoners()
    local rows = {}
    for i, row in ipairs(Jail.list()) do
        rows[i] = Wire.prisoner.pack({
            who = Numbers.of(row.identifier), id = row.id, name = row.name, place = settings.placeOf[row.place] or row.place, charges = Charges.wire(settings.chargeOf, row.charges), left = row.left,
            total = row.total, since = row.since, by = row.byName ~= "" and row.byName or nil,
        })
    end
    return { rows = rows }
end

--@ Less time for a prisoner, or out of jail
---@param ask table { who, minutes, reason }
---@param free boolean
---@return table|nil answer, string|nil why
function Records.shorten(officerId, ask, free)
    local identifier, minutes = Numbers.who(ask.who), math.tointeger(ask.minutes)
    local reason, officer = PoliceBook.line(ask.reason, 100), officerOf(officerId)
    if not identifier or not free and (not minutes or minutes < 1) then
        return nil, "not_now"
    elseif identifier == officer.identifier then
        return nil, "not_yourself"
    elseif utf8.len(reason) < settings.jail.reason then
        return nil, "need_reason"
    end
    local name = nil
    for _, row in ipairs(Jail.list()) do
        name = row.identifier == identifier and row.name or name
    end
    if not name then
        return nil, "not_jailed"
    end
    Records.cut(identifier, name, not free and minutes * 60 or nil, reason, officer)
    Config.FrameworkNotify(officerId, free and "freed" or "shortened", "success", name)
    return { ok = true }
end

--@ Also for scripts
---@param seconds integer|nil nil lets them out
---@param officer table|nil { identifier, name, source }
---@return boolean done
function Records.cut(identifier, name, seconds, reason, officer)
    local record = {
        id = Numbers.next(), kind = Wire.RECORD.free, who = identifier, name = name, at = os.time(), by = officer and officer.identifier or "", byName = officer and PoliceBook.line(officer.name, 60) or "",
        charges = {}, fine = 0, minutes = 0, place = "", note = reason, case = 0, step = 0, owed = 0,
    }
    if not Jail.cut(identifier, seconds, record, officer and "officer" or "script", officer) then
        return false
    end
    Config.FrameworkLog("Release", ("%s took %d minutes of the time of %s: %s"):format(record.byName ~= "" and record.byName or "A script", record.minutes, name, reason), officer and officer.source or nil,
        nil, { record = record.id, target = identifier, minutes = record.minutes })
    return true
end

--@ Officers look for somebody from now on
---@param ask table { who, kind, reason, days = place in Config.Wanted.days }
---@return table|nil answer, string|nil why
function Records.warrant(officerId, ask)
    local identifier, kind, days = Numbers.who(ask.who), math.tointeger(ask.kind), settings.wanted.days[math.tointeger(ask.days) or 0]
    if not identifier or not Wire.WANTED[kind or 0] or not days then
        return nil, "not_now"
    elseif identifier == officerOf(officerId).identifier then
        return nil, "not_yourself"
    end
    local player = Config.FrameworkPlayerOf(identifier)
    local about = player and { name = player.name() } or Config.DatabasePerson(identifier)
    if not about then
        return nil, "no_data"
    end
    --@ The database may have taken a while
    if not Officers.may(officerId, "wanted") then
        return nil, "no_right"
    end
    local ok, why = Wanted.put({ identifier = identifier, name = about.name }, kind, ask.reason, days, officerOf(officerId))
    return ok and { ok = true } or nil, why
end

---@param ask table { who, kind }
function Records.lift(officerId, ask)
    local identifier, officer = Numbers.who(ask.who), officerOf(officerId)
    if identifier == officer.identifier then
        return nil, "not_yourself"
    elseif not identifier or not Wanted.lift(identifier, math.tointeger(ask.kind) or 0, officer) then
        return nil, "not_wanted"
    end
    return { ok = true }
end

--@ For scripts. Waits for the database
---@return table { identifier, name, times, jailed, fines, owed, left, wanted, records }
function Records.public(identifier)
    Writer.settled(SETTLE)
    local out, player = totalsOf(identifier), Config.FrameworkPlayerOf(identifier)
    out.who, out.identifier, out.left, out.wanted, out.records = nil, identifier, Jail.left(identifier), {}, {}
    for i, row in ipairs(Wanted.all(identifier)) do
        out.wanted[i] = Wanted.public(row)
    end
    for i, row in ipairs(Config.DatabaseRecords(identifier, nil, rule.page)) do
        out.records[i] = Charge.public(row)
        out.name = out.name or row.name
    end
    out.name = player and player.name() or out.name
    return out
end

return Records
