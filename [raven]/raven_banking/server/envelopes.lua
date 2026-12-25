BankEnvelopes = {}

--@ Envelopes with money in them. A phone or another script shows them and says who may open one, the money and the rules are here.
--@ Every payment has a reference made of the number of the envelope, so a step that is done again after a crash counts once

local Envelopes, Envelope, Accounts, Moves, People, History, Desk = BankEnvelopes, BankEnvelope, BankAccounts, BankMoves, BankPeople, BankHistory, BankDesk
local M, Members, Locks, Remote, Wire, Places = BankMove, BankMembers, BankLocks, BankRemote, BankWire, BankPlaces
local open <const> = Remote.export

local EVERY <const> = math.max(10, tonumber(Config.Settle.every) or 60)
--@ Seconds in which whoever makes one is still busy with it
local FRESH <const> = 60
local WORK_MOST <const> = 200

--@ When a payment got no answer from the database. It can still be written for a while after that
local unsure = {}

local function key(id)
    return "envelope:" .. id
end

local function refOf(id, what)
    return ("envelope:%d:%s"):format(id, what)
end

---@return table|nil person, table|nil account The main account of somebody
local function mainOf(uid)
    local person = People.of(uid)
    return person, person and Accounts.main(person.identifier)
end

--@ The money of a part goes to whoever took it
---@return boolean ok
local function payOut(envelope, part)
    local person, main = mainOf(part.uid)
    if not main then
        return false
    end
    local ok, why = Moves.run({ account = Accounts.held(Envelope.KIND) }, { person = person, account = main }, part.amount, {
        kind = M.KIND.envelope, uid = envelope.uid, note = envelope.wish, ref = refOf(envelope.id, part.place),
    })
    if not ok then
        Console.warning("envelopes", "%d of envelope %d did not reach %s yet, it is tried again: %s", part.amount, envelope.id, person.identifier, tostring(why))
        return false
    end
    Config.DatabasePaidPart(envelope.id, part.place)
    return true
end

--@ What nobody took goes back to the account it came from. When that is closed, to the main account of its owner or the first one of the job
---@return boolean ok
local function payBack(envelope, rest)
    local info = { kind = M.KIND.refund, uid = envelope.uid, note = envelope.wish, ref = refOf(envelope.id, "back") }
    if Config.DatabaseMoveOf(info.ref) then
        return true
    end
    local held = { account = Accounts.held(Envelope.KIND) }
    local source = Config.DatabaseAccountOf(envelope.account)
    if source and source.kind ~= "main" then
        local ok, why = Moves.run(held, { account = source }, rest, info)
        if ok or why == "database" then
            return ok
        end
    end
    local to = Accounts.instead(envelope.account)
    if not to then
        Console.warning("envelopes", "%d of envelope %d have no account to go back to, it is tried again", rest, envelope.id)
        return false
    end
    return (Moves.run(held, { person = to.kind == "main" and People.find(to.owner) or nil, account = to }, rest, info))
end

--@ Brings an envelope as far as it gets right now. Whoever calls has its lock
local function step(id)
    local envelope = Config.DatabaseEnvelope(id)
    if not envelope or envelope.state == Envelope.DONE then
        return envelope
    end
    if envelope.state == Envelope.NEW then
        local move = Config.DatabaseMoveOf(refOf(id, "in"))
        if move and move.state == M.DONE and move.target == Accounts.held(Envelope.KIND).id then
            envelope.state = Envelope.OPEN
            Config.DatabaseEnvelopeState(id, envelope.state)
        elseif move and move.state == M.BEGUN or not move and os.time() - math.max(M.at(id), unsure[id] or 0) < FRESH then
            return envelope
        else
            Config.DatabaseDropEnvelope(id)
            unsure[id] = nil
            return nil
        end
        unsure[id] = nil
    end
    if envelope.state == Envelope.OPEN and envelope.till <= os.time() then
        envelope.state = Envelope.BACK
        Config.DatabaseEnvelopeState(id, envelope.state)
    end
    local rest, waits = 0, false
    for _, part in ipairs(Config.DatabaseParts(id)) do
        if part.state == Envelope.FREE then
            rest = rest + part.amount
        elseif part.state == Envelope.TAKEN and not payOut(envelope, part) then
            waits = true
        end
    end
    if waits or rest > 0 and (envelope.state ~= Envelope.BACK or not payBack(envelope, rest)) then
        return envelope
    end
    envelope.state = Envelope.DONE
    Config.DatabaseEnvelopeState(id, envelope.state)
    return envelope
end

--@ Everything that waits for the next step
function Envelopes.work()
    for _, id in ipairs(Config.DatabaseWaitingEnvelopes(os.time(), WORK_MOST)) do
        local ok, problem = pcall(Locks.run, { key(id) }, step, id)
        if not ok then
            Console.error("envelopes", "envelope %d is tried again: %s", id, tostring(problem))
        end
    end
end

function Envelopes.start()
    CreateThread(function()
        while true do
            local ok, problem = pcall(Envelopes.work)
            if not ok then
                Console.error("envelopes", "envelopes could not be read, they are tried again: %s", tostring(problem))
            end
            Wait(EVERY * 1000)
        end
    end)
