PhoneBank = {}

--@ The bank app. All money is moved by the bank, here is only what a player asks for and who a phone number belongs to

local Bank = PhoneBank
local People, Text, Number, Money, Use = PhonePeople, PhoneText, PhoneNumber, PhoneMoney, PhoneUse
local B <const>, F <const> = Config.Bank, Config.Features
local NOTE <const> = 200

local wrong = PhoneQuota.new(B.wrong.most, B.wrong.minutes * 60000)
--@ { [identifier] = person } who looked at their money, they get every change while the phone is in their hand
local looking = {}

local ASK = {}
Bank.ASK = ASK

--@ A reason of the bank as a key of config.locale.lua. A hook of the bank can answer with a text of its own
local function reason(why)
    if type(why) ~= "string" then
        return "failed"
    end
    local key = "bank_" .. why
    if type(Config.Locale[key]) == "string" then
        return key
    end
    return why:find("%s") and why or "bank_refused"
end
Bank.reason = reason

--@ Set by server/shops.lua: the account of a shop a player pinned, paying there, and that the bank does not know its account any more
function Bank.shop()
    return nil, "bank_refused"
end
function Bank.order()
    return false, "bank_refused"
end
function Bank.lost()
end

--@ Where the money goes: the number of an account, a phone number, the sign of a shop, or the shop of a player
---@return string|table|nil to, string|nil why, any extra
local function target(person, by, value, amount)
    if by == "shop" then
        return Bank.shop(person, value, amount)
    end
    if by == "account" then
        local number = Money.account(value)
        return number, not number and "bank_bad_number" or nil
    end
    if by == "sign" and F.signs and type(value) == "string" and #value <= 64 then
        return { sign = value }
    end
    local number = by == "phone" and F.phoneNumber and Number.clean(value)
    if not number then
        return nil, "bank_refused"
    end
    local now = GetGameTimer()
    if wrong.full(person.uid, now) then
        return nil, "bank_wrong_numbers", B.wrong.minutes
    end
    local other = People.ofNumber(number)
    local identifier = other and other.identifier or Config.DatabaseWho(number)
    if not identifier then
        wrong.add(person.uid, now)
        return nil, "number_none"
    end
    return { identifier = identifier }
end
Bank.target = target

--@ What waits for a second person, packed for the page
local function waiting(rows)
    local out = {}
    for i, r in ipairs(rows) do
        out[i] = {
            r.id, r.kind, tostring(r.number), r.amount, r.who or false, r.me == true, r.other and tostring(r.other) or false, r.people or false, r.person or false, r.every or false,
            r.note or false, r.till,
        }
    end
    return out
end

function ASK.look(person)
    if not Config.BankReady() then
        return false, "bank_not_ready"
    end
    local bank, why = Config.BankLook(person.source)
    if not bank then
        return false, reason(why)
    end
    looking[person.identifier] = person
    local accounts, recent = {}, {}
    for i, a in ipairs(bank.accounts) do
        accounts[i] = { tostring(a.number), a.name or false, a.label or false, a.color or false, a.balance or 0 }
    end
    local sends = F.transfer and bank.sends ~= false
    for i, r in ipairs(sends and F.recent and bank.recent or {}) do
        recent[i] = { tostring(r.number), r.person or false }
    end
    return { accounts = accounts, recent = recent, sign = bank.sign, format = bank.format, note = bank.note, phones = sends and F.phoneNumber, page = B.page, sends = sends,
        typed = bank.typed ~= false, signs = sends and F.signs and bank.signs == true, envelope = sends and F.envelopes and bank.envelope or false,
        schedule = sends and F.schedules and bank.schedule or false, approvals = F.approvals and bank.approvals and waiting(bank.approvals) or false }
end

function ASK.past(person, number, before)
    number = Money.account(number)
    if not number or before and math.type(before) ~= "integer" then
        return false, "failed"
    end
    local rows, why = Config.BankHistory(person.source, number, before or nil, B.page)
    if not rows then
        return false, reason(why)
    end
    local out = {}
    for i, r in ipairs(rows) do
        out[i] = { r.id, r.at, r.kind, r.amount, r.after or false, r.note or false, r.number and tostring(r.number) or false, r.person or false, r.fee or false, r.place or false }
    end
    return out
end

