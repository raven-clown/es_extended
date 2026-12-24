BillCollect = {}

--@ Paying: by the player, or by itself once the time of a bill is over

local Collect, Debtors, Payments, Bill, Split, People, Bank = BillCollect, BillDebtors, BillPayments, BillBill, BillSplit, BillPeople, BillBank

local book <const> = Debtors.book
local features <const> = book.features
local OWN <const> = {}
for i, name in ipairs(book.order) do
    OWN[i] = book.names[name]
end
local ALL <const> = book.collect.accounts

---@return table[] { number, name, balance }
function Collect.accounts(playerId)
    return next(ALL) and Bank.accounts(playerId, ALL) or {}
end

---@param bill table as it is now, with the amount on it
local function heard(bill, person, amount, byItself)
    local shown = Debtors.shown(bill, person)
    TriggerEvent("raven_billing:paid", shown, amount, byItself)
    RavenHooks.run("Paid", shown, amount, byItself)
end

--@ A payment that was finished after everybody stopped waiting for it
Payments.told = function(person, payment)
    local list, sum = {}, 0
    for i, part in ipairs(Config.DatabasePartsOf(payment.id)) do
        list[i], sum = { bill = Config.DatabaseBill(part.bill), amount = part.amount }, sum + part.amount
    end
    for _, entry in ipairs(list) do
        if entry.bill then
            heard(entry.bill, person, entry.amount, payment.how == Bill.AUTO)
        end
    end
    Config.FrameworkLog("Payment finished later", ("%s, %s"):format(person.name, person.identifier), nil, {
        { name = "Amount", value = Config.Currency .. sum },
    }, { amount = sum, payment = payment.id, player = person.identifier })
end

--@ What follows when money arrived on bills: the ones that are paid go, and everybody hears about it
local function settled(debtor, results, how)
    local sums = { money = 0, bank = 0, other = 0 }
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
        }, { amount = total, owed = Debtors.debt(debtor) })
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

--@ Takes what is over from a player, never the last of their money
---@param why string "join", "due", "income" or "sweep"
function Collect.run(debtor, why)
    People.alone(debtor.person.uid, function()
        if debtor.stale or Debtors.ofPerson(debtor.person.uid) ~= debtor or not RavenHooks.allow("CanCollect", debtor.playerId) then
            return
        end
        local bills, results = Debtors.open(debtor, true), {}
        if #bills == 0 then
            return
        end
        local options = { how = Bill.AUTO, keep = book.collect.keep, note = Config.Locale.pay_note }
        results[1] = Payments.take(debtor.person, bills, Split.total(bills), OWN, options)
        --@ The other accounts are looked at with every other reason, so money that comes in costs no question to the bank
        if book.others and features.accounts and features.accounts.auto and why ~= "income" and Split.total(bills) > 0 then
            local player = Config.FrameworkPlayer(debtor.playerId)
            local stays = player and book.collect.keep - player.money(book.names.money) - player.money(book.names.bank) or 0
            for _, account in ipairs(player and Collect.accounts(debtor.playerId) or {}) do
                local spare = account.balance - math.max(0, stays)
                stays = stays - account.balance
                if spare > 0 and Split.total(bills) > 0 then
                    results[#results + 1] = Payments.take(debtor.person, bills, Split.total(bills), { number = account.number, balance = spare }, options)
                end
            end
        end
        if next(results) == nil then
            return
        end
        local list = {}
        for _, result in pairs(results) do
            list[#list + 1] = result
        end
        tell(debtor, settled(debtor, list, Bill.AUTO))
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
---@return boolean ok, integer|string amount or why
function Collect.pay(playerId, id, amount, from)
    local debtor = Debtors.of(playerId)
    if not Debtors.known(playerId) then
        return false, "not_ready"
    end
    if not debtor then
        return false, "bill_gone"
    end
    --@ Two at once are never meant
    if People.locks.busy("uid:" .. debtor.person.uid) then
        return false, "busy"
    end
    return People.alone(debtor.person.uid, function()
        local bills = {}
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
        local result, problem = Payments.take(debtor.person, bills, sum, places, { how = Bill.SELF, exact = true, note = Config.Locale.pay_note })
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

return Collect
