GangWishes = { of = {} }

--@ What members ask for when they change a field: what it costs, when the next change can come, and what waits for the council.
--@ of is { [gang id] = { [field] = { changed, wanted, asked, by, name, price, from } } }

local Wishes, Fields = GangWishes, GangFields
local State, Sign = GangState, GangSign
--@ When a bank that could not say whether the money left is asked again, in seconds
local LATER <const> = { 10, 30, 60, 300, 900 }
--@ The bank knows a reference for 30 days. After that the same payment would be taken a second time
local OLD <const> = 20 * 86400
local ACCOUNTS <const> = Fields.ACCOUNTS
local HOUR_MS <const> = 3600000
--@ Changes that were not paid and are still in the database: { [gang id] = { ref, columns, fields } }
local undo = {}
--@ Own money of somebody who left before it could be given back: { [identifier] = { [account] = price } }
local owed = {}

local seed = { os.time(), os.clock(), GetGameTimer(), tostring({}), tostring(print) }
for i = 1, 4 do
    seed[#seed + 1] = math.random(0)
end
local make = Sign.maker(table.concat(seed, ":"))

--@ Counts what a character did within the last hour
---@return fun(identifier: string, more: boolean|nil): integer count more adds one
function Wishes.hour()
    local recent = {}
    return function(identifier, more)
        local list, from = recent[identifier] or {}, GetGameTimer() - HOUR_MS
        while list[1] and list[1] <= from do
            table.remove(list, 1)
        end
        if more then
            list[#list + 1] = GetGameTimer()
        end
        recent[identifier] = #list > 0 and list or nil
        return #list
    end
end

--@ How often somebody asked the council
Wishes.lately = Wishes.hour()

local function entryOf(gang, field)
    return (Wishes.of[gang.id] or {})[field] or {}
end

---@return integer|nil till When members can change this field again
function Wishes.till(gang, field)
    local rule = State.fields(gang)[field]
    return rule.days and Fields.waits(entryOf(gang, field).changed, rule.days, os.time()) or nil
end

---@return table<string, integer>|nil tills { [field] = till }
function Wishes.tills(gang)
    local out
    for _, field in ipairs(Fields.LIST) do
        local till = (field ~= "logo" or State.on("logo", gang)) and Wishes.till(gang, field)
        if till then
            out = out or {}
            out[field] = till
        end
    end
    return out
end

---@return table|nil entry What waits for the council. Not what the gang has already
function Wishes.asked(gang, field)
    local entry = entryOf(gang, field)
    if entry.wanted and entry.wanted ~= gang[field] and State.fields(gang)[field].ask and (field ~= "logo" or State.on("logo", gang)) then
        return entry
    end
end

---@return string|nil value
function Wishes.wanted(gang, field)
    return (Wishes.asked(gang, field) or {}).wanted
end

--@ Whether a file waits for the council somewhere, also with a switch that is off for now
function Wishes.holds(logo)
    for _, fields in pairs(Wishes.of) do
        if fields.logo and fields.logo.wanted == logo then
            return true
        end
    end
    return false
end

--@ Whoever pays with their own money has to be here with the same character
local function there(payer)
    local person = payer.source and State.person(payer.source)
    return person and person.identifier == payer.identifier
end

---@param bill table|nil From GangFields.bill
---@param payer table { source, identifier }
---@return string|nil why It can not be paid
function Wishes.short(gang, bill, payer)
    for _, account in ipairs(bill and ACCOUNTS or {}) do
        local price = bill[account]
        if price and account == "gang" then
            local balance = Config.BankBalance(gang.id)
            if not balance or balance < price then
                return not balance and "no_bank" or "no_money_gang"
            end
        elseif price and not there(payer) then
            return "field_payer"
        elseif price and Config.FrameworkMoney(payer.source, account) < price then
            return "no_money"
        end
    end
end

--@ What the account of the gang shows for it
---@param fields string "name,logo"
local function note(fields)
    if fields == "logo" and Config.Locale.logo_note then
        return Config.Locale.logo_note
    end
    --@ A locale from before 1.9.0 has no field_note
    return (Config.Locale.field_note or "%s"):format((fields:gsub("(%a+)(,?)", function(field, more)
        return (Config.Locale["field_" .. field] or field) .. (more ~= "" and ", " or "")
    end)))
end

---@param due table { ref, gang, amount, fields, at }
local function take(due)
    return Config.BankTake(due.gang, due.amount, note(due.fields), due.ref)
end

local function settled(due)
    local ok, err = pcall(Config.DatabaseDropDue, due.ref)
    if not ok then
        Console.error("fields", "the payment %s is over and could not be written down as such: %s", due.ref, tostring(err))
    end
end

--@ The gang has what it wanted and pays as soon as the bank answers. The same reference never takes twice
---@param due table { ref, gang, amount, fields, at }
local function later(due)
    CreateThread(function()
        for _, seconds in ipairs(LATER) do
            Wait(seconds * 1000)
            local ok, paid, why = pcall(take, due)
            if not ok then
                Console.error("fields", "the payment %s failed: %s", due.ref, tostring(paid))
            elseif paid and why ~= "later" then
                return settled(due)
            elseif why == "no_money" then
                settled(due)
                return Console.warning("fields", "the gang %d has its change and not the %d it costs (%s)", due.gang, due.amount, due.ref)
            end
        end
        Console.warning("fields", "the gang %d has its change and did not pay %d for it, the bank gave no answer. It is asked again after the next start (%s)", due.gang, due.amount, due.ref)
    end)
end

--@ Takes everything or nothing
---@return boolean paid, string|nil why "later" with true when the bank gave no answer yet
local function pay(bill, payer, due)
    local taken = {}
    local function back(why)
        for account, price in pairs(taken) do
            if there(payer) then
                Config.FrameworkRefund(payer.source, account, price, "gang not changed")
            else
                local mine = owed[payer.identifier] or {}
                owed[payer.identifier] = mine
                mine[account] = (mine[account] or 0) + price
                Console.warning("fields", "%s left before %d %s could be given back and gets it when they are here again, unless the server restarts first", payer.identifier, price, account)
            end
        end
        return false, why
    end
    for _, account in ipairs(ACCOUNTS) do
        local price = bill[account]
        if price and account ~= "gang" then
            if not there(payer) then
                return back("field_payer")
            elseif not Config.FrameworkPay(payer.source, account, price, "gang changed") then
                return back("no_money")
            end
            taken[account] = price
        end
    end
    if not due then
        return true
    end
    local ok, paid, why = pcall(take, due)
    if ok and paid then
        return true, why == "later" and why or nil
    elseif not ok then
        Console.error("fields", "the change of the gang %d could not be paid: %s", due.gang, tostring(paid))
        why = "failed"
    end
    return back(why == "no_money" and "no_money_gang" or why)
end

--@ What somebody did not get back because they left in between
---@param person table { source, identifier }
function Wishes.arrive(person)
    local mine = owed[person.identifier]
    owed[person.identifier] = nil
    for account, price in pairs(mine or {}) do
        Config.FrameworkRefund(person.source, account, price, "gang not changed")
    end
end

--@ Puts the database back to what the gang has, and drops the payment that did not happen
---@return boolean done
local function takeBack(gang)
    local left = undo[gang.id]
    if not left then
        return true
    end
    local back, before = {}, {}
    for i, column in ipairs(left.columns) do
        back[i] = { column, gang[column] }
    end
    for _, field in ipairs(left.fields) do
        before[field] = entryOf(gang, field)
    end
    local ok, done = pcall(Config.DatabaseSetFields, gang.id, back, before, nil, left.ref)
    if ok and done then
        undo[gang.id] = nil
        return true
    end
    return false
end

--@ While it is not taken back, a restart would take the money for it
local function takeBackLater(gang)
    local left = undo[gang.id]
    Console.error("fields", "the change of %s was not paid and could not be taken back in the database. It is tried again, until then the gang can not be changed", gang.name)
    CreateThread(function()
        for _, seconds in ipairs(LATER) do
            Wait(seconds * 1000)
            if undo[gang.id] ~= left or State.inTurn(takeBack, gang) then
                return
            end
        end
        Console.error("fields", "the change of %s is still in the database. It is tried again with its next change, after a restart the gang has it and pays for it", gang.name)
    end)
end

--@ Saved first and paid after it, so nobody pays for what could not be saved. The payment is written down with the change: when the
--@ server stops in between, it is taken after the next start. Not paid means it is all as before
---@param save table[] { column, value }
---@param states table<string, table>|nil { [field] = entry }
---@param bill table|nil From GangFields.bill, nil when nobody has to pay
---@param payer table|nil { source, identifier }
---@return boolean|nil done, string|nil why
function Wishes.store(gang, save, states, bill, payer)
    if not takeBack(gang) then
        return nil, "failed"
    end
    states = states or {}
    local due = bill and bill.gang and {
        ref = ("fields:%d:%s"):format(gang.id, Sign.short(make(GetGameTimer() .. ":" .. math.random(0)))), gang = gang.id, amount = bill.gang, fields = bill.fields, at = os.time(),
    } or nil
    local done
    if due or next(states) then
        done = Config.DatabaseSetFields(gang.id, save, states, due)
    else
        done = Config.DatabaseSetGang(gang.id, save)
    end
    if not done then
        return nil, "failed"
    end
    if bill then
        local ok, why = pay(bill, payer, due)
        if not ok then
            local left = { ref = due and due.ref, columns = {}, fields = {} }
            for i, entry in ipairs(save) do
                left.columns[i] = entry[1]
            end
            for field in pairs(states) do
                left.fields[#left.fields + 1] = field
            end
            undo[gang.id] = left
            if not takeBack(gang) then
                takeBackLater(gang)
            end
            return nil, why or "failed"
        elseif why == "later" then
            later(due)
        elseif due then
            settled(due)
        end
    end
    if next(states) then
        local all = Wishes.of[gang.id] or {}
        Wishes.of[gang.id] = all
        for field, entry in pairs(states) do
            all[field] = entry
        end
    end
    return true
end

--@ A logo a gang was founded with counts as its first one. The rest is chosen anew with the next change
function Wishes.founded(gang)
    if gang.logo and State.fields(gang).logo.days then
        local ok, done = pcall(Wishes.store, gang, {}, { logo = { changed = os.time() } })
        if not ok or not done then
            Console.error("fields", "when %s got its logo could not be saved: %s", gang.name, tostring(done))
        end
    end
end

--@ How the entry of a field looks after members or the council changed it. nil when there is nothing to write down
---@param mine boolean Whether a member did it, only then the days count from now
---@param value any What the gang has now
function Wishes.after(gang, field, mine, value)
    local entry = entryOf(gang, field)
    if mine and (State.fields(gang)[field].days or next(entry)) then
        return { changed = os.time() }
    --@ What it has now does not wait any more, nor what it had and lost
    elseif not mine and entry.wanted and (entry.wanted == value or entry.wanted == gang[field]) then
        return { changed = entry.changed }
    end
end

--@ Puts a value before the council, in the place of the one that waited. The price is the one of now, also when the rules change
function Wishes.ask(gang, field, value, actor)
    local rule = State.fields(gang)[field]
    return { changed = entryOf(gang, field).changed, wanted = value, asked = os.time(), by = actor.identifier, name = actor.name, price = rule.price or 0, from = rule.from }
end

--@ What a yes to it costs. One from before 1.9.0 does not know its price
---@param entry table From Wishes.asked
---@return table|nil bill
function Wishes.bill(gang, field, entry)
    local rule = State.fields(gang)[field]
    if entry.price then
        rule = { price = entry.price > 0 and entry.price or nil, from = entry.from }
    end
    return Fields.bill({ [field] = rule }, { [field] = true })
end

--@ Nothing waits any more
function Wishes.none(gang, field)
    return { changed = entryOf(gang, field).changed }
end

function Wishes.load()
    --@ A config.database.lua from before works on as long as no field needs more
    if not State.kinds.rules and not Config.DatabaseLoadFields then
        return
    end
    for _, row in ipairs(Config.DatabaseLoadFields()) do
        Wishes.of[row.gang] = Wishes.of[row.gang] or {}
        Wishes.of[row.gang][row.field] = { changed = row.changed, wanted = row.wanted, asked = row.asked, by = row.asked_by, name = row.asked_name, price = row.price, from = row.pay_from }
    end
    for _, due in ipairs(Config.DatabaseLoadDues()) do
        if due.at + OLD < os.time() then
            Console.warning("fields", "the gang %d never paid %d for a change, it is too late to ask the bank (%s)", due.gang, due.amount, due.ref)
            settled(due)
        else
            later(due)
        end
    end
end

--@ The gang is gone for good
function Wishes.drop(gangId)
    Wishes.of[gangId], undo[gangId] = nil, nil
end

return Wishes
