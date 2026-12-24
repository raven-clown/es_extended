PhoneBills = {}

--@ Money in a chat: the number of an account, asking for money, splitting it in a group, and a slip for what was sent there.
--@ The bank moves the money, here is only who asked for how much and who still has to pay

local Bills, Chat, Money = PhoneBills, PhoneChat, PhoneMoney
local Chats, People, Outbox, Text, Bank = PhoneChats, PhonePeople, PhoneOutbox, PhoneText, PhoneBank
local C <const>, F <const> = Config.Bills, Config.Features
local WAITS <const>, PAID <const>, REFUSED <const> = 0, 1, 2
local AT_ONCE <const> = 40

local sent = PhoneQuota.new(C.hour, 3600000)
--@ Payments that have their slip in a chat already: { [uid:ref] = { at, message, body } }, true after a while. RUN keeps a request of before the last start from being the same payment
local slips, RUN <const> = {}, ("%x%x"):format(os.time(), math.random(0, 0xFFFF))

local SLIP_MS <const> = 3600000
--@ Payments the bank still works on: { [bill:uid] = { person, id } }
local moving = {}
--@ After these nobody knows whether the money left, or it may still leave
local OPEN <const> = { bank_database = true, bank_approval_asked = true }
--@ The bank keeps saying this to the same payment, so the next try is a new one
local OVER <const> = { bank_approval_refused = true, bank_approval_over = true, bank_target_gone = true }
--@ Said before the bank looked for the payment
local EARLY <const> = { bank_not_ready = true, bank_not_here = true }

local ASK = {}
Bills.ASK = ASK

--@ The database gives large numbers back with a fraction
local function int(value)
    return math.tointeger(tonumber(value))
end

local function read(ids)
    local out = {}
    local rows, people = Config.DatabaseBills(ids)
    for _, row in ipairs(rows) do
        out[int(row.id)] = { id = int(row.id), chat = int(row.chat), owner = int(row.owner), account = tostring(row.account), amount = int(row.amount), note = row.note, closed = int(row.closed) == 1, people = {}, tried = {} }
    end
    for _, p in ipairs(people) do
        local bill = out[int(p.bill)]
        if bill then
            bill.people[int(p.uid)] = int(p.state)
            bill.tried[int(p.uid)] = { from = p.account and tostring(p.account) or nil, times = int(p.tries) or 0 }
        end
    end
    return out
end

--@ The bill, when the player is in its chat
local function find(person, id)
    local bill = Chat.isId(id) and read({ id })[id]
    if bill and Chats.enter(person, bill.chat) then
        return bill
    end
end

