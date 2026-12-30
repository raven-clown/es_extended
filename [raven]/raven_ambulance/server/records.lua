MedicRecords = {}

--@ Old cases and what each medic did. The time on duty is counted here, everything else comes with the cases

local Records, Medics, Cases, Down = MedicRecords, MedicMedics, MedicCases, MedicDown
local Crew = MedicCrew

local features <const>, settings <const> = Medics.book.features, Medics.book.settings
local TICK <const>, SAVE_EVERY <const>, MOVED <const> = 30, 2, 2
local FAILED <const> = { MedicWire.END.expired, MedicWire.END.giveup, MedicWire.END.leave, MedicWire.END.nobody }

--@ { [identifier] = { day, name, duty, skips, loaded, dirty } } of today, also of medics who left, so joining again never counts from an old number
local days = {}
--@ { [medicId] = { at, moved } }
local stood = {}
local today = { day = 0, cases = 0, arrivals = 0, arrive = 0 }

--@ Numbers for people in old cases, a page never gets an identifier
local numbers, people, names = {}, {}, {}

---@param name string what they were called there
---@return integer|nil
function Records.number(identifier, name)
    if not identifier or identifier == "" then
        return nil
    end
    if not numbers[identifier] then
        people[#people + 1] = identifier
        numbers[identifier] = #people
    end
    names[numbers[identifier]] = name or names[numbers[identifier]]
    return numbers[identifier]
end

---@return string|nil identifier, string|nil name
function Records.person(number)
    number = math.tointeger(number) or 0
    return people[number], names[number]
end

--@ What the medics did today, together
---@return integer cases, integer|nil average seconds until a medic was there
function Records.today()
    if today.day ~= Crew.day(os.time()) then
        today = { day = Crew.day(os.time()), cases = 0, arrivals = 0, arrive = 0 }
    end
    return today.cases, today.arrivals > 0 and today.arrive // today.arrivals or nil
end

Cases.on(function(case)
    Records.today()
    for _, member in ipairs(case.crew) do
        if member.sums then
            today.cases = today.cases + (member.medic == case.medic and member.sums.cases or 0)
            today.arrivals, today.arrive = today.arrivals + member.sums.arrivals, today.arrive + member.sums.arrive
        end
    end
end)

--@ When a span of the page starts: today, this week, this month, or everything
---@param code any 1 to 4
---@return integer|nil
function Records.since(code)
    local now = os.date("*t")
    local day = now.day
    if code == 2 then
        day = day - (now.wday + 5) % 7
    elseif code == 3 then
        day = 1
    elseif code ~= 1 then
        return nil
    end
    return os.time({ year = now.year, month = now.month, day = day, hour = 0, min = 0, sec = 0 })
end

--@ filter of the export getHistory, checked
---@return table
function Records.filter(raw)
    raw = type(raw) == "table" and raw or {}
    local out = { limit = math.max(1, math.min(500, math.tointeger(tonumber(raw.limit)) or 100)) }
    for _, name in ipairs({ "medic", "patient", "zone" }) do
        out[name] = type(raw[name]) == "string" and raw[name] or nil
    end
    for _, name in ipairs({ "from", "to", "ended", "id" }) do
        out[name] = math.tointeger(tonumber(raw[name]))
    end
    local hows = raw.failed and FAILED or nil
    if type(raw.how) == "string" then
        hows = { MedicWire.END[raw.how] or 0 }
    end
    out.hows = hows
    return out
end

---@param playerId integer who looks
---@param ask table { mine, failed, zone, span, medic, ended, id } from the page
---@return table[] rows, boolean more
function Records.history(playerId, ask)
    local zone, own = settings.zones[math.tointeger(ask.zone) or 0], Config.FrameworkPlayer(playerId)
    local filter = Records.filter({ failed = ask.failed == true, ended = ask.ended, id = ask.id, limit = settings.page + 1, from = Records.since(ask.span) })
    filter.zone = zone and zone.id
    filter.medic = ask.mine == true and own.identifier or Records.person(ask.medic)
    local rows, more = Config.DatabaseHistory(filter), false
    if #rows > settings.page then
        rows[#rows], more = nil, true
    end
    local out = {}
    for i, row in ipairs(rows) do
        local first, helpers = row.crew[1], {}
        for _, member in ipairs(row.crew) do
            if member.medic == row.medic then
                first = member
            end
        end
        for _, member in ipairs(row.crew) do
            if member ~= first then
                helpers[#helpers + 1] = member.name
            end
        end
        local place = nil
        for n, entry in ipairs(settings.zones) do
            place = entry.id == row.zone and n or place
        end
        local timed = row.taken > 0 and row.medic ~= ""
        out[i] = MedicWire.old.pack({
            id = row.id, at = row.ended, name = row.patientName, medic = first and first.name or nil, helpers = #helpers > 0 and helpers or nil, zone = place or row.zone ~= "" and row.zone or nil,
            how = row.how, arrive = timed and row.arrived > 0 and math.max(0, row.arrived - row.taken) or nil, finish = timed and math.max(0, row.ended - row.taken) or nil,
            fee = row.fee, paid = row.paid, open = row.step > 0 or nil, who = Records.number(row.patient, row.patientName),
        })
    end
    return out, more
end

---@return table[]
function Records.stats(ask)
    local from = Records.since(ask.span)
    local rows = Config.DatabaseSums(from and Crew.day(from) or 0, Crew.day(os.time()))
    for i, row in ipairs(rows) do
        local mine = days[row.medic]
        rows[i] = MedicWire.sum.pack({
            who = Records.number(row.medic, row.name), name = row.name, cases = row.cases, arrive = row.arrivals > 0 and row.arrive // row.arrivals or nil,
            finish = row.arrivals > 0 and row.finish // row.arrivals or nil, skips = row.skips + (mine and mine.loaded and mine.skips - mine.saved[2] or 0),
            duty = row.duty + (mine and mine.loaded and mine.duty - mine.saved[1] or 0), fees = row.fees,
        })
    end
    return rows
end

---@param medic string identifier
---@return table { cases, arrive, finish, skips, duty, fees }
function Records.of(medic, from, to)
    from, to = math.tointeger(tonumber(from)), math.tointeger(tonumber(to))
    local row = Config.DatabaseSums(from and Crew.day(from) or 0, Crew.day(to or os.time()), medic, 1)[1] or { cases = 0, arrivals = 0, skips = 0, duty = 0, fees = 0 }
    return {
        cases = row.cases, arrive = row.arrivals > 0 and row.arrive / row.arrivals or nil, finish = row.arrivals > 0 and row.finish / row.arrivals or nil, skips = row.skips, duty = row.duty,
        fees = row.fees,
    }
end

local function load(identifier, entry)
    CreateThread(function()
        while days[identifier] == entry do
            local ok, duty, skips = pcall(Config.DatabaseDuty, entry.day, identifier)
            if ok then
                entry.duty, entry.skips, entry.saved, entry.loaded = entry.duty + duty, entry.skips + skips, { duty, skips }, true
                return
            end
            Wait(5000)
        end
    end)
end

local function write(identifier, entry)
    if not entry.loaded or not entry.dirty then
        return
    end
    entry.dirty = false
    local duty, skips = entry.duty, entry.skips
    local ok = pcall(Config.DatabaseDutySave, entry.day, identifier, entry.name, duty, skips)
    if ok then
        entry.saved = { duty, skips }
    else
        entry.dirty = true
    end
end

--@ The numbers of a medic for today
local function mine(medicId)
    local who = Medics.all()[medicId]
    if not who then
        return nil
    end
    local day, entry = Crew.day(os.time()), days[who.identifier]
    if not entry or entry.day ~= day then
        local old = entry
        entry = { day = day, name = who.name, duty = 0, skips = 0, saved = { 0, 0 } }
        days[who.identifier] = entry
        load(who.identifier, entry)
        if old then
            CreateThread(function()
                write(who.identifier, old)
            end)
        end
    end
    return entry
end

--@ They were asked for a case and did not take it
function Records.skip(medicId)
    local entry = features.stats and mine(medicId)
    if entry then
        entry.skips, entry.dirty = entry.skips + 1, true
    end
end

--@ Whether a medic moved in the last minutes. Standing around is no duty
local function awake(medicId, now)
    local at, last = Down.coords(medicId), stood[medicId]
    if not at then
        return false
    elseif not last or #(at - last.at) > MOVED then
        stood[medicId] = { at = at, moved = now }
        return true
    end
    return settings.idle == 0 or now - last.moved < settings.idle
end

local function count(seconds)
    local now = os.time()
    for medicId in pairs(Medics.all()) do
        if awake(medicId, now) then
            local entry = mine(medicId)
            if entry then
                entry.duty, entry.dirty = entry.duty + seconds, true
            end
        end
    end
end

local function saveAll()
    local list = {}
    for identifier in pairs(days) do
        list[#list + 1] = identifier
    end
    for _, identifier in ipairs(list) do
        local entry = days[identifier]
        write(identifier, entry)
        if entry.day ~= Crew.day(os.time()) and not entry.dirty then
            days[identifier] = nil
        end
    end
end

Medics.onChange(function(medicId, on)
    stood[medicId] = nil
    if on and features.stats then
        mine(medicId)
    end
end)

function Records.start()
    if features.dispatch then
        local day = Crew.day(os.time())
        local ok, row = pcall(Config.DatabaseDay, day, Records.since(1))
        Records.today()
        if ok and today.day == day then
            today.cases, today.arrivals, today.arrive = today.cases + row.cases, today.arrivals + row.arrivals, today.arrive + row.arrive
        end
    end
    if not features.stats then
        return
    end
    CreateThread(function()
        local turn = 0
        while true do
            Wait(TICK * 1000)
            count(TICK)
            turn = turn + 1
            if turn % SAVE_EVERY == 0 then
                saveAll()
            end
        end
    end)
end

return Records
