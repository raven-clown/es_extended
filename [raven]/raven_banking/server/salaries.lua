BankSalaries = {}

--@ Salaries from the account of the job. The framework counts the time and says who earned what, here it is only paid. Every paycheck
--@ has a reference of its own, and it is in the saved row of the player before any money moves. So whoever comes back after a crash is
--@ asked for with again = true, and one that was paid is found, also after the feature was turned off

local Salaries, Desk, Accounts, Members, People, Moves, Locks, M = BankSalaries, BankDesk, BankAccounts, BankMembers, BankPeople, BankMoves, BankLocks, BankMove

local rule <const> = Accounts.book.features.salary
--@ Between two of them, so everybody paid at the same minute does not take the database for itself
local REST <const> = 25
local SAVES <const> = 3
--@ Older ones can not be looked up any more. A day less than the moves are kept
local OLDEST <const> = (M.KEEP_DAYS - 1) * 86400

--@ { [reference] = paycheck }, and the references in their order. The same one again only brings a newer ticket
local waiting, order, first, last = {}, {}, 1, 0
local working, ready = false, false
--@ The id of the account of each job, it never changes
local ids = {}

--@ Whether this job is paid from its account
local function covers(job)
    if not rule or not Accounts.book.features.agency or not Accounts.book.kindOfJob(job) then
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

--@ Whether the saved row of the player says that the bank has this paycheck
local function noted(paycheck)
    for try = 1, SAVES do
        local player = Config.FrameworkPlayerOf(paycheck.identifier)
        if player then
            Config.FrameworkSave(player.source)
        end
        if Config.DatabaseNoted(paycheck.identifier, paycheck.since) then
            return true
        end
        Wait(400 * try)
    end
    return false
end

--@ Nobody else changes the account meanwhile
---@return boolean ok, integer|string what What the player got, or why nobody knows yet
local function settle(paycheck, ref, id)
    local account, amount = nil, 0
    if covers(paycheck.job) then
        account, amount = offers(id, paycheck.amount)
        if amount == 0 and rule.short ~= "core" then
            return true, 0
        end
    end
    local source = amount > 0 and { account = account } or nil
    amount = source and amount or paycheck.amount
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
    local before = Moves.of(ref)
    local ok, what = true, before and before.amount
    if not before and paycheck.at and os.time() - paycheck.at > OLDEST then
        Console.warning("salaries", "%d for %s (%s) is from %s, nobody knows any more whether it was paid, so it is not paid now", paycheck.amount,
            paycheck.identifier, paycheck.job, os.date("%Y-%m-%d", paycheck.at))
        what = 0
    elseif not before then
        if not noted(paycheck) then
            error("the player could not be saved", 0)
        end
        local id = idOf(paycheck.job)
        ok, what = Locks.run(id and { "account:" .. id } or {}, settle, paycheck, ref, id)
    end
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
        while first <= last do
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
        first, last, working = 1, 0, false
    end)
end

--@ Called by the framework for everybody who earned a salary, so it only writes it down
---@param paycheck table { ticket, playerId, identifier, job, amount, account, since, at, again }
---@return boolean|nil taken nil leaves it to the framework
function Salaries.ask(paycheck)
    local known = paycheck.account == Config.Money.main or paycheck.account == Config.Money.cash
    --@ One that was taken before is answered here in any case, only the bank knows whether it was paid
    if not paycheck.again and not (known and covers(paycheck.job)) then
        return nil
    end
    local ref = ("salary:%s:%d"):format(paycheck.identifier, paycheck.since)
    if not waiting[ref] then
        last = last + 1
        order[last] = ref
    end
    waiting[ref] = paycheck
    work()
    return true
end

function Salaries.start()
    for _, job in pairs(rule and rule.jobs or {}) do
        if not covers(job) then
            Console.warning("config", "features.salary.jobs: %s has no account, its salaries are paid as before", tostring(job))
        end
    end
    ready = true
    work()
end

if rule then
    local ok, why = Config.FrameworkPaychecks(Salaries.ask, { skip = rule.short ~= "core" })
    if not ok then
        Console.warning("config", "features.salary is on, but salaries are paid as before: %s", tostring(why))
    end
else
    --@ It may have been on before this restart. What was begun then is still finished
    Config.FrameworkPaychecks(Salaries.ask, { finish = true })
end

return Salaries
