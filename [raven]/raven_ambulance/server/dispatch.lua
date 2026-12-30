MedicDispatch = {}

--@ Which medic goes to whom. A job is everybody who is down in one place and called. The medics in the queue are asked one after the other,
--@ and a job never has more medics than it wants: everything that gives one to a medic goes through assign()

local Dispatch, Down, Medics, Cases, Records, Blacklist, Quiet = MedicDispatch, MedicDown, MedicMedics, MedicCases, MedicRecords, MedicBlacklist, MedicQuiet
local Wire, Zones = MedicWire, MedicZones

local features <const>, settings <const> = Medics.book.features, Medics.book.settings
local on <const>, rule <const> = features.dispatch, settings.dispatch
local LOOK_MS <const>, WALK_MS <const>, STEP <const> = 500, 2000, 5
--@ People every medic is told of within LOOK_MS, the others follow in the next looks
local SHOUTS <const> = 10

--@ { [number] = job }, { [case] = job }, { [medicId] = work } and { [medicId] = job } who is being asked
--@ job = { n, patients = { { case, playerId, name, identifier, till, phone, quiet } }, x, y, z, bucket, zone, called, calls, crew = { work, ... }, want,
--@ asked = { [medicId] = os.time }, offer = { id, till }, note, again, wanted }
--@ quiet and wanted (the name of who asks for one more) are told to all medics as soon as nobody of the queue can be asked
--@ work = { id, medic, name, taken, arrived, at, moved, before } before is their entry in the queue, nil when they were not in it
--@ A patient with service called the number of the medics and is not down. Their job has it too until they go down, caller is their identifier
local jobs, byCase, works, offers = {}, {}, {}, {}
--@ { [identifier] = case } of those callers
local callers = {}
local queue <const> = MedicQueue.new()
--@ { [medicId] = os.time } since when they are not in the queue, and { [medicId] = place in Config.Zones }
local outside, zones = {}, {}
local last, auto = 0, rule.pick ~= "manual"
local pick <const> = rule.pick == "manual" and "turn" or rule.pick
--@ What the cards and the patients were told last, so only what changed is sent
local corners, lines = {}, {}

function Dispatch.jobs()
    return jobs
end

function Dispatch.auto()
    return auto
end

--@ What a medic does right now
---@return string state one of Wire.STATES
---@return integer since
---@return table|nil job
---@return integer|nil place in the queue
function Dispatch.state(medicId)
    local work, offer = works[medicId], offers[medicId]
    if work then
        return "busy", work.taken, work.job
    end
    local place = queue.place(medicId)
    local since = place and queue.all()[place].since or outside[medicId] or os.time()
    if offer then
        return "asked", since, offer, place
    end
    return place and "queue" or "out", since, nil, place
end

---@return integer|nil
function Dispatch.zoneOf(medicId)
    return zones[medicId]
end

local function gapTo(job, playerId)
    local at = Down.coords(playerId)
    if not at or GetPlayerRoutingBucket(playerId) ~= job.bucket then
        return nil
    end
    return #(at - vector3(job.x, job.y, job.z))
end

