local Accounts, Moves, Places, People, Main, History = BankAccounts, BankMoves, BankPlaces, BankPeople, BankMain, BankHistory
local M, Limits, Number, Wire, Locks, Rights, Members, Changes = BankMove, BankLimits, BankNumber, BankWire, BankLocks, BankRights, BankMembers, BankChanges
local book <const> = Accounts.book

local AMOUNT_MOST <const> = tonumber(Config.AmountMost) or 1000000000
local PAGE <const> = math.max(5, math.min(100, tonumber(Config.History.page) or 30))
local ANSWERS <const> = 8
--@ How long changes of others are collected before a window hears about them. The page reads up to two lists each time
local TOGETHER <const> = 1000
--@ A number they got from us without the name that belongs to it
local NAMELESS <const> = "nameless"

BankDesk = {}

--@ Everybody with a character whose main account is known: { person, main = account }
local members = {}
--@ Who has the window open: { spot, channel, answers, order, has = ids of the accounts in it, known = numbers they got from us,
--@   unlocked = ids of the accounts whose PIN they typed here, approved = reference of a move a second person said yes to,
--@   payee = number of the account a sign is for, sum = the only amount it takes }
local sessions = {}
--@ Whose move is running right now, by identifier and not by window: closing it and opening it again does not start a second one
local busy = {}
--@ Wrong numbers by identifier, so joining again does not start over: { count, untilAt }
local wrong = {}
--@ Whose window gets something new in a moment
local soon = {}
local ready = false

local function shown(account)
    return { id = account.id, number = account.number, kind = account.kind, owner = account.owner, name = account.name, balance = Accounts.balance(account) or 0 }
end

local named <const> = Members.named

--@ For what nobody waits for: it says what went wrong and that is all
local function aside(run, ...)
    local args = table.pack(...)
    CreateThread(function()
        local ok, problem = pcall(run, table.unpack(args, 1, args.n))
        if not ok then
            Console.error("requests", "%s", tostring(problem))
        end
    end)
end

--@ Members

local function join(playerId)
    local player = Config.FrameworkPlayer(playerId)
    if not player or members[playerId] then
        return members[playerId]
    end
    return Locks.run({ "join:" .. playerId }, function()
        local member = members[playerId]
        if member then
            return member
        end
        local person = People.join(player.identifier, player.name() or "")
        local main = Accounts.main(player.identifier)
        main.access = { role = "owner", rights = Rights.ALL }
        Config.DatabaseUnbind(person.uid, Members.who(person, player).jobOwner)
        --@ They may have left while the database answered
        local now = Config.FrameworkPlayer(playerId)
        if not now or now.identifier ~= player.identifier then
            People.leave(player.identifier)
            return nil
        end
        member = { person = person, main = main }
        members[playerId] = member
        Main.join(playerId, main, now.money(false))
        Moves.join(person)
        aside(BankSchedules.back, person)
        return member
    end)
end

local function tryJoin(playerId)
    local ok, answer = pcall(join, playerId)
    if not ok then
        Console.error("join", "the accounts of id %s could not be read: %s", playerId, tostring(answer))
        return nil
    end
    return answer
end

--@ Sessions

local function placeOf(session)
    return session.spot and Places.shown(session.spot.place, session.spot.coords) or nil
end

local function leave(playerId, tell, ...)
    local session = sessions[playerId]
    if not session then
        return
    end
    sessions[playerId] = nil
    BankConfirm.forget(playerId)
    RavenHooks.run("Closed", playerId, placeOf(session))
    if tell then
        TriggerClientEvent("raven_banking:close", playerId)
        Config.FrameworkNotify(playerId, tell, "error", ...)
    end
end

local function rulesOf(session)
    return session.spot and session.spot.place.rules or session.rules
end

local function takes(session, kind)
    return not session.spot or book.takes(session.spot.place, kind)
end

--@ What the PIN of an account means here: "has" it is fine, "ask" it has to be typed first, "none" the account needs one first
---@return string|nil nil without one
local function lockOf(session, account)
    local rule = rulesOf(session).features.pin
    if not rule then
        return nil
    end
    if session.channel.screen ~= "atm" then
        return account.coded and "has" or nil
    end
    if account.coded then
        return session.unlocked and session.unlocked[account.id] and "has" or "ask"
    end
    return rule.must and "none" or nil
end

local function shut(session, account)
    local lock = lockOf(session, account)
    return (lock == "ask" or lock == "none") and lock or nil
end

--@ An ATM wants to see a card
local function cardless(playerId, session)
    local rule = session.channel.screen == "atm" and rulesOf(session).features.card
    return rule and not Config.FrameworkHas(playerId, type(rule.items) == "table" and rule.items or { rule.items })
end

