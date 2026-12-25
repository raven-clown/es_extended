BankSchedules = {}

--@ Transfers that repeat every day, week or month. Every date has a reference of its own, so it is paid once whatever happens. Dates
--@ that went by while the server was off are paid once and not one by one, and money of a player who is not here waits until they come

local Schedules, Desk, Accounts, Members, People, Moves = BankSchedules, BankDesk, BankAccounts, BankMembers, BankPeople, BankMoves
local M, History, Rights, Locks, Limits, Number, Wire, Office, Approvals = BankMove, BankHistory, BankRights, BankLocks, BankLimits, BankNumber, BankWire, BankOffice, BankApprovals
local book <const> = Accounts.book

local EVERY <const> = math.max(5, tonumber(Config.Settle.every) or 60)
local PART <const> = 50
local TIMES_MOST <const> = 1000

--@ Money of a gang that waits because nobody can say who is in it: since when, and whether the console said so
local unsure, warned = nil, false
local PATIENCE <const> = 600

--@ Players whose waiting ones could not be woken up because the database did not answer
local asleep = {}

local function key(id)
    return "schedule:" .. id
end

local function makerOf(row)
    local person = People.of(row.uid)
    return person, person and Config.FrameworkPlayerOf(person.identifier) or nil
end

local function tell(player, ...)
    if player then
        Config.FrameworkNotify(player.source, ...)
        Desk.refresh(player.identifier)
    end
end

local function refOf(row)
    return ("schedule:%d:%d"):format(row.id, row.due)
end

---@return boolean|nil ok nil when it has to be tried again, string|nil why, any
local function send(row, person, player, inside)
    local ref = refOf(row)
    local before = Moves.of(ref)
    if before then
        if Moves.took(before) then
            return true
        end
        return nil
    end
    local channel = book.channel(row.channel)
    local account = Accounts.tidy(Config.DatabaseAccountOf(row.account))
    local other = Accounts.find(row.target)
    if not channel or not account then
        return false, "gone"
    end
    if not other then
        return false, "target_gone"
    end
    local who = Members.lately(person, player)
    local features = channel.rules.features
    local mine = who and Members.find(account.number, who, features)
    if not mine or not Rights.has(mine.access.rights, "transfer") then
        return false, "no_right"
    end
    local session, member = { channel = channel, rules = channel.rules, known = {}, has = {} }, { person = person }
    local why, extra = Desk.heldBack(session, member, mine, "transfer", row.amount, true)
    if why then
        return false, why, extra
    end
    local fee
    if player then
        local ok, reason = Desk.allowed("WillMove", player.source, "transfer", Desk.shown(mine), row.amount, Desk.shown(other))
        if not ok then
            return false, reason
        end
        fee = Desk.price(player.source, session, "transfer", mine, row.amount)
    else
        fee = Limits.fee(channel.rules.transfer, row.amount)
    end
    local to = { account = other }
    if other.kind == "main" then
        to.person = People.find(other.owner)
        if not to.person then
            return false, "target_gone"
        end
    end
    local info = { kind = M.KIND.transfer, fee = fee, uid = person.uid, note = row.note ~= "" and row.note or nil, channel = channel.index, ref = ref }
    info.check = function()
        local now = Members.find(account.number, who, features)
        if not now or not Rights.has(now.access.rights, "transfer") then
            return "no_right"
        end
        return Desk.heldBack(session, member, now, "transfer", row.amount, true)
    end
    local function run()
        return Moves.run(Desk.endOf(member, mine), to, row.amount, info)
    end
    local ok, id, pending
    if player and not inside then
        ok, id, pending = Desk.alone(person.identifier, run)
    else
        ok, id, pending = run()
    end
    if not ok then
        if id == "database" or id == "busy" or id == "offline" then
            return nil, id
        end
        return false, Desk.quietly(mine, id), pending
    end
    if player then
        Desk.log("Transfer", player.source, { person = person }, mine, row.amount, fee, {
            { name = "To", value = Number.show(other.number, Config.NumberFormat) }, { name = "Repeats", value = Office.EVERY[row.every] },
        })
        RavenHooks.run("Moved", player.source, "transfer", Desk.shown(mine), row.amount, fee, Desk.shown(other))
    end
    Desk.taken(player and player.source, session, member, mine, row.amount)
    Desk.touched(mine.id)
    return true
end

--@ What ends it for good. Everything else is only a date without a payment
local ENDS <const> = { gone = true, target_gone = true, no_right = true }

