--@ What other scripts on the server can use, see README

local Down, Medics, Modes, Calls, Cases, Records, Dispatch, Fees = MedicDown, MedicMedics, MedicModes, MedicCalls, MedicCases, MedicRecords, MedicDispatch, MedicFees

local settings <const>, features <const> = Medics.book.settings, Medics.book.features
--@ How a script may bring somebody back, everything else is a script
local HOWS <const> = { admin = true, item = true, script = true }

local function id(playerId)
    return math.tointeger(tonumber(playerId))
end

local function percent(value, usual)
    value = tonumber(value)
    return value and value == value and math.max(1, math.min(100, value)) or usual
end

exports("isDown", function(playerId)
    return Down.of(id(playerId)) ~= nil
end)

---@return table|nil { id, playerId, identifier, name, since, till, left, kind, coords, cause, killer, called, mode }
exports("getDown", function(playerId)
    playerId = id(playerId)
    local down = Down.of(playerId)
    return down and Down.public(playerId, down) or nil
end)

---@param options table|nil { by, how = "admin" | "item" | "script", health, armour, at, place }
---@return boolean ok, string|nil why
exports("revive", function(playerId, options)
    options = type(options) == "table" and options or {}
    local at = nil
    if options.at ~= nil then
        at = MedicMode.place(options.at)
        if not at then
            return false, "at is no place"
        end
    end
    local how = HOWS[options.how] and options.how or "script"
    local entry = Modes.of(id(playerId))
    if how == "item" and entry and not entry.mode.treat then
        return false, "in_event"
    end
    return Down.raise(id(playerId), how, {
        by = id(options.by), place = at, armour = options.armour ~= nil and percent(options.armour) or nil, price = type(options.place) == "string" and MedicBook.cut(options.place, 60) or nil, counts = false,
        health = percent(options.health, how == "item" and settings.treatments.revive.health or 100),
    })
end)

--@ Health and armour for somebody who is not down
---@param options table|nil { health = percent on top, armour = percent }
---@return boolean ok, string|nil why
exports("heal", function(playerId, options)
    playerId, options = id(playerId), type(options) == "table" and options or {}
    if not playerId or not Config.FrameworkPlayer(playerId) then
        return false, "nobody"
    elseif Down.of(playerId) then
        return false, "is_down"
    end
    TriggerClientEvent("raven_ambulance:heal", playerId, percent(options.health, 100), options.armour ~= nil and percent(options.armour) or nil)
    return true
end)

exports("countMedics", function()
    return Medics.count()
end)

exports("isMedic", function(playerId)
    return Medics.is(id(playerId))
end)

--@ Calls for a player who is down, as if they had pressed the button
---@param who string "medic" or "gang"
---@return boolean ok, string|nil why
exports("call", function(playerId, who)
    if who == "gang" then
        return Calls.gang(id(playerId))
    end
    return Calls.medic(id(playerId))
end)

--@ Cases that wait or have a medic, Features.dispatch
---@return table[] { id, patients = { { id, playerId, identifier, name } }, medics, coords, called, zone, want, note }
exports("getCases", function()
    local out = {}
    for i, job in ipairs(Dispatch.sorted()) do
        out[i] = Dispatch.public(job)
    end
    return out
end)

--@ Gives a case to a medic, as if they had taken it out of the list
---@return boolean ok, string|nil why
exports("acceptCase", function(playerId, caseId)
    local job = Dispatch.of(math.tointeger(tonumber(caseId)))
    local state, _, own = Dispatch.state(id(playerId))
    if state == "busy" and own == job then
        return false, "on_it"
    end
    return Dispatch.take(id(playerId), job and job.n)
end)

--@ A medic does not go there any more, as if they had given it back
---@param caseId integer|nil only when it is this one, nil is whichever they have
---@return boolean ok, string|nil why
exports("leaveCase", function(playerId, caseId)
    playerId = id(playerId)
    local state, _, job = Dispatch.state(playerId)
    if state ~= "busy" or caseId ~= nil and Dispatch.of(id(caseId)) ~= job then
        return false, "case_gone"
    end
    return Dispatch.release(playerId, "gave_up")
end)

--@ For a request of raven_phone or of another script. The same ref again answers with the same case, somebody who is down has their own case
---@param request table { ref = number or text, playerId, name, phone, coords, bucket }, without a name nobody sees who it is
---@return integer|false id
---@return table|string crew the medics who go there already as player ids, or why not
exports("openService", function(request)
    return MedicService.open(request)
end)

