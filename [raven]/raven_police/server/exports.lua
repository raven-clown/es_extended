--@ What other scripts can use on the server, see README. Handcuffs and cases of a script do not ask for a job, the script did that

local Officers, Cuffs, Cases, History = PoliceOfficers, PoliceCuffs, PoliceCases, PoliceHistory
local Jail, Charge, Records, Wanted, Curfew = PoliceJail, PoliceCharge, PoliceRecords, PoliceWanted, PoliceCurfew

local function id(playerId)
    return math.tointeger(tonumber(playerId))
end

--@ Officers on duty who can go to a case
---@return integer
exports("countPolice", function()
    return Officers.count()
end)

---@param right string see config.jobs.lua
---@return boolean
exports("hasRight", function(playerId, right)
    playerId = id(playerId)
    return playerId ~= nil and Officers.may(playerId, right) ~= nil
end)

---@return boolean
exports("isCuffed", function(playerId)
    playerId = id(playerId)
    return playerId ~= nil and Cuffs.is(playerId)
end)

--@ Handcuffs on or off at once, without a bar
---@param on boolean
---@param options table|nil { by = player id of an officer, minutes = until they come off by themselves }
---@return boolean ok, string|nil why
exports("setCuffed", function(playerId, on, options)
    playerId, options = id(playerId), type(options) == "table" and options or {}
    if not playerId or not Officers.book.features.cuff and on == true then
        return false, playerId and "the feature cuff is off" or "nobody"
    end
    if on == true then
        return Cuffs.put(playerId, id(options.by), tonumber(options.minutes))
    end
    return Cuffs.free(playerId, id(options.by), "script")
end)

--@ For a match or an event: no officer handcuffs, walks along, seats, searches or charges this player until the same resource says false, and
--@ they do it to nobody. Handcuffs rest until then
---@param on boolean
---@return boolean done false when there is no such player
exports("forbidPolice", function(playerId, on)
    local by = GetInvokingResource() or GetCurrentResourceName()
    playerId = id(playerId)
    return playerId ~= nil and PoliceGuard.set(by, playerId, on == true)
end)

--@ Somebody by their player id or by their identifier
---@return table|nil person { identifier, name, id = player id or nil }
local function personOf(player)
    local number = id(player)
    local here = number and Config.FrameworkPlayer(number) or type(player) == "string" and Config.FrameworkPlayerOf(player) or nil
    if here then
        return { identifier = here.identifier, name = here.name(), id = here.source }
    end
    local about = type(player) == "string" and not number and Config.DatabasePerson(player) or nil
    return about and { identifier = player, name = about.name } or nil
end

---@param player integer|string player id or identifier
---@return string|nil identifier
local function identifierOf(player)
    local number = id(player)
    local here = number and Config.FrameworkPlayer(number)
    return here and here.identifier or not number and type(player) == "string" and player or nil
end

---@param by any player id of an officer
---@return table|nil officer { identifier, name, source }
local function officerOf(by)
    local player = id(by) and Config.FrameworkPlayer(id(by))
    return player and { identifier = player.identifier, name = player.name(), source = player.source } or nil
end

---@param player integer|string player id or identifier
---@return boolean
exports("isJailed", function(player)
    local identifier = identifierOf(player)
    return identifier ~= nil and Jail.left(identifier) > 0
end)

---@return integer seconds, 0 for who is free
exports("getJailTime", function(player)
    local identifier = identifierOf(player)
    return identifier and Jail.left(identifier) or 0
end)

--@ Puts somebody into jail, or gives them more time there. Leaves a line in the records. Call it in a thread
---@param player integer|string player id or identifier
---@param minutes integer
---@param options table|nil { charges = { codes of Config.Charges }, place = name in Config.Prisons, by = player id of an officer, note }
---@return integer|false minutes that were added, string|nil why
exports("jail", function(player, minutes, options)
    minutes, options = math.tointeger(tonumber(minutes)), type(options) == "table" and options or {}
    if not Jail.open() then
        return false, "the feature jail is off, or there is no place in Config.Prisons"
    elseif not Cases.ready() then
        return false, "not_ready"
    elseif not minutes or minutes < 1 then
        return false, "bad_minutes"
    end
    local codes = {}
    for i, code in ipairs(type(options.charges) == "table" and options.charges or {}) do
        if not Officers.book.settings.chargeOf[code] then
            return false, "bad_charges"
        end
        codes[i] = code
    end
    local person = personOf(player)
    if not person then
        return false, "nobody"
    end
    minutes = PoliceCharges.term(Officers.book.settings.jail, minutes)
    local ok, why = RavenHooks.allow("WillJail", person.id, minutes, id(options.by))
    if not ok then
        return false, why or "not_now"
    end
    --@ They may have come or gone while the hook waited
    local here = Config.FrameworkPlayerOf(person.identifier)
    person.id = here and here.source or nil
    local place = Jail.placeFor(person.identifier, minutes, options.place)
    if not place then
        return false, "no_place"
    end
    return Charge.write(person, { codes = codes, fine = 0, minutes = minutes, place = place, note = options.note }, officerOf(options.by)).minutes
end)

--@ Lets somebody out, or takes some minutes off
---@param player integer|string player id or identifier
---@param options table|nil { minutes = only so many less, in whole ones, reason, by = player id of an officer }
---@return boolean done false when they are not in jail, or for minutes that are less than one
exports("release", function(player, options)
    options = type(options) == "table" and options or {}
    local identifier, minutes = identifierOf(player), nil
    if options.minutes then
        minutes = tonumber(options.minutes)
        --@ Not a number is not at least one either
        if not minutes or not (minutes >= 0.5 and minutes <= 1000000) then
            return false
        end
        minutes = math.floor(minutes + 0.5)
    end
    for _, row in ipairs(identifier and Jail.list() or {}) do
        if row.identifier == identifier then
            return Records.cut(identifier, row.name, minutes and minutes * 60 or nil, PoliceBook.line(options.reason, 100), officerOf(options.by))
        end
    end
    return false
end)

