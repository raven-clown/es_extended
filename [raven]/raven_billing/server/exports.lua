--@ For other scripts. player is a player id or an identifier, also of somebody who is not here. What changes something answers true and
--@ a number, or false and a key of config.locale.lua

local Debtors, Collect, Cancel, Court, Write, Desk, People, Bill, Wire = BillDebtors, BillCollect, BillCancel, BillCourt, BillWrite, BillDesk, BillPeople, BillBill, BillWire

local ROWS_MOST <const> = 200
local AMOUNT_MOST <const> = math.tointeger(Config.AmountMost) or 100000000

--@ run gets the name of the resource that called first, it is only known until something waits
local function open(name, run)
    exports(name, function(...)
        local caller = GetInvokingResource() or GetCurrentResourceName()
        if not Debtors.ready() then
            return false, "not_ready"
        end
        local result = table.pack(pcall(run, caller, ...))
        if not result[1] then
            Console.error("exports", "%s for %s: %s", name, caller, tostring(result[2]))
            return false, "database"
        end
        return table.unpack(result, 2, result.n)
    end)
end

local function personOf(player)
    if type(player) == "number" then
        local found = Config.FrameworkPlayer(player)
        return found and People.here(found) or nil
    end
    return type(player) == "string" and player ~= "" and People.find(player) or nil
end

local function identifierOf(player)
    if type(player) == "number" then
        local found = Config.FrameworkPlayer(player)
        return found and found.identifier or nil
    end
    return type(player) == "string" and player ~= "" and player or nil
end

--@ data = { amount = 500, reason = "Rent", note, agency = "police" gets the money, minutes = 30 until it is taken by itself,
--@   accept = true lets the player refuse, kind = "script", ref = the same one again writes nothing and answers like the first time,
--@   reasons = { { code = "speeding", amount = 500 }, { label = "Broken window", amount = 200 } } instead of amount and reason }
---@return boolean ok, integer|string number of the bill
open("create", function(caller, target, data)
    if not Debtors.book.features.script then
        return false, "not_here"
    end
    local person = personOf(target)
    if not person then
        return false, "bad_player"
    end
    return Write.create(person, type(data) == "table" and data or {}, nil, caller)
end)

--@ What was paid goes back to the player
---@return boolean ok, integer|string refund
open("cancel", function(caller, bill, reason)
    local id = RavenThings.whole(bill, 1, 4294967295)
    if not id then
        return false, "bill_gone"
    end
    return Cancel.run(id, reason, { name = caller })
end)

---@param bill integer|nil nil pays all of them
---@param amount integer|nil nil pays what is left
---@param from string|nil "money", "bank" or the number of an account. nil takes the order of the config
---@return boolean ok, integer|string paid
open("pay", function(_, player, bill, amount, from)
    local found = type(player) == "number" and Config.FrameworkPlayer(player) or type(player) == "string" and Config.FrameworkPlayerOf(player)
    if not found then
        return false, "offline"
    end
    if amount ~= nil then
        amount = Bill.amount(amount, AMOUNT_MOST)
        if not amount then
            return false, "bad_amount"
        end
    end
    from = from == "money" and 1 or from == "bank" and 2 or from
    return Collect.pay(found.source, bill ~= nil and (RavenThings.whole(bill, 1, 4294967295) or 0) or nil, amount, from)
end)

--@ A player who is here says that a bill is wrong, once for each bill
---@param text string what is wrong with it
---@return boolean ok, string|nil why
open("dispute", function(_, player, bill, text)
    local id, person = RavenThings.whole(bill, 1, 4294967295), personOf(player)
    local found = person and Config.FrameworkPlayerOf(person.identifier)
    if not id or not found then
        return false, id and "offline" or "bill_gone"
    end
    local ok, why = Court.open(person, found.source, id, text)
    return ok, why
end)

--@ Decides about a disputed bill, like staff does
---@param verdict string "keep", "lower" or "cancel"
---@param amount integer|nil what it costs from now on, for "lower"
---@return boolean ok, integer|string what goes back to the player, or why
open("judge", function(caller, bill, verdict, amount, reason)
    local id = RavenThings.whole(bill, 1, 4294967295)
    if not id then
        return false, "bill_gone"
    end
    return Court.judge(id, verdict, amount, reason, { name = caller, staff = true })
end)

--@ Pays the first of several instalments
---@param bill integer|nil nil is everything the player owes
---@param count integer how many, the first one too
---@param from string|nil like in pay
---@return boolean ok, integer|string paid
open("plan", function(_, player, bill, count, from)
    local found = type(player) == "number" and Config.FrameworkPlayer(player) or type(player) == "string" and Config.FrameworkPlayerOf(player)
    if not found then
        return false, "offline"
    end
    from = from == "money" and 1 or from == "bank" and 2 or from
    return Collect.plan(found.source, bill ~= nil and (RavenThings.whole(bill, 1, 4294967295) or 0) or nil, count, from)
end)

