AgencyPayroll = {}

--@ The pay. A run is worked out, written down as a whole, and only then the money moves, one line after the other. Wherever the server stops,
--@ the next start goes on at the same line, and the bank knows by the reference what it paid already

local Payroll, People, Shifts, Roster, Writer = AgencyPayroll, AgencyPeople, AgencyShifts, AgencyRoster, AgencyWriter
local History, Jobs, Rules, Pay = AgencyHistory, AgencyJobs, AgencyRules, AgencyPay

local settings <const>, feature <const> = People.book.settings, People.book.features.pay
local EVERY <const>, SETTLE <const> = 15000, 5000
--@ Seconds work is asked for again that was looked at in the run before. What was finished or paid in its last moment may be written later
local OVERLAP <const> = 600
--@ ms what a run would give now is kept, so many windows at once work it out once
local FRESH <const> = 10000
--@ The bank forgets a reference after 30 days
local FORGOTTEN <const> = 29 * 86400
--@ A bank or an account that is not there for so long does not come back
local ABANDONED <const> = 86400
--@ The history has a number of 32 bit for the sum
local INT <const> = 2147483647
--@ More than that can not be the bill of one piece of work
local PAID_MOST <const> = 2000000000

--@ { [agency] = { since, rules, coming } } and the last run of each, false when there was none. Empty until the tables were read
local states, runs = {}, {}
local kept, changes = {}, {}
local lastRun, lastExtra = 0, 0
--@ The first keeps whoever changes something apart, the second whoever only wants to know
local locks <const>, reads <const> = RavenLocks.new(), RavenLocks.new()
--@ { [what] = true } what the console said already and is still so
local said = {}

local function trouble(key, text, ...)
    if not said[key] then
        said[key] = true
        Console.warning("pay", text, ...)
    end
end

---@return table|nil state, table|nil agency, table|nil job
local function open(name)
    local agency, job = People.agency(name)
    if agency and agency.pay and states[name] then
        return states[name], agency, job
    end
end

local function changed(name)
    kept[name], changes[name] = nil, (changes[name] or 0) + 1
end

--@ The rules that count for the run that is open now
local function rulesOf(name, text)
    local agency, job = People.agency(name)
    return Pay.with(agency.pay, job.grades, text or states[name].rules)
end

local function whole(value, least, most)
    local number = math.tointeger(tonumber(value))
    return number and number >= least and number <= most and number or nil
end