--@ The accounts the player can use here, with what they have right now
local function listOf(session, member, player)
    local out = {}
    for _, account in ipairs(Members.reach(Members.who(member.person, player), rulesOf(session).features)) do
        --@ Whoever may only pay bills from it has nothing to do with it in a window
        if takes(session, account.kind) and (session.script or account.access.rights ~= 0 or account.access.why) then
            if account.kind == "main" then
                account.balance = player.money(false)
            end
            out[#out + 1] = account
        end
    end
    return out
end

--@ Who wants to close an account of two: "mine", "theirs", or "ready" when the other one had time enough to answer
local function closingOf(account, uid)
    if account.asker == 0 or book.kind(account.kind).gangs then
        return nil
    end
    if account.asker ~= uid then
        return "theirs"
    end
    local days = book.kind(account.kind).close.days
    return days and os.time() - account.asked >= days * 86400 and "ready" or "mine"
end

local function packed(session, member, list)
    local out, features = {}, rulesOf(session).features
    session.has = {}
    for i, account in ipairs(list) do
        local access, closing = account.access, closingOf(account, member.person.uid)
        local lock = lockOf(session, account)
        local owner, sees = access.role == "owner", Rights.has(access.rights, "see") and lock ~= "ask" and lock ~= "none"
        local asker = closing == "theirs" and People.of(account.asker)
        session.has[account.id], session.known[account.number] = true, true
        local ask, envelope = BankPrivacy.shown(session, member, account)
        out[i] = Wire.accounts.pack({
            number = account.number, kind = book.kind(account.kind).index, color = account.color, balance = sees and account.balance or nil, name = account.name,
            role = not owner and access.role or nil, rights = not owner and access.rights or nil, once = access.once, day = access.day,
            till = (access.till or 0) > 0 and access.till or nil, person = not owner and Members.whose(account.kind, account.owner, account.person) or asker and named(asker.name) or nil,
            frozen = Members.frozen(account, features) and account.reason or nil, closing = closing,
            notice = account.notice > 0 and Rights.has(access.rights, "settings") and account.notice or nil, why = access.why,
            lock = lock, goal = sees and BankGoals.of(features, account) or nil, ask = ask, envelope = envelope,
        })
    end
    return out
end

--@ Invitations that wait for an answer of the player
local function invited(session, member)
    local rules, out = rulesOf(session), {}
    if not rules.members or not rules.features.share then
        return out
    end
    local lasts = os.time() - Members.oldest()
    for _, row in ipairs(Config.DatabaseInvites(member.person.uid, Members.oldest())) do
        local kind = book.kind(row.kind)
        if kind and kind.share and takes(session, row.kind) and (not kind.jobs or rules.features.agency) then
            out[#out + 1] = Wire.invites.pack({
                number = math.tointeger(row.number), kind = kind.index, name = row.name, person = Members.whose(row.kind, row.owner, row.person), rights = row.rights, till = row.since + lasts,
            })
        end
    end
    return out
end

--@ What waits for a second person. Only a branch shows it
local function waiting(session, member, list)
    return session.channel.screen == "branch" and Wire.approvals.packAll(BankApprovals.of(session, member, list)) or {}
end

--@ The window shows what there is now
local function refresh(playerId)
    local session, member, player = sessions[playerId], members[playerId], Config.FrameworkPlayer(playerId)
    if session and member and player then
        local list = listOf(session, member, player)
        local accounts, invites = packed(session, member, list), invited(session, member)
        TriggerClientEvent("raven_banking:accounts", playerId, accounts, player.money(true), invites, waiting(session, member, list))
    end
end

--@ Many changes in a short time are shown together
local function refreshSoon(playerId)
    if soon[playerId] then
        return
    end
    soon[playerId] = true
    aside(function()
        Wait(TOGETHER)
        soon[playerId] = nil
        local member = members[playerId]
        if member and not busy[member.person.identifier] then
            refresh(playerId)
        end
    end)
end

--@ Everybody else who has the account open sees what changed. Whoever is moving something gets it with their answer
---@param id integer
---@param except integer|nil
local function touched(id, except)
    for playerId, session in pairs(sessions) do
        if playerId ~= except and session.has[id] then
            refreshSoon(playerId)
        end
    end
end

--@ Everybody at the job sees that there is another account
local function touchedJob(job, except)
    for playerId in pairs(sessions) do
        local player = playerId ~= except and Config.FrameworkPlayer(playerId)
        if player and player.job == job then
            refreshSoon(playerId)
        end
    end
end

--@ The window of staff is not there any more. server/admin.lua takes this over
function BankDesk.left() end

---@param channel table A channel of the book
local function open(playerId, spot, channel)
    if not ready then
        return "not_ready"
    end
    local member = tryJoin(playerId)
    local player = Config.FrameworkPlayer(playerId)
    if not member or not player then
        return "not_ready"
    end
    local why, number = Places.barred(playerId, player, spot)
    if why then
        return why, number
    end
    local allowed, reason = RavenHooks.allow("WillOpen", playerId, spot and Places.shown(spot.place, spot.coords) or nil)
    if not allowed then
        return reason or "refused"
    end
    local session = { spot = spot, channel = channel, rules = channel.rules, answers = {}, order = {}, has = {}, known = {}, unlocked = {} }
    if cardless(playerId, session) then
        return "no_card"
    end
    local pays, payee = spot and spot.place.pays, nil
    local ok, accounts, invites, approvals = pcall(function()
        local to = pays and Accounts.read(pays)
        if to then
            session.payee, session.sum = to.number, spot.place.amount
            payee = { to.number, Members.whose(to.kind, to.owner, to.person, to.name) or "" }
        end
        local list = listOf(session, member, player)
        return packed(session, member, list), invited(session, member), waiting(session, member, list)
    end)
    if not ok then
        Console.error("open", "%s", tostring(accounts))
        return "database"
    end
    if #accounts == 0 then
        return "not_yours"
    end
    if (channel.screen == "sign") ~= (payee ~= nil) then
        return "not_here"
    end
    sessions[playerId] = session
    BankDesk.left(playerId)
    TriggerClientEvent("raven_banking:show", playerId, spot and spot.place.index or 0, spot and spot.point or 0, channel.index, accounts, player.money(true), invites, payee, approvals)
    RavenHooks.run("Opened", playerId, placeOf(session))
    return nil