end

local function whole(value)
    return math.tointeger(tonumber(value))
end

--@ What stops somebody from making one
---@param counted boolean Whether this one is in the count of the day already
---@return string|nil why, any
local function barred(rule, member, amount, shares, counted)
    if not Envelope.inSeason(rule.dates, os.time()) then
        return "envelope_season"
    end
    if not shares or shares < 1 or shares > rule.shares or shares > amount then
        return "envelope_shares", rule.shares
    end
    if amount > rule.most then
        return "most", rule.most
    end
    if not counted and Config.DatabaseCountEnvelopes(member.person.uid, Desk.today()) >= rule.day then
        return "envelope_day", rule.day
    end
    return nil
end

--@ What was made with the same reference and is paid. One nobody paid for yet answers nothing, then it is paid now
---@return boolean|nil ok, integer|string|nil id, boolean|nil pending, integer|nil fee
local function madeBefore(before, member, from, amount, options)
    if before.uid ~= member.person.uid or before.amount ~= amount or before.shares ~= whole(options.shares) or before.random and options.random ~= true
        or before.account ~= Remote.idOf(from) then
        return false, "ref_used"
    end
    return Locks.run({ key(before.id) }, function()
        local move = Moves.of(refOf(before.id, "in"))
        if before.state ~= Envelope.NEW then
            return true, before.id, nil, move and move.fee or 0
        elseif not move then
            return nil
        elseif not Moves.took(move) then
            return false, "database"
        end
        local now = step(before.id)
        if not now then
            return false, "envelope_gone"
        end
        return true, before.id, now.state == Envelope.NEW or nil, move.fee
    end)
end

--@ The money leaves the account at once and waits at the bank
---@param from integer|string The number of an account they may send from
---@param options table { shares, random, wish, design = a word of yours that comes back with getEnvelope, channel, ref, confirm like pay,
---@   to = the identifier of the only one it is for, then they have to want envelopes of this player }
---@return boolean ok, integer|string id, boolean|nil pending Nobody can open it before the bank is sure about the money
---@return integer|nil fee After false what belongs to why
open("makeEnvelope", function(caller, playerId, from, amount, options)
    playerId, options = tonumber(playerId), type(options) == "table" and options or {}
    local came = GetGameTimer()
    local ref, fine = Remote.refOf(caller, options.ref)
    if not fine then
        return false, "ref_used"
    end
    local session, member, player = Remote.enter(playerId, options.channel)
    if not session then
        return false, member
    end
    return Desk.alone(member.person.identifier, function()
        local rule, value = session.rules.features.envelope, whole(amount)
        if not value or value < 1 then
            return false, "bad_amount"
        end
        local before = ref and Config.DatabaseEnvelopeOf(ref)
        if before then
            local made, answer, waits, cost = madeBefore(before, member, from, value, options)
            if made ~= nil then
                return made, answer, waits, cost
            end
        end
        if not rule or not session.rules.transfer then
            return false, "not_here"
        end
        local why, extra = Places.barred(playerId, player, nil)
        if not why then
            why, extra = barred(rule, member, value, whole(options.shares), before ~= nil)
        end
        if not why and options.to ~= nil then
            local reader = type(options.to) == "string" and People.find(options.to)
            local fits, no = true, "bad_player"
            if reader then
                fits, no = BankPrivacy.accepts(member.person, reader, "envelope")
            end
            why = not (reader and fits) and no or nil
        end
        if why then
            return false, why, extra
        end
        local source = Accounts.read(from)
        local account, reason = Desk.mine(session, member, player, source and source.number, "transfer")
        if not account then
            return false, reason
        end
        why, extra = Desk.heldBack(session, member, account, "transfer", value, false)
        if why then
            return false, why, extra
        end
        if BankApprovals.needs(session, member, account, value, BankOffice.ASK.transfer) then
            return false, "approval_transfer"
        end
        local fee = Desk.price(playerId, session, "transfer", account, value)
        local ok, no = Desk.allowed("WillMove", playerId, "envelope", Desk.shown(account), value, nil)
        if not ok then
            return false, no
        end
        --@ One that is written down already was confirmed then
        if not before then
            ok, no, extra = BankConfirm.passes(playerId, session, member, player, { action = "envelope", account = account, amount = value }, options.confirm, came)
        end
        if not ok then
            return false, no, extra
        end
        local id = before and before.id or History.stamp()
        local envelope = {
            id = id, ref = ref, uid = member.person.uid, account = account.id, amount = value, shares = whole(options.shares), random = rule.random and options.random == true,
            own = rule.own, wish = Wire.text(options.wish, Config.NoteMost), design = type(options.design) == "string" and options.design:sub(1, 32) or nil,
            till = os.time() + rule.hours * 3600,
        }
        return Locks.run({ key(id) }, function()
            local there = before and Config.DatabaseEnvelope(id)
            if not there and not Config.DatabaseAddEnvelope(envelope, Envelope.split(value, envelope.shares, envelope.random and math.random or nil)) and not Config.DatabaseEnvelope(id) then
                return false, "database"
            end
            local info = Desk.infoOf(session, member, "envelope", fee, envelope.wish)
            info.ref, info.check = refOf(id, "in"), Desk.lastLook(playerId, session, member, account.number, "transfer", value)
            local done, answer, pending = Moves.run(Desk.endOf(member, account), { account = Accounts.held(Envelope.KIND) }, value, info)
            if not done then
                --@ Without an answer of the database nobody knows, then the worker looks at it later
                if answer ~= "database" then
                    Config.DatabaseDropEnvelope(id)
                else
                    unsure[id] = os.time()
                end
                return false, Desk.quietly(account, answer), pending
            end
            --@ It is paid, so nothing that goes wrong from here on may say no. The worker opens it later
            if not pending then
                pending = not pcall(Config.DatabaseEnvelopeState, id, Envelope.OPEN) or nil
            end
            Desk.taken(playerId, session, member, account, value)
            Desk.touched(account.id)
            Desk.refresh(member.person.identifier)
            Desk.log("Envelope", playerId, member, account, value, fee, { { name = "Shares", value = tostring(envelope.shares) } })
            RavenHooks.run("Moved", playerId, "envelope", Desk.shown(account), value, fee, nil)
            return true, id, pending, fee
        end)
    end)
end)