--@ The instalments of a player who is here
---@return table|nil { left, next = os.time() of the next one, amount, owed, bills = { number, ... } }
open("getPlan", function(_, player)
    local identifier = identifierOf(player)
    local found = identifier and Config.FrameworkPlayerOf(identifier)
    local plan = found and Debtors.plan(Debtors.of(found.source))
    if not plan then
        return nil
    end
    local bills = {}
    for i, bill in ipairs(plan.bills) do
        bills[i] = bill.id
    end
    return { left = plan.left, next = plan.next, amount = plan.amount, owed = plan.owed, bills = bills }
end)

---@param accepted boolean|nil false declines it
open("accept", function(_, player, bill, accepted)
    local id = RavenThings.whole(bill, 1, 4294967295)
    if not id or not Debtors.known(tonumber(player)) then
        return false, "bill_gone"
    end
    return Write.accept(tonumber(player), id, accepted ~= false)
end)

--@ Everything that has to be paid. Invoices nobody accepted yet are not in it
---@return integer
open("getDebt", function(_, player)
    local identifier = identifierOf(player)
    local found = identifier and Config.FrameworkPlayerOf(identifier)
    if found and Debtors.known(found.source) then
        return Debtors.debt(Debtors.of(found.source))
    end
    return identifier and Config.DatabaseDebt(identifier) or 0
end)

--@ { { id, kind, agency, amount, paid, owed, state, player, issuer, reasons, note, created, closed, left }, ... }, the newest first
---@param filter table|nil { state = "open" or "closed", count = 20, before = number of the last bill you have }
open("getBills", function(_, player, filter)
    filter = type(filter) == "table" and filter or {}
    local identifier = identifierOf(player)
    local out = {}
    if not identifier then
        return out
    end
    if filter.state ~= "closed" then
        local found = Config.FrameworkPlayerOf(identifier)
        local debtor = found and Debtors.known(found.source) and Debtors.of(found.source)
        local list = {}
        if found and Debtors.known(found.source) then
            for _, bill in pairs(debtor and debtor.bills or {}) do
                list[#list + 1] = bill
            end
        else
            list = Config.DatabaseOpenBills({ identifier })
        end
        table.sort(list, function(a, b)
            return a.id > b.id
        end)
        for i, bill in ipairs(list) do
            out[i] = Debtors.shown(bill, { identifier = identifier })
        end
    end
    if filter.state ~= "open" then
        local person = Config.DatabasePerson(identifier)
        local most = RavenThings.whole(filter.count, 1, ROWS_MOST) or 20
        for _, bill in ipairs(person and Config.DatabaseHistory(person.uid, RavenThings.whole(filter.before, 0, 4294967295) or 0, most) or {}) do
            out[#out + 1] = Debtors.shown(bill, { identifier = identifier })
        end
    end
    return out
end)

--@ One bill like in getBills, whoever it belongs to. Who may see it is up to the script that asks
---@return table|nil
open("getBill", function(_, bill)
    local id = RavenThings.whole(bill, 1, 4294967295)
    local row = id and Config.DatabaseBill(id)
    local person = row and Config.DatabasePersonOf(row.uid)
    local found = person and Config.FrameworkPlayerOf(person.identifier)
    local debtor = found and Debtors.known(found.source) and Debtors.of(found.source)
    --@ In memory the time that is left is the right one
    return row and Debtors.shown(debtor and debtor.bills[id] or row, person) or nil
end)

--@ Where a player can pay from: { { id = "money", "bank" or the number of an account, name, balance }, ... }. id is from in the export pay
open("getSources", function(_, player)
    local found = type(player) == "number" and Config.FrameworkPlayer(player) or type(player) == "string" and Config.FrameworkPlayerOf(player)
    return found and Collect.sources(found.source) or {}
end)

--@ What a window of another script should offer. The export pay itself does not look at the switches
---@return table { currency, history, others, pay = false or { part, all, choose }, dispute = false or { hours, letters },
---  plan = false or { least, most, hours } }
exports("getInfo", function()
    local features = Debtors.book.features
    local pay, dispute, plan = features.pay, features.dispute, features.plan
    return {
        dispute = dispute and { hours = dispute.hours, letters = Config.DisputeMost } or false,
        plan = plan and { least = plan.least, most = plan.most, hours = plan.hours } or false,
        currency = Config.Currency, history = features.history ~= false, others = false,
        pay = pay and { part = pay.part == true, all = pay.all == true, choose = pay.choose == true } or false,
    }
end)

--@ Whether a player who owes something may move money away: "vault", "trunk", "bank", or "savings" for money of a savings account that
--@ goes to somebody else. Or whether they get no vehicle and can not trade after days without paying: "garage" or "shops". The second
--@ value is a text that says why not
---@param amount integer|string|nil the money, or the id of the shop
---@return boolean blocked, string|nil text
exports("isBlocked", function(player, act, amount)
    return Desk.blocks(tonumber(player), act, amount)
end)

--@ Opens a window from anywhere: "bills", "pad" or "office"
open("open", function(_, player, window)
    local index = Wire.WINDOWS[window or "bills"]
    return index ~= nil and Desk.open(tonumber(player), index)
end)
