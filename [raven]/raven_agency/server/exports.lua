--@ What other scripts on the server can use, see README. Everything that changes a member waits until it is done, so call it in a thread

local People, Shifts, Roster, Jobs, Duty, Invites, History = AgencyPeople, AgencyShifts, AgencyRoster, AgencyJobs, AgencyDuty, AgencyInvites, AgencyHistory
local Payroll, Wire = AgencyPayroll, AgencyWire

local function id(value)
    return math.tointeger(tonumber(value))
end

--@ A player id as a number, or the identifier of a character
local function identifierOf(target)
    if type(target) == "number" then
        local person = People.of(id(target))
        return person and person.identifier
    end
    return type(target) == "string" and target ~= "" and target or nil
end

--@ The agency somebody is in, also while they are away. Waits for the database for whoever is
local function agencyOf(identifier)
    local person = People.find(identifier)
    if person then
        return person.agency
    end
    local ok, row = pcall(Config.DatabaseMember, identifier)
    return ok and row and People.agency(row.job) and row.job or nil
end

--@ The rules only count for somebody. by that is no player is a mistake of the script, not a script that may do everything
---@return boolean ok, integer|nil by
local function doer(options)
    if options.by == nil then
        return true, nil
    end
    local by = id(options.by)
    return by ~= nil and People.of(by) ~= nil, by
end

--@ Asks a player to join, who has to say yes. Whether they do comes with the event raven_agency:joined
---@param playerId integer|nil who asks, held to the same rules as in the window. nil for the script itself
---@param targetId integer who is asked
---@param options table|nil { agency = name, needed without playerId, grade = only without playerId }
---@return boolean asked, string|nil why
exports("invite", function(playerId, targetId, options)
    options = type(options) == "table" and options or {}
    if playerId ~= nil then
        local person = People.of(id(playerId))
        if not person or not person.agency then
            return false, "no_agency"
        end
        local ok, why = Invites.ask(person.playerId, person.agency, targetId)
        return ok, why
    end
    local ok, why = Invites.ask(nil, options.agency, targetId, id(options.grade))
    return ok, why
end)

--@ Gives a member another rank, also while they are away
---@param target integer|string a player id or an identifier
---@param options table|nil { by = the player who does it, held to the same rules as in the window }
---@return boolean done, string|nil why
exports("setRank", function(target, grade, options)
    local identifier = identifierOf(target)
    local ok, by = doer(type(options) == "table" and options or {})
    if not identifier or not ok then
        return false, "nobody"
    end
    return Jobs.rank(by, agencyOf(identifier), identifier, grade)
end)

--@ Throws a member out, also while they are away
---@param options table|nil { by, reason } a reason is needed with by
---@return boolean done, string|nil why
exports("kick", function(target, options)
    options = type(options) == "table" and options or {}
    local identifier = identifierOf(target)
    local ok, by = doer(options)
    if not identifier or not ok then
        return false, "nobody"
    end
    return Jobs.kick(by, agencyOf(identifier), identifier, options.reason)
end)

--@ A player leaves their agency, as if they had pressed the button
---@return boolean done, string|nil why
exports("quit", function(playerId)
    return Jobs.quit(id(playerId), true)
end)

--@ Puts a member on duty or takes them off it. No place and no pause between two changes for a script
---@return boolean done, string|nil why
exports("setDuty", function(playerId, on)
    local ok, why = Duty.set(id(playerId), on == true, true)
    return ok, why
end)

--@ Everybody whose job it is. Waits for the database
---@param agency string the name of the job
---@return table[]|nil { { identifier, name, grade, playerId = nil when they are away, onDuty }, ... } nil when the database does not answer
exports("getMembers", function(agency)
    local rows = People.agency(agency) and Roster.read(agency) or nil
    for _, row in ipairs(rows or {}) do
        row.onDuty = Shifts.of(row.identifier) ~= nil
    end
    return rows
end)

--@ Whoever is on duty right now. Does not wait
---@param agency string
---@return table[] { { playerId, identifier, name, grade, since, seconds = what counts of it up to now }, ... } the longest first
exports("getOnDuty", function(agency)
    local out, now = {}, os.time()
    for identifier, shift in pairs(Shifts.all()) do
        if shift.agency == agency then
            out[#out + 1] = {
                playerId = shift.playerId, identifier = identifier, name = shift.name, grade = shift.grade, since = shift.since,
                seconds = shift.counted + (shift.from and now - shift.from or 0),
            }
        end
    end
    table.sort(out, function(a, b)
        return a.since < b.since or a.since == b.since and a.identifier < b.identifier
    end)
    return out
end)

