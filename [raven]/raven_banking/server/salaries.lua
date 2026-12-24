BankSalaries = {}

--@ Salaries from the account of the job. The framework counts the time and says who earned what, here it is only paid. Every paycheck
--@ has a reference of its own, so one that is asked for twice, also after a crash, is paid once

local Salaries, Desk, Accounts, Members, People, Moves, Locks, M = BankSalaries, BankDesk, BankAccounts, BankMembers, BankPeople, BankMoves, BankLocks, BankMove

local rule <const> = Accounts.book.features.salary
--@ Between two of them, so everybody paid at the same minute does not take the database for itself
local REST <const> = 25

--@ { [reference] = paycheck }, and the references in their order. The same one again only brings a newer ticket
local waiting, order, first = {}, {}, 1
local working, ready = false, false
--@ The id of the account of each job, it never changes
local ids = {}

--@ Whether this job is paid from its account
local function covers(job)
    if not Accounts.book.features.agency or not Accounts.book.kindOfJob(job) then
        return false
    end
    if not rule.jobs then
        return true
    end
    for _, name in pairs(rule.jobs) do
        if name == job then
            return true
        end
    end
    return false
end

local function idOf(job)
    if not ids[job] and covers(job) then
        local account = Accounts.ofJob(job)[1]
        ids[job] = account and account.id
    end
    return ids[job]
end

--@ What the account gives for this paycheck. The rest is up to features.salary.short
---@return table|nil account, integer amount
local function offers(id, amount)
    local account = id and Accounts.tidy(Config.DatabaseAccountOf(id))
    if not account or Members.frozen(account, Accounts.book.features) then
        return nil, 0
    end
    if account.balance >= amount then
        return account, amount
    end
    return account, rule.short == "part" and account.balance or 0
end

--@ Nobody else changes the account meanwhile
---@return boolean ok, integer|string what What the player got, or why nobody knows yet
local function settle(paycheck, ref, id)
    local before = Moves.of(ref)
    if before then
        return true, before.amount
    end
    local account, amount = offers(id, paycheck.amount)
    local source = amount > 0 and { account = account } or nil
    if not source then
        if rule.short ~= "core" then
            return true, 0
        end
        amount = paycheck.amount
    end
    local person = assert(People.find(paycheck.identifier), "there is no such character")
    local to = { person = person }
    if paycheck.account == Config.Money.cash then
        to.cash = true
    else
        to.account = Accounts.main(person.identifier)
    end
    local ok, why = Moves.run(source, to, amount, { kind = M.KIND.wage, ref = ref, held = true })
    if not ok then
        return false, why
    end
    if source then
        Desk.touched(id)
    end
    return true, amount
end

local function pay(paycheck, ref)
    local id = idOf(paycheck.job)
    local ok, what = Locks.run(id and { "account:" .. id } or {}, settle, paycheck, ref, id)
    if not ok then
        error(what, 0)
    end
    Config.FrameworkPaid(paycheck.playerId, paycheck.ticket, what)
end

--@ One after the other. One that failed is not answered, so the framework asks for it again later
local function work()
    if working or not ready then
        return
    end
    working = true
    CreateThread(function()
        while order[first] do
            local ref = order[first]
            local paycheck = waiting[ref]
            order[first], first = nil, first + 1
            waiting[ref] = nil
            local ok, problem = pcall(pay, paycheck, ref)
            if not ok then
                Console.warning("salaries", "%d for %s (%s) could not be paid, it is tried again: %s", paycheck.amount, paycheck.identifier, paycheck.job, tostring(problem))
            end
            Wait(REST)
        end
        first, working = 1, false
    end)
end

--@ Called by the framework for everybody who earned a salary, so it only writes it down
---@param paycheck table { ticket, playerId, identifier, job, amount, account, since, again }
---@return boolean|nil taken nil leaves it to the framework
function Salaries.ask(paycheck)
    local known = paycheck.account == Config.Money.main or paycheck.account == Config.Money.cash
    --@ One that was taken before is answered here in any case, only the bank knows whether it was paid
    if not paycheck.again and not (known and covers(paycheck.job)) then
        return nil
    end
    local ref = ("salary:%s:%d"):format(paycheck.identifier, paycheck.since)
    if not waiting[ref] then
        order[#order + 1] = ref
    end
    waiting[ref] = paycheck
    work()
    return true
end

function Salaries.start()
    if not rule then
        return
    end
    for _, job in pairs(rule.jobs or {}) do
        if not covers(job) then
            Console.warning("config", "features.salary.jobs: %s has no account, its salaries are paid as before", tostring(job))
        end
    end
    ready = true
    work()
end

if rule then
    local ok, why = Config.FrameworkPaychecks(Salaries.ask, rule.short ~= "core")
    if not ok then
        Console.warning("config", "features.salary is on, but salaries are paid as before: %s", tostring(why))
    end
else
    --@ It may have been on before this restart
    Config.FrameworkPaychecks(nil)
end

return Salaries