end

Config.FrameworkEvent("raven_banking:use", function(playerId, placeIndex, pointIndex)
    local spot = Places.spot(playerId, placeIndex, pointIndex)
    if not spot then
        return
    end
    local why, number = open(playerId, spot, spot.place.channel)
    if why then
        Config.FrameworkNotify(playerId, why, "error", number)
    end
end)

Config.FrameworkEvent("raven_banking:leave", function(playerId)
    leave(playerId)
    BankDesk.left(playerId)
end, nil, true)

--@ For other scripts and the exports: a channel without a place, so nobody has to stand anywhere
function BankDesk.open(playerId, channelName)
    local channel = book.channel(channelName or "branch")
    if not channel or not channel.screen then
        return false, "not_here"
    end
    local why = open(playerId, nil, channel)
    return why == nil, why
end

--@ What every request goes through before anything else is read
---@return table|nil session, table|nil member, table|nil player
local function gate(playerId)
    local session, member, player = sessions[playerId], members[playerId], Config.FrameworkPlayer(playerId)
    if not session or not member or not player then
        --@ The bank closed while the window still asked
        TriggerClientEvent("raven_banking:close", playerId)
        return nil
    end
    local why, number = Places.barred(playerId, player, session.spot)
    if not why and cardless(playerId, session) then
        why = "no_card"
    end
    if why then
        leave(playerId, why, number)
        return nil
    end
    return session, member, player
end

local function answer(playerId, request, ok, ...)
    TriggerClientEvent("raven_banking:answer", playerId, request, ok, ...)
end

--@ An account the player gets at by its number, with their access. Their rights are read again every time
---@param right string|nil What they need for it, nil when it is only about having the account
---@param locked boolean|nil Also while it waits for its PIN
---@return table|nil account, string|nil why
local function mine(session, member, player, number, right, locked)
    if math.type(number) ~= "integer" then
        return nil, "not_yours"
    end
    local account = number == member.main.number and member.main or Members.find(number, Members.who(member.person, player), rulesOf(session).features)
    if not account or not takes(session, account.kind) then
        return nil, "not_yours"
    end
    if right and not Rights.has(account.access.rights, right) then
        return nil, account.access.why and Rights.OUT & Rights.BIT[right] ~= 0 and account.access.why or "no_right"
    end
    local lock = not locked and shut(session, account)
    if lock then
        return nil, lock == "ask" and "pin_first" or "pin_missing"
    end
    return account
end

--@ Everything the window can not send comes from somebody who writes their own requests
local function odd(playerId, what, value)
    Config.FrameworkFlag(playerId, ("%s %s"):format(what, tostring(value):sub(1, 60)))
end

--@ Wrong numbers

local function numbersLeft(identifier)
    local row = wrong[identifier]
    if row and row.untilAt and row.untilAt <= os.time() then
        wrong[identifier], row = nil, nil
    end
    if row and row.count >= Config.WrongNumbers.most then
        return false, math.max(1, math.ceil((row.untilAt - os.time()) / 60))
    end
    return true
end

local function wrongNumber(playerId, identifier)
    local row = wrong[identifier] or { count = 0 }
    row.count, row.untilAt = row.count + 1, os.time() + Config.WrongNumbers.minutes * 60
    wrong[identifier] = row
    if row.count == Config.WrongNumbers.most then
        Console.warning("numbers", "%s (id %s) typed %d account numbers that do not exist", GetPlayerName(playerId), playerId, row.count)
    end
end

--@ The account a player wants to send something to. What we gave them ourselves works too while typing numbers is off
---@return table|nil account, string|nil why, any
local function targetOf(playerId, session, member, value)
    local identifier = member.person.identifier
    local left, minutes = numbersLeft(identifier)
    if not left then
        return nil, "wrong_numbers", minutes
    end
    local whole = Number.read(value)
    if not rulesOf(session).features.number and not (whole and session.known[whole]) then
        return nil, "not_here"
    end
    local account = whole and Accounts.find(whole)
    if not account then
        wrongNumber(playerId, identifier)
        return nil, "bad_number"
    end
    return account
end

--@ Reading

local reads = {}

--@ Midnight, in the time of the server
local function today()
    local date = os.date("*t")
    return M.from(os.time({ year = date.year, month = date.month, day = date.day, hour = 0 }))
end

--@ What the graph of an account needs. The page counts back from what the newest row left, so later rows are not in it
---@return integer[]|nil days, integer|nil count, integer|nil today When the last day began, in seconds
---@param newest integer|nil The number of the newest row, nil when there is none
local function graphOf(account, newest)
    local count = math.floor(math.min(90, tonumber(Config.History.graph) or 0, tonumber(Config.History.days) or 90))
    if count < 1 or account.kind == "main" and not Config.History.others then
        return nil
    end
    local last, day = today(), M.from(86400)
    return newest and Config.DatabaseDays(account.id, last - (count - 1) * day, newest, day) or {}, count, M.at(last)
end