--@ How long somebody was on duty between two moments. Two spans next to each other never have a second twice. Waits for the database
---@param target integer|string|nil a player id or an identifier. nil for everybody of an agency
---@param from integer os.time, this moment counts
---@param to integer os.time, this one does not
---@param agency string|nil only the time in this agency. Needed for everybody
---@return integer|table<string, integer>|nil seconds a number, or { [identifier] = seconds } for everybody. nil when nobody knows, ask again
---@return string|nil why
exports("getHours", function(target, from, to, agency)
    from, to = id(from), id(to)
    local identifier = identifierOf(target)
    if not from or not to then
        return nil, "from and to have to be moments"
    elseif target ~= nil and not identifier then
        return nil, "nobody"
    elseif agency ~= nil and not People.agency(agency) or not identifier and not agency then
        return nil, "no_agency"
    elseif not People.book.features.shifts then
        return nil, "the feature shifts is off"
    end
    local sums = Shifts.hours({ agency = agency, identifier = identifier }, { { from, math.max(from, to) } })
    if not sums then
        return nil, "database"
    elseif identifier then
        return (sums[identifier] or { 0 })[1]
    end
    local out = {}
    for who, seconds in pairs(sums) do
        out[who] = seconds[1] > 0 and seconds[1] or nil
    end
    return out
end)

--@ Whether a player may do something in their agency
---@param right string "see", "hours", "invite", "rank", "kick", "money", "log" or "pay"
---@return boolean
exports("hasRight", function(playerId, right)
    return People.may(id(playerId), right)
end)

--@ The history, the newest first. Waits for the database
---@param filter table|nil { member = identifier, kind = "people", "duty" or "pay", before = id of the last line that was seen }
---@return table[]|nil { { id, at, kind, by, byName, about, aboutName, a, b, reason }, ... } kind is a word, see shared/domain/wire.lua
exports("getHistory", function(agency, filter)
    filter = type(filter) == "table" and filter or {}
    if not People.agency(agency) then
        return nil
    end
    local rows = History.page(agency, { filter = Wire.FILTER[filter.kind], before = filter.before }, type(filter.member) == "string" and filter.member or nil)
    for _, row in ipairs(rows or {}) do
        row.kind = Wire.KINDS[row.kind]
    end
    return rows
end)

--@ What everybody would get if it was paid now, or what they got in the last run. Waits for the database
---@param last boolean|nil
---@return table|nil { from, till, income, cases, need = what all of them should get, lines = { { identifier, name, cases, share, bonus, seconds, salary,
--- extra, carried, cut, total, pay, paid = the money is in the bank, only in the last run }, ... } } nil when nobody knows, or without a run
exports("getPay", function(agency, last)
    local run = Payroll.on(agency) and Payroll.look(agency, last == true) or nil
    if not run then
        return nil
    end
    local lines = {}
    for i, line in ipairs(run.lines) do
        lines[i] = {
            identifier = line.member, name = line.name, cases = line.cases, share = line.share, bonus = line.bonus, seconds = line.seconds, salary = line.salary, extra = line.extra,
            carried = line.carried, cut = line.cut, total = line.total, pay = line.pay,
        }
        if last == true then
            lines[i].paid = line.state == AgencyPay.PAID
        end
    end
    return { from = run.started, till = run.ended, income = run.income, cases = run.cases, need = run.need, lines = lines }
end)

--@ Pays an agency up to now. The money goes out after the answer, raven_agency:paid tells who has it
---@param options table|nil { by = the player who does it, held to the same rules as in the window }
---@return boolean done, string|nil why
exports("payNow", function(agency, options)
    local ok, by = doer(type(options) == "table" and options or {})
    if not ok then
        return false, "nobody"
    end
    local done, why = Payroll.now(by, agency)
    return done, why
end)

--@ A bonus in the next pay of a member, or a deduction below 0
---@param target integer|string a player id or an identifier
---@param options table|nil { by, reason } a reason is needed with by
---@return boolean done, string|nil why
exports("addPay", function(target, amount, options)
    options = type(options) == "table" and options or {}
    local identifier = identifierOf(target)
    local ok, by = doer(options)
    if not identifier or not ok then
        return false, "nobody"
    end
    return Payroll.extra(by, agencyOf(identifier), identifier, amount, options.reason)
end)

--@ Other rules from the next run on
---@param changes table { share, perCase, bonus, fund, salary = { [grade] = amount } } only what is another one
---@param options table|nil { by }
---@return boolean done, string|nil why
exports("setPayRules", function(agency, changes, options)
    local ok, by = doer(type(options) == "table" and options or {})
    if not ok then
        return false, "nobody"
    elseif type(changes) ~= "table" then
        return false, "bad_rules"
    end
    local parts = {}
    for key, value in pairs(changes) do
        if key ~= "salary" then
            parts[#parts + 1] = ("%s %s"):format(key, math.tointeger(tonumber(value)) or "")
        end
    end
    for grade, value in pairs(type(changes.salary) == "table" and changes.salary or {}) do
        parts[#parts + 1] = ("s%s %s"):format(grade, math.tointeger(tonumber(value)) or "")
    end
    return Payroll.change(by, agency, table.concat(parts, ","))
end)

--@ Opens the window for a player. Does nothing without an agency
---@param page string|nil "overview", "members", "pay" or "history"
---@return boolean
exports("open", function(playerId, page)
    playerId = id(playerId)
    if not People.book.features.window or not People.may(playerId, "see") then
        return false
    end
    TriggerClientEvent("raven_agency:open", playerId, type(page) == "string" and page or nil)
    return true
end)
