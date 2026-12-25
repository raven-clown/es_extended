BillRemote = {}

--@ The bills without a window of ours: what another script asks for a player. The exports trust the script, request only does what the
--@ channel in config.channels.lua may do, for the player it names

local Remote, Debtors, Collect, Court, Write, People, Bill, Split = BillRemote, BillDebtors, BillCollect, BillCourt, BillWrite, BillPeople, BillBill, BillSplit

local features <const> = Debtors.book.features
local ROWS_MOST <const>, REF_MOST <const>, ID_MOST <const> = 200, 80, 4294967295
local AMOUNT_MOST <const> = math.tointeger(Config.AmountMost) or 100000000

local channels <const> = BillChannels.read(Config.Channels, features, function(what, text)
    Console.warning("config", "%s %s", what, text)
end)

--@ run gets the name of the resource that called first, it is only known until something waits.
--@ An error in here never reaches the script that called, it gets false and "database"
function Remote.export(name, run)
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

---@param player integer|string A player id or an identifier
function Remote.playerOf(player)
    if type(player) == "number" then
        return Config.FrameworkPlayer(player)
    end
    return type(player) == "string" and player ~= "" and Config.FrameworkPlayerOf(player) or nil
end

--@ The number of a bill, nil when it can not be one
function Remote.idOf(value)
    return RavenThings.whole(value, 1, ID_MOST)
end

--@ Like the export pay
---@param caller string the resource that asks, a reference only counts for itself
---@param bill integer|nil nil pays all of them
---@param others boolean|nil the bill may belong to somebody else
---@return boolean ok, integer|string paid
function Remote.pay(caller, player, bill, amount, from, ref, others)
    local found = Remote.playerOf(player)
    if not found then
        return false, "offline"
    end
    if amount ~= nil then
        amount = Bill.amount(amount, AMOUNT_MOST)
        if not amount then
            return false, "bad_amount"
        end
    end
    if ref ~= nil then
        ref = tostring(ref)
        if ref == "" or #ref > REF_MOST then
            return false, "ref_used"
        end
        --@ Never cut, two of them could be the same then
        ref = ("%s:%s"):format(caller, ref)
        if #ref > 128 then
            return false, "ref_used"
        end
    end
    local id = bill ~= nil and (Remote.idOf(bill) or 0) or nil
    from = from == "money" and 1 or from == "bank" and 2 or from
    if others and id then
        return Collect.payFor(found.source, id, amount, from, ref)
    end
    return Collect.pay(found.source, id, amount, from, ref)
end

--@ Like the export plan
function Remote.plan(player, bill, count, from)
    local found = Remote.playerOf(player)
    if not found then
        return false, "offline"
    end
    from = from == "money" and 1 or from == "bank" and 2 or from
    return Collect.plan(found.source, bill ~= nil and (Remote.idOf(bill) or 0) or nil, count, from)
end

--@ Like the export dispute
function Remote.dispute(player, bill, text)
    local id, found = Remote.idOf(bill), Remote.playerOf(player)
    if not id or not found then
        return false, id and "offline" or "bill_gone"
    end
    local ok, why = Court.open(People.here(found), found.source, id, text)
    return ok, why
end

--@ Like the export accept
function Remote.answer(player, bill, accepted)
    local id, found = Remote.idOf(bill), Remote.playerOf(player)
    if not id or not found or not Debtors.known(found.source) then
        return false, "bill_gone"
    end
    return Write.accept(found.source, id, accepted ~= false)
end

