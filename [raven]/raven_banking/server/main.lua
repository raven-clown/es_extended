local Accounts, Moves, Places, People, Main, History = BankAccounts, BankMoves, BankPlaces, BankPeople, BankMain, BankHistory
local M, Limits, Number, Wire, Locks = BankMove, BankLimits, BankNumber, BankWire, BankLocks
local book <const> = Accounts.book

local AMOUNT_MOST <const> = tonumber(Config.AmountMost) or 1000000000
local PAGE <const> = math.max(5, math.min(100, tonumber(Config.History.page) or 30))
local ANSWERS <const> = 8

BankDesk = {}

--@ Everybody with a character whose main account is known: { person, main = account }
local members = {}
--@ Who has the window open: { spot, channel, answers, order }
local sessions = {}
--@ Whose move is running right now, by identifier and not by window: closing it and opening it again does not start a second one
local busy = {}
--@ Wrong numbers by identifier, so joining again does not start over: { count, untilAt }
local wrong = {}
local ready = false

local function shown(account)
    return { id = account.id, number = account.number, kind = account.kind, owner = account.owner, name = account.name, balance = Accounts.balance(account) or 0 }
end

local function named(name)
    return Config.Recipients.fullName and name or Wire.short(name)
end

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
        --@ They may have left while the database answered
        local now = Config.FrameworkPlayer(playerId)
        if not now or now.identifier ~= player.identifier then
            People.leave(player.identifier)
            return nil
        end
        member = { person = person, main = main }
        members[playerId] = member
        Main.join(playerId, main.id, now.money(false))
        Moves.join(person)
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

--@ The accounts the player can use here, with what they have right now
local function listOf(session, member, player)
    local out = {}
    for _, account in ipairs(Accounts.of(member.person.identifier)) do
        if takes(session, account.kind) then
            if account.kind == "main" then
                account.balance = player.money(false)
            end
            out[#out + 1] = account
        end
    end
    return out
end

local function packed(list)
    local out = {}
    for i, account in ipairs(list) do
        out[i] = Wire.accounts.pack({
            number = account.number, kind = book.kind(account.kind).index, color = account.color, balance = account.balance, name = account.name,
        })
    end
    return out
end

--@ The window shows what there is now
local function refresh(playerId)
    local session, member, player = sessions[playerId], members[playerId], Config.FrameworkPlayer(playerId)
    if session and member and player then
        TriggerClientEvent("raven_banking:accounts", playerId, packed(listOf(session, member, player)), player.money(true))
    end
end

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
    local session = { spot = spot, channel = channel, rules = channel.rules, answers = {}, order = {} }
    local ok, accounts = pcall(listOf, session, member, player)
    if not ok then
        Console.error("open", "%s", tostring(accounts))
        return "database"
    end
    if #accounts == 0 then
        return "not_yours"
    end
    sessions[playerId] = session
    TriggerClientEvent("raven_banking:show", playerId, spot and spot.place.index or 0, spot and spot.point or 0, channel.index, packed(accounts), player.money(true))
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
end, nil, true)

--@ For other scripts and the exports: a channel without a place, so nobody has to stand anywhere
function BankDesk.open(playerId, channelName)
    local channel = book.channel(channelName or "branch")
    if not channel then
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
    if why then
        leave(playerId, why, number)
        return nil
    end
    return session, member, player
end

local function answer(playerId, request, ok, ...)
    TriggerClientEvent("raven_banking:answer", playerId, request, ok, ...)
end

--@ An account of the player by its number, for reading and moving
local function mine(session, member, number)
    if math.type(number) ~= "integer" then
        return nil
    end
    local account = number == member.main.number and member.main or Accounts.find(number)
    if not account or account.owner ~= member.person.identifier or not takes(session, account.kind) or not book.kind(account.kind) then
        return nil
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

