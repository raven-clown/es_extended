--@ For other scripts. player is a player id or an identifier, also of somebody who is not here. What changes something answers true and
--@ a number, or false and a key of config.locale.lua

local Remote, Debtors, Collect, Cancel, Court, Write, Desk, People, Wire = BillRemote, BillDebtors, BillCollect, BillCancel, BillCourt, BillWrite, BillDesk, BillPeople, BillWire

local open <const> = Remote.export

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

--@ What was paid goes back to whoever paid it
---@return boolean ok, integer|string refund
open("cancel", function(caller, bill, reason)
    local id = Remote.idOf(bill)
    if not id then
        return false, "bill_gone"
    end
    return Cancel.run(id, reason, { name = caller })
end)

--@ Another amount for a bill. Less also when it is paid already, more only while it is open
---@param amount integer
---@return boolean ok, integer|string what goes back to the player, or why
open("change", function(caller, bill, amount, reason)
    local id = Remote.idOf(bill)
    if not id then
        return false, "bill_gone"
    end
    amount = BillBill.amount(amount, math.tointeger(Config.AmountMost) or 100000000)
    if not amount then
        return false, "bad_amount"
    end
    return Cancel.price(id, amount, reason, { name = caller })
end)

--@ Nothing of what somebody owes has to be paid any more, what was paid stays paid. 100 bills at once at most
---@return boolean ok, integer|string how much that is, or why
open("clear", function(caller, player, reason)
    return BillAdmin.clear(identifierOf(player), reason, { name = caller })
end)

--@ People by a name, a player id, an identifier or the number of a bill
---@return table[] { { player = identifier, name, source = when they are here, count, owed, bill }, ... }
open("find", function(_, text)
    return BillAdmin.find(type(text) == "number" and tostring(text) or text)
end)

--@ The window of staff, only for whoever has the ace of its command
---@return boolean ok, string|nil why
open("openStaff", function(_, player)
    return BillAdmin.open(tonumber(player))
end)

---@param bill integer|nil nil pays all of them
---@param amount integer|nil nil pays what is left
---@param from string|nil "money", "bank" or the number of an account. nil takes the order of the config
---@param ref string|nil the same one again takes nothing and answers like the first time, for at least 30 days. After false and
---@   "pay_waits" or "database" ask again with the same one
---@return boolean ok, integer|string paid
open("pay", function(caller, player, bill, amount, from, ref)
    return Remote.pay(caller, player, bill, amount, from, ref)
end)

--@ A player who is here pays a bill of somebody else, who may be away. It goes back to who paid it when the bill is cancelled or costs less
---@param payer integer|string
---@param bill integer
---@return boolean ok, integer|string paid
open("payFor", function(caller, payer, bill, amount, from, ref)
    if bill == nil then
        return false, "bill_gone"
    end
    return Remote.pay(caller, payer, bill, amount, from, ref, true)
end)

--@ A player who is here says that a bill is wrong, once for each bill
---@param text string what is wrong with it
---@return boolean ok, string|nil why
open("dispute", function(_, player, bill, text)
    return Remote.dispute(player, bill, text)
end)

--@ Decides about a disputed bill, like staff does
---@param verdict string "keep", "lower" or "cancel"
---@param amount integer|nil what it costs from now on, for "lower"
---@return boolean ok, integer|string what goes back, or why
open("judge", function(caller, bill, verdict, amount, reason)
    local id = Remote.idOf(bill)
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
    return Remote.plan(player, bill, count, from)
end)

--@ The instalments of a player who is here
---@return table|nil { left, next = os.time() of the next one, amount, owed, bills = { number, ... } }
open("getPlan", function(_, player)
    local found = Remote.playerOf(player)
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
    return Remote.answer(player, bill, accepted)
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
    local identifier = identifierOf(player)
    return identifier and Remote.bills(identifier, type(filter) == "table" and filter or {}) or {}
end)

--@ One bill like in getBills, whoever it belongs to. Who may see it is up to the script that asks
---@return table|nil
open("getBill", function(_, bill)
    local id = Remote.idOf(bill)
    local row = id and Config.DatabaseBill(id)
    local person = row and Config.DatabasePersonOf(row.uid)
    local found = person and Config.FrameworkPlayerOf(person.identifier)
    local debtor = found and Debtors.known(found.source) and Debtors.of(found.source)
    --@ In memory the time that is left is the right one
    return row and Debtors.shown(debtor and debtor.bills[id] or row, person) or nil
end)

--@ Where a player can pay from: { { id = "money", "bank" or the number of an account, name, balance }, ... }. id is from in the export pay
open("getSources", function(_, player)
    local found = Remote.playerOf(player)
    return found and Collect.sources(found.source) or {}
end)

--@ What a window of another script should offer. The export pay itself does not look at the switches
---@param channel string|nil only what this channel of config.channels.lua may do, false when there is no such channel
---@return table|false { currency, history, others = whether payFor works, pay = false or { part, all, choose },
---  dispute = false or { hours, letters }, plan = false or { least, most, hours } }
exports("getInfo", function(channel)
    return Remote.info(channel)
end)

--@ The way in for a phone or anything else a player holds: only what the channel in config.channels.lua may do, and only for the bills of
--@ this player
---@param player integer the id of the player who asks for it
---@param channel string "phone"
---@param action string "info", "bills", "sources", "pay", "plan", "dispute" or "answer"
---@param data table|nil bills = { state, count, before }, pay = { bill, amount, from, ref }, plan = { bill, count, from },
---@   dispute = { bill, text }, answer = { bill, accept }
---@return boolean ok, any result or why
open("request", function(caller, player, channel, action, data)
    return Remote.request(caller, player, channel, action, data)
end)

--@ What the core asks before a player hands over or drops money, see hand in Features.guard and Config.FrameworkGuard
---@return boolean blocked, string|nil text
exports("keepsDebt", function(player, account, amount)
    if account ~= Debtors.book.names.money and account ~= Debtors.book.names.bank then
        return false
    end
    return Desk.blocks(tonumber(player), "hand", amount)
end)

--@ Whether a player who owes something may move money away: "vault", "trunk", "bank", "hand", or "savings" for money of a savings account that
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