local function show(bill)
    local people = {}
    for uid, state in pairs(bill.people) do
        people[#people + 1] = { uid, state }
    end
    table.sort(people, function(a, b)
        return a[1] < b[1]
    end)
    return { bill.id, bill.owner, bill.account, bill.amount, bill.note, bill.closed, people }
end

--@ Who came into the group later, or emptied the chat, sees no bill of before. Who asked or has to pay always does
local function visible(bill, uid, member)
    return bill.id > member.clear or bill.owner == uid or bill.people[uid] ~= nil
end

--@ uid and state of who answered, or 0 when it was closed
local function tell(bill, who, state)
    for uid, member in pairs(Chats.members(bill.chat)) do
        if visible(bill, uid, member) then
            Chats.push(uid, "bill", bill.id, who, state)
        end
    end
end

--@ A room the player can write in now, with the hook of messages
local function write(person, chat, kind, text)
    if Outbox.full() then
        return nil, "chat_full"
    end
    local room, why = Chats.shape(person, chat, true)
    if not room then
        return nil, why
    end
    if sent.full(person.uid, GetGameTimer()) then
        return nil, "bill_many"
    end
    local allowed, reason = RavenHooks.allow("WillSend", person.source, { chat = room.id, kind = kind, text = text, group = room.kind == Chat.GROUP })
    if not allowed then
        return nil, reason or "chat_bad"
    end
    if not room.members[person.uid] then
        return nil, "chat_gone"
    end
    return room
end

Bills.write = write

--@ One more in this hour
function Bills.count(person)
    sent.add(person.uid, GetGameTimer())
end

--@ The number of an own account as a card. Whose it is, everybody sees by who wrote it
function ASK.account(person, chat, number)
    local account, why = Bank.owned(person, number)
    if not account then
        return false, why
    end
    local body = tostring(account.number)
    local room, no = write(person, chat, Chat.ACCOUNT, body)
    if not room then
        return false, no
    end
    sent.add(person.uid, GetGameTimer())
    return { (Chats.post(room, person.uid, Chat.ACCOUNT, body)), body }
end

---@param amount integer What each of them pays
---@param uids integer[]|false Who pays, in a group
function ASK.make(person, chat, number, amount, note, uids)
    amount, note = Money.amount(amount), Text.clean(note or "", C.note)
    if not amount then
        return false, "bank_bad_amount"
    end
    if not note then
        return false, "failed"
    end
    local account, why = Bank.owned(person, number)
    if not account then
        return false, why
    end
    local room, no = write(person, chat, Chat.BILL, note)
    if not room then
        return false, no
    end
    local people, seen = {}, { [person.uid] = true }
    for uid in pairs(room.members) do
        local wanted = room.kind == Chat.PAIR
        for i = 1, type(uids) == "table" and Config.Messages.people or 0 do
            wanted = wanted or int(uids[i]) == uid
        end
        if wanted and not seen[uid] then
            seen[uid], people[#people + 1] = true, uid
        end
    end
    if #people == 0 then
        return false, "bill_nobody"
    end
    if not F.split and #people > 1 then
        return false, "failed"
    end
    sent.add(person.uid, GetGameTimer())
    local bill = { id = Outbox.id(GetGameTimer()), chat = room.id, owner = person.uid, account = tostring(account.number), amount = amount, note = note, people = people }
    if not Config.DatabaseSaveBill(bill) then
        return false, "failed"
    end
    local body = ("%d %d %d %s"):format(bill.id, amount, #people, note)
    return { (Chats.post(room, person.uid, Chat.BILL, body)), body }
end

--@ How far the bills on the screen are
function ASK.look(person, ids)
    local wanted = {}
    for i = 1, type(ids) == "table" and AT_ONCE or 0 do
        local id = int(ids[i])
        if Chat.isId(id) then
            wanted[#wanted + 1] = id
        end
    end
    local out = {}
    for _, bill in pairs(#wanted > 0 and read(wanted) or {}) do
        local _, me = Chats.enter(person, bill.chat)
        if me and visible(bill, person.uid, me) then
            out[#out + 1] = show(bill)
        end
    end
    return out
end

local function paid(bill, uid)
    Config.DatabaseBillState(bill.id, uid, PAID)
    tell(bill, uid, PAID)
end

local function refOf(id, times)
    return times == 0 and ("bill:%d"):format(id) or ("bill:%d:%d"):format(id, times)
end

--@ The bank knows the payment by the bill and the player, so a second try after a break costs nothing.
--@ A try nobody knows the end of is asked about with its own account first, whatever account was chosen now
function ASK.pay(person, id, from)
    local bill = find(person, id)
    local state = bill and bill.people[person.uid]
    if not state or bill.closed then
        return false, "bill_gone"
    end
    if state == PAID then
        return false, "bill_paid"
    end
    from = Money.account(from)
    if not from then
        return false, "bank_bad_number"
    end
    local uid, tried = person.uid, bill.tried[person.uid]
    while true do
        local account, again = tried.from or from, tried.from ~= nil
        if not again then
            Config.DatabaseBillFrom(id, uid, account, tried.times)
        end
        local value, why, extra = Bank.move(person, account, bill.account, bill.amount, bill.note, refOf(id, tried.times))
        if value then
            --@ Money the bank still works on is not there yet
            if value[2] then
                moving[("%d:%d"):format(id, uid)] = { person = person, id = id }
            else
                paid(bill, uid)
            end
            if account ~= from then
                return false, value[2] and "bank_busy" or "bill_paid"
            end
            return value
        end
        if OPEN[why] or again and EARLY[why] then
            return false, why, extra
        end
        tried = { times = tried.times + (OVER[why] and 1 or 0) }
        Config.DatabaseBillFrom(id, uid, nil, tried.times)
        if account == from then
            return false, why, extra
        end
    end
end

--@ How a payment went the bank was still working on. It has the reference, so asking moves nothing
local function settle(one)
    local uid = one.person.uid
    local bill = read({ one.id })[one.id]
    local tried = bill and bill.people[uid] == WAITS and bill.tried[uid]
    if not tried or not tried.from then
        return true
    end
    local value, why = Bank.move(one.person, tried.from, bill.account, bill.amount, bill.note, refOf(one.id, tried.times))
    if value and not value[2] then
        paid(bill, uid)
        return true
    elseif OVER[why] then
        Config.DatabaseBillFrom(one.id, uid, nil, tried.times + 1)
        return true
    end
    return false
end

function ASK.refuse(person, id)
    local bill = find(person, id)
    if not bill or bill.closed or bill.people[person.uid] ~= WAITS then
        return false, "bill_gone"
    end
    if bill.tried[person.uid].from then
        return false, "bill_moving"
    end
    Config.DatabaseBillState(id, person.uid, REFUSED)
    tell(bill, person.uid, REFUSED)
    return true
end

--@ Who asked does not want it any more. What was paid stays paid
function ASK.close(person, id)
    local bill = find(person, id)
    if not bill or bill.owner ~= person.uid then
        return false, "bill_gone"
    end
    if not bill.closed then
        Config.DatabaseCloseBill(id)
        tell(bill, 0, 0)
    end
    return true
end

--@ Money for somebody in the chat. The slip is written here, after the bank said yes, so nobody can make one up
function ASK.send(person, chat, uid, from, amount, note, ref)
    amount, note = Money.amount(amount), Text.clean(note or "", C.note)
    local room, why = write(person, chat, Chat.PAID, note or "")
    if not room then
        return false, why
    end
    local member = uid ~= person.uid and room.members[uid]
    if not member then
        return false, "chat_gone"
    end
    if not amount then
        return false, "bank_bad_amount"
    end
    if not note or not Money.isRef(ref) then
        return false, "failed"
    end
    local other = People.ofUid(uid)
    local identifier = other and other.identifier or Config.DatabaseWho(member.number)
    if not identifier then
        return false, "number_none"
    end
    local value, no, extra = Bank.move(person, from, { identifier = identifier }, amount, note, RUN .. ref)
    if not value then
        return false, no, extra
    end
    local body = ("%s %d %d %s"):format(value[1], uid, amount, note)
    local key = ("%d:%s"):format(person.uid, ref)
    if not value[2] and not slips[key] then
        slips[key] = { at = GetGameTimer(), body = body }
        sent.add(person.uid, GetGameTimer())
        slips[key].message = Chats.post(room, person.uid, Chat.PAID, body)
    end
    local slip = slips[key]
    if type(slip) == "table" then
        value[4], value[5] = slip.message, slip.body
    end
    return value
end

function Bills.tidy()
    sent.tidy(GetGameTimer())
    for key, one in pairs(slips) do
        --@ The bank still knows the payment, so that there was a slip is never forgotten
        if one ~= true and GetGameTimer() - one.at > SLIP_MS then
            slips[key] = true
        end
    end
    for key, one in pairs(moving) do
        if People.known(one.person.source) ~= one.person then
            moving[key] = nil
        elseif not one.asked and Config.BankReady() then
            --@ On its own, a bank that stops meanwhile never answers
            one.asked = true
            CreateThread(function()
                local ok, over = pcall(settle, one)
                one.asked = nil
                if ok and over and moving[key] == one then
                    moving[key] = nil
                end
            end)
        end
    end
end

--@ What config.features.lua turns off is a request nobody knows
if not F.shareAccount then
    ASK.account = nil
end
if not F.bills then
    ASK.make = nil
end
if not F.transfer then
    ASK.pay = nil
end
if not F.transfer or not F.chatMoney or not F.phoneNumber then
    ASK.send = nil
end

return Bills
