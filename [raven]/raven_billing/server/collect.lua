BillCollect = {}

--@ Paying: by the player, or by itself once the time of a bill is over

local Collect, Debtors, Payments, Bill, Split, Plan, People, Bank = BillCollect, BillDebtors, BillPayments, BillBill, BillSplit, BillPlan, BillPeople, BillBank

local book <const> = Debtors.book
local features <const> = book.features
local OWN <const> = {}
for i, name in ipairs(book.order) do
    OWN[i] = book.names[name]
end
local ALL <const> = book.collect.accounts

---@return table[] accounts { number, name, balance }, boolean known false when the bank could not say it
function Collect.accounts(playerId)
    if not next(ALL) then
        return {}, true
    end
    return Bank.accounts(playerId, ALL)
end

---@param bill table as it is now, with the amount on it
---@param person table who has to pay it
---@param payer table|nil who did, when it was somebody else
local function heard(bill, person, amount, byItself, payer)
    local shown = Debtors.shown(bill, person)
    TriggerEvent("raven_billing:paid", shown, amount, byItself, payer and payer.identifier)
    local taken = WasEventCanceled()
    RavenHooks.run("Paid", shown, amount, byItself, payer and payer.identifier)
    local player = payer and not taken and Config.FrameworkPlayerOf(person.identifier)
    if player then
        Config.FrameworkNotify(player.source, "paid_for_you", "success", payer.name, amount, bill.id)
    end
end

--@ A payment that was finished after everybody stopped waiting for it
Payments.told = function(person, payment)
    local list, sum, numbers = {}, 0, {}
    for i, part in ipairs(Config.DatabasePartsOf(payment.id)) do
        local bill = Config.DatabaseBill(part.bill)
        numbers[i] = part.bill
        list[i], sum = { bill = bill, owner = bill and bill.uid ~= person.uid and People.of(bill.uid), amount = part.amount }, sum + part.amount
    end
    for _, entry in ipairs(list) do
        if entry.bill then
            heard(entry.bill, entry.owner or person, entry.amount, payment.how == Bill.AUTO, entry.owner and person or nil)
        end
    end
    Config.FrameworkLog("Payment finished later", ("%s, %s"):format(person.name, person.identifier), nil, {
        { name = "Amount", value = Config.Currency .. sum },
    }, { amount = sum, payment = payment.id, player = person.identifier, bills = numbers })
end

