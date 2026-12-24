PhoneBills = {}

--@ Money in a chat: the number of an account, asking for money, splitting it in a group, and a slip for what was sent there.
--@ The bank moves the money, here is only who asked for how much and who still has to pay

local Bills, Chat, Money = PhoneBills, PhoneChat, PhoneMoney
local Chats, People, Outbox, Text, Bank = PhoneChats, PhonePeople, PhoneOutbox, PhoneText, PhoneBank
local C <const>, F <const> = Config.Bills, Config.Features
local WAITS <const>, PAID <const>, REFUSED <const> = 0, 1, 2
local AT_ONCE <const> = 40

local sent = PhoneQuota.new(C.hour, 3600000)
--@ Payments that have their slip in a chat already. RUN keeps a request of before the last start from being the same payment
local slips, RUN <const> = {}, ("%x%x"):format(os.time(), math.random(0, 0xFFFF))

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
        out[int(row.id)] = { id = int(row.id), chat = int(row.chat), owner = int(row.owner), account = tostring(row.account), amount = int(row.amount), note = row.note, closed = int(row.closed) == 1, people = {} }
    end
    for _, p in ipairs(people) do
        local bill = out[int(p.bill)]
        if bill then
            bill.people[int(p.uid)] = int(p.state)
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

--@ The bank knows the payment by the bill and the player, so a second try after a break costs nothing
function ASK.pay(person, id, from)
    local bill = find(person, id)
    local state = bill and bill.people[person.uid]
    if not state or bill.closed then
        return false, "bill_gone"
    end
    if state == PAID then
        return false, "bill_paid"
    end
    local ref, other = ("bill:%d"):format(id), nil
    local value, why, extra = Bank.move(person, from, bill.account, bill.amount, bill.note, ref)
    if why == "bank_ref_used" then
        local no, more
        value, no, more = Bank.elsewhere(person, from, bill.account, bill.amount, bill.note, ref)
        why, extra = no or why, more
        other = value and (value[2] and "bank_busy" or "bill_paid")
    end
    if not value then
        return false, why, extra
    end
    --@ Money the bank still works on is not there yet. Pressed again later it is the same payment
    if not value[2] then
        Config.DatabaseBillState(id, person.uid, PAID)
        tell(bill, person.uid, PAID)
    end
    if other then
        return false, other
    end
    return value
end

function ASK.refuse(person, id)
    local bill = find(person, id)
    if not bill or bill.closed or bill.people[person.uid] ~= WAITS then
        return false, "bill_gone"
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
    if not value[2] and not slips[value[1]] then
        slips[value[1]] = true
        sent.add(person.uid, GetGameTimer())
        value[4] = Chats.post(room, person.uid, Chat.PAID, body)
        value[5] = body
    end
    return value
end

function Bills.tidy()
    sent.tidy(GetGameTimer())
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