--@ Whether it only goes out while the player it belongs to is here
local function needs(row, account)
    local other = account.kind ~= "main" and Accounts.find(row.target)
    if other == nil or other and RavenHooks.ask("WaitsForOwner", false, Desk.shown(account), Desk.shown(other)) ~= true then
        return false
    end
    --@ A date that is paid already is only written down. Its reference would be gone after a month of waiting
    local before = Moves.of(refOf(row))
    return not before or not Moves.took(before)
end

local function hesitate()
    unsure = unsure or os.time()
    if not warned and os.time() - unsure >= PATIENCE then
        warned = true
        Console.warning("schedules", "transfers that repeat out of the account of a gang wait, because the gangs can not be asked who is in them")
    end
    return nil, "not_ready"
end

--@ Does the date that is due, if there is one
---@param inside boolean|nil The player it belongs to is waiting for it right now
---@return boolean|nil ok, string|nil why, any
local function step(id, inside)
    local row = Config.DatabaseSchedule(id)
    if not row or row.state ~= Office.ON or row.due > os.time() then
        return nil
    end
    local person, player = makerOf(row)
    if not person then
        Config.DatabaseScheduleState(id, Office.ON, Office.OVER)
        return false, "gone"
    end
    local account = Accounts.tidy(Config.DatabaseAccountOf(row.account))
    if account and not player and needs(row, account) then
        Config.DatabaseAway(row.uid, id)
        --@ They may have come in the meantime
        if Config.FrameworkPlayerOf(person.identifier) then
            Config.DatabaseAway(row.uid)
        end
        return nil
    end
    local ok, why, extra = send(row, person, player, inside)
    if ok == nil then
        return nil, why
    end
    local channel = why == "no_right" and account and book.channel(row.channel)
    local doubt = channel and Members.doubt(person, account, "transfer", channel.rules.features)
    if doubt == "unsure" then
        return hesitate()
    end
    if account and Rights.gangOf(account.owner) then
        unsure, warned = nil, false
    end
    local rule = book.features.schedule or {}
    local turned = { state = Office.ON, due = Office.next(row.first, row.every, os.time()), times = row.times, misses = 0 }
    if doubt then
        --@ This date goes by, the gang can still come back
        turned.misses = row.misses
        Config.DatabaseTurnSchedule(id, row.due, turned)
        return nil, why
    end
    if ok then
        turned.times = row.times > 0 and row.times - 1 or 0
        turned.state = row.times == 1 and Office.OVER or Office.ON
    else
        turned.misses = row.misses + 1
        turned.state = (ENDS[why] or turned.misses >= (rule.misses or 3)) and Office.STOPPED or Office.ON
    end
    Config.DatabaseTurnSchedule(id, row.due, turned)
    if not ok then
        Console.warning("schedules", "%s of schedule %d was not sent: %s%s", row.amount, id, why, turned.state == Office.STOPPED and ", it was stopped" or "")
        if not inside then
            tell(player, turned.state == Office.STOPPED and "schedule_stopped" or "schedule_failed", "error", row.amount)
        end
    elseif turned.state == Office.OVER and not inside then
        tell(player, "schedule_done", "info", row.amount)
    end
    return ok, why, extra
end

local function work(id, inside)
    return Locks.run({ key(id) }, step, id, inside)
end

--@ A second person said yes
Approvals.starts[Office.ASK.schedule] = function(row)
    if not Config.DatabaseScheduleState(row.about, Office.ASKED, Office.ON) then
        local now = Config.DatabaseSchedule(row.about)
        if not now or now.state ~= Office.ON then
            return false, "approval_gone"
        end
    end
    Desk.aside(work, row.about)
    return true, row.about
end

Approvals.stops[Office.ASK.schedule] = function(row)
    if Config.DatabaseScheduleState(row.about, Office.ASKED, Office.STOPPED) then
        return true
    end
    local now = Config.DatabaseSchedule(row.about)
    return not now or now.state == Office.STOPPED
end

local function featureOf(session)
    local rules = Desk.rulesOf(session)
    local screen = session.channel.screen
    return screen ~= "atm" and screen ~= "sign" and rules.transfer and rules.features.schedule or nil
end

--@ Changes the state of a new one. When the answer is lost it looks, and when that is lost too the new one has to count as on
---@return boolean done
local function switch(id, from, to)
    if pcall(Config.DatabaseScheduleState, id, from, to) then
        return true
    end
    local read, row = pcall(Config.DatabaseSchedule, id)
    if read then
        return row ~= nil and row.state ~= from
    end
    return to == Office.ON
end

