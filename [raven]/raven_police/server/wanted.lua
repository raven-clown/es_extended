PoliceWanted = {}

--@ Whom officers look for. What is active is in memory, everything that ever was stays in the table with who did it

local Wanted, Officers, Numbers, Wire, Writer = PoliceWanted, PoliceOfficers, PoliceNumbers, PoliceWire, PoliceWriter

local features <const>, settings <const> = Officers.book.features, Officers.book.settings
local rule <const> = settings.wanted

--@ { [identifier] = { [number of Wire.WANTED] = row } }
local active = {}

local function over(row)
    return row.till > 0 and row.till <= os.time()
end

---@param kind integer
---@return table|nil row
local function find(identifier, kind)
    local row = active[identifier] and active[identifier][kind]
    return row and not over(row) and row or nil
end

--@ What is worse comes first
---@return table|nil row { id, kind, who, name, reason, at, till, by, byName }
function Wanted.of(identifier)
    if not features.wanted then
        return nil
    end
    return find(identifier, Wire.WANT.warrant) or find(identifier, Wire.WANT.watch)
end

---@return table[] both kinds
function Wanted.all(identifier)
    local out = {}
    for kind = 1, #Wire.WANTED do
        out[#out + 1] = features.wanted and find(identifier, kind) or nil
    end
    return out
end

--@ Everybody, the newest first, and how many there are of each kind
---@param kind integer|nil
---@param fits nil|fun(row: table): boolean
---@return table[] rows, integer[] counts
function Wanted.list(kind, fits)
    local out, counts = {}, { 0, 0 }
    for identifier in pairs(features.wanted and active or {}) do
        local worst = nil
        for _, row in ipairs(Wanted.all(identifier)) do
            counts[row.kind] = counts[row.kind] + 1
            if (not kind or row.kind == kind) and (not fits or fits(row)) then
                worst = worst or row
            end
        end
        out[#out + 1] = worst
    end
    table.sort(out, function(a, b)
        return a.id > b.id
    end)
    return out, counts
end

function Wanted.public(row)
    return {
        kind = Wire.WANTED[row.kind], identifier = row.who, name = row.name, reason = row.reason, at = row.at, till = row.till > 0 and row.till or nil, by = row.by ~= "" and row.by or nil,
        byName = row.byName ~= "" and row.byName or nil,
    }
end

local function tell(row, on)
    local public = Wanted.public(row)
    TriggerEvent("raven_police:wanted", public, on)
    RavenHooks.run("Wanted", public, on)
end

---@param officer table|nil { identifier, name } nil for a script
local function off(row, officer)
    active[row.who][row.kind] = nil
    if not next(active[row.who]) then
        active[row.who] = nil
    end
    local now, by, name = os.time(), officer and officer.identifier or "", officer and officer.name or ""
    Writer.push(function()
        Config.DatabaseWantedOff(row.id, now, by, name)
    end)
end

--@ One of each kind at most, a new one takes the place of the old one
---@param person table { identifier, name }
---@param kind integer of Wire.WANTED
---@param days integer 0 has no end
---@param officer table|nil { identifier, name, source }
---@return boolean ok, string|nil why
function Wanted.put(person, kind, reason, days, officer)
    if not features.wanted or kind == Wire.WANT.watch and not features.wanted.watch then
        return false, "not_now"
    end
    reason = PoliceBook.line(reason, 100)
    if utf8.len(reason) < rule.reason then
        return false, "need_reason"
    end
    local old = find(person.identifier, kind)
    if old then
        off(old, officer)
    end
    local now = os.time()
    local row = {
        id = Numbers.next(), kind = kind, who = person.identifier, name = PoliceBook.line(person.name, 60), reason = reason, at = now, till = days > 0 and now + days * 86400 or 0,
        by = officer and officer.identifier or "", byName = officer and PoliceBook.line(officer.name, 60) or "",
    }
    active[row.who] = active[row.who] or {}
    active[row.who][kind] = row
    Writer.push(function()
        Config.DatabaseWantedOn(row)
    end)
    tell(row, true)
    Config.FrameworkLog("Wanted", ("%s: %s for %s, %s"):format(row.byName ~= "" and row.byName or "a script", Wire.WANTED[kind], row.name, reason), officer and officer.source or nil, nil, { target = row.who })
    return true
end

---@param officer table|nil { identifier, name, source }
---@return boolean ended false when there was none
function Wanted.lift(identifier, kind, officer)
    local row = find(identifier, kind)
    if not row then
        return false
    end
    off(row, officer)
    tell(row, false)
    Config.FrameworkLog("Wanted", ("%s ended the %s for %s"):format(officer and officer.name or "a script", Wire.WANTED[kind], row.name), officer and officer.source or nil, nil, { target = row.who })
    return true
end

--@ They were found
function Wanted.jailed(identifier, officer)
    if rule.jailed then
        Wanted.lift(identifier, Wire.WANT.warrant, officer)
    end
end

--@ What ran out does not have to stay in memory
function Wanted.sweep()
    for identifier, kinds in pairs(active) do
        for kind, row in pairs(kinds) do
            if over(row) then
                kinds[kind] = nil
            end
        end
        if not next(kinds) then
            active[identifier] = nil
        end
    end
end

function Wanted.start()
    if not features.wanted then
        return
    end
    for _, row in ipairs(Config.DatabaseWanted(os.time())) do
        active[row.who] = active[row.who] or {}
        active[row.who][row.kind] = active[row.who][row.kind] or row
    end
end

return Wanted
