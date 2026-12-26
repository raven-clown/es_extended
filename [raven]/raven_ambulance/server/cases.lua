MedicCases = {}

--@ Everything that is written down: who is down right now, and every case once it is over. Nobody waits for the database to get up. What
--@ could not be written is tried again, in the order it happened

local Cases, Fees = MedicCases, MedicFees

local settings <const>, zones <const> = MedicMedics.book.settings, MedicMedics.book.features.zones
local RETRY <const> = 5000
local CLEAN_EVERY <const> = 43200

local last, ready = 0, false
--@ { [identifier] = { job, ... } } writes that are not done yet, the first one runs
local queues = {}

---@return integer
function Cases.number()
    last = RavenMarks.stamp(last, os.time())
    return last
end

--@ False until the tables were read once, nobody is asked before that
function Cases.ready()
    return ready
end

local function work(identifier)
    local queue = queues[identifier]
    while queue[1] do
        local job = queue[1]
        local ok, err = pcall(job.write, job.told)
        if ok then
            table.remove(queue, 1)
            if job.after then
                job.after()
            end
        else
            if not job.told then
                job.told = true
                Console.error("cases", "%s of %s could not be written, it is tried again: %s", job.what, identifier, tostring(err))
            end
            Wait(RETRY)
        end
    end
    queues[identifier] = nil
end

---@param what string for the console
---@param write fun(again: boolean|nil) throws when it did not work. Running it twice has to be the same as once
---@param after fun()|nil
local function push(identifier, what, write, after)
    local job = { what = what, write = write, after = after }
    local queue = queues[identifier]
    if queue then
        queue[#queue + 1] = job
        return
    end
    queues[identifier] = { job }
    CreateThread(function()
        work(identifier)
    end)
end

--@ Nothing waits for the player any more, so their row can be read
local function settled(identifier)
    while queues[identifier] do
        Wait(50)
    end
end

function Cases.down(down)
    local copy = {}
    for key, value in pairs(down) do
        copy[key] = value
    end
    local now = os.time()
    push(down.identifier, "the death", function()
        Config.DatabaseDown(copy, now)
    end)
end

local function row(down)
    return { identifier = down.identifier, id = down.id, till = down.till, kind = down.kind, called = down.called, away = down.away }
end

function Cases.change(down)
    local copy, now = row(down), os.time()
    push(down.identifier, "the time", function()
        Config.DatabaseDownChange(copy, now)
    end)
end

function Cases.away(down)
    local copy, now = row(down), os.time()
    push(down.identifier, "leaving", function()
        Config.DatabaseDownAway(copy, now)
    end)
end

--@ { ["medic patient"] = os.time } of the last time it counted, and when the old ones were thrown away
local helped, swept = {}, 0

--@ Whether helping this patient counts for the medic. The same two shortly after are written down, but not counted
---@param medic string identifier
---@param patient string identifier
---@return boolean
function Cases.fresh(medic, patient)
    local key, now = medic .. " " .. patient, os.time()
    if helped[key] and now - helped[key] < settings.again then
        return false
    end
    if now - swept >= 60 then
        swept = now
        for other, at in pairs(helped) do
            if now - at >= settings.again then
                helped[other] = nil
            end
        end
    end
    helped[key] = now
    return true
end

--@ { [case] = ended } cases that are over and not in the table yet
local pending = {}

--@ Whether every case that ended before a moment is in the table. Waits a little for those that are on their way
---@return boolean
function Cases.written(before)
    for _ = 1, 100 do
        local open = false
        for _, ended in pairs(pending) do
            open = open or ended < before
        end
        if not open then
            return true
        end
        Wait(100)
    end
    return false
end

local members, listeners = function() end, {}

---@param run fun(case: table): table[]|nil who is on the way to a case that ends now, see MedicCrew.fill
function Cases.crew(run)
    members = run
end

---@param run fun(case: table) for every case that is over
function Cases.on(run)
    listeners[#listeners + 1] = run
end

--@ What other scripts get of a case
function Cases.public(case)
    local crew = {}
    for i, member in ipairs(case.crew or {}) do
        crew[i] = { identifier = member.medic, name = member.name, role = member.role, taken = member.taken, arrived = member.arrived }
    end
    return {
        id = case.id, how = MedicWire.ENDS[case.how], patient = case.patient, patientName = case.patientName, medic = case.medic ~= "" and case.medic or nil,
        medicName = case.medic ~= "" and case.medicName or nil, crew = crew, since = case.since, called = case.called, taken = case.taken, arrived = case.arrived, ended = case.ended,
        zone = case.zone ~= "" and case.zone or nil, place = case.place, fee = case.fee, paid = case.paid or 0, bill = (case.bill or 0) > 0 and case.bill or nil, counts = case.counts and true or false,
    }
end

--@ A case is over
---@param down table|nil who was down, nil for a treatment of somebody who was not
---@param case table|nil see insertCase in config.database.lua, nil when it is not kept
function Cases.close(identifier, down, case)
    if case then
        local zone = zones and MedicZones.at(settings.zones, case.x, case.y)
        case.zone = zone and settings.zones[zone].id or ""
        local treated = case.how == MedicWire.END.medic or case.how == MedicWire.END.group
        MedicCrew.fill(case, members(case), treated and function(medic)
            return Cases.fresh(medic, case.patient)
        end or nil)
        case.changed = math.max(case.ended, Fees.moment())
        pending[case.id] = case.ended
        for _, run in ipairs(listeners) do
            run(case)
        end
    end
    push(identifier, "the case", function(again)
        if down then
            Config.DatabaseUp(identifier, down.id, case, again)
        elseif case then
            Config.DatabaseCase(case, again)
        end
    end, case and function()
        pending[case.id] = nil
        Fees.add(case)
        local public = Cases.public(case)
        TriggerEvent("raven_ambulance:closed", public)
        RavenHooks.run("CaseClosed", public)
    end)
end

--@ What the table says about somebody who joins. Waits for the database as long as they are here
---@param here fun(): boolean
---@return table|nil
function Cases.of(identifier, here)
    while here() do
        settled(identifier)
        local ok, saved = pcall(Config.DatabaseDownOf, identifier)
        if ok then
            return saved
        end
        Console.error("cases", "whether %s is down could not be read, it is tried again: %s", identifier, tostring(saved))
        Wait(RETRY)
    end
end

---@param run fun() once everything is known
function Cases.start(run)
    while true do
        local ok, err = pcall(function()
            Config.DatabaseCreate()
            last = math.max(last, Config.DatabaseLast())
            Config.DatabaseDownsAway()
            Fees.start()
        end)
        if ok then
            break
        end
        Console.error("cases", "the tables could not be read, it is tried again: %s", tostring(err))
        Wait(RETRY)
    end
    ready = true
    CreateThread(run)
    local days = tonumber((Config.Cases or {}).days)
    while days and days > 0 do
        local ok, more = nil, nil
        repeat
            ok, more = pcall(Config.DatabaseClean, os.time() - math.floor(days * 86400))
            Wait(1000)
        until not ok or not more
        if not ok then
            Console.warning("cases", "old cases could not be deleted: %s", tostring(more))
        end
        Wait(CLEAN_EVERY * 1000)
    end
end

return Cases
