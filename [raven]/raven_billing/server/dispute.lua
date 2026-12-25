BillCourt = {}

--@ A player says that a bill is wrong, and somebody else than the writer decides. The rules are in shared/domain/dispute.lua

local Court, Debtors, Cancel, Bill, Dispute, Issue, People = BillCourt, BillDebtors, BillCancel, BillBill, BillDispute, BillIssue, BillPeople

local book <const> = Debtors.book
local rules <const> = book.features.dispute
local TEXT_MOST <const> = math.max(20, math.min(250, math.tointeger(Config.DisputeMost) or 200))
local AMOUNT_MOST <const> = math.tointeger(Config.AmountMost) or 100000000
local EVERY <const> = 600
local AT_ONCE <const> = 50

--@ Set by server/office.lua: the list of an agency changed
Court.changed = nil

local function changed(agency)
    if Court.changed and agency ~= "" then
        Court.changed(agency)
    end
end

--@ Everybody who can decide as staff and is here
---@param ids integer[] of bills
local function tellStaff(key, ids)
    local command = type(Config.Admin) == "table" and Config.Admin.judge
    if type(command) ~= "string" or command == "" or #ids == 0 then
        return
    end
    for _, playerId in ipairs(GetPlayers()) do
        if IsPlayerAceAllowed(playerId, "command." .. command) then
            for _, id in ipairs(ids) do
                Config.FrameworkNotify(tonumber(playerId), key, "info", id)
            end
        end
    end
end

--@ Whoever of the agency can decide about the bill and is on duty
local function tellAgency(agency, bill)
    for _, playerId in ipairs(Config.FrameworkAtJob(agency.name)) do
        local player = Config.FrameworkPlayer(playerId)
        local debtor = Debtors.of(playerId)
        if player and player.duty and Issue.reaches(agency.judge, player.grade) and not (debtor and debtor.person.uid == bill.uid) then
            Config.FrameworkNotify(playerId, "dispute_new", "info", bill.id)
        end
    end
end

--@ What is known in memory about the dispute of a bill
local function remember(bill, fight, verdict)
    local debtor = Debtors.ofPerson(bill.uid)
    local known = debtor and debtor.bills[bill.id]
    if known then
        known.fight, known.verdict = fight, verdict
        if Debtors.show then
            Debtors.show(debtor.playerId)
        end
    end
end

---@param person table who has to pay the bill
---@param playerId integer|nil
---@return boolean ok, string|nil why, any extra, boolean|nil odd
function Court.open(person, playerId, id, text)
    if not rules then
        return false, "refused"
    end
    text = Bill.text(text, TEXT_MOST)
    if not text then
        return false, "dispute_text"
    end
    return People.alone(person.uid, function()
        local bill = Config.DatabaseBill(id)
        if not bill or bill.uid ~= person.uid then
            return false, "bill_gone", nil, bill ~= nil
        end
        if not Dispute.left(bill, os.time(), rules) then
            return false, "dispute_gone"
        end
        local shown = Debtors.shown(bill, person)
        local ok, why = RavenHooks.allow("WillDispute", playerId, shown, text)
        if not ok then
            return false, why or "refused"
        end
        local agency = book.agency(bill.agency)
        local passed = not agency or agency.judge == false
        local asked, done = pcall(Config.DatabaseDispute, id, text, passed, os.time())
        if not asked then
            Debtors.unclear(person)
            return false, "database"
        elseif not done then
            return false, "dispute_gone"
        end
        remember(bill, Dispute.OPEN, nil)
        shown.dispute = Dispute.STATES[Dispute.OPEN]
        TriggerEvent("raven_billing:disputed", shown, text)
        RavenHooks.run("Disputed", shown, text)
        Config.FrameworkLog("Bill disputed", ("%s, %s"):format(person.name, person.identifier), playerId, {
            { name = "Bill", value = tostring(id) },
            { name = "Amount", value = Config.Currency .. bill.amount },
            { name = "Text", value = text },
        }, { bill = id, agency = bill.agency, amount = bill.amount, player = person.identifier })
        if passed then
            tellStaff("dispute_new", { id })
        else
            tellAgency(agency, bill)
        end
        changed(bill.agency)
        return true
    end)
end