--@ A case without a player who is down
---@param case table { name, coords, seconds, note, bucket }
---@return integer|false id, string|nil why
exports("addCase", function(case)
    local at = type(case) == "table" and case.coords
    local x, y, z = nil, nil, nil
    if at then
        x, y, z = tonumber(at.x), tonumber(at.y), tonumber(at.z)
    end
    if not features.dispatch then
        return false, "the feature dispatch is off"
    elseif not x or not y or not z then
        return false, "coords is no place"
    end
    return Dispatch.add({
        name = MedicBook.cut(tostring(case.name or ""), 60), coords = { x = x, y = y, z = z }, seconds = tonumber(case.seconds),
        note = MedicBook.cut(tostring(case.note or case.name or ""), 60),
        bucket = tonumber(case.bucket),
    })
end)

--@ Ends a case of addCase
---@param playerId integer|nil the medic who did it, the case counts for them
---@return boolean closed
exports("closeCase", function(caseId, playerId)
    return Dispatch.close(math.tointeger(tonumber(caseId)), id(playerId))
end)

--@ Old cases, the newest first. Waits for the database, so call it in a thread
---@param filter table|nil { medic, patient, zone, from, to, how, failed, limit } identifiers and moments of os.time
---@return table[]
exports("getHistory", function(filter)
    local rows = Config.DatabaseHistory(Records.filter(filter))
    for i, row in ipairs(rows) do
        rows[i] = Cases.public(row)
    end
    return rows
end)

--@ How many cases count for each medic between two moments. Two spans next to each other never have a case twice. Waits for the database
---@param from integer os.time, this moment counts
---@param to integer os.time, this one does not
---@param medic string|nil an identifier, nil for everybody
---@return table[]|nil { medic, name, cases, treated } nil when it is not sure, ask again
---@return string|nil why
exports("countCases", function(from, to, medic)
    from, to = math.tointeger(tonumber(from)), math.tointeger(tonumber(to))
    if not from or not to then
        return nil, "from and to have to be moments"
    elseif not Cases.ready() or not Cases.written(to) then
        return nil, "database"
    end
    local ok, rows = pcall(Config.DatabaseCount, from, to, type(medic) == "string" and medic or nil)
    if not ok then
        return nil, "database"
    end
    return rows
end)

--@ The cases that ended, or whose payment changed, between two moments, with everybody who worked on them. A wage needs no more than this: paid
--@ is all that was paid so far, so whoever asks again takes off what they counted before. Waits for the database
---@param since integer os.time, this moment counts
---@param to integer os.time, this one does not. Not later than now
---@return table[]|nil { id, at, paid, about = the patient, crew = { { member, name, counts, seconds }, ... } } nil when it is not sure, ask again
---@return string|nil why
exports("getWork", function(since, to)
    since, to = math.tointeger(tonumber(since)), math.tointeger(tonumber(to))
    if not since or not to then
        return nil, "since and to have to be moments"
    elseif to > os.time() then
        return nil, "to is not over yet"
    end
    Fees.heard(to)
    if not Cases.ready() or not Cases.written(to) or not Fees.written(to) then
        return nil, "database"
    end
    local ok, rows = pcall(Config.DatabaseWork, since, to)
    if not ok then
        return nil, "database"
    end
    return MedicCrew.work(rows)
end)

--@ What a medic did between two moments, whole days. Waits for the database
---@param medic integer|string a player id or an identifier
---@return table|nil { cases, arrive, finish, skips, duty, fees } arrive and finish are averages, duty is seconds
exports("getMedicStats", function(medic, from, to)
    local player = type(medic) == "number" and Config.FrameworkPlayer(medic) or nil
    local identifier = player and player.identifier or type(medic) == "string" and medic or nil
    return identifier and Records.of(identifier, from, to) or nil
end)

---@param mode table see README
---@return boolean ok, string|nil why
exports("setMode", function(playerId, mode)
    local owner = GetInvokingResource() or GetCurrentResourceName()
    playerId = id(playerId)
    if not features.events then
        return false, "the feature events is off"
    elseif not playerId or not Config.FrameworkPlayer(playerId) then
        return false, "nobody"
    end
    local ok, why = Modes.set(playerId, mode, owner)
    if ok then
        Down.modeChanged(playerId)
    end
    return ok, why
end)

---@return boolean cleared
exports("clearMode", function(playerId)
    local owner = GetInvokingResource()
    playerId = id(playerId)
    local cleared = playerId ~= nil and Modes.clear(playerId, owner)
    if cleared then
        Down.modeChanged(playerId)
    end
    return cleared
end)

AddEventHandler("onResourceStop", function(name)
    for _, playerId in ipairs(Modes.ofOwner(name)) do
        Modes.clear(playerId, name)
        Down.modeChanged(playerId)
    end
end)