--@ Which rows, and the days of the graph with the first page
function reads.history(playerId, session, member, _, number, before)
    if not rulesOf(session).history then
        return false, "not_here"
    end
    local account = mine(session, member, number)
    if not account then
        return false, "not_yours"
    end
    if before ~= nil and (math.type(before) ~= "integer" or before < 1) then
        odd(playerId, "history before", before)
        return false, "refused"
    end
    if account.kind == "main" then
        History.flush(true)
    end
    local rows, uid, newest = {}, member.person.uid, nil
    for i, row in ipairs(Config.DatabaseHistory(account.id, before, PAGE)) do
        newest = newest or math.tointeger(row.id)
        local place = book.place(row.place)
        rows[i] = Wire.history.pack({
            id = math.tointeger(row.id), kind = math.tointeger(row.kind), amount = math.tointeger(row.amount), after = row.after and math.tointeger(row.after),
            channel = math.tointeger(row.channel), place = place and place.index or 0, x = math.tointeger(row.x), y = math.tointeger(row.y),
            who = row.uid and (math.tointeger(row.uid) == uid and 0 or named(row.who) or "") or nil,
            other = row.number and math.tointeger(row.number), person = row.owner and row.owner ~= member.person.identifier and named(row.person) or nil,
            note = row.note ~= "" and row.note or nil,
        })
    end
    if before then
        return true, rows, #rows == PAGE
    end
    return true, rows, #rows == PAGE, graphOf(account, newest)
end

--@ Who a number belongs to, before anything is sent
function reads.number(playerId, _, member, _, number)
    local left, minutes = numbersLeft(member.person.identifier)
    if not left then
        return false, "wrong_numbers", minutes
    end
    local whole = Number.read(number)
    local account = whole and Accounts.find(whole)
    if not account then
        wrongNumber(playerId, member.person.identifier)
        return false, "bad_number"
    end
    if account.owner == member.person.identifier then
        return true, account.number, account.name, book.kind(account.kind) and book.kind(account.kind).index or 0
    end
    return true, account.number, named(account.person) or ""
end