--@ One page of the history as it goes to a window, and the days of the graph with the first one
---@param reader table { uid, identifier, all, sees, full }: without all they read what they did themselves, sees is about the balance,
---@   full is for whole names
---@return table[] rows, boolean more, integer[]|nil days, integer|nil count, integer|nil today
function BankDesk.pageOf(account, before, reader)
    if account.kind == "main" then
        History.flush(true)
    end
    local rows, newest = {}, nil
    for i, row in ipairs(Config.DatabaseHistory(account.id, before, PAGE, not reader.all and reader.uid or nil)) do
        newest = newest or math.tointeger(row.id)
        local place = book.place(row.place)
        rows[i] = Wire.history.pack({
            id = math.tointeger(row.id), kind = math.tointeger(row.kind), amount = math.tointeger(row.amount), after = reader.sees and row.after and math.tointeger(row.after) or nil,
            channel = math.tointeger(row.channel), place = place and place.index or 0, x = math.tointeger(row.x), y = math.tointeger(row.y),
            who = row.uid and (math.tointeger(row.uid) == reader.uid and 0 or named(row.who, reader.full) or "") or nil,
            other = Changes.number(row), person = row.owner and Changes.person(row, reader.identifier, reader.full) or nil,
            note = row.note ~= "" and row.note or nil,
        })
    end
    if before or not reader.all or not reader.sees then
        return rows, #rows == PAGE
    end
    return rows, #rows == PAGE, graphOf(account, newest)
end

--@ Which rows, and the days of the graph with the first page
function reads.history(playerId, session, member, player, number, before)
    if not rulesOf(session).history then
        return false, "not_here"
    end
    local account, why = mine(session, member, player, number)
    if not account then
        return false, why
    end
    if before ~= nil and (math.type(before) ~= "integer" or before < 1) then
        odd(playerId, "history before", before)
        return false, "refused"
    end
    return true, BankDesk.pageOf(account, before, {
        uid = member.person.uid, identifier = member.person.identifier, all = Rights.has(account.access.rights, "history"), sees = Rights.has(account.access.rights, "see"),
    })
end

--@ Who a number belongs to, before anything is sent
function reads.number(playerId, session, member, _, number)
    local account, why, extra = targetOf(playerId, session, member, number)
    if not account then
        return false, why, extra
    end
    if account.owner == member.person.identifier then
        return true, account.number, account.name, book.kind(account.kind) and book.kind(account.kind).index or 0
    end
    if session.known[account.number] == NAMELESS then
        return true, account.number, ""
    end
    return true, account.number, Members.whose(account.kind, account.owner, account.person, account.name) or ""
end

--@ The main account of a player by the id they have on the server. A wrong id counts like a wrong number
function reads.player(playerId, session, member, _, id)
    local rule = rulesOf(session).features.playerId
    if not rule then
        return false, "not_here"
    end
    if math.type(id) ~= "integer" then
        odd(playerId, "player id", id)
        return false, "refused"
    end
    local left, minutes = numbersLeft(member.person.identifier)
    if not left then
        return false, "wrong_numbers", minutes
    end
    local other = id ~= playerId and members[id]
    if other and rule.distance then
        local ped, otherPed = GetPlayerPed(playerId), GetPlayerPed(id)
        if ped == 0 or otherPed == 0 or #(GetEntityCoords(ped) - GetEntityCoords(otherPed)) > rule.distance or GetPlayerRoutingBucket(playerId) ~= GetPlayerRoutingBucket(id) then
            other = nil
        end
    end
    if not other then
        wrongNumber(playerId, member.person.identifier)
        return false, "bad_player"
    end
    local name = rule.name == "full" and other.person.name or rule.name == "short" and Wire.short(other.person.name) or ""
    session.known[other.main.number] = session.known[other.main.number] or (name == "" and NAMELESS or true)
    return true, other.main.number, name, id
end

