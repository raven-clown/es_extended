--@ What other scripts can use on the server, see README. Handcuffs and cases of a script do not ask for a job, the script did that

local Officers, Cuffs, Cases, History = PoliceOfficers, PoliceCuffs, PoliceCases, PoliceHistory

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