--@ Like the export getBills
---@param identifier string
---@param filter table { state = "open" or "closed", count, before }
function Remote.bills(identifier, filter)
    local out = {}
    if filter.state ~= "closed" then
        local found = Config.FrameworkPlayerOf(identifier)
        local known = found and Debtors.known(found.source)
        local debtor, list = known and Debtors.of(found.source), {}
        if known then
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
        for _, bill in ipairs(person and Config.DatabaseHistory(person.uid, RavenThings.whole(filter.before, 0, ID_MOST) or 0, most) or {}) do
            out[#out + 1] = Debtors.shown(bill, { identifier = identifier })
        end
    end
    return out
end

--@ Like the export getInfo, cut down to what a channel may do
---@param name string|nil a channel
---@return table|false
function Remote.info(name)
    local rules = name ~= nil and channels[name] or nil
    if name ~= nil and not rules then
        return false
    end
    local pay, dispute, plan = features.pay, features.dispute, features.plan
    if rules then
        pay, dispute, plan = rules.pay, rules.dispute and dispute, rules.plan and plan
    end
    local out = {
        dispute = dispute and { hours = dispute.hours, letters = Config.DisputeMost } or false,
        plan = plan and { least = plan.least, most = plan.most, hours = plan.hours } or false,
        currency = Config.Currency, history = features.history ~= false, others = pay and pay.others == true or false,
        pay = pay and { part = pay.part == true, all = pay.all == true, choose = pay.choose == true } or false,
    }
    if rules then
        out.bills, out.history, out.sources, out.answer = rules.bills, rules.history, rules.sources, rules.answer
    end
    return out
end

--@ What a channel can ask for: does(caller, player, rules, data)

local does = {}

function does.info(_, _, _, _, name)
    return true, Remote.info(name)
end

--@ data = { state = "open" or "closed", count = 20, before = number of the last bill there is already }
function does.bills(_, player, rules, data)
    local state = data.state == "closed" and "closed" or data.state == nil and rules.history and "all" or "open"
    if state == "closed" and not rules.history or state ~= "closed" and not rules.bills then
        return false, "not_here"
    end
    return true, Remote.bills(player.identifier, { state = state, count = data.count, before = data.before })
end

function does.sources(_, player, rules)
    if not rules.sources then
        return false, "not_here"
    end
    return true, Collect.sources(player.source)
end

--@ data = { bill = nil for all of them, amount = nil for what is left, from, ref }
function does.pay(caller, player, rules, data)
    local pay = rules.pay
    if not pay then
        return false, "not_here"
    end
    if data.bill == nil and not pay.all or data.from ~= nil and not pay.choose then
        return false, "refused"
    end
    if data.amount ~= nil and not pay.part then
        local debtor, id = Debtors.of(player.source), Remote.idOf(data.bill)
        local bill = debtor and id and debtor.bills[id] or id and Config.DatabaseBill(id)
        if not bill or (tonumber(data.amount) or 0) < Split.owed(bill) then
            return false, "refused"
        end
    end
    --@ The number comes from the phone of a player, so it only counts for them
    return Remote.pay(("%s:#%d"):format(caller, People.here(player).uid), player.source, data.bill, data.amount, data.from, data.ref, pay.others)
end

--@ data = { bill, count, from }
function does.plan(_, player, rules, data)
    if not rules.plan then
        return false, "not_here"
    elseif data.from ~= nil and not (rules.pay and rules.pay.choose) then
        return false, "refused"
    end
    return Remote.plan(player.source, data.bill, data.count, data.from)
end

--@ data = { bill, text }
function does.dispute(_, player, rules, data)
    if not rules.dispute then
        return false, "not_here"
    end
    return Remote.dispute(player.source, data.bill, data.text)
end

--@ data = { bill, accept = false declines it }
function does.answer(_, player, rules, data)
    if not rules.answer then
        return false, "not_here"
    end
    return Remote.answer(player.source, data.bill, data.accept)
end

---@param playerId integer who does it. Only a player who is here, and only their own bills
---@param name string a channel of config.channels.lua
---@param action string "info", "bills", "sources", "pay", "plan", "dispute" or "answer"
---@return boolean ok, any result or why, any extra
function Remote.request(caller, playerId, name, action, data)
    local rules, run = type(name) == "string" and channels[name], type(action) == "string" and does[action]
    if not rules or not run then
        return false, "not_here"
    end
    playerId = math.tointeger(tonumber(playerId))
    local player = playerId and Config.FrameworkPlayer(playerId)
    if not player then
        return false, "offline"
    end
    return run(caller, player, rules, type(data) == "table" and data or {}, name)
end

return Remote