local function nearby(playerId, session)
    local out, reach = {}, rulesOf(session).features.nearby and tonumber(Config.Recipients.nearby)
    local ped = GetPlayerPed(playerId)
    if not reach or ped == 0 then
        return out
    end
    local here, bucket = GetEntityCoords(ped), GetPlayerRoutingBucket(playerId)
    for otherId, member in pairs(members) do
        if otherId ~= playerId then
            local other = GetPlayerPed(otherId)
            if other ~= 0 and #(GetEntityCoords(other) - here) <= reach and GetPlayerRoutingBucket(otherId) == bucket and RavenHooks.allow("CanBeSeen", playerId, otherId) then
                session.known[member.main.number] = true
                out[#out + 1] = Wire.people.pack({ number = member.main.number, person = named(member.person.name) or "" })
            end
        end
    end
    return out
end

function reads.people(playerId, session, member, player)
    local ids, recent = {}, {}
    local most = rulesOf(session).features.recent and tonumber(Config.Recipients.recent)
    if most and most > 0 then
        for _, account in ipairs(listOf(session, member, player)) do
            if Rights.has(account.access.rights, "history") and not shut(session, account) then
                ids[#ids + 1] = account.id
            end
        end
        if #ids > 0 then
            for i, row in ipairs(Config.DatabaseRecent(ids, member.person.identifier, most)) do
                local number = math.tointeger(row.number)
                session.known[number] = true
                recent[i] = Wire.people.pack({ number = number, person = Members.whose(nil, row.owner, row.person, row.title) or "" })
            end
        end
    end
    return true, nearby(playerId, session), recent, BankFavorites.packed(session, member)
end

--@ A request that fails on its way is answered too, or the window would wait forever
local function guarded(run, ...)
    local result = table.pack(pcall(run, ...))
    if not result[1] then
        Console.error("requests", "%s", tostring(result[2]))
        return false, "database"
    end
    return table.unpack(result, 2, result.n)
end

Config.FrameworkEvent("raven_banking:read", function(playerId, request, what, ...)
    local run = math.type(what) == "integer" and reads[Wire.READ[what]]
    if math.type(request) ~= "integer" or not run then
        return odd(playerId, "read", what)
    end
    local session, member, player = gate(playerId)
    if not session then
        return
    end
    local result = table.pack(guarded(run, playerId, session, member, player, ...))
    if sessions[playerId] ~= session then
        return
    end
    if result[1] then
        return answer(playerId, request, true, table.unpack(result, 2, result.n))
    end
    answer(playerId, request, false, Config.FrameworkMessage(result[2], "error", result[3]))
end)

--@ Moving

--@ What stops a move: a frozen account, the limits of whoever does it, and the limits of the place
---@param sums boolean With what was moved today already. That only says something while nobody else can move anything
---@return string|nil why, any
local function heldBack(session, member, account, action, amount, sums)
    local rule, access = rulesOf(session)[action], account.access
    if not rule then
        return "not_here"
    end
    if action ~= "deposit" then
        if Members.frozen(account, rulesOf(session).features) then
            return "frozen"
        end
        local why, number = Rights.problem(access, amount, sums and access.day and Config.DatabaseTook(account.id, member.person.uid, today()) or 0)
        if why then
            return why, number
        end
    end
    local used = nil
    if sums and rule.day then
        if account.kind == "main" then
            History.flush(true)
        end
        used = Config.DatabaseUsed(account.id, M.KIND[action], session.channel.index, today())
    end
    return Limits.problem(rule, amount, used)
end

--@ The same once more when it is their turn. Others with the same account may have been faster, or somebody took their rights away
local function lastLook(playerId, session, member, number, action, amount)
    return function()
        local player = Config.FrameworkPlayer(playerId)
        if not player then
            return "offline"
        end
        local account, why = mine(session, member, player, number, action)
        if not account then
            return why
        end
        return heldBack(session, member, account, action, amount, true)
    end
end

---@return integer fee
local function price(playerId, session, action, account, amount)
    local fee = Limits.fee(rulesOf(session)[action], amount)
    fee = RavenHooks.ask("Fee", fee, playerId, action, shown(account), amount, fee)
    return type(fee) == "number" and fee == fee and math.tointeger(math.max(0, math.min(AMOUNT_MOST, math.floor(fee)))) or 0
end

--@ Whoever does not see the balance does not learn it from what went wrong either
local function quietly(account, why)
    return why == "no_money" and not Rights.has(account.access.rights, "see") and "ask_owner" or why
end

--@ Tells whoever looks after an account that somebody else took a lot out of it
local function tellTaken(playerId, session, member, account, amount)
    if account.notice == 0 or amount < account.notice or not rulesOf(session).features.notice then
        return
    end
    for _, bossId in ipairs(Members.bosses(account)) do
        if bossId ~= playerId then
            Config.FrameworkNotify(bossId, "taken", "info", named(member.person.name) or "", amount, account.name ~= "" and account.name or book.kind(account.kind).label)
        end
    end
end

function BankDesk.taken(...)
    aside(tellTaken, ...)
end

local function amountOf(playerId, value)
    local amount = Limits.amount(value, AMOUNT_MOST)
    if not amount then
        --@ The window only sends whole numbers from 1. Too much is a mistake a player can make
        if type(value) ~= "number" or value ~= value or value < 1 or value ~= math.floor(value) then
            odd(playerId, "amount", value)
        end
        return nil
    end
    return amount
end

local function infoOf(session, member, kind, fee, note)
    local info = { kind = M.KIND[kind], fee = fee, uid = member.person.uid, note = note, channel = session.channel.index }
    local spot = session.spot
    if spot then
        info.place, info.x, info.y = spot.place.name, spot.coords.x, spot.coords.y
    end
    return info
end

---@param other table|nil the account on the other side
local function log(title, playerId, member, account, amount, fee, more, other)
    local fields = {
        { name = "Account", value = Number.show(account.number, Config.NumberFormat) },
        { name = "Amount", value = Config.Currency .. amount },
    }
    if fee > 0 then
        fields[#fields + 1] = { name = "Fee", value = Config.Currency .. fee }
    end
    for _, field in ipairs(more or {}) do
        fields[#fields + 1] = field
    end
    Config.FrameworkLog(title, ("%s, %s"):format(member.person.name, member.person.identifier), playerId, fields,
        { account = account.number, amount = amount, fee = fee, to = other and other.number, owner = other and other.owner })
end

--@ An own account as the end of a move
local function endOf(member, account)
    if account.kind == "main" then
        return { person = member.person, account = account }
    end
    return { account = account }
end

local function allowed(name, ...)
    local ok, why = RavenHooks.allow(name, ...)
    return ok, why or "refused"
end

local does = {}

--@ Whether a second person has to say yes first. server/approvals.lua takes this over
---@return boolean waits, string|nil why, any
function BankDesk.second()
    return false
end

local function cashMove(action, title)
    return function(playerId, session, member, player, number, value)
        local account, barred = mine(session, member, player, number, action)
        if not account then
            return false, barred
        end
        local amount = amountOf(playerId, value)
        if not amount then
            return false, "bad_amount"
        end
        local held, number_left = heldBack(session, member, account, action, amount, false)
        if held then
            return false, held, number_left
        end
        local fee = price(playerId, session, action, account, amount)
        local ok, reason = allowed("WillMove", playerId, action, shown(account), amount, nil)
        if not ok then
            return false, reason
        end
        if action == "withdraw" then
            local waits, wait, extra = BankDesk.second(playerId, session, member, account, action, amount)
            if waits then
                return false, wait, extra
            end
        end
        local cash, own = { person = member.person, cash = true }, endOf(member, account)
        local from, to = own, cash
        if action == "deposit" then
            from, to = cash, own
        end
        local info = infoOf(session, member, action, fee)
        info.check, info.ref = lastLook(playerId, session, member, number, action, amount), session.approved
        local done, id, pending = Moves.run(from, to, amount, info)
        if not done then
            return false, id == "no_money" and action == "deposit" and "no_cash" or quietly(account, id), pending
        end
        if action == "withdraw" then
            aside(tellTaken, playerId, session, member, account, amount)
        end
        touched(account.id, playerId)
        log(title, playerId, member, account, amount, fee)
        RavenHooks.run("Moved", playerId, action, shown(account), amount, fee, nil)
        return true, id, pending, amount, fee
    end
end

does.deposit = cashMove("deposit", "Deposit")
does.withdraw = cashMove("withdraw", "Withdrawal")

---@param target any What was typed, a sign knows it itself
---@param ref string|nil The same one again does nothing. It never comes from a window
---@param given any How the player confirmed it, see server/confirm.lua
local function transfer(playerId, session, member, player, number, value, target, note, ref, given)
    local came = GetGameTimer()
    local account, barred = mine(session, member, player, number, "transfer")
    if not account then
        return false, barred
    end
    local amount = amountOf(playerId, value)
    if not amount then
        return false, "bad_amount"
    end
    if note ~= nil and type(note) ~= "string" then
        odd(playerId, "note", note)
        return false, "refused"
    end
    local other, wrongly, minutes = nil, "target_gone", nil
    if session.payee then
        other = Accounts.find(session.payee)
    else
        other, wrongly, minutes = targetOf(playerId, session, member, target)
    end
    if not other then
        return false, wrongly, minutes
    end
    if session.sum and session.sum ~= amount then
        odd(playerId, "amount at a sign", amount)
        return false, "bad_amount"
    end
    if other.id == account.id then
        return false, "same_account"
    end
    local held, number_left = heldBack(session, member, account, "transfer", amount, false)
    if held then
        return false, held, number_left
    end
    local fee = price(playerId, session, "transfer", account, amount)
    local ok, reason = allowed("WillMove", playerId, "transfer", shown(account), amount, shown(other))
    if not ok then
        return false, reason
    end
    --@ It was confirmed when a second person was asked. The answer is only what became of that
    local became = not session.approved and BankApprovals.became(ref, member, account, amount, other)
    if became then
        return false, became
    end
    local sure, unsure, how = BankConfirm.passes(playerId, session, member, player, { action = "transfer", account = account, other = other, amount = amount }, given, came)
    if not sure then
        return false, unsure, how
    end
    local text = Wire.text(note, Config.NoteMost)
    local waits, wait, extra = BankDesk.second(playerId, session, member, account, "transfer", amount, other, text, ref)
    if waits then
        return false, wait, extra
    end
    local to = { account = other }
    if other.kind == "main" then
        to.person = other.owner == member.person.identifier and member.person or People.find(other.owner)
        if not to.person then
            return false, "bad_number"
        end
    end
    local info = infoOf(session, member, "transfer", fee, text)
    info.check, info.ref = lastLook(playerId, session, member, number, "transfer", amount), ref
    local done, id, pending = Moves.run(endOf(member, account), to, amount, info)
    if not done then
        return false, quietly(account, id), pending
    end
    aside(tellTaken, playerId, session, member, account, amount)
    touched(account.id, playerId)
    log("Transfer", playerId, member, account, amount, fee, {
        { name = "To", value = ("%s, %s"):format(Number.show(other.number, Config.NumberFormat), other.person or Members.whose(other.kind, other.owner, nil, other.name)) },
    }, other)
    RavenHooks.run("Moved", playerId, "transfer", shown(account), amount, fee, shown(other))
    return true, id, pending, amount, fee
end

function does.transfer(playerId, session, member, player, number, value, target, note, given)
    return transfer(playerId, session, member, player, number, value, target, note, nil, given)
end

---@param kindIndex integer
function does.open(playerId, session, member, player, kindIndex, color, name)
    if not rulesOf(session).open then
        return false, "not_here"
    end
    local kind = math.type(kindIndex) == "integer" and book.kinds[kindIndex]
    if not kind or not kind.create and not kind.jobs or math.type(color) ~= "integer" or not book.colors[color] then
        odd(playerId, "open", kindIndex)
        return false, "refused"
    end
    local create, owner = kind.create or {}, kind.jobs and Rights.jobOwner(player.job or "") or member.person.identifier
    local most = book.opens(kind, rulesOf(session).features, player.job, player.grade)
    if not takes(session, kind.name) or not most or create.require and not Config.FrameworkAllowed(playerId, create.require) then
        return false, "no_access"
    end
    local ok, reason = allowed("WillCreate", playerId, kind.name)
    if not ok then
        return false, reason
    end
    return Locks.run({ "open:" .. owner }, function()
        if most > 0 and Config.DatabaseCountAccounts(owner, kind.name) >= most then
            return false, "kind_most"
        end
        if kind.share and not Members.hasRoom(kind, member.person) then
            return false, "joined_most"
        end
        local cost = create.price
        if cost and not cost.cash then
            local lock = shut(session, member.main)
            if lock then
                return false, lock == "ask" and "pin_first" or "pin_missing"
            elseif Members.frozen(member.main, rulesOf(session).features) then
                return false, "frozen"
            end
        end
        local account = Accounts.add(owner, kind.name, Wire.text(name, Config.NameMost), color, cost and M.PENDING or M.OPEN)
        local pending = nil
        if cost then
            local from = { person = member.person, cash = cost.cash or nil, account = not cost.cash and member.main or nil }
            local done, why, wait = Moves.run(from, { account = account }, 0, infoOf(session, member, "open", cost.count))
            if not done then
                Config.DatabaseDropPending(account.id)
                return false, why == "no_money" and cost.cash and "no_cash" or why
            end
            pending = wait
        end
        if kind.share or kind.jobs then
            Members.log(account, "opened", member.person.uid, nil, nil, account.name)
        end
        if kind.jobs then
            touchedJob(player.job, playerId)
        end
        log("Account opened", playerId, member, account, 0, cost and cost.count or 0)
        RavenHooks.run("Created", playerId, shown(account))
        return true, account.number, pending, 0, cost and cost.count or 0
    end)
end

---@param notice integer|nil Taking out this much or more tells whoever looks after a shared account, 0 is never
---@param goal integer|nil What they save for, 0 is nothing
---@param ask integer|nil Who may ask the owner of a main account for money, a place in Wire.WHO
---@param envelope integer|nil Who may send them envelopes
function does.settings(playerId, session, member, player, number, color, name, notice, goal, ask, envelope)
    if not rulesOf(session).settings then
        return false, "not_here"
    end
    local account, why = mine(session, member, player, number, "settings")
    if not account then
        return false, why
    end
    if notice == nil then
        notice = account.notice
    elseif math.type(notice) ~= "integer" or notice < 0 then
        odd(playerId, "notice", notice)
        return false, "refused"
    elseif notice > AMOUNT_MOST then
        return false, "bad_amount"
    end
    if math.type(color) ~= "integer" or not book.colors[color] then
        odd(playerId, "color", color)
        return false, "refused"
    end
    if goal ~= nil then
        local fits, wrongly = BankGoals.fits(playerId, session, account, goal)
        if not fits then
            return false, wrongly
        end
    end
    if ask ~= nil or envelope ~= nil then
        local fits, wrongly = BankPrivacy.choose(playerId, session, member, account, ask, envelope)
        if not fits then
            return false, wrongly
        end
    end
    if goal ~= nil and goal ~= account.goal then
        BankGoals.save(account, goal)
    end
    account.color, account.name, account.notice = color, Wire.text(name, Config.NameMost) or "", notice
    Config.DatabaseSettings(account.id, account.name, color, notice)
    local kind = book.kind(account.kind)
    if kind.share or kind.jobs or kind.gangs then
        Members.log(account, "settings", member.person.uid, nil, nil, account.name)
        touched(account.id, playerId)
    end
    return true, account.number, nil, 0, 0
end

--@ The answer of a request is kept, so one that is sent twice is not done twice
local function keep(session, request, result)
    session.answers[request] = result
    session.order[#session.order + 1] = request
    if #session.order > ANSWERS then
        session.answers[table.remove(session.order, 1)] = nil
    end
end

--@ What a player reads about a no. Waiting for a second person, or for the player to confirm it, is no mistake
---@return string key, string kind, any
local function saying(why, extra)
    if why == "confirm" then
        return extra.with == "pin" and "confirm_pin" or "confirm", "info"
    end
    return why, why == "approval_asked" and "info" or "error", extra
end

Config.FrameworkEvent("raven_banking:move", function(playerId, request, what, ...)
    local run = math.type(what) == "integer" and does[Wire.DO[what]]
    if math.type(request) ~= "integer" or not run then
        return odd(playerId, "move", what)
    end
    local session = sessions[playerId]
    local before = session and session.answers[request]
    if before then
        return answer(playerId, request, table.unpack(before, 1, before.n))
    end
    local member, player
    session, member, player = gate(playerId)
    if not session then
        return
    end
    local identifier = member.person.identifier
    local other = busy[identifier]
    if other then
        if other.session ~= session or other.request ~= request then
            answer(playerId, request, false, Config.FrameworkMessage("busy", "error"))
        end
        return
    end
    busy[identifier] = { session = session, request = request }
    local result = table.pack(guarded(run, playerId, session, member, player, ...))
    busy[identifier] = nil
    local reply
    if result[1] then
        reply = table.pack(true, table.unpack(result, 2, result.n))
    else
        reply = table.pack(false, Config.FrameworkMessage(saying(result[2], result[3])))
    end
    keep(session, request, reply)
    if sessions[playerId] ~= session then
        --@ The window is gone, the player still wants to know
        if not result[1] then
            Config.FrameworkNotify(playerId, saying(result[2], result[3]))
        end
        --@ Another one may be open already
        aside(refresh, playerId)
        return
    end
    local ok, problem = pcall(refresh, playerId)
    if not ok then
        Console.error("requests", "%s", tostring(problem))
    end
    answer(playerId, request, table.unpack(reply, 1, reply.n))
end)

--@ Money came in from somebody else. What the player reads about it comes from server/changes.lua
Moves.arrived = function(_, identifier, account)
    if account then
        touched(account)
    end
    local player = Config.FrameworkPlayerOf(identifier)
    if not player then
        return
    end
    local playerId = player.source
    if not account and sessions[playerId] and not busy[identifier] then
        aside(refresh, playerId)
    end
end

--@ For the exports. The money is where it belongs already, so nothing that goes wrong here may reach them
function BankDesk.refresh(identifier)
    local player = Config.FrameworkPlayerOf(identifier)
    if player and sessions[player.source] then
        aside(refresh, player.source)
    end
end

--@ Several changes at once are one refresh
function BankDesk.refreshSoon(playerId)
    if sessions[playerId] then
        refreshSoon(playerId)
    end
end

--@ The main account of somebody who is here is kept in memory, so it has to hear about this
function BankDesk.frozen(account, at, reason)
    for _, member in pairs(members) do
        if member.main.id == account.id then
            member.main.frozen, member.main.reason = at, reason
        end
    end
end

function BankDesk.goal(id, goal)
    for _, member in pairs(members) do
        if member.main.id == id then
            member.main.goal = goal
        end
    end
end

--@ An account got a PIN, another one, or none any more. Every ATM asks for it again
function BankDesk.coded(id, coded)
    for _, member in pairs(members) do
        if member.main.id == id then
            member.main.coded = coded
        end
    end
    for _, session in pairs(sessions) do
        if session.unlocked then
            session.unlocked[id] = nil
        end
    end
end

--@ An ATM was taken away while somebody used it
Places.gone = function(place, pointIndex)
    for playerId, session in pairs(sessions) do
        if session.spot and session.spot.place == place and session.spot.point == pointIndex then
            leave(playerId, "refused")
        end
    end
end

--@ What server/sharing.lua and server/closing.lua build on
BankDesk.reads, BankDesk.does, BankDesk.mine, BankDesk.targetOf = reads, does, mine, targetOf
BankDesk.rulesOf, BankDesk.infoOf, BankDesk.allowed, BankDesk.shown = rulesOf, infoOf, allowed, shown
BankDesk.odd, BankDesk.log, BankDesk.touched, BankDesk.today = odd, log, touched, today
--@ And server/remote.lua and server/envelopes.lua
BankDesk.transfer, BankDesk.listOf, BankDesk.heldBack, BankDesk.lastLook = transfer, listOf, heldBack, lastLook
BankDesk.price, BankDesk.endOf, BankDesk.quietly, BankDesk.join = price, endOf, quietly, tryJoin
BankDesk.aside, BankDesk.amountOf, BankDesk.NAMELESS = aside, amountOf, NAMELESS
--@ And server/admin.lua
BankDesk.away = leave

--@ One request of a player that moves money at a time, wherever it comes from
---@return boolean ok, string|any why
function BankDesk.alone(identifier, run, ...)
    if busy[identifier] then
        return false, "busy"
    end
    busy[identifier] = {}
    local result = table.pack(pcall(run, ...))
    busy[identifier] = nil
    if not result[1] then
        error(result[2], 0)
    end
    return table.unpack(result, 2, result.n)
end

function BankDesk.ready()
    return ready
end

function BankDesk.member(playerId)
    return members[playerId]
end

for _, name in ipairs({ "raven_banking:give", "raven_banking:setBalance" }) do
    Config.FrameworkDecoy(name)
end

AddEventHandler(Config.EventRoute.serverPlayerLoaded, function(playerId)
    if ready then
        CreateThread(function()
            tryJoin(playerId)
        end)
    end
end)

--@ Another job or another grade: what they got with the old one is gone at once, also from an open window
AddEventHandler(Config.EventRoute.serverSetJob, function(playerId)
    local member = members[playerId]
    if member then
        aside(function()
            local player = Config.FrameworkPlayer(playerId)
            if player then
                Config.DatabaseUnbind(member.person.uid, Members.who(member.person, player).jobOwner)
                refresh(playerId)
            end
        end)
    end
end)

AddEventHandler(Config.EventRoute.serverSetDuty, function(playerId)
    if sessions[playerId] then
        aside(refresh, playerId)
    end
end)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    local member = members[playerId]
    leave(playerId)
    Main.leave(playerId)
    Places.forget(playerId)
    members[playerId] = nil
    if member then
        Moves.left(member.person)
        People.leave(member.person.identifier)
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and ready then
        History.last()
    end
end)

AddEventHandler("txAdmin:events:serverShuttingDown", function()
    if ready then
        aside(History.flush, true)
    end
end)

--@ Wrong numbers of players who left do not stay forever
CreateThread(function()
    while true do
        Wait(60000)
        local now = os.time()
        for identifier, row in pairs(wrong) do
            if row.untilAt <= now then
                wrong[identifier] = nil
            end
        end
    end
end)

Config.DatabaseReady(function()
    Config.DatabaseCreate()
    Config.DatabaseUpgrade()
    History.start(Config.DatabaseLast())
    local found = Places.start()
    Config.DatabaseDropPending(nil, os.time() + 1)
    Accounts.jobs()
    ready = true
    local points = 0
    for _, place in ipairs(book.places) do
        points = points + #place.points
    end
    Console.loaded(points, found > 0 and ("places, %d of them added in the game"):format(found) or "places")
    for _, playerId in ipairs(GetPlayers()) do
        tryJoin(tonumber(playerId))
    end
    Moves.start()
    BankEnvelopes.start()
    BankPayroll.start()
    BankSchedules.start()
    BankSalaries.start()
    BankGangs.start()
end)
