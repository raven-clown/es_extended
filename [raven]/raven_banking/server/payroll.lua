BankPayroll = {}

--@ Paying everybody of a job at once. Who gets what is written down first and every wage has a reference of its own, so a crash in the
--@ middle goes on where it stopped and nobody is paid twice

local Payroll, Desk, Accounts, Members, People, Moves = BankPayroll, BankDesk, BankAccounts, BankMembers, BankPeople, BankMoves
local M, History, Rights, Locks, Wire, Office, Approvals = BankMove, BankHistory, BankRights, BankLocks, BankWire, BankOffice, BankApprovals

local EVERY <const> = math.max(5, tonumber(Config.Settle.every) or 60)
--@ Between two wages, so a large job does not take the database for itself
local REST <const> = 25

local running = {}

local function key(id)
    return "payroll:" .. id
end

--@ How far the config lets this go: the place of features.payAll.who in Office.WHO
local function reachOf(rule)
    for i, name in ipairs(Office.WHO) do
        if name == rule.who then
            return i
        end
    end
    return 1
end

--@ The uids of everybody who gets something
---@param who integer A place in Office.WHO
---@param self boolean Whether the one who pays is one of them
local function peopleOf(job, who, uid, self, most)
    local out, seen = {}, {}
    local function add(one)
        if one and not seen[one] and (self or one ~= uid) then
            seen[one] = true
            out[#out + 1] = one
        end
    end
    for _, playerId in ipairs(Config.FrameworkAtJob(job)) do
        local player = Config.FrameworkPlayer(playerId)
        local member = player and Desk.member(playerId)
        if member and (who > 1 or player.duty) then
            add(member.person.uid)
        end
    end
    if who == 3 then
        for _, row in ipairs(Config.DatabaseWorkers(job, most + 1)) do
            --@ What the table says about somebody who is here may be old
            if not Config.FrameworkPlayerOf(row.identifier) then
                add(row.uid)
            end
        end
    end
    return out
end

local function tellMaker(row, code, kind, ...)
    local person = People.of(row.uid)
    local player = person and Config.FrameworkPlayerOf(person.identifier)
    if player then
        Config.FrameworkNotify(player.source, code, kind, ...)
        Desk.refresh(person.identifier)
    end
end

--@ Whether somebody has another job by now
local function left(person, job)
    local player = Config.FrameworkPlayerOf(person.identifier)
    local now = player or Config.DatabaseJobOf(person.identifier)
    return not now or now.job ~= job
end

--@ Pays who is not paid yet
---@return boolean over false when the database has to be asked again later
local function pay(id)
    local row = Config.DatabasePayroll(id)
    if not row or row.state ~= Office.ON then
        return true
    end
    local wages, paid = Config.DatabaseWages(id), 0
    local account = Accounts.tidy(Config.DatabaseAccountOf(row.account))
    local function check()
        local now = Accounts.tidy(Config.DatabaseAccountOf(row.account))
        if not now then
            return "target_gone"
        end
        return Members.frozen(now, Accounts.book.features) and "frozen" or nil
    end
    local why = nil
    for _, wage in ipairs(wages) do
        if wage.state == Office.PAID then
            paid = paid + 1
        elseif wage.state == Office.UNPAID then
            local person, ref = People.of(wage.uid), ("payroll:%d:%d"):format(id, wage.uid)
            local before = Moves.of(ref)
            if before and not Moves.took(before) then
                return false
            end
            if not before and not account then
                why = "target_gone"
                break
            end
            local gone = not before and (not person or left(person, Rights.jobOf(account.owner)))
            if not before and not gone then
                local ok, problem = Moves.run({ account = account }, { person = person, account = Accounts.main(person.identifier) }, row.amount, {
                    kind = M.KIND.wage, uid = row.uid, note = row.note ~= "" and row.note or nil, channel = row.channel, ref = ref, check = check,
                })
                if not ok and (problem == "database" or problem == "busy") then
                    return false
                elseif not ok then
                    why = problem
                    break
                end
                Wait(REST)
            end
            Config.DatabaseWage(id, wage.uid, gone and Office.LEFT or Office.PAID)
            paid = paid + (gone and 0 or 1)
        end
    end
    if not Config.DatabasePayrollState(id, Office.ON, why and Office.STOPPED or Office.OVER) then
        return true
    end
    Desk.touched(row.account)
    if why then
        Console.warning("payroll", "payroll %d stopped after %d of %d people: %s", id, paid, #wages, why)
        tellMaker(row, "payall_stopped", "error", paid, #wages)
    else
        tellMaker(row, "payall_done", "success", paid, row.amount)
    end
    return true
end

--@ One at a time for each payroll. What could not be finished stays in the table and is tried again
local function work(id)
    if running[id] then
        return
    end
    running[id] = true
    local ok, over = pcall(Locks.run, { key(id) }, pay, id)
    running[id] = nil
    if not ok or not over then
        Console.warning("payroll", "payroll %d is tried again: %s", id, ok and "the database did not answer" or tostring(over))
    end
end

--@ Whoever asked has to be allowed to do it now too, here or not
local function release(row, account)
    local session, person = Approvals.sessionOf(row, account), People.of(row.uid)
    if not session then
        return false, "not_here"
    end
    local player = person and Config.FrameworkPlayerOf(person.identifier)
    local who = person and Members.lately(person, player)
    local theirs = who and Members.find(math.tointeger(account.number), who, Desk.rulesOf(session).features)
    if not theirs or not Rights.has(theirs.access.rights, "people") or not Rights.has(theirs.access.rights, "transfer") then
        return false, "no_right"
    end
    local member = { person = person }
    local why, extra = Desk.heldBack(session, member, theirs, "transfer", row.amount, true)
    if why then
        return false, why, extra
    end
    if theirs.balance < row.amount then
        return false, Desk.quietly(account, "no_money")
    end
    if not Config.DatabasePayrollState(row.about, Office.ASKED, Office.ON) then
        return false, "approval_gone"
    end
    Desk.taken(player and player.source, session, member, theirs, row.amount)
    return true
end

--@ A second person said yes
Approvals.starts[Office.ASK.payall] = function(row, account)
    local now = Config.DatabasePayroll(row.about)
    if not now or now.state == Office.STOPPED then
        return false, "approval_gone"
    end
    if now.state == Office.ASKED then
        local ok, why, extra = Locks.run({ "account:" .. account.id }, release, row, account)
        if not ok then
            return false, why, extra
        end
    end
    Desk.aside(work, row.about)
    return true, row.about
end

Approvals.stops[Office.ASK.payall] = function(row)
    if Config.DatabasePayrollState(row.about, Office.ASKED, Office.STOPPED) then
        return true
    end
    local now = Config.DatabasePayroll(row.about)
    return not now or now.state == Office.STOPPED
end

--@ The job of an account and what holds for paying everybody there
---@return table|nil account, string why or job, table|nil rule
local function ready(session, member, player, number)
    local rule = Desk.rulesOf(session).features.payAll
    if not rule or session.channel.screen ~= "branch" or not Desk.rulesOf(session).transfer then
        return nil, "not_here"
    end
    local account, why = Desk.mine(session, member, player, number, "people")
    if not account then
        return nil, why
    end
    if not Rights.has(account.access.rights, "transfer") then
        return nil, "no_right"
    end
    local job = Rights.jobOf(account.owner)
    if not job then
        return nil, "not_here"
    end
    return account, job, rule
end

--@ How many would be paid: on duty, here, and all of them
function Desk.reads.staff(playerId, session, member, player, number)
    local account, job, rule = ready(session, member, player, number)
    if not account then
        return false, job
    end
    local out = {}
    for who = 1, reachOf(rule) do
        out[who] = #peopleOf(job, who, member.person.uid, rule.self, rule.people)
    end
    return true, out
end

---@param each integer What everybody gets
---@param who integer A place in Office.WHO
function Desk.does.payall(playerId, session, member, player, number, each, who, note)
    local account, job, rule = ready(session, member, player, number)
    if not account then
        return false, job
    end
    local amount = Desk.amountOf(playerId, each)
    if not amount then
        return false, "bad_amount"
    end
    if math.type(who) ~= "integer" or who < 1 or who > reachOf(rule) or note ~= nil and type(note) ~= "string" then
        Desk.odd(playerId, "pay everybody", who)
        return false, "refused"
    end
    if amount > rule.most then
        return false, "payall_most", rule.most
    end
    local people = peopleOf(job, who, member.person.uid, rule.self, rule.people)
    if #people == 0 then
        return false, "payall_nobody"
    elseif #people > rule.people then
        return false, "payall_people", rule.people
    end
    local total = amount * #people
    if account.balance < total then
        return false, Desk.quietly(account, "no_money")
    end
    local ok, reason = Desk.allowed("WillMove", playerId, "payall", Desk.shown(account), total, nil)
    if not ok then
        return false, reason
    end
    local id, text, asks = History.stamp(), Wire.text(note, Config.NoteMost), false
    --@ Looked at and written down in one go, so the next one already sees what this one is going to take
    local put, why, extra = Locks.run({ "account:" .. account.id }, function()
        local held, number_left = Desk.heldBack(session, member, account, "transfer", total, true)
        if held then
            return false, held, number_left
        end
        asks = Approvals.needs(session, member, account, total, Office.ASK.payall)
        local row = { id = id, state = asks and Office.ASKED or Office.ON, account = account.id, uid = member.person.uid, amount = amount, note = text, channel = session.channel.index }
        return Config.DatabaseAddPayroll(row, people) or Config.DatabasePayroll(id) ~= nil, "database"
    end)
    if not put then
        return false, why, extra
    end
    if asks then
        local _, wait, more = Approvals.ask(playerId, session, member, account, { kind = Office.ASK.payall, amount = total, target = #people, about = id, note = text })
        if wait ~= "approval_asked" then
            Config.DatabasePayrollState(id, Office.ASKED, Office.STOPPED)
        end
        return false, wait, more
    end
    Desk.taken(playerId, session, member, account, total)
    Members.log(account, "payall", member.person.uid, nil, nil, tostring(total))
    Desk.log("Payroll", playerId, member, account, total, 0, { { name = "People", value = tostring(#people) }, { name = "Each", value = Config.Currency .. amount } })
    Desk.aside(work, id)
    return true, id, nil, total, 0, #people
end

function Payroll.work()
    for _, id in ipairs(Config.DatabasePayrolls()) do
        work(id)
    end
end

--@ What was not finished when the server stopped, and what the database did not answer
function Payroll.start()
    CreateThread(function()
        while true do
            local ok, problem = pcall(Payroll.work)
            if not ok then
                Console.error("payroll", "unfinished payrolls could not be read, they are tried again: %s", tostring(problem))
            end
            Wait(EVERY * 1000)
        end
    end)
end

return Payroll