--@ What another resource says, without what is not as it should be
local function readWork(name, list, from)
    local out, wrong = {}, 0
    for _, entry in ipairs(list) do
        local id, at, paid = nil, nil, nil
        if type(entry) == "table" then
            id, at, paid = whole(entry.id, 1, math.maxinteger), whole(entry.at, 0, math.maxinteger), whole(entry.paid or 0, 0, PAID_MOST)
        end
        if not id or not at or not paid or type(entry.crew) ~= "table" then
            wrong = wrong + 1
        elseif at >= from then
            local crew = {}
            for _, member in ipairs(entry.crew) do
                if type(member) == "table" and type(member.member) == "string" and member.member ~= "" and #member.member <= 64 then
                    crew[#crew + 1] = { member = member.member, name = type(member.name) == "string" and AgencyBook.line(member.name, 60) or nil, counts = member.counts ~= false, seconds = whole(member.seconds, 0, 86400) }
                end
            end
            out[#out + 1] = { id = id, at = at, paid = paid, about = type(entry.about) == "string" and entry.about or "", crew = crew }
        end
    end
    if wrong > 0 then
        trouble("work " .. name, "%s: %d pieces of work are not as they should be and are left out, see getWork in the README", name, wrong)
    end
    return out
end

--@ What is new since the last run
local function newWork(name, agency, since, till, rules)
    if not agency.work then
        return {}
    end
    local list = Config.Work(agency.work, since - OVERLAP, till)
    if not list then
        return nil
    end
    list = readWork(name, list, since - agency.pay.keep * 86400)
    local ids, seen, out = {}, {}, {}
    for _, work in ipairs(list) do
        if not seen[work.id] then
            seen[work.id] = true
            ids[#ids + 1] = work.id
        end
    end
    local known = Config.DatabasePayWork(name, ids)
    for _, work in ipairs(list) do
        if seen[work.id] then
            seen[work.id] = nil
            out[#out + 1] = Pay.count(work, known[work.id], rules, since - OVERLAP)
        end
    end
    return out
end

--@ Names for whoever only has hours, and nobody who left stays on the list for what they owe
local function named(name, lines)
    local members, out = {}, {}
    local list = Roster.read(name)
    if not list then
        return nil
    end
    for _, row in ipairs(list) do
        members[row.identifier] = row.name
    end
    for _, line in ipairs(lines) do
        local fresh = line.cases ~= 0 or line.share ~= 0 or line.salary ~= 0 or line.extra ~= 0
        if members[line.member] or fresh or line.total > 0 then
            line.name = members[line.member] or line.name
            if not line.name then
                local row = Config.DatabaseMember(line.member)
                line.name = row and AgencyBook.line(row.name, 60) or line.member
            end
            out[#out + 1] = line
        end
    end
    return out
end

--@ Everything a run from the last one up to a moment would give. Waits for the database and the bank
---@return table|nil run, string|nil why
local function collect(name, till)
    local state, agency = open(name)
    local since, before = state.since, runs[name]
    local rules = rulesOf(name)
    if not Writer.settled(SETTLE) then
        return nil, "the database does not answer"
    end
    local worked = Shifts.worked(name, since, till)
    if not worked then
        return nil, "nobody knows the hours"
    end
    local work = newWork(name, agency, since, till, rules)
    if not work then
        return nil, ("%s does not say what the members did"):format(agency.work.resource)
    end
    local extras, carried = Config.DatabasePayExtras(name, 0), {}
    for _, line in ipairs(before and before.lines or {}) do
        local left = Pay.left(line)
        if left ~= 0 then
            carried[#carried + 1] = { member = line.member, name = line.name, amount = left }
        end
    end
    local lines, income, cases = Pay.lines({ work = work, worked = worked, extras = extras, carried = carried }, rules)
    lines = named(name, lines)
    if not lines then
        return nil, "the database does not answer"
    end
    local bank, unknown = Config.Bank.has(agency.account)
    local money = bank and Config.Bank.money(agency.account) or nil
    local need = Pay.fit(lines, money)
    return {
        agency = name, started = since, ended = till, rules = state.rules, account = bank and agency.account or "", income = income, cases = cases, need = need,
        lines = lines, work = work, extras = extras, bank = bank, unknown = unknown, money = money,
    }
end

--@ A run that was written, by this start of the server or by an answer that came too late
local function adopt(name, run)
    local state = states[name]
    runs[name] = run
    state.since, state.rules, state.coming = run.ended, state.coming or state.rules, nil
    changed(name)
end

local function tellLine(run, line)
    local person = People.find(line.member)
    local playerId = person and person.playerId
    if playerId then
        Config.FrameworkNotify(playerId, "got_pay", "success", (Config.Currency or "$") .. AgencyBook.number(line.pay))
    end
    local who = { playerId = playerId, name = line.name, grade = person and person.agency == run.agency and person.grade or nil, amount = line.pay, run = run.id }
    TriggerEvent("raven_agency:paid", run.agency, line.member, who)
    RavenHooks.run("Paid", run.agency, line.member, who)
end

local function tellRun(run)
    local sum, count, short = 0, 0, 0
    for _, line in ipairs(run.lines) do
        if line.state == Pay.PAID or line.state == Pay.SHOWN then
            sum, count = sum + line.pay, count + (line.pay > 0 and 1 or 0)
        end
        short = short + math.max(0, Pay.left(line))
    end
    if #run.lines == 0 then
        return
    end
    History.add("paid", run.agency, { by = run.by ~= "" and run.by or nil, byName = run.byName, about = "", aboutName = "", a = math.min(sum, INT), b = count })
    Config.FrameworkLog("Pay", ("%s paid %d to %d members"):format(People.label(run.agency), sum, count), run.by ~= "" and run.by or nil, {
        { name = "Run", value = tostring(run.id) }, { name = "Left for the next one", value = tostring(short) },
    }, { agency = run.agency, run = run.id, amount = sum, members = count, by = run.by ~= "" and run.by or nil })
end

local function mark(run, line, state)
    Config.DatabasePayLine(run.id, line.line, state, Pay.OPEN)
    line.state = state
end

--@ The bank can not be asked any more. Lines are paid one after the other, so only the first that is open may have been paid already. The
--@ others wait for the next run. From the last one up, so that after a crash the first is still the same
local function giveUp(name, run)
    for i = #run.lines, 1, -1 do
        local line, first = run.lines[i], true
        if line.state == Pay.OPEN then
            for before = 1, i - 1 do
                first = first and run.lines[before].state ~= Pay.OPEN
            end
            if first then
                Console.error("pay", "%s: nobody knows whether %s (%s) got %d, look into the bank. It is not paid again on its own", name, line.name, line.member, line.pay)
            end
            mark(run, line, first and Pay.LOST or Pay.SHORT)
        end
    end
end

--@ The money of a run that is written down. Every line that is open is asked for, with the same reference as before
---@return boolean over
local function settle(name)
    local run = runs[name]
    if not run or run.over > 0 then
        return true
    end
    local age = os.time() - run.made
    if age > FORGOTTEN then
        giveUp(name, run)
    end
    for _, line in ipairs(run.lines) do
        if line.state == Pay.OPEN then
            local how, why = Config.Bank.pay(run.account, line.member, line.pay, ("pay:%s:%d:%d"):format(name, run.started, line.line), Config.Locale.pay_note)
            if how == "wait" then
                if age > ABANDONED and Config.Bank.has(run.account) == false then
                    giveUp(name, run)
                    break
                end
                trouble("pay " .. name, "%s: the bank does not pay right now, it is tried again: %s", name, why or "no answer")
                return false
            elseif how == "gone" then
                --@ The bank makes an account for every character it finds. A character it does not find may only be on its way
                local read, row = pcall(Config.DatabaseMember, line.member)
                how = (not read or row) and "short" or "gone"
                Console.warning("pay", "%s: %s (%s) can not be paid %s, the bank does not know them", name, line.name, line.member, how == "short" and "before the next run" or "any more")
            elseif how == "used" then
                Console.error("pay", "%s: the bank paid something else for the line of %s (%s), %d, look into it. It is not paid again", name, line.name, line.member, line.pay)
            end
            mark(run, line, how == "paid" and Pay.PAID or how == "short" and Pay.SHORT or Pay.LOST)
            if how == "paid" then
                tellLine(run, line)
            end
        end
    end
    local now = os.time()
    Config.DatabasePayOver(run.id, now)
    run.over = now
    changed(name)
    said["pay " .. name] = nil
    tellRun(run)
    return true
end

--@ Works out a run, writes it down, and the pay can begin
---@param by table|nil { identifier, name } the leader who wants it
---@param sure fun(): boolean, string|nil asked right before it is written
---@return boolean done, string|nil why
local function make(name, till, by, sure)
    local run, why = collect(name, till)
    if not run or run.bank == nil or run.bank and not run.money then
        trouble("run " .. name, "%s can not be paid right now, it is tried again: %s", name, why or "the bank does not answer")
        return false, "not_now"
    end
    if sure then
        local ok, reason = sure(run)
        if not ok then
            return false, reason
        end
    end
    for i, line in ipairs(run.lines) do
        line.line = i
        line.state = line.pay == 0 and Pay.NONE or run.bank and Pay.OPEN or Pay.SHOWN
    end
    lastRun = lastRun + 1
    run.id, run.made, run.over, run.by, run.byName = lastRun, os.time(), 0, by and by.identifier or "", by and by.name or ""
    local ids = {}
    for i, extra in ipairs(run.extras) do
        ids[i] = extra.id
    end
    run.extras = ids
    if not Config.DatabasePaySave(run) then
        --@ Only the answer may have got lost, or one that was given up is there now
        local there = Config.DatabasePayRun(name)
        if not there or there.started ~= run.started then
            trouble("run " .. name, "%s can not be paid right now, it is tried again: the run could not be written", name)
            return false, "not_now"
        end
        run = there
    end
    said["run " .. name] = nil
    if run.unknown then
        trouble("account " .. name, "%s: raven_banking has no account %s, so its pay is only shown and nobody gets it. Give the job one there, or set account = false", name, settings.agencies[name].account)
    elseif run.bank then
        said["account " .. name] = nil
    end
    run.work, run.extras = nil, nil
    adopt(name, run)
    return true
end

--@ What is due for one agency
local function turn(name)
    local state, agency = open(name)
    if not state or not settle(name) then
        return
    end
    local due = Pay.due(state.since, os.time(), agency.pay)
    if due and make(name, due) then
        settle(name)
    end
end

local function look(name)
    local ok, why = pcall(locks.run, { name }, turn, name)
    if not ok then
        trouble("error " .. name, "%s: %s", name, tostring(why))
    else
        said["error " .. name] = nil
    end
end

---@return boolean the pay of this agency is on
function Payroll.on(name)
    return feature and open(name) ~= nil
end

--@ What everybody would get if it was paid now, or the last run
---@param last boolean|nil
---@return table|nil run with lines. nil when nobody knows
function Payroll.look(name, last)
    if last then
        return runs[name] or nil
    end
    return reads.run({ name }, function()
        local entry = kept[name]
        if entry and GetGameTimer() - entry.at < FRESH then
            return entry.run
        end
        for _ = 1, 3 do
            local change, state = changes[name], open(name)
            --@ The money of a run that is on its way is still in the account
            local ok, run = pcall(collect, name, math.max(os.time(), state.since))
            if not ok or not run then
                return nil
            elseif changes[name] == change then
                kept[name] = { at = GetGameTimer(), run = run }
                return run
            end
        end
    end)
end

--@ The rules: what counts now, what counts from the next run on, and when that is
---@return string rules, string|nil coming, integer|nil due
function Payroll.rules(name)
    local state, agency = open(name)
    return state.rules, state.coming, Pay.next(math.max(state.since, os.time()), agency.pay)
end

--@ What was added by hand for one member
---@return table[]|nil
function Payroll.extras(name, identifier, last)
    local run = last and runs[name]
    if last and not run then
        return {}
    end
    Writer.settled(SETTLE)
    local ok, rows = pcall(Config.DatabasePayExtras, name, run and run.id or 0, identifier)
    return ok and rows or nil
end

--@ Whoever does something, as they are in this moment. nil when they are not in the agency any more
---@param by integer|nil
---@return table|nil { identifier, name, job, grade }
local function actor(by)
    local player = by and Config.FrameworkPlayer(by)
    return player and { identifier = player.identifier, name = AgencyBook.line(player.name(), 60), job = player.job, grade = player.grade }
end

local function may(agency, who)
    if not who or who.job ~= agency.name then
        return false, "no_agency"
    end
    return Rules.has(agency, who.grade, "pay"), "no_right"
end

--@ Pays now, up to this moment
---@param by integer|nil the player who does it, nil for a script
---@return boolean done, string|nil why. The money is on its way then
function Payroll.now(by, name)
    local state, agency = open(name)
    if not feature or not state or by and not feature.now then
        return false, "not_now"
    end
    return locks.run({ name }, function()
        if not settle(name) then
            return false, "pay_running"
        end
        local who = actor(by)
        local ok, why = make(name, math.max(os.time(), state.since), who, function(run)
            local allowed, reason = true, nil
            who = actor(by)
            if by then
                allowed, reason = may(agency, who)
            end
            if not allowed then
                return false, reason
            elseif run.ended <= run.started or #run.lines == 0 then
                return false, "no_pay"
            end
            return RavenHooks.allow("WillPay", by, name, run.need)
        end)
        if ok then
            CreateThread(function()
                look(name)
            end)
        end
        return ok, why
    end)
end

--@ A bonus, or below 0 a deduction, in the next run
---@param by integer|nil the player who does it, nil for a script
---@return boolean done, string|nil why
function Payroll.extra(by, name, identifier, amount, reason)
    local state, agency = open(name)
    if not feature or not state or by and not feature.extras then
        return false, "not_now"
    end
    reason, amount = Jobs.reason(reason), math.tointeger(tonumber(amount))
    if by and not reason then
        return false, "no_reason"
    end
    return locks.run({ name }, function()
        if not Writer.settled(SETTLE) then
            return false, "not_now"
        end
        amount = amount or 0
        local read, already = pcall(Config.DatabasePayGiven, name, identifier, Pay.window(os.time(), agency.pay), amount < 0)
        local found, row = true, nil
        if not People.find(identifier) then
            found, row = pcall(Config.DatabaseMember, identifier)
        end
        if not read or not found then
            return false, "not_now"
        end
        --@ Nothing waits from here on
        local person, who = People.find(identifier), actor(by)
        local target = person and { identifier = identifier, job = person.agency, grade = person.grade, name = person.name } or row
        local ok, why = Rules.extra(agency, who, target, amount, already, agency.pay.limits.extra, by == nil)
        if not ok then
            return false, why
        end
        lastExtra = lastExtra + 1
        local line = {
            id = lastExtra, agency = name, member = identifier, name = AgencyBook.line(target.name, 60), amount = amount, reason = reason or "", by = who and who.identifier, byName = who and who.name, at = os.time(),
        }
        Writer.push(function()
            Config.DatabasePayExtra(line)
        end)
        changed(name)
        History.add("extra", name, { by = line.by, byName = line.byName, about = identifier, aboutName = line.name, a = math.max(-INT, math.min(INT, amount)), reason = line.reason })
        Config.FrameworkLog("Bonus", ("%s gets %d in the next pay of %s"):format(line.name, amount, People.label(name)), line.by or identifier, {
            { name = "Member", value = ("%s (%s)"):format(line.name, identifier) }, { name = "Reason", value = line.reason },
        }, { agency = name, member = identifier, amount = amount, by = line.by })
        return true
    end)
end

--@ Other rules from the next run on
---@param by integer|nil the player who does it, nil for a script
---@param text string "share 50,s2 1700"
---@return boolean done, string|nil why
function Payroll.change(by, name, text)
    local state, agency, job = open(name)
    if not feature or not state or by and not feature.rules then
        return false, "not_now"
    end
    return locks.run({ name }, function()
        local who = actor(by)
        if by then
            local ok, why = may(agency, who)
            if not ok then
                return false, why
            end
        end
        local after, what = Pay.change(text, Pay.with(agency.pay, job.grades), state.coming or state.rules, agency.pay.limits)
        if not after then
            return false, "bad_rules"
        elseif #what == 0 then
            return true
        end
        state.coming = after
        Writer.push(function()
            Config.DatabasePayRules(name, after)
        end)
        local parts, length = {}, 0
        for _, entry in ipairs(what) do
            local part = ("%s %d %d"):format(entry.key, entry.old, entry.value)
            length = length + #part + 1
            --@ As much as fits into the reason of a line
            if length <= 200 then
                parts[#parts + 1] = part
            end
        end
        local about, aboutName = who and who.identifier or "", who and who.name or ""
        History.add("rules", name, { by = who and who.identifier, byName = who and who.name, about = about, aboutName = aboutName, reason = table.concat(parts, ",") })
        Config.FrameworkLog("Rules", ("The pay of %s has other rules from the next run on"):format(People.label(name)), about ~= "" and about or nil, {
            { name = "Changed", value = table.concat(parts, ", ") },
        }, { agency = name, rules = after, by = who and who.identifier })
        return true
    end)
end

--@ Reads how far everybody is. Again when the framework has other jobs, whoever is known already stays as they are
function Payroll.start()
    local names = {}
    for _, name in ipairs(settings.order) do
        if feature and People.agency(name) and settings.agencies[name].pay then
            names[#names + 1] = name
        end
    end
    local known, run, extra = Config.DatabasePayBegin(names, os.time())
    lastRun, lastExtra = math.max(lastRun, run), math.max(lastExtra, extra)
    for _, name in ipairs(names) do
        if not states[name] then
            runs[name] = Config.DatabasePayRun(name) or false
            states[name] = known[name]
        end
    end
end

function Payroll.loop()
    local cleaned = 0
    while true do
        for _, name in ipairs(settings.order) do
            if states[name] then
                look(name)
            end
        end
        if os.time() - cleaned > 3600 then
            cleaned = os.time()
            pcall(Payroll.clean)
        end
        Wait(EVERY)
    end
end

function Payroll.clean()
    local keep, now = 0, os.time()
    local since = now
    for name, state in pairs(states) do
        keep, since = math.max(keep, settings.agencies[name].pay.keep), math.min(since, state.since)
    end
    --@ Work counts from as long before a run as it is kept, so it is only forgotten when no run asks for it any more
    while next(states) and Config.DatabasePayClean(now - keep * 86400, since - keep * 86400) do
        Wait(500)
    end
end

--@ The framework pays them as well
function Payroll.twice(name, money)
    if feature and open(name) and (tonumber(money) or 0) > 0 then
        trouble("twice " .. name, "raven_core pays %s as well, so they get both. Set Rules.%s = false in config/server/paycheck.lua of raven_core", name, name)
    end
end

return Payroll