local function partOf(parts, uid)
    for _, part in ipairs(parts) do
        if part.uid == uid then
            return part
        end
    end
    return nil
end

--@ Opens an envelope for a player, once. Ask yourself before whether they may see it at all, for example in a chat
---@return boolean ok, integer|string amount What was in it, or a key of config.locale.lua
---@return boolean|nil again They had opened it already
open("openEnvelope", function(_, playerId, id)
    playerId, id = tonumber(playerId), whole(id)
    local member = playerId and Desk.join(playerId)
    if not member then
        return false, "not_ready"
    end
    if not id then
        return false, "envelope_gone"
    end
    return Locks.run({ key(id) }, function()
        local envelope = step(id)
        if not envelope or envelope.state == Envelope.NEW then
            return false, "envelope_gone"
        end
        local uid, parts, free = member.person.uid, Config.DatabaseParts(id), nil
        local mine = partOf(parts, uid)
        if mine then
            return true, mine.amount, true
        end
        for _, part in ipairs(parts) do
            free = free or part.state == Envelope.FREE and part or nil
        end
        if not free then
            return false, "envelope_empty"
        end
        if envelope.state ~= Envelope.OPEN then
            return false, "envelope_over"
        end
        if envelope.uid == uid and not envelope.own then
            return false, "envelope_own"
        end
        if not Config.DatabaseTakePart(id, free.place, uid, os.time()) then
            return false, "database"
        end
        --@ It is theirs from here on. If the money does not arrive now, the worker brings it
        free.uid = uid
        local ok, paid = pcall(payOut, envelope, free)
        if not ok then
            Console.error("envelopes", "envelope %d is tried again: %s", id, tostring(paid))
        elseif paid and #parts == free.place then
            pcall(step, id)
        end
        return true, free.amount, false
    end)
end)

local STATES <const> = { [Envelope.NEW] = "waiting", [Envelope.OPEN] = "open", [Envelope.BACK] = "over", [Envelope.DONE] = "over" }

--@ What an envelope looks like, for whoever draws it
---@param playerId integer|nil What this player got is in mine, and me is true in their row
---@return table|nil envelope { id, at, till, state = "waiting", "open", "empty" or "over", amount, shares, left, random, wish, design, person, own = they sent it,
---@   mine, people = { { person, amount, at, me, best }, ... } }. What others got from a random one is only there once it is not open any more
open("getEnvelope", function(_, id, playerId)
    id = whole(id)
    local envelope = id and Config.DatabaseEnvelope(id)
    if not envelope then
        return nil
    end
    local member = playerId and Desk.join(tonumber(playerId))
    local uid, state, left, mine, best, people = member and member.person.uid, STATES[envelope.state], 0, nil, nil, {}
    if envelope.state == Envelope.OPEN and envelope.till <= os.time() then
        state = "over"
    end
    for _, part in ipairs(Config.DatabaseParts(id)) do
        if part.state == Envelope.FREE then
            left = left + 1
        else
            local row = { person = Members.named(part.person), amount = part.amount, at = part.at, me = part.uid == uid or nil }
            people[#people + 1] = row
            mine = row.me and part.amount or mine
            best = (not best or part.amount > best.amount) and row or best
        end
    end
    if left == 0 then
        state = "empty"
    end
    if state ~= "open" and envelope.random and best and #people > 1 then
        best.best = true
    end
    for _, row in ipairs(people) do
        if state == "open" and not row.me and envelope.random then
            row.amount = nil
        end
    end
    return {
        id = id, at = M.at(id), till = envelope.till, state = state, amount = envelope.amount, shares = envelope.shares, left = left, random = envelope.random,
        wish = envelope.wish ~= "" and envelope.wish or nil, design = envelope.design ~= "" and envelope.design or nil, person = Members.named(envelope.person),
        own = uid ~= nil and envelope.uid == uid, mine = mine, people = people,
    }
end)

return Envelopes