---@param player integer|string player id or identifier
---@return string|false kind "warrant" or "watch"
exports("isWanted", function(player)
    local identifier = identifierOf(player)
    local row = identifier and Wanted.of(identifier)
    return row and PoliceWire.WANTED[row.kind] or false
end)

--@ What is known about somebody. Waits for the database, so call it in a thread
---@param player integer|string player id or identifier
---@return table|nil { identifier, name, times, jailed, fines, owed, left = seconds in jail, wanted = { entry, ... }, records = the newest ones first }
exports("getRecord", function(player)
    local identifier = identifierOf(player)
    return identifier and Records.public(identifier) or nil
end)

--@ The curfew a place lies in
---@param coords vector3|table
---@param bucket integer|nil only the ones of this bucket
---@return table|false area { id, coords, radius, name = nil when it is called like its street, bucket, at, till, by, byName }
exports("inCurfew", function(coords, bucket)
    local at = PoliceSettings.spot(coords)
    local ring = at and Curfew.at(at, bucket)
    return ring and Curfew.public(ring) or false
end)

---@return table[] areas the oldest first
exports("getCurfews", function()
    return Curfew.all()
end)

---@param coords vector3|table
---@param radius number meters, 5 to 1000
---@param options table|nil { name, minutes, bucket, by = player id of an officer }
---@return integer|false id, string|nil why
exports("startCurfew", function(coords, radius, options)
    options = type(options) == "table" and options or {}
    local at, minutes = PoliceSettings.spot(coords), tonumber(options.minutes) or Officers.book.settings.curfew.minutes
    radius = tonumber(radius)
    if not Officers.book.features.curfew then
        return false, "the feature curfew is off"
    elseif not at or not radius or not (radius >= 5 and radius <= 1000) or not (minutes >= 1 and minutes <= 1440) then
        return false, "bad_numbers"
    end
    return Curfew.start(at, radius, { name = options.name, minutes = math.floor(minutes), bucket = id(options.bucket), officer = officerOf(options.by) })
end)

---@return boolean ended false when there is none with this number
exports("stopCurfew", function(curfewId)
    return Curfew.stop(id(curfewId) or 0, "script")
end)

--@ Reports something to the officers on duty
---@param kind string id in Config.Kinds
---@param coords vector3|table
---@param options table|nil { by = player id of who reports, name, phone, title, note, weapon = hash, blur = meters, bucket }
---@return integer|false id, string|nil why. The id of the case it was added to when it was reported already
exports("addCase", function(kind, coords, options)
    return Cases.add(kind, coords, options)
end)

---@param result string|nil "caught", "fined", "nobody", "false" or "script"
---@return boolean closed
exports("closeCase", function(caseId, result)
    return Cases.close(caseId, result)
end)

--@ For a request of raven_phone or of another script: a case of the kind with this service. The same ref again answers with the same case
---@param service string the one in Config.Kinds, "police"
---@param request table { ref = number or text, playerId, name, phone, coords, bucket }, without a name nobody sees who it is
---@return integer|false id
---@return table|string who goes there already as player ids, or why not
---@return string[]|nil ends what finishCase takes here
---@return table|nil seen { key = "case:call", players = { player ids } } who got the card of a new case
exports("openService", function(service, request)
    return Cases.serve(service, request)
end)

--@ An officer goes to a case, as if they had taken it on the board
---@return boolean ok, string|nil why "no_right", "case_gone", "on_it", "have_case", "case_full" or what a hook said
exports("takeCase", function(playerId, caseId)
    return Cases.take(id(playerId), id(caseId))
end)

--@ An officer does not go there any more
---@param caseId integer|nil only when it is this one, nil is whichever they have
---@return boolean ok, string|nil why
exports("leaveCase", function(playerId, caseId)
    playerId = id(playerId)
    local case = playerId and Cases.at(playerId)
    if not case or caseId ~= nil and case.id ~= id(caseId) then
        return false, "case_gone"
    end
    return Cases.leave(playerId)
end)

--@ The officer who took it first says how it ended, as if they had done it on the board
---@param result string "caught", "fined", "nobody" or "false", only what Config.Board.results has
---@return boolean ok, string|nil why
exports("finishCase", function(playerId, caseId, result)
    return Cases.finishAs(id(playerId), id(caseId), result)
end)

--@ Every open case
---@return table[] { id, kind, title, coords, at, count, taken, by, byName, note, crew = { { identifier, playerId, name, taken, arrived } } }
exports("getCases", function()
    local out = {}
    for _, case in pairs(Cases.all()) do
        out[#out + 1] = Cases.public(case)
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end)

--@ Old cases, the newest first. Waits for the database, so call it in a thread
---@param filter table|nil { kind, officer, by, result, from, to, limit } identifiers and moments of os.time
---@return table[]
exports("getHistory", function(filter)
    return History.find(filter)
end)

--@ The work between two moments for the pay of raven_agency. Waits for the database
---@param since integer os.time, this moment counts
---@param to integer os.time, this one does not
---@return table[]|nil { id, at, paid, about, crew = { { member, name, counts, seconds } } } nil when it is not sure, ask again
---@return string|nil why
exports("getWork", function(since, to)
    return History.work(since, to)
end)