---@param by string "account", "phone", "sign" or "shop"
---@param amount integer|false What it would cost is only known with an amount
function ASK.who(person, from, by, value, amount)
    from = Money.account(from)
    if not from or amount and not Money.amount(amount) then
        return false, "bank_bad_amount"
    end
    local to, why, extra = target(person, by, value, amount)
    if not to then
        return false, why, extra
    end
    local who, no, more = Config.BankWho(person.source, from, to, amount or nil)
    if not who then
        if by == "shop" and no == "bad_number" then
            Bank.lost(value)
            return false, "shop_gone"
        end
        return false, reason(no), more
    end
    return { tostring(who.number), who.person or false, who.own == true, who.fee or 0 }
end

--@ An account of this player, whatever number a page sends
---@return table|nil account, string|nil whyOrFormat, table|nil bank
function Bank.owned(person, number)
    number = Money.account(number)
    if not number then
        return nil, "bank_bad_number"
    end
    if not Config.BankReady() then
        return nil, "bank_not_ready"
    end
    local bank, why = Config.BankLook(person.source)
    for _, account in ipairs(bank and bank.accounts or {}) do
        if tostring(account.number) == number then
            return account, bank.format, bank
        end
    end
    return nil, bank and "bank_not_yours" or reason(why)
end

--@ What every payment of the phone goes through
---@param to string|table
---@param ref string The same one counts once
---@return table|false value { id, pending, fee }, string|nil why, any extra
function Bank.move(person, from, to, amount, note, ref)
    from = Money.account(from)
    if not from or not amount then
        return false, "bank_bad_amount"
    end
    if not Config.BankReady() then
        return false, "bank_not_ready"
    end
    note, ref = note ~= "" and note or nil, ("%d:%s"):format(person.uid, ref)
    local ok, id, more, fee = Config.BankPay(person.source, from, to, amount, note, ref)
    if not ok and id == "database" then
        --@ Nobody knows whether it was written. The same payment again is not paid twice
        ok, id, more, fee = Config.BankPay(person.source, from, to, amount, note, ref)
    end
    if not ok then
        return false, reason(id), more
    end
    return { id, more == true, fee or 0 }
end

--@ A payment that was made from another account of the player. Asked with its own account the bank only says how it went
---@return table|false|nil value, string|nil why Like Bank.move. nil when none of them made it
function Bank.elsewhere(person, from, to, amount, note, ref)
    local bank = Config.BankLook(person.source)
    for _, account in ipairs(bank and bank.accounts or {}) do
        if tostring(account.number) ~= from then
            local value, why, extra = Bank.move(person, account.number, to, amount, note, ref)
            if value or why ~= "bank_ref_used" then
                return value, why, extra
            end
        end
    end
end

---@param ref string The page makes one for every payment, so sending it again never pays twice
---@param seen string|nil Only for the shop of a player: the account the page showed
function ASK.pay(person, from, by, value, amount, note, ref, seen)
    amount = Money.amount(amount)
    note = Text.clean(note or "", NOTE)
    if not amount then
        return false, "bank_bad_amount"
    end
    if not note or not Money.isRef(ref) then
        return false, "failed"
    end
    if by == "shop" then
        return Bank.order(person, from, value, amount, note, ref, seen)
    end
    local to, why, extra = target(person, by, value, amount)
    if not to then
        return false, why, extra
    end
    return Bank.move(person, from, to, amount, note, ref)
end

--@ What config.features.lua turns off is a request nobody knows
if not F.transfer then
    ASK.who, ASK.pay = nil, nil
end

--@ Money came or went. Most of these are pay and fines of somebody who does not look at the phone, they end here
---@return boolean told The phone shows it to the player
function Bank.changed(change)
    local person = looking[change.identifier]
    if person and People.known(person.source) ~= person then
        looking[change.identifier], person = nil, nil
    end
    local open = person ~= nil and person.open ~= nil
    local tell = B.notify.others
    if change.kind == "transfer" then
        tell = B.notify.transfers and change.amount > 0 and not change.own
    end
    if not open and not tell then
        return false
    end
    local playerId = person and person.source or Config.FrameworkPlayerOf(change.identifier)
    if not playerId or not People.known(playerId) then
        return false
    end
    tell = tell and Use.carries(playerId) ~= nil
    if not open and not tell then
        return false
    end
    TriggerClientEvent("raven_phone:push", playerId, "bank", tostring(change.number), change.kind, change.amount, change.after or false, change.person or false,
        change.note or false, tell == true, tell and (Config.BankSign()) or false)
    return tell == true
end

function Bank.gone(person)
    if looking[person.identifier] == person then
        looking[person.identifier] = nil
    end
end

function Bank.tidy()
    wrong.tidy(GetGameTimer())
end

function Bank.enabled()
    for _, app in ipairs(Config.Apps) do
        if app.id == "bank" then
            return app.enable ~= false
        end
    end
    return false
end

return Bank