--@ The first one goes out at once, and only when that works it repeats
---@param every integer A place in Office.EVERY
---@param times integer|nil How often altogether, nil or 0 until somebody stops it
---@param given any How the player confirmed it, see server/confirm.lua
---@return boolean ok, integer|string id or why, any, integer|nil amount, integer|nil fee, integer|nil next date
function Schedules.add(playerId, session, member, player, number, value, target, note, every, times, given)
    local came = GetGameTimer()
    local rule = featureOf(session)
    if not rule then
        return false, "not_here"
    end
    times = times or 0
    if math.type(every) ~= "integer" or not Office.EVERY[every] or math.type(times) ~= "integer" or times < 0 or times > TIMES_MOST or note ~= nil and type(note) ~= "string" then
        Desk.odd(playerId, "schedule", every)
        return false, "refused"
    end
    if not rule[Office.EVERY[every]] then
        return false, "not_here"
    end
    local account, barred = Desk.mine(session, member, player, number, "transfer")
    if not account then
        return false, barred
    end
    local amount = Desk.amountOf(playerId, value)
    if not amount then
        return false, "bad_amount"
    end
    if amount < rule.least then
        return false, "least", rule.least
    end
    local other, wrongly, minutes = Desk.targetOf(playerId, session, member, target)
    if not other then
        return false, wrongly, minutes
    end
    if other.id == account.id then
        return false, "same_account"
    end
    local held, extra = Desk.heldBack(session, member, account, "transfer", amount, false)
    if held then
        return false, held, extra
    end
    --@ One that nobody confirmed in time does not count any more
    local approve = Desk.rulesOf(session).features.approve
    if Config.DatabaseCountSchedules(member.person.uid, os.time() - (approve and approve.hours or 0) * 3600) >= rule.perPlayer then
        return false, "schedule_most", rule.perPlayer
    end
    local sure, unsure, how = BankConfirm.passes(playerId, session, member, player, { action = "schedule", account = account, other = other, amount = amount }, given, came)
    if not sure then
        return false, unsure, how
    end
    local asks = Approvals.needs(session, member, account, amount, Office.ASK.schedule)
    local id, now, text = History.stamp(), os.time(), Wire.text(note, Config.NoteMost)
    Config.DatabaseAddSchedule({
        id = id, state = Office.ASKED, account = account.id, uid = member.person.uid, target = other.number, amount = amount, note = text,
        every = every, first = now, due = now, times = times, channel = session.channel.name,
    })
    if asks then
        local _, wait, more = Approvals.ask(playerId, session, member, account, { kind = Office.ASK.schedule, amount = amount, target = other.number, about = id, note = text })
        if wait ~= "approval_asked" then
            Config.DatabaseScheduleState(id, Office.ASKED, Office.STOPPED)
        end
        return false, wait, more
    end
    --@ Until here nothing repeats, whatever the database did not answer. From here on only what surely ended may say no
    if not switch(id, Office.ASKED, Office.ON) then
        return false, "database"
    end
    local ran, ok, why, more = pcall(work, id, true)
    if not ran then
        Console.warning("schedules", "whether the first payment of schedule %d went out is not known yet: %s", id, tostring(ok))
        ok = nil
    elseif ok == false then
        if switch(id, Office.ON, Office.STOPPED) then
            return false, why, more
        end
        ok = nil
    end
    Members.log(account, "schedule", member.person.uid, nil, nil, tostring(amount))
    return true, id, ok == nil or nil, amount, 0, times ~= 1 and Office.at(now, every, 1) or 0
end

--@ Whoever made it, and whoever looks after the people of the account
function Schedules.stop(playerId, session, member, player, id)
    if math.type(id) ~= "integer" then
        Desk.odd(playerId, "schedule", id)
        return false, "refused"
    end
    return Locks.run({ key(id) }, function()
        local row = Config.DatabaseSchedule(id)
        local account = row and Config.DatabaseAccountOf(row.account)
        if not account or row.state ~= Office.ON then
            return false, "schedule_gone"
        end
        if row.uid ~= member.person.uid then
            account = Desk.mine(session, member, player, math.tointeger(account.number), "people")
            if not account then
                return false, "schedule_gone"
            end
        end
        if not Config.DatabaseScheduleState(id, Office.ON, Office.STOPPED) then
            return false, "schedule_gone"
        end
        Members.log(account, "unschedule", member.person.uid, row.uid ~= member.person.uid and row.uid or nil, nil, tostring(row.amount))
        return true, id, nil, row.amount, 0
    end)
end

