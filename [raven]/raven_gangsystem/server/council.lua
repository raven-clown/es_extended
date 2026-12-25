GangOffice = {}

--@ Who is in the council, and the lists only the council reads

local Office = GangOffice
local State, Views, Council, Deeds = GangState, GangViews, GangCouncil, GangDeeds
local book = State.book
local SHOW <const> = 100
local STAFF_MS <const> = 30000
local REPORT_SECONDS <const> = 60
local QUIET <const> = { [Deeds.id("points")] = true, [Deeds.id("points_reset")] = true, [Deeds.id("reward")] = true }

local jobs, problems = Council.read(Config.Council.jobs)
for _, text in ipairs(problems) do
    State.problems[#State.problems + 1] = text
end

local places, misplaced = GangLimits.places(Config.Council.at)
State.problems[#State.problems + 1] = misplaced

local function there(playerId)
    if not places then
        return true
    end
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return false
    end
    local at = GetEntityCoords(ped)
    for _, place in ipairs(places) do
        if #(at - place.coords) <= place.radius then
            return true
        end
    end
    return false
end

--@ The job alone, wherever they are
local function rightsOf(playerId)
    if Config.Council.admin and Config.FrameworkIsAdmin(playerId) then
        return Council.all(), true
    end
    local job, grade, duty = Config.FrameworkJob(playerId)
    if Config.Council.duty and not duty then
        return nil
    end
    local rights = Council.rights(jobs, job, grade)
    if rights and not GangRewards.limits then
        rights.prize = nil
    end
    return rights, false
end

---@return table|nil rights, string|nil why, boolean|nil admin
function Office.rights(playerId)
    if not State.on("council") then
        return nil, "no_council"
    end
    local rights, admin = rightsOf(playerId)
    if not rights then
        return nil, "no_council"
    end
    local person = State.person(playerId)
    if person then
        person.council = os.time()
    end
    if not admin and not there(playerId) then
        return nil, "council_place"
    end
    return rights, nil, admin
end

--@ Why this council member may not do this, or nil
---@param right string|string[] One of a list is enough
---@param gang table|nil The gang it is about
function Office.barred(playerId, right, gang)
    local rights, why, admin = Office.rights(playerId)
    if not rights then
        return why
    end
    local has = false
    for _, name in ipairs(type(right) == "table" and right or { right }) do
        has = has or rights[name] == true
    end
    if not has then
        return "no_right"
    end
    if gang and not admin and not Config.Council.ownGang and right ~= "see" then
        local person = State.person(playerId)
        if person and book:memberIn(person.identifier, gang.id) then
            return "own_gang"
        end
    end
end

--@ The window has no button for this, unless they lost the job a moment ago
function Office.report(person, what)
    local now = os.time()
    if not State.on("council") or now - (person.council or 0) <= 300 or now - (person.reported or 0) < REPORT_SECONDS then
        return
    end
    person.reported = now
    local detail = ("asked the council for %s without being in it"):format(what)
    if not Config.FrameworkFlag or not Config.FrameworkFlag(person.source, detail) then
        Console.cheat("council", "%s (id %d, %s) %s", person.name, person.source, person.identifier, detail)
    end
end

function Office.waits()
    local out, now = {}, os.time()
    for _, wait in pairs(State.waits) do
        if wait.till > now then
            local gang = book.gangs[wait.gang] or State.gone[wait.gang]
            out[#out + 1] = { key = wait.key, name = wait.name, till = wait.till, at = wait.at, why = wait.why, tag = gang and gang.tag, gang = gang and gang.name }
        end
    end
    table.sort(out, function(a, b)
        return a.at > b.at
    end)
    for i = #out, SHOW + 1, -1 do
        out[i] = nil
    end
    return out
end

function Office.waitOf(key)
    for identifier, wait in pairs(State.waits) do
        if wait.key == key then
            return identifier
        end
    end
end

function Office.gone()
    local out = {}
    for _, gang in pairs(State.gone) do
        local locked = GangCars.waiting(gang)
        out[#out + 1] = {
            id = gang.id, type = gang.type, name = gang.name, tag = gang.tag, color = gang.color, shape = gang.shape, logo = Views.logo(gang),
            at = gang.gone, till = gang.gone + Config.KeepDisbanded * 86400, count = #(State.decode(gang.roster) or {}),
            cars = locked > 0 and locked or nil,
        }
    end
    table.sort(out, function(a, b)
        return a.at > b.at
    end)
    return out
end

--@ One page of the history with short names, the way the window reads it
--@ Marks for the council only are not in the history others read
local function publicMarks(text)
    local out = {}
    for name in (text or ""):gmatch("[^,%s]+") do
        local mark = Config.Marks[name]
        if mark and mark.who ~= "council" then
            out[#out + 1] = name
        end
    end
    return #out > 0 and table.concat(out, ", ") or nil
end

---@param council boolean|nil Whether the reader is in the council
---@return table page more is the id to go on from, or false
function Office.page(gangId, group, before, council)
    local size = Config.History.page
    local whats = Deeds.of(group, State.kinds.features)
    if #whats == 0 then
        return { rows = {}, more = false }
    end
    local rows = Config.DatabaseHistory(gangId, whats, before, size + 1)
    local out = {}
    for i = 1, math.min(size, #rows) do
        local row = rows[i]
        local was, is = row.before, row.after
        local hide = row.what == Deeds.id("marks") and not council
        if hide then
            was, is = publicMarks(was), publicMarks(is)
        end
        local office = (tonumber(row.council) or 0) > 0
        --@ Who in the council changed points is not for the gang, as in the log of the ranking
        local quiet = office and not council and QUIET[row.what]
        if not hide or was ~= is then
            out[#out + 1] = {
                id = row.id, at = row.at, what = row.what, council = office or nil, by = not quiet and row.actor_name or nil, who = row.target, before = was, after = is,
                tag = not gangId and row.tag or nil, gang = not gangId and row.gang_name or nil,
            }
        end
    end
    return { rows = out, more = #rows > size and rows[size].id }
end

local staff, steps, staffAt = nil, nil, -STAFF_MS

--@ Everybody with a job of the council. Read again after half a minute at the soonest
---@param full boolean With what they did last, only for the council
function Office.staff(full)
    if not staff or GetGameTimer() - staffAt > STAFF_MS then
        local names, labels = {}, Config.FrameworkJobs()
        for name in pairs(jobs) do
            names[#names + 1] = name
        end
        local rows = #names > 0 and Config.DatabaseWorkers(names, SHOW) or {}
        local list, ids = {}, {}
        for _, row in ipairs(rows) do
            if Council.rights(jobs, row.job, row.job_grade) then
                list[#list + 1] = { identifier = row.identifier, name = ("%s %s"):format(row.firstname or "", row.lastname or ""), grade = ((labels[row.job] or {}).grades or {})[row.job_grade] or row.job }
                ids[#ids + 1] = row.identifier
            end
        end
        local last = {}
        for _, row in ipairs(Config.DatabaseLastDone(ids)) do
            last[row.actor] = { at = row.at, what = row.what, who = row.target, before = row.before, after = row.after, tag = row.tag }
        end
        for _, entry in ipairs(list) do
            entry.last = last[entry.identifier]
        end
        steps = {}
        for name, grades in pairs(jobs) do
            for _, step in ipairs(grades) do
                steps[#steps + 1] = { job = name, grade = step.grade, label = ((labels[name] or {}).grades or {})[step.grade] or ("%s %d"):format(name, step.grade), mask = Council.mask(Council.rights(jobs, name, step.grade)) }
            end
        end
        table.sort(steps, function(a, b)
            if a.job ~= b.job then
                return a.job < b.job
            end
            return a.grade < b.grade
        end)
        staff, staffAt = list, GetGameTimer()
    end
    local out = {}
    for i, entry in ipairs(staff) do
        out[i] = { name = entry.name, grade = entry.grade, on = State.personOf(entry.identifier) ~= nil or nil, last = full and entry.last or nil }
    end
    return { people = out, grades = steps }
end
return Office
