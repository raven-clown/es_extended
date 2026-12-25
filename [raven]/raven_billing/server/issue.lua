BillWrite = {}

--@ New bills: from a player with the pad, from staff and from other scripts. And the answer to an invoice

local Write, Debtors, Payments, Bill, Issue, People = BillWrite, BillDebtors, BillPayments, BillBill, BillIssue, BillPeople

local book <const> = Debtors.book
local AMOUNT_MOST <const> = math.tointeger(Config.AmountMost) or 100000000
local SMALL_MOST <const> = 32000
local REF_MOST <const> = 80
local LIMITS <const> = {
    lines = math.min(12, math.tointeger(Config.LinesMost) or 6), text = math.min(120, math.tointeger(Config.ReasonMost) or 60), most = AMOUNT_MOST,
}
local NOTE_MOST <const> = math.min(255, math.tointeger(Config.NoteMost) or 120)
local AGAIN <const> = 15
--@ Staff writes as much as their window takes. Texts of scripts are only cut
local STAFF_LETTERS <const>, BYTES_MOST <const> = 120, 4096

local function small(value)
    return math.max(-SMALL_MOST, math.min(SMALL_MOST, math.floor(tonumber(value) or 0)))
end

local function coordsOf(playerId)
    local ped = GetPlayerPed(playerId)
    return ped and ped ~= 0 and GetEntityCoords(ped) or nil
end

--@ Meters between two players, nil when one of them is nowhere or in another dimension
---@return number|nil
function Write.apart(playerId, otherId)
    local mine, theirs = coordsOf(playerId), coordsOf(otherId)
    if not mine or not theirs or GetPlayerRoutingBucket(playerId) ~= GetPlayerRoutingBucket(otherId) then
        return nil
    end
    return #(mine - theirs)
end

local function reasonsOf(bill, person)
    local words = {}
    for i, reason in ipairs(Debtors.shown(bill, person).reasons) do
        words[i] = ("%s %s%d"):format(reason.label, Config.Currency, reason.amount)
    end
    return table.concat(words, ", ")
end

--@ Writes the bill down and tells the player when they are here
---@param bill table { kind, agency, amount, lines, note, x, y, ref, seconds, asks }
---@param writer table|nil { person, playerId } nobody for a script
---@return boolean ok, table|string bill or why
local function write(person, bill, writer)
    local player = Config.FrameworkPlayerOf(person.identifier)
    local now = os.time()
    bill.uid, bill.issuer, bill.created, bill.seen = person.uid, writer and writer.person and writer.person.uid or 0, now, player and now or 0
    --@ Nobody can accept it who is not here
    bill.state = bill.asks and Bill.ASKED or Bill.OPEN
    bill.left, bill.paid, bill.held, bill.closed, bill.how, bill.x, bill.y = bill.seconds, 0, 0, 0, 0, small(bill.x), small(bill.y)
    bill.note, bill.issuer_name = bill.note or "", writer and writer.person and writer.person.name or nil
    bill.fee, bill.plan, bill.fight = 0, false, 0
    local ok, id = pcall(function()
        --@ Days and instalments of bills that are over count for nothing any more
        if not Debtors.ofPerson(person.uid) then
            Config.DatabaseFresh(person.uid)
        end
        return Config.DatabaseAddBill(bill)
    end)
    if not ok or not id then
        --@ It may be there although nobody heard about it
        Payments.changed(person)
        return false, "database"
    end
    bill.id = id
    local shown = Debtors.shown(bill, person)
    TriggerEvent("raven_billing:created", shown)
    --@ Somebody else shows it, a phone for example
    local taken = WasEventCanceled()
    RavenHooks.run("Issued", writer and writer.playerId, shown)
    Config.FrameworkLog("Bill written", writer and (writer.person and ("%s, %s"):format(writer.person.name, writer.person.identifier) or writer.name) or "a script", writer and writer.playerId, {
        { name = "Bill", value = tostring(bill.id) },
        { name = "Player", value = ("%s, %s"):format(person.name, person.identifier) },
        { name = "Amount", value = Config.Currency .. bill.amount },
        { name = "Reasons", value = reasonsOf(bill, person) },
        { name = "Note", value = bill.note ~= "" and bill.note or "-" },
    }, { bill = bill.id, agency = bill.agency, amount = bill.amount, player = person.identifier })
    player = Config.FrameworkPlayerOf(person.identifier)
    if player then
        Debtors.add(person, player.source, bill)
        if not taken then
            Config.FrameworkNotify(player.source, bill.asks and "new_invoice" or bill.seconds > 0 and "new_bill" or "new_bill_now", "info", bill.amount, bill.id, bill.asks and book.kinds[bill.kind].answer or math.ceil(bill.seconds / 60))
        end
    end
    return true, bill