--@ What follows when money arrived on bills: the ones that are paid go, and everybody hears about it
local function settled(debtor, results, how)
    local sums, numbers = { money = 0, bank = 0, other = 0 }, {}
    local byItself = how == Bill.AUTO
    for _, result in ipairs(results) do
        --@ Without an answer of the bank nobody knows yet, see Payments.told
        if not result.unsure then
            for _, entry in ipairs(result.taken) do
                local name = entry.name == book.names.money and "money" or entry.name == book.names.bank and "bank" or "other"
                sums[name] = sums[name] + entry.amount
            end
        end
        for _, part in ipairs(result.done and result.parts or {}) do
            local bill = debtor.bills[part.bill]
            if bill then
                numbers[#numbers + 1] = part.bill
                bill.how = how
                if bill.paid >= bill.amount and Bill.isOpen(bill) then
                    bill.state, bill.closed = Bill.PAID, os.time()
                    Debtors.remove(debtor, bill)
                end
                heard(bill, debtor.person, part.amount, byItself)
            end
        end
    end
    local total = sums.money + sums.bank + sums.other
    if total > 0 then
        Config.FrameworkLog(byItself and "Money taken" or "Bill paid", ("%s, %s"):format(debtor.person.name, debtor.person.identifier), debtor.playerId, {
            { name = "Cash", value = Config.Currency .. sums.money },
            { name = "Bank", value = Config.Currency .. sums.bank },
            { name = "Other accounts", value = Config.Currency .. sums.other },
            { name = "Still owed", value = Config.Currency .. Debtors.debt(debtor) },
        }, { amount = total, owed = Debtors.debt(debtor), bills = numbers })
    end
    if Debtors.show then
        Debtors.show(debtor.playerId)
    end
    return total, sums
end

local function tell(debtor, total, sums)
    local player = Config.FrameworkPlayer(debtor.playerId)
    if not player or total < 1 then
        return
    end
    local owed = Debtors.debt(debtor)
    if features.summary then
        TriggerClientEvent("raven_billing:slip", debtor.playerId, sums.money, sums.bank, sums.other, owed, player.money(book.names.money) + player.money(book.names.bank))
    else
        Config.FrameworkNotify(debtor.playerId, owed > 0 and "taken_owed" or "taken", "info", total, owed)
    end
end

--@ Takes up to sum for the bills, never the last of the money
---@param results table[] what was taken comes to it
---@param others boolean whether the other accounts are looked at too
---@return integer taken, boolean sure false when it was not the money that was missing
local function gather(debtor, bills, sum, others, results)
    local options = { how = Bill.AUTO, keep = book.collect.keep, note = Config.Locale.pay_note }
    local left, sure = sum, true
    local function from(places)
        local result, why = Payments.take(debtor.person, bills, left, places, options)
        if result then
            results[#results + 1], left = result, left - result.total
        elseif why ~= "no_money" then
            sure = false
        end
    end
    from(OWN)
    if others and left > 0 and book.others and features.accounts and features.accounts.auto then
        local player = Config.FrameworkPlayer(debtor.playerId)
        if not player then
            return sum - left, false
        end
        local stays = book.collect.keep - player.money(book.names.money) - player.money(book.names.bank)
        local accounts, known = Collect.accounts(debtor.playerId)
        sure = sure and known
        for _, account in ipairs(accounts) do
            local spare = account.balance - math.max(0, stays)
            stays = stays - account.balance
            if spare > 0 and left > 0 then
                from({ number = account.number, balance = spare })
            end
        end
    end
    return sum - left, sure
end

--@ The next instalment. It is counted before the money is taken, so a crash in between makes the others larger and takes none twice.
--@ One that can not be paid ends it. When something else went wrong the others get larger too, but the last one is only asked for twice
---@return boolean ended
local function instalment(debtor, plan, results)
    local left, next = math.max(0, plan.left - 1), os.time() + (features.plan and features.plan.hours or 24) * 3600
    if not Config.DatabasePlanStep(debtor.person.uid, left, next) then
        Debtors.unsure(debtor)
        return false
    end
    debtor.plan.left, debtor.plan.next = left, next
    local taken, sure = gather(debtor, plan.bills, plan.amount, true, results)
    if taken >= plan.amount or debtor.stale or not sure and plan.left > 0 then
        return false
    end
    if not Config.DatabasePlanEnd(debtor.person.uid) then
        Debtors.unsure(debtor)
        return false
    end
    Debtors.planOver(debtor)
    return true
end

--@ Takes what is over from a player, never the last of their money
---@param why string "join", "due", "plan", "income" or "sweep"
function Collect.run(debtor, why)
    People.alone(debtor.person.uid, function()
        if debtor.stale or Debtors.ofPerson(debtor.person.uid) ~= debtor or not RavenHooks.allow("CanCollect", debtor.playerId) then
            return
        end
        local results, ended = {}, false
        local plan = Debtors.plan(debtor)
        if plan and plan.next <= os.time() then
            ended = instalment(debtor, plan, results)
        end
        --@ The other accounts are looked at with every other reason, so money that comes in costs no question to the bank
        local bills = debtor.stale and {} or Debtors.open(debtor, true)
        if #bills > 0 then
            gather(debtor, bills, Split.total(bills), why ~= "income", results)
        end
        if #results > 0 then
            tell(debtor, settled(debtor, results, Bill.AUTO))
        end
        if ended then
            Config.FrameworkNotify(debtor.playerId, "plan_ended", "error")
        end
    end)
end

Debtors.collect = Collect.run

--@ Where a player wants to pay from
---@param from integer|string|nil nil takes the order of the config, 1 is cash, 2 the main account, anything else the number of an account
---@return table|nil from, string|nil why
local function sourceOf(playerId, from)
    if from == nil then
        return OWN
    end
    if from == 1 or from == 2 then
        return { from == 1 and book.names.money or book.names.bank }
    end
    if not features.accounts or not features.accounts.self then
        return nil, "refused"
    end
    for _, account in ipairs(Collect.accounts(playerId)) do
        if tostring(account.number) == tostring(from) then
            return { number = account.number, balance = account.balance }
        end
    end
    return nil, "account_gone"
end

--@ The number of a player, who owes nothing any more when only an answer is left to give
---@return integer|nil
local function uidOf(playerId, ref)
    local debtor = Debtors.of(playerId)
    if debtor or not ref then
        return debtor and debtor.person.uid
    end
    local player = Config.FrameworkPlayer(playerId)
    local person = player and Config.DatabasePerson(player.identifier)
    return person and person.uid
end

--@ Where a player can pay from right now, in the order it would be taken: { { id = what Collect.pay takes, name, balance }, ... }
function Collect.sources(playerId)
    local player, out = Config.FrameworkPlayer(playerId), {}
    if not player then
        return out
    end
    for i, key in ipairs(book.order) do
        out[i] = { id = key, name = Config.Locale.ui[key == "money" and "cash" or "bank"], balance = player.money(book.names[key]) }
    end
    for _, account in ipairs(features.accounts and features.accounts.self and Collect.accounts(playerId) or {}) do
        out[#out + 1] = { id = account.number, name = account.name, balance = account.balance }
    end
    return out
end

---@param id integer|nil The number of the bill, nil pays all of them
---@param amount integer|nil Only a part, nil pays what is left
---@param from integer|string|nil see sourceOf
---@param ref string|nil The same one again takes nothing and answers like the first time
---@return boolean ok, integer|string amount or why
function Collect.pay(playerId, id, amount, from, ref)
    if not Debtors.known(playerId) then
        return false, "not_ready"
    end
    local uid = uidOf(playerId, ref)
    if not uid then
        return false, "bill_gone"
    end
    --@ Two at once are never meant
    if People.locks.busy("uid:" .. uid) then
        return false, "busy"
    end
    return People.alone(uid, function()
        local done, answer = Payments.before(ref, uid, id)
        if done ~= nil then
            return done, answer
        end
        local debtor, bills = Debtors.of(playerId), {}
        if not debtor then
            return false, "bill_gone"
        end
        if id then
            local bill = debtor.bills[id]
            bills[1] = bill and Bill.isOpen(bill) and Split.owed(bill) > 0 and bill or nil
        else
            bills = Debtors.open(debtor)
        end
        if #bills == 0 or debtor.stale then
            return false, "bill_gone"
        end
        local sum = Split.total(bills)
        if amount then
            sum = math.min(sum, amount)
        end
        local places, why = sourceOf(playerId, from)
        if not places then
            return false, why
        end
        for _, bill in ipairs(bills) do
            local ok, reason = RavenHooks.allow("WillPay", playerId, Debtors.shown(bill, debtor.person), math.min(sum, Split.owed(bill)))
            if not ok then
                return false, reason or "refused"
            end
        end
        local result, problem = Payments.take(debtor.person, bills, sum, places, { how = Bill.SELF, exact = true, note = Config.Locale.pay_note, bill = id, ref = ref })
        if not result then
            return false, problem == "no_money" and from == 1 and "no_cash" or problem
        end
        settled(debtor, { result }, Bill.SELF)
        if result.unsure then
            return false, "pay_waits"
        end
        return true, result.total
    end)
end

--@ A bill of somebody else as it is now. From the memory when they are here, their time and their money go on in there
---@return table|nil bill, table|nil debtor
local function openOf(owner, id)
    local debtor = Debtors.ofPerson(owner.uid)
    if debtor and debtor.stale then
        return nil
    end
    local bill = debtor and debtor.bills[id]
    if not bill then
        debtor, bill = nil, Config.DatabaseBill(id)
    end
    return bill and Bill.isOpen(bill) and Split.owed(bill) > 0 and bill or nil, debtor
end

--@ What a player owes themselves when less than that would stay with them, see Config.Features.guard
---@return integer|nil
local function missing(playerId, places, sum)
    local debt = features.guard and features.guard.others and Debtors.debt(Debtors.of(playerId)) or 0
    local player = debt > 0 and Config.FrameworkPlayer(playerId)
    local have = player and player.money(book.names.money) + player.money(book.names.bank) or 0
    return not Split.mayLeave(have, places.number and 0 or sum, debt) and debt or nil
end

--@ A player pays a bill of somebody else, who may not even be here. When it is cancelled later the money goes back to who paid it
---@param id integer
---@param amount integer|nil Only a part, nil pays what is left
---@param from integer|string|nil see sourceOf
---@param ref string|nil see Collect.pay
---@return boolean ok, integer|string amount or why
function Collect.payFor(playerId, id, amount, from, ref)
    if not Debtors.known(playerId) then
        return false, "not_ready"
    end
    local player, bill = Config.FrameworkPlayer(playerId), Config.DatabaseBill(id)
    local payer, owner = player and People.here(player), bill and People.of(bill.uid)
    if not payer then
        return false, "offline"
    elseif not owner then
        return false, "bill_gone"
    elseif owner.uid == payer.uid then
        return Collect.pay(playerId, id, amount, from, ref)
    elseif not features.pay or not features.pay.others then
        return false, "refused"
    elseif People.locks.busy("uid:" .. owner.uid) then
        return false, "busy"
    end
    --@ The payer too, so two payments at once can not both count the same money
    return People.locks.run({ "uid:" .. owner.uid, "uid:" .. payer.uid }, function()
        local done, answer = Payments.before(ref, payer.uid, id)
        if done ~= nil then
            return done, answer
        end
        local now, debtor = openOf(owner, id)
        if not now then
            return false, "bill_gone"
        end
        local sum = math.min(Split.owed(now), amount or math.maxinteger)
        local places, why = sourceOf(playerId, from)
        if not places then
            return false, why
        end
        local ok, reason = RavenHooks.allow("WillPay", playerId, Debtors.shown(now, owner), sum)
        if not ok then
            return false, reason or "refused"
        end
        local debt = missing(playerId, places, sum)
        if debt then
            return false, "owes_first", debt
        end
        local result, problem = Payments.take(payer, { now }, sum, places, { how = Bill.SELF, exact = true, note = Config.Locale.pay_note, owner = owner, bill = id, ref = ref })
        if not result then
            return false, problem == "no_money" and from == 1 and "no_cash" or problem
        end
        if result.done then
            now.how = Bill.SELF
            if now.paid >= now.amount then
                now.state, now.closed = Bill.PAID, os.time()
            end
            heard(now, owner, result.total, false, payer)
        end
        if not debtor or Debtors.ofPerson(owner.uid) ~= debtor then
            --@ They came or left meanwhile, or are being read right now
            Payments.changed(owner)
        elseif now.state == Bill.PAID then
            Debtors.remove(debtor, now)
        elseif Debtors.show then
            Debtors.show(debtor.playerId)
        end
        if result.unsure then
            return false, "pay_waits"
        end
        Config.FrameworkLog("Bill paid for somebody", ("%s, %s"):format(payer.name, payer.identifier), playerId, {
            { name = "Bill", value = tostring(id) },
            { name = "Of", value = ("%s, %s"):format(owner.name, owner.identifier) },
            { name = "Amount", value = Config.Currency .. result.total },
        }, { bill = id, amount = result.total, player = owner.identifier })
        return true, result.total
    end)
end

--@ Pays the first of several instalments right now. The others are taken one after the other
---@param id integer|nil The number of the bill, nil is everything
---@param count integer how many, the first one too
---@param from integer|string|nil see sourceOf
---@return boolean ok, integer|string amount or why
function Collect.plan(playerId, id, count, from)
    local rules, debtor = features.plan, Debtors.of(playerId)
    if not rules then
        return false, "refused"
    elseif not Debtors.known(playerId) then
        return false, "not_ready"
    elseif not debtor then
        return false, "bill_gone"
    elseif People.locks.busy("uid:" .. debtor.person.uid) then
        return false, "busy"
    end
    return People.alone(debtor.person.uid, function()
        if debtor.stale then
            return false, "bill_gone"
        elseif Debtors.plan(debtor) then
            return false, "plan_there"
        end
        local bills = {}
        for _, bill in ipairs(Debtors.open(debtor)) do
            if not id or bill.id == id then
                bills[#bills + 1] = bill
            end
        end
        if #bills == 0 then
            return false, "bill_gone"
        end
        local owed = Split.total(bills)
        local why = Plan.barred(owed, count, rules)
        if why then
            return false, why, why == "plan_small" and rules.least or nil
        end
        local places, problem = sourceOf(playerId, from)
        if not places then
            return false, problem
        end
        local first, shown = Plan.part(owed, count), {}
        for i, bill in ipairs(bills) do
            shown[i] = Debtors.shown(bill, debtor.person)
        end
        local ok, reason = RavenHooks.allow("WillPlan", playerId, shown, count, first)
        if not ok then
            return false, reason or "refused"
        end
        local result
        result, problem = Payments.take(debtor.person, bills, first, places, { how = Bill.SELF, exact = true, note = Config.Locale.pay_note })
        if not result then
            return false, problem
        end
        settled(debtor, { result }, Bill.SELF)
        if result.unsure then
            return false, "pay_waits"
        end
        local ids, rest = {}, {}
        for _, bill in ipairs(bills) do
            if Bill.isOpen(bill) and Split.owed(bill) > 0 then
                ids[#ids + 1], rest[#rest + 1] = bill.id, bill
            end
        end
        local left, next = count - 1, os.time() + rules.hours * 3600
        local written, done = pcall(Config.DatabasePlan, debtor.person.uid, ids, left, next)
        if not written or not done then
            Debtors.unsure(debtor)
            return false, "plan_unsaved"
        end
        Debtors.planned(debtor, rest, left, next)
        Config.FrameworkLog("Instalments", ("%s, %s"):format(debtor.person.name, debtor.person.identifier), playerId, {
            { name = "First", value = Config.Currency .. result.total },
            { name = "Still owed", value = Config.Currency .. Split.total(rest) },
            { name = "Left", value = tostring(left) },
        }, { amount = result.total, owed = Split.total(rest), left = left, bills = ids })
        return true, result.total
    end)
end

return Collect