--@ The ones of an account. Without the right to read its history only their own
---@return table[]|nil rows of Wire.schedules, not packed, string|nil why
function Schedules.of(session, member, player, number)
    if not featureOf(session) then
        return nil, "not_here"
    end
    local account, why = Desk.mine(session, member, player, number)
    if not account then
        return nil, why
    end
    local all, boss, out = Rights.has(account.access.rights, "history"), Rights.has(account.access.rights, "people"), {}
    for _, row in ipairs(Config.DatabaseSchedules(account.id)) do
        local me = row.uid == member.person.uid
        if me or all then
            out[#out + 1] = {
                id = row.id, amount = row.amount, other = row.target, person = row.to_owner and Members.whose(row.to_kind, row.to_owner, row.to_person, row.to_name) or nil,
                who = not me and Members.named(row.maker) or nil, mine = me or boss or nil, every = Office.EVERY[row.every], due = row.due,
                times = row.times > 0 and row.times or nil, misses = row.misses > 0 and row.misses or nil, note = row.note ~= "" and row.note or nil,
            }
        end
    end
    return out
end

Desk.does.schedule, Desk.does.unschedule = Schedules.add, Schedules.stop

function Desk.reads.schedules(_, session, member, player, number)
    local rows, why = Schedules.of(session, member, player, number)
    if not rows then
        return false, why
    end
    return true, Wire.schedules.packAll(rows)
end

--@ A player came, so what waited for them goes out now
function Schedules.back(person)
    if not book.features.schedule then
        return
    end
    asleep[person.uid] = true
    Config.DatabaseAway(person.uid)
    asleep[person.uid] = nil
end

function Schedules.work()
    if not book.features.schedule then
        return
    end
    local waiting = {}
    for uid in pairs(asleep) do
        waiting[#waiting + 1] = uid
    end
    for _, uid in ipairs(waiting) do
        Schedules.back({ uid = uid })
    end
    local now, after = os.time(), { due = 0, id = 0 }
    while after do
        local rows = Config.DatabaseDue(now, after, PART)
        for _, row in ipairs(rows) do
            local ok, problem = pcall(work, row.id)
            if not ok then
                Console.error("schedules", "schedule %d is tried again: %s", row.id, tostring(problem))
            end
        end
        after = #rows == PART and rows[#rows] or nil
    end
end

function Schedules.start()
    CreateThread(function()
        while true do
            --@ First, so resources that start after the bank can say something about it
            Wait(EVERY * 1000)
            local ok, problem = pcall(Schedules.work)
            if not ok then
                Console.error("schedules", "what is due could not be read, it is tried again: %s", tostring(problem))
            end
        end
    end)
end

--@ For a phone. It has to name the account, the rest is like pay
---@param to string|integer The number of an account
---@param options table { every = "daily", "weekly" or "monthly", times, note, channel, confirm like pay }
BankRemote.export("addSchedule", function(_, playerId, from, to, amount, options)
    playerId, options = tonumber(playerId), type(options) == "table" and options or {}
    local session, member, player = BankRemote.enter(playerId, options.channel)
    if not session then
        return false, member
    end
    local why, extra = BankPlaces.barred(playerId, player, nil)
    if why then
        return false, why, extra
    end
    local every
    for i, name in ipairs(Office.EVERY) do
        every = name == options.every and i or every
    end
    local value, source = math.tointeger(tonumber(amount)), Accounts.read(from)
    if not every then
        return false, "refused"
    elseif not value or value < 1 then
        return false, "bad_amount"
    elseif not source then
        return false, "not_yours"
    end
    return Desk.alone(member.person.identifier, function()
        local ok, id, more, _, _, next = Schedules.add(playerId, session, member, player, source.number, value, to, type(options.note) == "string" and options.note or nil, every,
            math.tointeger(tonumber(options.times)), options.confirm)
        Desk.refresh(member.person.identifier)
        return ok, id, more, next
    end)
end)

BankRemote.export("stopSchedule", function(_, playerId, id, channelName)
    playerId = tonumber(playerId)
    local session, member, player = BankRemote.enter(playerId, channelName)
    if not session then
        return false, member
    end
    return Schedules.stop(playerId, session, member, player, math.tointeger(tonumber(id)) or 0)
end)

BankRemote.export("getSchedules", function(_, playerId, account, channelName)
    local session, member, player = BankRemote.enter(tonumber(playerId), channelName)
    local source = session and Accounts.read(account)
    if not source then
        return false, session and "not_yours" or member
    end
    return Schedules.of(session, member, player, source.number)
end)

return Schedules