end

--@ From the pad

--@ What the player is for the pad right now
---@return table|nil who { player, agency, grade }, string|nil why
function Write.writer(playerId)
    local player = Config.FrameworkPlayer(playerId)
    local agency = player and player.job and book.agency(player.job)
    if not agency or #book.writes(agency) == 0 then
        return nil, "no_access"
    end
    local why = Issue.barred(agency, player)
    if why then
        return nil, why
    end
    return { player = player, agency = agency, grade = player.grade }
end

--@ Players the pad offers. Only the ones the client saw, and only who really is close
---@param ids any
---@return table[]
function Write.near(playerId, who, ids)
    local out = {}
    for i = 1, math.min(#ids, 24) do
        local otherId = math.tointeger(ids[i])
        local other = otherId and otherId ~= playerId and Config.FrameworkPlayer(otherId)
        local apart = other and Write.apart(playerId, otherId)
        if apart and apart <= who.agency.distance + Config.DistanceSlack and RavenHooks.allow("CanBeSeen", playerId, otherId) then
            local name = other.name()
            out[#out + 1] = {
                id = otherId, name = Config.FullName == false and Bill.short(name) or name, apart = math.floor(apart * 10), owes = Debtors.count(Debtors.of(otherId)),
            }
        end
    end
    return out
end

---@param kindIndex any
---@param targetId any
---@param raw any the lines as the window sends them
---@param note any
---@return boolean ok, string|integer why or the number of the bill, any extra, boolean|nil odd
function Write.issue(playerId, kindIndex, targetId, raw, note)
    local who, why = Write.writer(playerId)
    if not who then
        return false, why
    end
    local agency = who.agency
    local writes = false
    for _, kind in ipairs(book.writes(agency)) do
        writes = writes or kind == kindIndex
    end
    if not writes or math.type(targetId) ~= "integer" or note ~= nil and type(note) ~= "string" then
        return false, "refused", nil, true
    end
    if targetId == playerId then
        return false, "not_yourself", nil, true
    end
    local target = Config.FrameworkPlayer(targetId)
    local apart = target and Write.apart(playerId, targetId)
    if not apart or apart > agency.distance + Config.DistanceSlack then
        return false, "too_far", nil, apart ~= nil and apart > Config.CheatDistance
    end
    local lines, sum, extra, odd = Issue.lines(agency, who.grade, raw, LIMITS)
    if not lines then
        return false, sum, extra, odd
    end
    if not Debtors.known(targetId) then
        return false, "not_ready"
    end
    local writer, person = People.here(who.player), People.here(target)
    return People.locks.run({ "issue:" .. writer.uid, "issue:" .. person.uid }, function()
        local limits = agency.limits
        if book.high > 0 and Debtors.debt(Debtors.of(targetId)) > book.high and not Issue.reaches(agency.high, who.grade) then
            return false, "owes_much"
        end
        local now = os.time()
        local reason, minutes = Issue.tooMuch(now, Config.DatabaseRecent(writer.uid, person.uid, now - math.max(3600, limits.again)), {
            uid = person.uid, issuer = writer.uid, amount = sum, lines = lines,
        }, limits)
        if reason then
            return false, reason, minutes
        end
        local text = Bill.text(note, NOTE_MOST)
        local seconds, asks = book.terms(kindIndex, agency)
        local at = coordsOf(targetId) or vector3(0.0, 0.0, 0.0)
        local bill = { kind = kindIndex, agency = agency.name, amount = sum, lines = lines, note = text, seconds = seconds, asks = asks, x = at.x, y = at.y }
        local ok, refused = RavenHooks.allow("WillIssue", playerId, targetId, {
            kind = Bill.KINDS[kindIndex], agency = agency.name, amount = sum, reasons = Debtors.shown({ kind = kindIndex, agency = agency.name, lines = lines, note = text or "", state = Bill.OPEN,
                amount = sum, paid = 0, closed = 0, left = seconds }).reasons, note = text,
        })
        if not ok then
            return false, refused or "refused"
        end
        local done, written = write(person, bill, { person = writer, playerId = playerId })
        return done, done and written.id or written
    end)
end

--@ The answer to an invoice

---@return boolean ok, string|nil why
function Write.answer(debtor, id, accepted)
    return People.alone(debtor.person.uid, function()
        local bill = debtor.bills[id]
        if not bill or bill.state ~= Bill.ASKED then
            return false, "bill_gone"
        end
        local ok, done = pcall(Config.DatabaseAnswer, id, accepted and Bill.OPEN or Bill.DECLINED, os.time())
        if not ok or not done then
            Debtors.unsure(debtor)
            return false, ok and "bill_gone" or "database"
        end
        if accepted then
            Debtors.accepted(debtor, bill)
        else
            bill.state = Bill.DECLINED
            Debtors.remove(debtor, bill)
        end
        return true
    end)
end

local function tellWriter(bill, key, kind)
    local writer = bill.issuer > 0 and People.of(bill.issuer)
    local player = writer and Config.FrameworkPlayerOf(writer.identifier)
    if player then
        Config.FrameworkNotify(player.source, key, kind, bill.id)
    end
end

--@ An invoice nobody accepted in time
Debtors.expired = function(debtor, bill)
    local ok = Write.answer(debtor, bill.id, false)
    if ok then
        tellWriter(bill, "invoice_declined", "info")
        if Debtors.known(debtor.playerId) and Config.FrameworkPlayer(debtor.playerId) then
            Config.FrameworkNotify(debtor.playerId, "invoice_over", "info", bill.id)
        end
    elseif bill.state == Bill.ASKED then
        bill.answer = os.time() + AGAIN
    end
end

---@return boolean ok, string|nil why
function Write.accept(playerId, id, accepted)
    local debtor = Debtors.of(playerId)
    if not debtor or debtor.stale then
        return false, "bill_gone"
    end
    local bill = debtor.bills[id]
    local ok, why = Write.answer(debtor, id, accepted)
    if ok then
        tellWriter(bill, accepted and "invoice_accepted" or "invoice_declined", accepted and "success" or "info")
    end
    return ok, why
end

--@ From staff and scripts

--@ { { code = "speeding", amount = 500 }, { label = "Broken window", amount = 200 } } as it is saved
---@param letters integer how long a reason can be
local function linesOf(data, agency, letters)
    local list = type(data.reasons) == "table" and data.reasons or { { label = data.reason or data.note, amount = data.amount } }
    local out, sum = {}, 0
    for _, entry in ipairs(list) do
        local amount = type(entry) == "table" and Bill.amount(entry.amount, AMOUNT_MOST)
        if not amount or #out == 20 then
            return nil
        end
        local known = agency and type(entry.code) == "string" and agency.byCode[entry.code]
        out[#out + 1] = known and { known.code, amount } or { false, amount, Bill.text(entry.label or entry.code, letters, BYTES_MOST) or "" }
        sum = sum + amount
    end
    return sum >= 1 and sum <= AMOUNT_MOST and out or nil, sum
end

---@param person table who has to pay
---@param data table { amount, reason, reasons, note, agency, kind, minutes, accept, ref }
---@param writer table|nil { playerId, person, name } staff
---@param caller string|nil The resource that asks, for the ref
---@return boolean ok, integer|string number or why
function Write.create(person, data, writer, caller)
    local kind = Bill.KIND[data.kind or "script"]
    if not kind or not book.has(kind) then
        return false, "not_here"
    end
    local agency = nil
    if data.agency ~= nil then
        agency = book.agency(data.agency)
        if not agency then
            return false, "bad_agency"
        end
    end
    local lines, sum = linesOf(data, agency, writer and STAFF_LETTERS or LIMITS.text)
    if not lines then
        return false, "bad_amount"
    end
    local seconds = book.terms(kind, agency)
    local minutes = data.minutes ~= nil and RavenThings.whole(data.minutes, 0, 43200)
    if data.minutes ~= nil and not minutes then
        return false, "bad_time"
    end
    if minutes then
        seconds = minutes * 60
    end
    local ref = data.ref ~= nil and tostring(data.ref) or nil
    if ref and (ref == "" or #ref > REF_MOST) then
        return false, "ref_used"
    end
    ref = ref and ("%s:%s"):format(caller or "raven_billing", ref):sub(1, 128) or nil
    local player = Config.FrameworkPlayerOf(person.identifier)
    if player and not Debtors.known(player.source) then
        return false, "not_ready"
    end
    if data.accept == true and not player then
        return false, "offline"
    end
    return People.locks.run({ ref and "ref:" .. ref or "issue:" .. person.uid }, function()
        local before = ref and Config.DatabaseBillOf(ref)
        if before then
            if before.uid ~= person.uid or before.amount ~= sum then
                return false, "ref_used"
            end
            return true, before.id
        end
        local at = player and coordsOf(player.source) or vector3(0.0, 0.0, 0.0)
        local ok, bill = write(person, {
            kind = kind, agency = agency and agency.name or "", amount = sum, lines = lines, note = Bill.text(data.note, NOTE_MOST, BYTES_MOST), seconds = seconds, asks = data.accept == true, ref = ref,
            x = at.x, y = at.y,
        }, writer)
        return ok, ok and bill.id or bill
    end)
end

return Write
