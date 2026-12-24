BillDays = {}

--@ What happens to somebody who does not pay for days. The rules are in shared/domain/penalty.lua

local Days, Debtors, Bill, Split, Dispute, Penalty, Issue, People = BillDays, BillDebtors, BillBill, BillSplit, BillDispute, BillPenalty, BillIssue, BillPeople

local book <const> = Debtors.book
local features <const> = book.features

--@ Another day with an overdue bill, or none any more
---@param today integer 0 when nothing is overdue
---@param before integer the last day that was counted, 0 when this is the first one
local function daily(debtor, today, before)
    local person = debtor.person
    People.alone(person.uid, function()
        if debtor.stale or Debtors.ofPerson(person.uid) ~= debtor then
            return
        end
        if today == 0 then
            local ok, problem = pcall(Config.DatabaseDayOver, person.uid)
            if not ok then
                Debtors.unsure(debtor)
                error(problem, 0)
            end
            return
        end
        local fees, sum = {}, 0
        for _, bill in ipairs(features.late and before > 0 and Debtors.overdue(debtor) or {}) do
            local fee = bill.fight ~= Dispute.OPEN and Penalty.fee(bill, features.late) or 0
            if fee > 0 then
                fees[#fees + 1], sum = { bill = bill.id, amount = bill.amount, fee = fee }, sum + fee
            end
        end
        if not Config.DatabaseDay(person.uid, today, fees) then
            Debtors.unsure(debtor)
            return
        end
        if before == 0 then
            return
        end
        debtor.days = debtor.days + 1
        for _, entry in ipairs(fees) do
            local bill = debtor.bills[entry.bill]
            bill.amount, bill.fee = bill.amount + entry.fee, bill.fee + entry.fee
        end
        if sum > 0 then
            Config.FrameworkNotify(debtor.playerId, "late_fee", "info", sum)
            if Debtors.show then
                Debtors.show(debtor.playerId)
            end
        end
    end)
end

--@ Who is on duty for an agency hears that somebody came who does not pay
local function arrived(debtor)
    local rule = features.arrive
    if not Penalty.on(rule, debtor.days, Debtors.debt(debtor)) then
        return
    end
    local owed = {}
    for _, bill in pairs(debtor.bills) do
        if bill.agency ~= "" and Bill.isOpen(bill) and not bill.plan then
            owed[bill.agency] = (owed[bill.agency] or 0) + Split.owed(bill)
        end
    end
    for name, sum in pairs(owed) do
        for _, playerId in ipairs(sum > 0 and book.agency(name) and Config.FrameworkAtJob(name) or {}) do
            local player = playerId ~= debtor.playerId and Config.FrameworkPlayer(playerId)
            if player and player.duty and Issue.reaches(rule.grade, player.grade) then
                Config.FrameworkNotify(playerId, "debtor_here", "info", debtor.person.name, sum, debtor.days)
            end
        end
    end
end

if features.debtors or features.garage or features.shops or features.arrive or features.late then
    Debtors.daily = daily
end
if features.arrive then
    Debtors.arrived = arrived
end

local function has(list, value)
    for _, entry in ipairs(list) do
        if entry == value then
            return true
        end
    end
    return false
end

--@ Whether somebody gets no vehicle or can not trade because of what they owe
---@param act string "garage" or "shops"
---@param name string|nil the id of the shop
---@return boolean blocked, integer|nil owed nil while nobody knows yet, integer|nil days
function Days.blocks(player, act, name)
    local rule, debtor = features[act], Debtors.of(player.source)
    if not rule or act == "shops" and #rule.only > 0 and not has(rule.only, name) then
        return false
    end
    if rule.duty and player.duty and player.job and book.agency(player.job) then
        return false
    end
    if not debtor then
        return not Debtors.known(player.source)
    end
    local owed = Split.total(Debtors.overdue(debtor))
    if not Penalty.on(rule, debtor.days, owed) then
        return false
    end
    return true, owed, debtor.days
end

return Days