local function nearby(playerId)
    local out, reach = {}, tonumber(Config.Recipients.nearby)
    local ped = GetPlayerPed(playerId)
    if not reach or ped == 0 then
        return out
    end
    local here, bucket = GetEntityCoords(ped), GetPlayerRoutingBucket(playerId)
    for otherId, member in pairs(members) do
        if otherId ~= playerId then
            local other = GetPlayerPed(otherId)
            if other ~= 0 and #(GetEntityCoords(other) - here) <= reach and GetPlayerRoutingBucket(otherId) == bucket and RavenHooks.allow("CanBeSeen", playerId, otherId) then
                out[#out + 1] = Wire.people.pack({ number = member.main.number, person = named(member.person.name) or "" })
            end
        end
    end
    return out
end

function reads.people(playerId, session, member)
    local ids, recent = {}, {}
    local most = tonumber(Config.Recipients.recent)
    if most and most > 0 then
        for _, account in ipairs(Accounts.of(member.person.identifier)) do
            if takes(session, account.kind) then
                ids[#ids + 1] = account.id
            end
        end
        if #ids > 0 then
            for i, row in ipairs(Config.DatabaseRecent(ids, member.person.identifier, most)) do
                recent[i] = Wire.people.pack({ number = math.tointeger(row.number), person = named(row.person) or "" })
            end
        end
    end
    return true, nearby(playerId), recent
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

--@ Whether the amount and the limits of the place let it through
---@return integer|nil fee, string|nil why, any
local function price(playerId, session, action, account, amount)
    local rule = rulesOf(session)[action]
    if not rule then
        return nil, "not_here"
    end
    local used = nil
    if rule.day then
        if account.kind == "main" then
            History.flush(true)
        end
        used = Config.DatabaseUsed(account.id, M.KIND[action], session.channel.index, today())
    end
    local why, number = Limits.problem(rule, amount, used)
    if why then
        return nil, why, number
    end
    local fee = Limits.fee(rule, amount)
    fee = RavenHooks.ask("Fee", fee, playerId, action, shown(account), amount, fee)
    fee = type(fee) == "number" and fee == fee and math.tointeger(math.max(0, math.min(AMOUNT_MOST, math.floor(fee)))) or 0
    return fee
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
    if session.spot then
        info.place, info.x, info.y = session.spot.place.name, session.spot.coords.x, session.spot.coords.y
    end
    return info
end

local function log(title, playerId, member, account, amount, fee, more)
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
    Config.FrameworkLog(title, ("%s, %s"):format(member.person.name, member.person.identifier), playerId, fields, { account = account.number, amount = amount, fee = fee })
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

local function cashMove(action, title)
    return function(playerId, session, member, _, number, value)
        local account = mine(session, member, number)
        if not account then
            return false, "not_yours"
        end
        local amount = amountOf(playerId, value)
        if not amount then
            return false, "bad_amount"
        end
        local fee, why, extra = price(playerId, session, action, account, amount)
        if not fee then
            return false, why, extra
        end
        local ok, reason = allowed("WillMove", playerId, action, shown(account), amount, nil)
        if not ok then
            return false, reason
        end
        local cash, own = { person = member.person, cash = true }, endOf(member, account)
        local from, to = own, cash
        if action == "deposit" then
            from, to = cash, own
        end
        local done, id, pending = Moves.run(from, to, amount, infoOf(session, member, action, fee))
        if not done then
            return false, id == "no_money" and action == "deposit" and "no_cash" or id
        end
        log(title, playerId, member, account, amount, fee)
        RavenHooks.run("Moved", playerId, action, shown(account), amount, fee, nil)
        return true, id, pending, amount, fee
    end
end

does.deposit = cashMove("deposit", "Deposit")
does.withdraw = cashMove("withdraw", "Withdrawal")

function does.transfer(playerId, session, member, _, number, value, target, note)
    local account = mine(session, member, number)
    if not account then
        return false, "not_yours"
    end
    local amount = amountOf(playerId, value)
    if not amount then
        return false, "bad_amount"
    end
    if note ~= nil and type(note) ~= "string" then
        odd(playerId, "note", note)
        return false, "refused"
    end
    local left, minutes = numbersLeft(member.person.identifier)
    if not left then
        return false, "wrong_numbers", minutes
    end
    local whole = Number.read(target)
    local other = whole and Accounts.find(whole)
    if not other then
        wrongNumber(playerId, member.person.identifier)
        return false, "bad_number"
    end
    if other.id == account.id then
        return false, "same_account"
    end
    local fee, why, extra = price(playerId, session, "transfer", account, amount)
    if not fee then
        return false, why, extra
    end
    local ok, reason = allowed("WillMove", playerId, "transfer", shown(account), amount, shown(other))
    if not ok then
        return false, reason
    end
    local to = { account = other }
    if other.kind == "main" then
        to.person = other.owner == member.person.identifier and member.person or People.find(other.owner)
        if not to.person then
            return false, "bad_number"
        end
    end
    local done, id, pending = Moves.run(endOf(member, account), to, amount, infoOf(session, member, "transfer", fee, Wire.text(note, Config.NoteMost)))
    if not done then
        return false, id
    end
    log("Transfer", playerId, member, account, amount, fee, {
        { name = "To", value = ("%s, %s"):format(Number.show(other.number, Config.NumberFormat), other.person or "") },
    })
    RavenHooks.run("Moved", playerId, "transfer", shown(account), amount, fee, shown(other))
    return true, id, pending, amount, fee
end

---@param kindIndex integer
function does.open(playerId, session, member, player, kindIndex, color, name)
    if not rulesOf(session).open then
        return false, "not_here"
    end
    local kind = math.type(kindIndex) == "integer" and book.kinds[kindIndex]
    if not kind or not kind.create or math.type(color) ~= "integer" or not book.colors[color] then
        odd(playerId, "open", kindIndex)
        return false, "refused"
    end
    local create, identifier = kind.create, member.person.identifier
    if not takes(session, kind.name) or not RavenThings.jobOk(create.jobs, player.job, player.grade)
        or create.require and not Config.FrameworkAllowed(playerId, create.require) then
        return false, "no_access"
    end
    local ok, reason = allowed("WillCreate", playerId, kind.name)
    if not ok then
        return false, reason
    end
    return Locks.run({ "open:" .. identifier }, function()
        if create.most > 0 and Config.DatabaseCountAccounts(identifier, kind.name) >= create.most then
            return false, "kind_most"
        end
        local cost = create.price
        local account = Accounts.add(identifier, kind.name, Wire.text(name, Config.NameMost), color, cost and M.PENDING or M.OPEN)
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
        log("Account opened", playerId, member, account, 0, cost and cost.count or 0)
        RavenHooks.run("Created", playerId, shown(account))
        return true, account.number, pending, 0, cost and cost.count or 0
    end)
end

function does.close(playerId, session, member, _, number)
    if not rulesOf(session).close then
        return false, "not_here"
    end
    local account = mine(session, member, number)
    if not account then
        return false, "not_yours"
    end
    if account.kind == "main" then
        return false, "account_main"
    end
    local ok, reason = allowed("WillClose", playerId, shown(account))
    if not ok then
        return false, reason
    end
    local rest = account.balance
    if rest > 0 then
        local info = infoOf(session, member, "close", 0)
        info.whole = true
        local done, why = Moves.run({ account = account }, { person = member.person, account = member.main }, rest, info)
        if not done then
            --@ More came in, or something is still on its way to it
            return false, why == "no_money" and "account_busy" or why
        end
    elseif not Config.DatabaseClose(account.id) then
        return false, "account_busy"
    end
    log("Account closed", playerId, member, account, rest, 0)
    RavenHooks.run("ClosedAccount", playerId, shown(account))
    return true, account.number, nil, rest, 0
end

function does.settings(playerId, session, member, _, number, color, name)
    if not rulesOf(session).settings then
        return false, "not_here"
    end
    local account = mine(session, member, number)
    if not account then
        return false, "not_yours"
    end
    if math.type(color) ~= "integer" or not book.colors[color] then
        odd(playerId, "color", color)
        return false, "refused"
    end
    Config.DatabaseSettings(account.id, Wire.text(name, Config.NameMost) or "", color)
    account.color = color
    account.name = Wire.text(name, Config.NameMost) or ""
    if account.id == member.main.id then
        member.main.color, member.main.name = account.color, account.name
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
        reply = table.pack(false, Config.FrameworkMessage(result[2], "error", result[3]))
    end
    keep(session, request, reply)
    if sessions[playerId] ~= session then
        --@ The window is gone, the player still wants to know
        if not result[1] then
            Config.FrameworkNotify(playerId, result[2], "error", result[3])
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

local function received(playerId, move)
    local from = move.uid and People.of(move.uid)
    if from and from.name ~= "" then
        Config.FrameworkNotify(playerId, "received", "success", move.amount, named(from.name))
    else
        Config.FrameworkNotify(playerId, "received_nameless", "success", move.amount)
    end
end

--@ Money came in from somebody else
Moves.arrived = function(move, identifier)
    local player = Config.FrameworkPlayerOf(identifier)
    if not player then
        return
    end
    local playerId = player.source
    if move.uid ~= (members[playerId] and members[playerId].person.uid) and not move.payee_cash then
        aside(received, playerId, move)
    end
    if sessions[playerId] and not busy[identifier] then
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
    History.start(Config.DatabaseLast())
    local found = Places.start()
    Config.DatabaseDropPending(nil, os.time() + 1)
    ready = true
    local points = 0
    for _, place in ipairs(book.places) do
        points = points + #place.points
    end
    Console.loaded(points, found > 0 and ("places, %d of them from /%s"):format(found, Config.ScanCommand or "bankscan") or "places")
    for _, playerId in ipairs(GetPlayers()) do
        tryJoin(tonumber(playerId))
    end
    Moves.start()
end)
