PhoneEnvelopes = {}

--@ Envelopes with money in a chat. The money waits at the bank and the message is only the number of the envelope.
--@ The bank does not know who is in a chat, so who may see and open one is decided here

local Envelopes, Chat, Money = PhoneEnvelopes, PhoneChat, PhoneMoney
local Chats, Text, Bank, Bills = PhoneChats, PhoneText, PhoneBank, PhoneBills
local E <const>, F <const> = Config.Envelopes, Config.Features
local AT_ONCE <const> = 20
local KNOWN_MOST <const> = 3000
--@ How long the message of an envelope is told again to a phone that did not hear of it
local POSTED_MS <const> = 3600000

--@ Messages with an envelope: { [message] = { chat, id } }. older are those before them
local known, older, count = {}, {}, 0
--@ Envelopes that have their message already: { [id] = { at, message } }, true after a while
local posted = {}

local DESIGNS <const> = {}
for _, name in ipairs(E.designs) do
    DESIGNS[name] = true
end

local ASK = {}
Envelopes.ASK = ASK

local function remember(message, chat, id)
    if count >= KNOWN_MOST then
        known, older, count = {}, known, 0
    end
    if not known[message] then
        count = count + 1
    end
    known[message] = { chat = chat, id = id }
    return known[message]
end

--@ The envelopes of these messages, as far as the player sees them
---@param messages integer[]
---@return table|nil found { [message] = id }
local function find(person, chat, messages)
    local room, me = Chats.enter(person, chat)
    if not room then
        return nil
    end
    local out, missing = {}, {}
    for _, message in ipairs(messages) do
        if message > me.clear then
            local one = known[message] or older[message]
            if not one then
                missing[#missing + 1] = message
            elseif one.chat == chat then
                out[message] = one.id
            end
        end
    end
    for _, row in ipairs(#missing > 0 and Config.DatabaseMessagesOf(chat, missing, me.clear) or {}) do
        local message, id = math.tointeger(tonumber(row.id)), row.kind == Chat.ENVELOPE and math.tointeger(tonumber(row.body))
        if message and id then
            out[message] = remember(message, chat, id).id
        end
    end
    return out
end

local function findOne(person, chat, message)
    return Chat.isId(message) and (find(person, chat, { message }) or {})[message] or nil
end

--@ How much is in one with parts of different size stays a secret until nobody can open it any more
local function show(message, e)
    local told = e.own or not e.random or e.state ~= "open" and e.state ~= "waiting"
    return { message, e.state, e.left, e.shares, told and e.amount or false, e.own == true, e.mine or false, e.till, e.wish or false, e.design or false, e.random == true }
end

---@return table[] cards { message, state, left, shares, amount, own, mine, till, wish, design, random }
function ASK.look(person, chat, messages)
    local wanted = {}
    for i = 1, type(messages) == "table" and AT_ONCE or 0 do
        local message = math.tointeger(tonumber(messages[i]))
        if Chat.isId(message) then
            wanted[#wanted + 1] = message
        end
    end
    local out = {}
    if #wanted == 0 then
        return out
    end
    if not Config.BankReady() then
        return false, "bank_not_ready"
    end
    for message, id in pairs(find(person, chat, wanted) or {}) do
        local e, why = Config.BankEnvelope(person.source, id)
        if e then
            out[#out + 1] = show(message, e)
        elseif why == "not_ready" or why == "database" then
            --@ Gone is what stays gone, this does not
            return false, Bank.reason(why)
        end
    end
    return out
end

--@ One with everybody who opened it
---@return table|false { card, people = { { name, amount, at, me, best }, ... } }
function ASK.one(person, chat, message)
    local id = findOne(person, chat, message)
    local e = id and Config.BankReady() and Config.BankEnvelope(person.source, id)
    if not e then
        return false, "bank_envelope_gone"
    end
    local people = {}
    for i, p in ipairs(e.people or {}) do
        people[i] = { p.person or false, p.amount or false, p.at or 0, p.me == true, p.best == true }
    end
    return { show(message, e), people }
end

---@return table|false value { amount, whether it was open already, card }
function ASK.open(person, chat, message)
    local id = findOne(person, chat, message)
    if not id then
        return false, "bank_envelope_gone"
    end
    if not Config.BankReady() then
        return false, "bank_not_ready"
    end
    local ok, amount, again = Config.BankOpen(person.source, id)
    if not ok then
        return false, Bank.reason(amount)
    end
    --@ It is theirs already, so what can not be read now is no reason to say no
    local fine, e = pcall(Config.BankEnvelope, person.source, id)
    e = fine and e or nil
    if e and not again then
        for uid, member in pairs(Chats.members(chat)) do
            if uid ~= person.uid and message > member.clear then
                Chats.push(uid, "envelope", chat, message, e.left, e.state)
            end
        end
    end
    return { amount, again == true, e and show(message, e) or false }
end

---@param shares integer How many people it is for, always one in a chat of two
---@param ref string The same one makes one envelope and one message, however often it comes
---@return table|false value { id, pending, fee, message, body }
function ASK.make(person, chat, from, amount, shares, random, wish, design, ref)
    from, amount, wish = Money.account(from), Money.amount(amount), Text.clean(wish or "", E.wish)
    if not from or not amount then
        return false, "bank_bad_amount"
    end
    if not wish or not Money.isRef(ref) then
        return false, "failed"
    end
    local room, why = Bills.write(person, chat, Chat.ENVELOPE, wish)
    if not room then
        return false, why
    end
    if not Config.BankReady() then
        return false, "bank_not_ready"
    end
    local pair = room.kind == Chat.PAIR
    local what = {
        shares = pair and 1 or math.type(shares) == "integer" and shares or 0, random = not pair and random == true, wish = wish ~= "" and wish or nil,
        design = DESIGNS[design] and design or E.designs[1], ref = ("%d:%s"):format(person.uid, ref),
    }
    local ok, id, extra, fee = Config.BankWrap(person.source, from, amount, what)
    if not ok and id == "database" then
        ok, id, extra, fee = Config.BankWrap(person.source, from, amount, what)
    end
    if not ok then
        return false, Bank.reason(id), extra
    end
    local value, body = { id, extra == true, fee or 0 }, tostring(id)
    if not posted[id] then
        posted[id] = { at = GetGameTimer() }
        Bills.count(person)
        posted[id].message = Chats.post(room, person.uid, Chat.ENVELOPE, body)
        remember(posted[id].message, room.id, id)
    end
    if posted[id] ~= true then
        value[4], value[5] = posted[id].message, body
    end
    return value
end

function Envelopes.tidy()
    local before = GetGameTimer() - POSTED_MS
    for id, one in pairs(posted) do
        --@ The bank still knows the envelope, so that it was sent is never forgotten
        if one ~= true and one.at < before then
            posted[id] = true
        end
    end
end

--@ What config.features.lua turns off is a request nobody knows
if not F.transfer then
    ASK.make = nil
end

return Envelopes