--@ Everybody hears what was decided
---@param bill table as it is now
local function decided(bill, person, verdict, amount, text, back, judge)
    local shown = Debtors.shown(bill, person)
    TriggerEvent("raven_billing:judged", shown, verdict, text, back)
    RavenHooks.run("Judged", shown, verdict, text, back)
    Config.FrameworkLog("Dispute decided", judge.name or "a script", judge.playerId, {
        { name = "Bill", value = tostring(bill.id) },
        { name = "Player", value = ("%s, %s"):format(person.name, person.identifier) },
        { name = "Decision", value = verdict == "lower" and ("%s %s%d"):format(verdict, Config.Currency, amount) or verdict },
        { name = "Back to the player", value = Config.Currency .. back },
        { name = "Answer", value = text ~= "" and text or "-" },
    }, { bill = bill.id, agency = bill.agency, refund = back, player = person.identifier })
    local player = verdict ~= "cancel" and Config.FrameworkPlayerOf(person.identifier)
    if player and verdict == "keep" then
        Config.FrameworkNotify(player.source, "dispute_kept", "info", bill.id)
    elseif player then
        Config.FrameworkNotify(player.source, "dispute_lowered", "success", bill.id, amount)
    end
    changed(bill.agency)
end

local function decide(id, verdict, amount, text, judge)
    local dispute = Config.DatabaseDisputeOf(id)
    local bill = dispute and Config.DatabaseBill(id)
    local person = bill and People.of(bill.uid)
    if not person or dispute.state ~= Dispute.OPEN then
        return false, "dispute_over"
    end
    local agency = book.agency(bill.agency)
    local why = Dispute.unknown(judge) or Dispute.barred({ uid = bill.uid, issuer = bill.issuer, agency = bill.agency, passed = dispute.passed, parts = Config.DatabaseParts(id) },
        { uid = judge.person and judge.person.uid, agency = judge.agency, grade = judge.grade, staff = judge.staff }, agency and agency.judge or false)
    if why then
        return false, why
    end
    local ok, answer = RavenHooks.allow("WillJudge", judge.playerId, Debtors.shown(bill, person), verdict, amount)
    if not ok then
        return false, answer or "refused"
    end
    answer = 0
    if verdict == "keep" then
        ok, answer = People.alone(bill.uid, function()
            local now = Config.DatabaseBill(id)
            if now and now.state == Bill.TURNING then
                return false, "cancel_waits"
            end
            local kept = Config.DatabaseKeep(id, judge.person and judge.person.uid or 0, text, os.time())
            return kept, kept and 0 or "dispute_over"
        end)
        if ok then
            remember(bill, Dispute.KEPT, text)
        end
    elseif verdict == "cancel" then
        ok, answer = Cancel.run(id, text, judge)
    else
        local now
        ok, answer, now = Cancel.lower(id, amount, text, judge)
        if ok then
            bill = now
            remember(bill, Dispute.LOWERED, text)
        end
    end
    if not ok then
        --@ The money of the agency is on its way, nobody can decide a second time
        if answer == "cancel_waits" then
            changed(bill.agency)
        end
        return false, answer
    end
    if verdict == "cancel" then
        bill.state = Bill.CANCELLED
    end
    bill.fight = verdict == "keep" and Dispute.KEPT or verdict == "cancel" and Dispute.CANCELLED or Dispute.LOWERED
    decided(bill, person, verdict, amount, text, answer, judge)
    return true, answer
end

--@ The bank answered late, so the decision is only known now
Cancel.judged = function(before, bill, person, back, judge)
    if bill then
        decided(bill, person, before.turn > 0 and "lower" or "cancel", before.turn, before.why, back, judge or {})
    else
        changed(before.agency)
    end
end

---@param verdict string "keep", "lower" or "cancel"
---@param amount integer|nil what the bill costs from now on, only for "lower"
---@param judge table { playerId, person, name, agency, grade, staff }
---@return boolean ok, integer|string what goes back to the player, or why
function Court.judge(id, verdict, amount, text, judge)
    if verdict == "lower" then
        amount = Bill.amount(amount, AMOUNT_MOST)
        if not amount then
            return false, "judge_amount"
        end
    elseif verdict ~= "keep" and verdict ~= "cancel" then
        return false, "refused"
    else
        amount = nil
    end
    text = Bill.text(text, TEXT_MOST) or ""
    judge.fair = true
    return People.locks.run({ "judge:" .. id }, decide, id, verdict, amount, text, judge)
end

--@ What nobody of the agency decided in time goes to staff. Without the feature that is everything that is left
---@return integer
function Court.pass()
    local ids = Config.DatabasePassed(os.time() - (rules and rules.staff * 3600 or 0), AT_ONCE)
    tellStaff("dispute_staff", ids)
    return #ids
end

function Court.start()
    CreateThread(function()
        while true do
            local ok, answer = pcall(Court.pass)
            if not ok then
                Console.error("disputes", "nobody could be told about old disputes: %s", tostring(answer))
            end
            if not ok or answer < AT_ONCE then
                Wait(EVERY * 1000)
            else
                Wait(1000)
            end
        end
    end)
end

return Court