--@ Meters to the closest patient of a job, they can lie apart from each other
---@return number|nil
local function nearest(job, medicId)
    local best, at = gapTo(job, medicId), Down.coords(medicId)
    for i = 2, best and #job.patients or 0 do
        local lies = job.patients[i].playerId and Down.coords(job.patients[i].playerId)
        best = lies and math.min(best, #(at - lies)) or best
    end
    return best
end

--@ The cases in the order they called
---@param open boolean|nil only those without a medic
---@return table[]
local function sorted(open)
    local list = {}
    for _, job in pairs(jobs) do
        if not open or #job.crew == 0 then
            list[#list + 1] = job
        end
    end
    table.sort(list, function(a, b)
        if a.called ~= b.called then
            return a.called < b.called
        end
        return a.n < b.n
    end)
    return list
end

Dispatch.sorted = sorted

--@ What a script gets of a job
function Dispatch.public(job)
    local patients, medics = {}, {}
    for i, patient in ipairs(job.patients) do
        patients[i] = { id = patient.case, playerId = patient.playerId, identifier = patient.identifier, name = patient.name }
    end
    for i, work in ipairs(job.crew) do
        medics[i] = work.id
    end
    return {
        id = job.patients[1].case, patients = patients, medics = medics, coords = vector3(job.x, job.y, job.z), called = job.called, zone = job.zone and settings.zones[job.zone].id or nil,
        want = job.want, note = job.note,
    }
end

--@ The soonest moment one of them gets up without help
local function till(job)
    local best
    for _, patient in ipairs(job.patients) do
        local down = patient.playerId and Down.of(patient.playerId)
        local at = down and down.till or not patient.service and patient.till
        best = at and (not best or at < best) and at or best
    end
    return best
end

function Dispatch.till(job)
    return till(job)
end

function Dispatch.marked(job)
    for _, patient in ipairs(job.patients) do
        if Blacklist.has(patient.identifier) then
            return true
        end
    end
    return false
end

local function card(job, seconds, helper)
    local ends = till(job)
    return Wire.job.pack({
        n = job.n, name = job.patients[1].name, x = job.x, y = job.y, z = job.z, left = ends and math.max(0, ends - os.time()) or nil, count = #job.patients, want = job.want,
        medics = #job.crew, seconds = seconds, helper = helper or nil, marked = Dispatch.marked(job) or nil, note = job.note,
        service = job.service,
    })
end

--@ The card of everybody who is on the way to this job
local function tellCrew(job)
    for _, work in ipairs(job.crew) do
        TriggerClientEvent("raven_ambulance:job", work.id, card(job))
    end
end

local function tellCorners()
    if not on.corner then
        return
    end
    local waiting, places = 0, {}
    for _, job in pairs(jobs) do
        waiting = waiting + (#job.crew == 0 and 1 or 0)
    end
    for place, entry in ipairs(queue.all()) do
        places[entry.id] = place
    end
    for medicId in pairs(Medics.all()) do
        local place = not works[medicId] and places[medicId] or nil
        local key = place and ("%d %d %d"):format(place, queue.size(), waiting) or nil
        if corners[medicId] ~= key then
            corners[medicId] = key
            TriggerClientEvent("raven_ambulance:queue", medicId, place or false, queue.size(), waiting)
        end
    end
end

--@ What everybody who called sees of it
local function tellPatients()
    for place, job in ipairs(sorted(true)) do
        for _, patient in ipairs(job.patients) do
            if patient.playerId then
                local key = ("%s %d"):format(job.again, place)
                if lines[patient.playerId] ~= key then
                    lines[patient.playerId] = key
                    TriggerClientEvent("raven_ambulance:line", patient.playerId, Wire.LINE[job.again and "again" or "place"], place)
                end
            end
        end
    end
    for _, job in pairs(jobs) do
        local first, best = job.crew[1], nil
        for _, work in ipairs(job.crew) do
            local meters = nearest(job, work.id)
            best = meters and (not best or meters < best) and meters or best
        end
        for _, patient in ipairs(first and job.patients or {}) do
            if patient.playerId then
                --@ false while the medic is somewhere without a way to the patient
                local meters = best and math.floor(best / STEP) * STEP or false
                local key = ("%s %s"):format(first.name, meters)
                if lines[patient.playerId] ~= key then
                    lines[patient.playerId] = key
                    TriggerClientEvent("raven_ambulance:line", patient.playerId, Wire.LINE.coming, first.name, meters)
                end
            end
        end
    end
end

local function stopOffer(job)
    local offer = job.offer
    if not offer then
        return
    end
    job.offer, offers[offer.id] = nil, nil
    TriggerClientEvent("raven_ambulance:offer", offer.id, false)
end

--@ Whether the queue can ask them
local function free(medicId)
    return Medics.is(medicId) and not Down.of(medicId) and not works[medicId] and not offers[medicId] and not Quiet.is(medicId)
end

--@ Whether a medic called for this one themself
local function called(job, medicId)
    local who = Medics.all()[medicId]
    for _, patient in ipairs(who and job.patients or {}) do
        if patient.playerId == medicId or patient.caller == who.identifier then
            return true
        end
    end
    return false
end

---@return boolean asked
local function ask(job)
    local medicId = queue.pick(pick, function(id)
        local asked = job.asked[id]
        return free(id) and (not asked or os.time() - asked >= rule.again) and gapTo(job, id) ~= nil and not called(job, id)
    end, function(id)
        return gapTo(job, id)
    end, function(id)
        return job.zone ~= nil and zones[id] == job.zone
    end)
    if not medicId then
        return false
    end
    job.offer = { id = medicId, till = GetGameTimer() + rule.answer * 1000 }
    offers[medicId] = job
    TriggerClientEvent("raven_ambulance:offer", medicId, card(job, rule.answer, #job.crew > 0))
    return true
end

--@ They did not take it: the next one is asked, and they are the last in the queue now
local function skipped(medicId, job)
    job.asked[medicId] = os.time()
    if queue.place(medicId) then
        queue.enter(medicId, os.time())
    end
    Records.skip(medicId)
end

local loud = function() end

---@param run fun(playerId: integer) for a call that only the queue heard of, and nobody of the queue can be asked
function Dispatch.onUnheard(run)
    loud = run
end

--@ How many messages to every medic are left, and when they were filled up again
local shouts, filled = 0, -LOOK_MS

local function unheard(job)
    if job.wanted and shouts > 0 then
        shouts = shouts - 1
        for other in pairs(Medics.all()) do
            if not works[other] then
                Config.FrameworkNotify(other, "more_wanted", "info", job.wanted)
            end
        end
        job.wanted = nil
    end
    for _, patient in ipairs(#job.crew == 0 and job.patients or {}) do
        if patient.quiet and shouts > 0 then
            patient.quiet, shouts = false, shouts - 1
            loud(patient.playerId)
        end
    end
end

--@ Looks at every job that needs a medic, the one that waits the longest first
local function look()
    --@ { [bucket] = how many of the queue can be asked there }
    local list, spare, now = sorted(), {}, GetGameTimer()
    if now - filled >= LOOK_MS then
        shouts, filled = SHOUTS, now
    end
    for _, job in ipairs(list) do
        local offer = job.offer
        if offer and now >= offer.till then
            stopOffer(job)
            skipped(offer.id, job)
            Config.FrameworkNotify(offer.id, "turn_over", "info")
        end
    end
    for _, entry in ipairs(#list > 0 and auto and on.queue and queue.all() or {}) do
        if free(entry.id) then
            local bucket = GetPlayerRoutingBucket(entry.id)
            spare[bucket] = (spare[bucket] or 0) + 1
        end
    end
    for _, job in ipairs(list) do
        if not job.offer and #job.crew < job.want then
            local left = spare[job.bucket] or 0
            if left > 0 and ask(job) then
                spare[job.bucket] = left - 1
            else
                unheard(job)
            end
        end
    end
    tellCorners()
end

local coming = false

--@ Something changed. Everything of the same moment is looked at once, many can call together
local function soon()
    if coming then
        return
    end
    coming = true
    SetTimeout(0, function()
        coming = false
        look()
        tellPatients()
    end)
end

--@ Whether the queue hears of a new case first. The others only get a message when nobody of it can be asked, see unheard()
---@return boolean
function Dispatch.asks()
    if not on or not on.queue or not auto then
        return false
    end
    for _, entry in ipairs(queue.all()) do
        if not Quiet.is(entry.id) then
            return true
        end
    end
    return false
end

local function drop(work)
    local job = work.job
    for i, entry in ipairs(job.crew) do
        if entry == work then
            table.remove(job.crew, i)
            break
        end
    end
    works[work.id] = nil
    TriggerClientEvent("raven_ambulance:job", work.id, false)
end

--@ A medic does not go there any more, the job looks for the next one
---@param why string "stalled", "down", "left" or "gave_up"
function Dispatch.release(medicId, why)
    local work = works[medicId]
    if not work then
        return false, "not_now"
    end
    local job = work.job
    drop(work)
    job.asked[medicId], job.again = os.time(), #job.crew == 0
    if #job.crew == 0 then
        job.lost = job.lost or {}
        job.lost[#job.lost + 1] = work
        job.want, job.wanted = 1, nil
        for _, patient in ipairs(job.patients) do
            patient.quiet = patient.playerId ~= nil and Dispatch.asks()
        end
    end
    if work.before and why ~= "left" and Medics.is(medicId) then
        queue.enter(medicId, os.time())
    else
        outside[medicId] = os.time()
    end
    if why ~= "left" then
        Config.FrameworkNotify(medicId, "case_" .. why, "info")
    end
    TriggerEvent("raven_ambulance:released", medicId, job.patients[1].case, why)
    tellCrew(job)
    soon()
    return true
end

--@ The only place where a medic gets a job
local function assign(player, job)
    local medicId, now = player.source, os.time()
    for _, other in pairs(jobs) do
        if other.offer and other.offer.id == medicId then
            stopOffer(other)
        end
    end
    local before, at = queue.leave(medicId), Down.coords(medicId)
    local work = { id = medicId, job = job, medic = player.identifier, name = player.name(), taken = now, arrived = 0, at = at, moved = now, before = before }
    works[medicId], outside[medicId] = work, nil
    job.crew[#job.crew + 1] = work
    job.again = false
    if #job.crew >= job.want then
        job.wanted = nil
        stopOffer(job)
    end
    tellCrew(job)
    local public = Dispatch.public(job)
    TriggerEvent("raven_ambulance:taken", medicId, public)
    RavenHooks.run("Taken", medicId, public)
    soon()
end

---@return boolean ok, string|nil why
local function possible(medicId, job)
    if not on then
        return false, "not_now"
    elseif not Medics.is(medicId) then
        return false, "not_medic"
    elseif Down.of(medicId) then
        return false, "not_now"
    elseif not job or jobs[job.n] ~= job then
        return false, "case_gone"
    elseif works[medicId] then
        return false, "have_case"
    elseif GetPlayerRoutingBucket(medicId) ~= job.bucket then
        return false, "too_far"
    elseif called(job, medicId) then
        return false, "not_self"
    end
    return true
end

--@ Takes a job, when it is their turn or out of the list
---@return boolean ok, string|nil why
function Dispatch.take(medicId, n)
    local job = jobs[math.tointeger(n) or 0]
    local function check()
        local ok, why = possible(medicId, job)
        if not ok then
            return false, why
        elseif #job.crew >= job.want then
            return false, "case_taken"
        elseif job.offer and job.offer.id == medicId then
            return true
        elseif job.offer then
            return false, "case_asked"
        elseif auto and on.queue and not rule.list then
            return false, "not_turn"
        end
        return true
    end
    local ok, why = check()
    if ok then
        ok, why = RavenHooks.allow("WillTake", medicId, job.patients[1].case)
        if ok then
            ok, why = check()
        end
    end
    if not ok then
        return false, why or "not_now"
    end
    assign(Config.FrameworkPlayer(medicId), job)
    return true
end

function Dispatch.pass(medicId)
    local job = offers[medicId]
    if not job then
        return false, "not_now"
    end
    stopOffer(job)
    skipped(medicId, job)
    soon()
    return true
end

--@ One more medic for the job they are at
function Dispatch.more(medicId)
    local work = works[medicId]
    if not work or not on.more then
        return false, "not_now"
    end
    local job = work.job
    if job.want > #job.crew then
        return false, "more_asked"
    elseif job.want >= rule.most then
        return false, "more_full"
    end
    job.want, job.wanted = job.want + 1, work.name
    tellCrew(job)
    soon()
    return true
end

---@return boolean
function Dispatch.leads(playerId)
    local player = Medics.is(playerId) and Config.FrameworkPlayer(playerId)
    return player and player.grade >= rule.lead or false
end

--@ A leader sends a medic, also one more to a job that has one
function Dispatch.send(leaderId, n, medicId)
    local job = jobs[math.tointeger(n) or 0]
    medicId = math.tointeger(medicId)
    if not Dispatch.leads(leaderId) then
        return false, "no_right"
    elseif not medicId or not Medics.is(medicId) then
        return false, "not_now"
    end
    local ok, why = possible(medicId, job)
    if not ok then
        return false, why == "have_case" and "they_have_case" or why
    elseif #job.crew >= rule.most then
        return false, "more_full"
    end
    job.want = math.max(job.want, #job.crew + 1)
    assign(Config.FrameworkPlayer(medicId), job)
    Config.FrameworkNotify(medicId, "case_sent", "info")
    return true
end

function Dispatch.setAuto(leaderId, value)
    if not Dispatch.leads(leaderId) then
        return false, "no_right"
    elseif not on.queue then
        return false, "not_now"
    end
    auto = value == true
    if not auto then
        for _, job in pairs(jobs) do
            stopOffer(job)
        end
    end
    soon()
    return true
end

function Dispatch.enter(medicId)
    if not on or not on.queue or not Medics.is(medicId) or works[medicId] then
        return false, "not_now"
    end
    if not queue.place(medicId) then
        queue.enter(medicId, os.time())
        outside[medicId] = nil
    end
    soon()
    return true
end

--@ A break. Whoever is asked right now is not any more
function Dispatch.quit(medicId)
    local work, job = works[medicId], offers[medicId]
    if work then
        work.before = nil
    end
    if queue.leave(medicId) then
        outside[medicId] = os.time()
    end
    if job then
        stopOffer(job)
    end
    soon()
    return true
end

function Dispatch.setZone(medicId, place)
    place = math.tointeger(place)
    zones[medicId] = place and settings.zones[place] and place or nil
    return true
end

local function number()
    last = last + 1
    return last
end

--@ Another patient for a job close by, or a new job
---@param patient table { case, playerId, name, identifier, till, quiet }
---@param at table { x, y, z }
---@param called integer os.time
local function add(patient, at, bucket, called, note)
    if patient.identifier and Config.Phone.here() then
        CreateThread(function()
            patient.phone = Config.Phone.number(patient.identifier)
        end)
    end
    --@ They called the number before they went down
    local own = patient.playerId and byCase[callers[patient.identifier]]
    if own then
        table.insert(own.patients, 1, patient)
        byCase[patient.case], own.service = own, nil
        own.x, own.y, own.z, own.bucket = at.x + 0.0, at.y + 0.0, at.z + 0.0, bucket
        tellCrew(own)
        return own
    end
    if rule.near > 0 and patient.playerId then
        local here, first = vector3(at.x, at.y, at.z), nil
        for _, job in pairs(jobs) do
            if job.bucket == bucket and not job.note and not job.service and (not first or job.n < first.n) and #(vector3(job.x, job.y, job.z) - here) <= rule.near then
                first = job
            end
        end
        if first then
            first.patients[#first.patients + 1] = patient
            byCase[patient.case], first.called = first, math.min(first.called, called)
            tellCrew(first)
            return first
        end
    end
    local job = {
        n = number(), patients = { patient }, x = at.x + 0.0, y = at.y + 0.0, z = at.z + 0.0, bucket = bucket, called = called, calls = 1, crew = {}, want = 1, asked = {}, note = note,
        service = patient.service, again = false, zone = features.zones and Zones.at(settings.zones, at.x, at.y) or nil,
    }
    jobs[job.n], byCase[patient.case] = job, job
    return job
end

--@ Somebody who is down called, maybe not for the first time
---@param quiet boolean|nil the medics only saw it on the map
function Dispatch.called(playerId, down, quiet)
    if not on then
        return
    end
    local job = byCase[down.id]
    if job then
        job.calls = job.calls + 1
        for _, patient in ipairs(job.patients) do
            if patient.case == down.id then
                patient.quiet = quiet
            end
        end
    else
        add({ case = down.id, playerId = playerId, name = down.name, identifier = down.identifier, quiet = quiet }, Down.coords(playerId) or down, GetPlayerRoutingBucket(playerId), down.called)
    end
    soon()
end

--@ A case of another script, without a player who is down
---@param case table { name, coords, seconds, note }
---@return integer id
function Dispatch.add(case)
    local id = Cases.number()
    add({ case = id, name = case.name, till = case.seconds and os.time() + case.seconds or nil }, case.coords, case.bucket or 0, os.time(), case.note)
    soon()
    return id
end

--@ Somebody who is not down called the number of the medics. The same caller again is the same case
---@param who table { caller = identifier, hidden, name, phone, coords, bucket, seconds }
---@return integer id
function Dispatch.help(who)
    local case = who.caller and callers[who.caller]
    if case and byCase[case] then
        byCase[case].calls = byCase[case].calls + 1
        return case
    end
    local id = Cases.number()
    add({
        case = id, service = true, caller = who.caller, identifier = not who.hidden and who.caller or nil, name = who.name, phone = who.phone, till = os.time() + who.seconds,
    }, who.coords, who.bucket or 0, os.time())
    if who.caller then
        callers[who.caller] = id
    end
    soon()
    return id
end

--@ One patient is not waiting any more. The job is over with the last one, and its medics are free again
---@param by string|nil identifier of the medic who helped
local function done(case, by)
    local job = byCase[case]
    if not job then
        return
    end
    byCase[case] = nil
    for i, patient in ipairs(job.patients) do
        if patient.case == case then
            if patient.playerId then
                lines[patient.playerId] = nil
            elseif patient.caller then
                callers[patient.caller] = nil
            end
            table.remove(job.patients, i)
            break
        end
    end
    if #job.patients > 0 then
        tellCrew(job)
        return
    end
    jobs[job.n] = nil
    stopOffer(job)
    local crew = { table.unpack(job.crew) }
    for _, work in ipairs(crew) do
        local there = work.arrived > 0 or by == work.medic
        drop(work)
        if not work.before or not Medics.is(work.id) then
            outside[work.id] = os.time()
        elseif there then
            queue.enter(work.id, os.time())
        else
            --@ Somebody else was faster, or nobody is there any more: they keep their place
            queue.back(work.before)
        end
        if not there then
            Config.FrameworkNotify(work.id, "case_over", "info")
        end
    end
    soon()
end

---@return table|nil job
function Dispatch.of(case)
    return byCase[case]
end

--@ The phone has a request for this case, whoever goes there can call back
function Dispatch.asked(case)
    for _, patient in ipairs(byCase[case].patients) do
        if patient.case == case then
            patient.asked = true
        end
    end
    soon()
end

---@return integer|nil case the first one of this job that came from the phone
function Dispatch.callable(job)
    for _, patient in ipairs(job.patients) do
        if patient.asked then
            return patient.case
        end
    end
end

--@ Ends a case of another script, or of somebody who called and is not down
---@param medicId integer|nil who helped
---@param how string|nil one of MedicWire.ENDS
---@param by string|nil identifier of who helped them get up, for the crew
---@return boolean
function Dispatch.close(id, medicId, how, by)
    local job, patient = byCase[id], nil
    for _, entry in ipairs(job and job.patients or {}) do
        patient = entry.case == id and entry or patient
    end
    if not patient or patient.playerId then
        return false
    end
    local player = medicId and Config.FrameworkPlayer(medicId)
    local now, counts = os.time(), player ~= nil
    if player and patient.service then
        local work = works[medicId]
        how = how or "helped"
        counts = work ~= nil and work.job == job and work.arrived > 0 and patient.caller ~= nil and patient.caller ~= player.identifier and Cases.fresh(player.identifier, patient.caller)
    end
    Cases.close("case:" .. id, nil, {
        id = id, how = Wire.END[how or "script"], patient = patient.service and patient.identifier or "", patientName = patient.name, medic = player and player.identifier or nil,
        medicName = player and player.name() or nil, since = job.called, called = job.called, ended = now, place = job.note or "", x = job.x, y = job.y, z = job.z, fee = 0, step = 0, counts = counts,
    })
    done(id, player and player.identifier or by)
    return true
end

--@ A medic leaves their case in the window. Somebody who called and is not down was helped once the medic was there, anybody else waits on
---@return boolean ok, string|nil why
function Dispatch.over(medicId)
    local work = works[medicId]
    if work and work.arrived > 0 and work.job.service then
        return Dispatch.close(work.job.patients[1].case, medicId)
    end
    return Dispatch.release(medicId, "gave_up")
end

--@ Whether a medic is on the way to somebody or just got there, for Features.calm. Who waits next to a medic that does nothing may give up
function Dispatch.coming(case)
    local job, now = byCase[case], os.time()
    for _, work in ipairs(job and job.crew or {}) do
        if work.arrived == 0 or now - work.arrived < 60 then
            return true
        end
    end
    return false
end

Cases.crew(function(case)
    local job = byCase[case.id]
    if not job then
        return nil
    end
    local members = { table.unpack(job.crew) }
    --@ Nobody was there in the end: who took it last is written down
    if #members == 0 and not (case.medic and case.medic ~= "") and job.lost then
        members[1] = job.lost[#job.lost]
    end
    return members
end)

---@param medic string|nil identifier
Down.on("up", function(playerId, down, medic)
    lines[playerId] = nil
    done(down.id, medic)
    --@ What they called for before they went down is over with it. Without a medic the request on the phone waits on
    if callers[down.identifier] then
        Dispatch.close(callers[down.identifier], nil, medic and "helped" or "nobody", medic)
    end
end)

Down.on("down", function(playerId)
    local job = offers[playerId]
    if job then
        stopOffer(job)
    end
    if works[playerId] then
        Dispatch.release(playerId, "down")
    end
end)

Medics.onChange(function(medicId, isOn)
    if not on then
        return
    end
    if isOn then
        outside[medicId] = os.time()
        if rule.join and on.queue then
            Dispatch.enter(medicId)
        end
        return
    end
    local job = offers[medicId]
    if job then
        stopOffer(job)
    end
    queue.leave(medicId)
    if works[medicId] then
        Dispatch.release(medicId, "left")
    end
    outside[medicId], zones[medicId] = nil, nil
    if corners[medicId] then
        corners[medicId] = nil
        TriggerClientEvent("raven_ambulance:queue", medicId, false, 0, 0)
    end
    soon()
end)

--@ Where the medics on the way are, and where the patients were taken
local function walk()
    local now = os.time()
    for _, job in ipairs(sorted()) do
        for _, patient in ipairs({ table.unpack(job.patients) }) do
            --@ A caller waits on while somebody is on the way
            if not patient.playerId and patient.till and now >= patient.till and (not patient.service or job.service and #job.crew == 0) then
                Dispatch.close(patient.case, nil, patient.service and "nobody" or "expired")
            end
        end
        for _, patient in ipairs(job.patients) do
            local at = patient.playerId and Down.coords(patient.playerId)
            if at then
                job.bucket = GetPlayerRoutingBucket(patient.playerId)
                if #(at - vector3(job.x, job.y, job.z)) > STEP then
                    job.x, job.y, job.z = at.x, at.y, at.z
                    tellCrew(job)
                end
                break
            end
        end
    end
    local list = {}
    for _, work in pairs(works) do
        list[#list + 1] = work
    end
    for _, work in ipairs(list) do
        --@ A script that hears of an arrival can end the case of the next one in the list
        local mine = works[work.id] == work
        local at, meters = Down.coords(work.id), mine and nearest(work.job, work.id)
        if meters and meters <= rule.arrive then
            work.moved, work.at = now, at
            if work.arrived == 0 then
                work.arrived = now
                TriggerEvent("raven_ambulance:arrived", work.id, work.job.patients[1].case)
            end
        elseif meters and (not work.at or #(at - work.at) > rule.still) then
            work.moved, work.at = now, at
        elseif mine and now - work.moved >= rule.stall then
            Dispatch.release(work.id, "stalled")
        end
    end
    tellPatients()
end

--@ The client of a medic starts over
function Dispatch.hello(medicId)
    corners[medicId] = nil
    local work, job = works[medicId], offers[medicId]
    if work then
        TriggerClientEvent("raven_ambulance:job", medicId, card(work.job))
    elseif job then
        TriggerClientEvent("raven_ambulance:offer", medicId, card(job, math.max(1, (job.offer.till - GetGameTimer()) // 1000), #job.crew > 0))
    end
    if on then
        tellCorners()
    end
end

--@ The screen of somebody who is down starts over
function Dispatch.helloPatient(playerId)
    lines[playerId] = nil
end

--@ One mistake must not end the watching for good
local function every(ms, run)
    CreateThread(function()
        local said
        while true do
            Wait(ms)
            if next(jobs) then
                local ok, err = pcall(run)
                if not ok and err ~= said then
                    said = err
                    Console.error("dispatch", "the cases could not be looked at: %s", tostring(err))
                end
            end
        end
    end)
end

function Dispatch.start()
    if on then
        every(LOOK_MS, look)
        every(WALK_MS, walk)
    end
end

return Dispatch
