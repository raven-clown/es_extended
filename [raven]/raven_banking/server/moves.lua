BankMoves = {}

--@ Every change of money goes through here. The rules are in shared/domain/move.lua, the queries in config.database.lua.
--@ An end is one of these:
--@   { person = person, cash = true }       the cash of a player
--@   { person = person, account = main }    their main account
--@   { account = account }                  any other account
--@   nil                                    a script, the money comes from nowhere or is gone

local Moves, M, Locks, History, Main, People, Changes = BankMoves, BankMove, BankLocks, BankHistory, BankMain, BankPeople, BankChanges

local PATIENCE <const> = math.max(60, tonumber(Config.Settle.giveUp) or 900)
local EVERY <const> = math.max(10, tonumber(Config.Settle.every) or 60)
local SAVES <const> = 3
--@ How often a move is looked for that nobody knows was written
local LOOKS <const> = 3
local SMALL_MOST <const> = 32000

--@ Moves somebody works on right now
local running = {}
--@ The ones of them that are finished in the background
local handed = {}
--@ Moves that could not be finished and are tried again: { [id] = times it was not found }
local later = {}
--@ Rows that may be written although nobody could read it, so nobody heard about them yet: { [id of the move] = numbers of the rows }
local untold = {}
--@ Players who came while the database could not say what waits for them: { [uid] = person }
local unread = {}
--@ The numbers of both accounts of a move somebody works on, for the history of the money: { [id of the move] = { from, to } }
local ends = {}
local traceFailed = false
--@ When somebody left: { [uid] = os.time() }. Their row can still be saved for a while after that
local gone = {}

--@ Set by server/main.lua. Runs when money arrived with somebody: move, the owner, and the id of an account of the table
Moves.arrived = nil

local function playerOf(person)
    return Config.FrameworkPlayerOf(person.identifier)
end

local function unmark(person, mark)
    local player = playerOf(person)
    if player then
        local marks = player.marks()
        if M.has(marks, mark) then
            player.mark(M.without(marks, mark))
        end
    end
end

--@ Changes the money of a player and marks them for it, in one go and without waiting. The mark comes first: if anything goes wrong
--@ in between, it goes away again and nothing happened
---@param change string "take" or "give"
---@return boolean ok
local function touch(player, change, cash, amount, mark, reason)
    local marks = mark and player.marks()
    if mark then
        player.mark(M.with(marks, mark))
    end
    local before = player.money(cash)
    local ok, answer = pcall(Main.own, player.source, function()
        return player[change](cash, amount, reason)
    end)
    if ok and answer or player.money(cash) == before + (change == "give" and amount or -amount) then
        return true
    end
    if mark then
        player.mark(marks)
    end
    if not ok then
        Console.error("moves", "the framework could not %s %d for %s: %s", change, amount, player.identifier, tostring(answer))
    end
    return false
end

local function reasonOf(move)
    return "bank " .. M.KINDS[move.kind]
end

--@ What an account got or gave, for the history of the money. Right after the change of a player it is the other half of that, so the
--@ money is in an account and not gone. side is 1 for the account it came from and 2 for the one it goes to
---@param change integer below 0 when it left the account
local function trace(move, side, cash, change, reason)
    local number = ends[move.id] and ends[move.id][side]
    if not number or change == 0 or Config.Trace == false or not Config.FrameworkTrace then
        return
    end
    local ok, problem = pcall(Config.FrameworkTrace, number, cash, change, reason or reasonOf(move))
    if not ok and not traceFailed then
        traceFailed = true
        Console.error("moves", "Config.FrameworkTrace failed, the history of the money misses the accounts: %s", tostring(problem))
    end
end

--@ The numbers of the accounts of a move that was left behind. After it came back both of them are the one of the payer
local function endsOf(move)
    local function numberOf(id)
        local ok, account = pcall(Config.DatabaseAccountOf, id)
        return ok and account and account.number or nil
    end
    if Config.Trace == false or not Config.FrameworkTrace then
        return nil
    end
    return { move.source and numberOf(move.source), move.target and move.target ~= move.source and numberOf(move.target) or nil }
end

--@ Saves the player until their row in the database carries the mark
---@return boolean written
local function saved(person, mark)
    for try = 1, SAVES do
        local player = playerOf(person)
        if player then
            Config.FrameworkSave(player.source)
        end
        local ok, marks = pcall(Config.DatabaseMarks, person.identifier)
        if ok and marks and M.has(marks, mark) then
            return true
        end
        if not player then
            return false
        end
        Wait(400 * try)
    end
    return false
end

local function stateOf(id)
    local ok, row = pcall(Config.DatabaseMove, id)
    return ok, row
end

local function arrived(move, identifier, account)
    if Moves.arrived and identifier and move.amount > 0 then
        local ok, problem = pcall(Moves.arrived, move, identifier, account)
        if not ok then
            Console.error("moves", "%s", tostring(problem))
        end
    end
end

--@ The row of the player says that the money left them: brings it on
---@return table|nil move as it is now, nil when it is not finished
local function bring(move, person, stamps, after)
    --@ Opening an account has only its price
    local rows = move.amount > 0 and { stamps.source, stamps.target } or { stamps.fee }
    untold[move.id] = rows
    Config.DatabaseTaken(move, stamps, after)
    local ok, now = stateOf(move.id)
    if ok and now and now.state == M.BEGUN and move.target and Config.DatabaseReturn(move.id) then
        Console.warning("moves", "the account of move %d is gone, %d go back to %s", move.id, now.amount + now.fee, person.identifier)
        ok, now = stateOf(move.id)
    end
    if not ok or not now or now.state == M.BEGUN then
        return nil
    end
    untold[move.id] = nil
    unmark(person, move.id)
    Changes.rows(rows)
    if move.amount > 0 and now.payee ~= move.payer then
        trace(move, 2, move.payer_cash, -move.fee, "bank fee")
    end
    return now
end

--@ Gives a player what they are owed, in memory
---@return table|nil player, integer|nil after
local function give(move, person)
    local player = playerOf(person)
    if not player then
        return nil
    end
    local mark = M.given(move.id)
    if M.has(player.marks(), mark) then
        return player
    end
    if not touch(player, "give", move.payee_cash, move.amount, mark, reasonOf(move)) then
        Console.error("moves", "%d could not be given to %s, it is tried again (move %d)", move.amount, person.identifier, move.id)
        later[move.id] = 0
        return nil
    end
    trace(move, move.payee == move.payer and 2 or 1, move.payee_cash, -move.amount)
    if not move.payee_cash and move.target then
        History.cut(move.target)
    end
    arrived(move, person.identifier)
    return player, not move.payee_cash and player.money(false) or nil
end

--@ The player has it, now it only has to be written down
local function close(move, person, stamp, after)
    local mark = M.given(move.id)
    if saved(person, mark) then
        untold[move.id] = { stamp }
        Config.DatabaseGiven(move, { target = stamp }, after)
        local ok, now = stateOf(move.id)
        if ok and now and now.state == M.DONE then
            untold[move.id] = nil
            Changes.rows({ stamp })
            return unmark(person, mark)
        end
    end
    later[move.id] = 0
end

--@ Runs work on a move nobody else touches meanwhile. An error leaves the move to the worker
local function alone(id, work, ...)
    running[id] = true
    local result = table.pack(pcall(work, ...))
    if not handed[id] then
        running[id] = nil
    end
    if not result[1] then
        later[id] = 0
        Console.error("moves", "move %d stopped, it is tried again: %s", id, tostring(result[2]))
        return false, "database"
    end
    return table.unpack(result, 2, result.n)
end

--@ Hands over what is owed and finishes it in the background, the player does not wait for that
local function hand(move, person)
    local player, after = give(move, person)
    if not player then
        return
    end
    local stamp = History.stamp()
    handed[move.id] = true
    CreateThread(function()
        local ok, problem = pcall(close, move, person, stamp, after)
        if not ok then
            later[move.id] = 0
            Console.error("moves", "move %d is tried again: %s", move.id, tostring(problem))
        end
        handed[move.id], running[move.id] = nil, nil
    end)
end

--@ A player pays
local function pay(move, from, to)
    local ok, written = pcall(Config.DatabaseBegin, move)
    if not ok then
        later[move.id] = 0
        Console.error("moves", "a payment of %s could not begin: %s", from.person.identifier, tostring(written))
        return false, "database"
    end
    if not written then
        return false, "target_gone"
    end
    local player, whole = playerOf(from.person), move.amount + move.fee
    local took = player and player.money(move.payer_cash) >= whole and touch(player, "take", move.payer_cash, whole, move.id, reasonOf(move))
    if not took then
        if not Config.DatabaseCancel(move.id) then
            later[move.id] = 0
        end
        return false, player and "no_money" or "offline"
    end
    --@ Opening an account has only its price, that is gone
    if move.amount > 0 then
        trace(move, 2, move.payer_cash, whole)
    end
    if move.source then
        History.cut(move.source)
    end
    local stamps, after = { source = History.stamp(), fee = History.stamp() }, not move.payer_cash and player.money(false) or nil
    local now = nil
    if saved(from.person, move.id) then
        stamps.target = History.stamp()
        now = bring(move, from.person, stamps, after)
    end
    if not now then
        later[move.id] = 0
        return true, move.id, true
    end
    if now.state == M.OWED then
        --@ It comes back when the account it was for is gone
        local back = now.payee == from.person.uid
        hand(now, back and from.person or to.person)
        if back then
            return false, "target_gone"
        end
    elseif to and to.account then
        arrived(move, to.account.owner, to.account.id)
    end
    return true, move.id
end

--@ Money of the table, or of a script
local function send(move, to)
    local stamps = { source = History.stamp(), fee = History.stamp(), target = History.stamp() }
    local sent = Config.DatabaseSend(move, stamps)
    local ok, now = stateOf(move.id)
    if not ok or not now then
        if not sent or not ok then
            later[move.id], untold[move.id] = 0, { stamps.source, stamps.target }
            return false, "database"
        end
        return false, "no_money"
    end
    Changes.rows({ stamps.source, stamps.target })
    trace(move, 1, false, -move.fee, "bank fee")
    if not move.source and not move.payee then
        trace(move, 2, false, move.amount)
    elseif not move.target and not move.payee then
        trace(move, 1, false, -move.amount)
    end
    if now.state == M.OWED then
        hand(now, to.person)
    elseif to and to.account then
        arrived(move, to.account.owner, to.account.id)
    end
    return true, move.id
end

--@ Cash and main account of the same player are saved together, that needs nothing more
local function swap(from, to, amount, info)
    local player = playerOf(from.person)
    if not player then
        return false, "offline"
    end
    local fee = info.fee or 0
    if player.money(from.cash == true) < amount + fee then
        return false, "no_money"
    end
    local reason = reasonOf(info)
    if not touch(player, "take", from.cash == true, amount + fee, nil, reason) then
        return false, "refused"
    end
    if not touch(player, "give", to.cash == true, amount, nil, reason) then
        if not touch(player, "give", from.cash == true, amount + fee, nil, reason .. " undone") then
            Console.error("moves", "%d could not go back to %s", amount + fee, player.identifier)
        end
        return false, "refused"
    end
    local after = player.money(false)
    local function row(kind, value, left)
        return History.add((from.account or to.account).id, {
            kind = kind, amount = value, after = left, uid = info.uid, channel = info.channel, place = info.place, x = info.x, y = info.y, note = info.note,
        })
    end
    local id = row(info.kind, from.account and -amount or amount, from.account and after + fee or after)
    if from.account and fee > 0 then
        row(M.KIND.fee, -fee, after)
    end
    Main.changed(player.source, {
        id = id, kind = info.kind, amount = from.account and -amount or amount, after = after, fee = from.account and fee or 0, note = info.note or "", uid = info.uid,
    })
    return true, History.stamp()
end

--@ The same reference again does nothing and answers like the first time
---@param own boolean|nil It only counts for the one who made it
---@return table|boolean|nil move false when it stood for something else, nil when there was nothing
local function again(ref, move, own)
    local before = Config.DatabaseMoveOf(ref)
    if not before then
        return nil
    end
    local same = before.amount == move.amount and before.source == move.source and before.target == move.target and before.kind == move.kind and (not own or before.uid == move.uid)
    return same and before or false
end

--@ Whether the money of a move left for sure. One that is only begun can still be taken back, so what the payer carries counts
function Moves.took(move)
    if move.state ~= M.BEGUN then
        return true
    end
    local person = People.of(move.payer)
    local player = person and playerOf(person)
    return player ~= nil and M.has(player.marks(), move.id)
end

local function small(value)
    return math.max(-SMALL_MOST, math.min(SMALL_MOST, math.floor(tonumber(value) or 0)))
end

--@ What a reference did. A payment that stopped before the money left is taken back first, then there is nothing and it can be made again
---@return table|nil move
function Moves.of(ref)
    local move = Config.DatabaseMoveOf(ref)
    if move and move.state == M.BEGUN and not running[move.id] then
        Moves.settle(move.id)
        return Config.DatabaseMoveOf(ref)
    end
    return move
end

---@param from table|nil
---@param to table|nil
---@param amount integer
---@param info table { kind, fee, uid = who did it, channel, place, x, y, note, ref, own = true when the ref is nobody else's, whole = true closes the account it comes from,
--@   held = true when whoever calls has the locks of the accounts already,
--@   check = asked once nobody else can touch the accounts any more, what it answers stops the move and comes back }
---@return boolean ok, string|integer why A key of config.locale.lua, or the number of the move
---@return boolean|integer|nil pending The money left, but it is not sure yet that it arrived. After false what belongs to why
function Moves.run(from, to, amount, info)
    local function stopped()
        if info.check then
            return info.check()
        end
    end
    if from and from.person and to and to.person and from.person.uid == to.person.uid then
        local why, extra = stopped()
        if why then
            return false, why, extra
        end
        return swap(from, to, amount, info)
    end
    local keys = {}
    for _, side in pairs({ from = from, to = to }) do
        --@ The accounts of the bank itself are used by everybody at once. Nothing is counted there, and the database looks at the balance
        if side.account and not side.person and not side.account.held and not info.held then
            keys[#keys + 1] = "account:" .. side.account.id
        end
    end
    if info.ref then
        keys[#keys + 1] = "ref:" .. info.ref
    end
    local function run()
        local why, extra = stopped()
        if why then
            return false, why, extra
        end
        local move = {
            kind = info.kind, amount = amount, fee = info.fee or 0, uid = info.uid, channel = info.channel, place = info.place, x = small(info.x), y = small(info.y),
            note = info.note, ref = info.ref, whole = info.whole,
            source = from and from.account and from.account.id, target = to and to.account and to.account.id,
            payer = from and from.person and from.person.uid, payer_cash = from ~= nil and from.cash == true,
            payee = to and to.person and to.person.uid, payee_cash = to ~= nil and to.cash == true,
        }
        if info.ref then
            local ok, before = pcall(again, info.ref, move, info.own)
            if not ok then
                return false, "database"
            elseif before and before.state == M.BEGUN then
                return nil, before
            elseif before then
                return true, before.id
            elseif before == false then
                return false, "ref_used"
            end
        end
        if move.payer and not playerOf(from.person) then
            return false, "offline"
        end
        move.id = History.stamp()
        ends[move.id] = { from and from.account and from.account.number, to and to.account and to.account.number }
        local result = table.pack(alone(move.id, move.payer and pay or send, move, move.payer and from or to, to))
        ends[move.id] = nil
        return table.unpack(result, 1, result.n)
    end
    local ok, id, pending = Locks.run(keys, run)
    if ok == nil then
        --@ Without the locks, bringing it on needs them itself
        Moves.settle(id.id)
        ok, id, pending = Locks.run(keys, run)
    end
    if ok == nil then
        if Moves.took(id) then
            return true, id.id, true
        end
        return false, "database"
    end
    return ok, id, pending
end

local function sweep(uid, mark)
    local person = People.of(uid)
    if person then
        unmark(person, mark)
    end
end

--@ Looks at a move that is not finished and does the next step
local function step(id)
    local ok, move = stateOf(id)
    if not ok then
        later[id] = later[id] or 0
        return
    end
    if not move then
        later[id] = later[id] and later[id] < LOOKS and later[id] + 1 or nil
        untold[id] = later[id] and untold[id]
        return
    end
    later[id] = nil
    if untold[id] and move.state ~= M.BEGUN then
        Changes.rows(untold[id])
        untold[id] = nil
    end
    --@ Somebody else finished it, or nobody could read that it is finished
    if move.state ~= M.BEGUN and move.payer then
        sweep(move.payer, id)
    end
    if move.state ~= M.OWED and move.payee then
        sweep(move.payee, M.given(id))
    end
    if move.state ~= M.BEGUN and move.state ~= M.OWED then
        return
    end
    local person = People.of(move.state == M.BEGUN and move.payer or move.payee)
    if not person then
        return
    end
    ends[id] = endsOf(move)
    --@ Before their row is read, or it could be saved in between
    if Config.FrameworkLeaving(person.identifier) then
        gone[person.uid] = os.time()
        later[id] = 0
        return
    end
    local player = playerOf(person)
    local marks = player and player.marks() or Config.DatabaseMarks(person.identifier) or {}
    local since = math.max(M.at(id), gone[person.uid] or 0)
    local what = M.next(id, move.state, { here = player ~= nil, marks = marks }, os.time() - since, PATIENCE)
    if what == "cancel" then
        if not Config.DatabaseCancel(id) then
            later[id] = 0
        end
    elseif what == "credit" then
        local now = saved(person, id) and Locks.run(move.target and { "account:" .. move.target } or {}, bring, move, person,
            { source = History.stamp(), fee = History.stamp(), target = History.stamp() }, nil)
        if not now then
            later[id] = 0
        elseif now.state == M.OWED then
            hand(now, People.of(now.payee))
        end
    elseif what == "give" or what == "close" and player then
        hand(move, person)
    elseif what == "close" then
        close(move, person, History.stamp(), nil)
    end
end

--@ Goes on with a move that was left behind. Does nothing while somebody works on it
function Moves.settle(id)
    if not running[id] then
        alone(id, step, id)
        ends[id] = nil
    end
end

function Moves.left(person)
    gone[person.uid] = os.time()
end

--@ A player came: finishes what waits for them and takes away marks nobody needs any more
function Moves.join(person)
    local player = playerOf(person)
    if not player then
        return
    end
    unread[person.uid] = person
    --@ In this order. A mark that is there now has its move in the table already
    local marks = player.marks()
    local waiting, needed = Config.DatabaseUnfinishedOf(person.uid), {}
    for _, id in ipairs(waiting) do
        needed[id] = true
        Moves.settle(id)
    end
    for _, mark in ipairs(marks) do
        local id = math.abs(mark)
        if running[id] then
            later[id] = 0
        elseif not needed[id] then
            unmark(person, mark)
        end
    end
    unread[person.uid] = nil
end

--@ Everything that was left behind
function Moves.work()
    local came = {}
    for _, person in pairs(unread) do
        came[#came + 1] = person
    end
    for _, person in ipairs(came) do
        unread[person.uid] = nil
        local ok, problem = pcall(Moves.join, person)
        if not ok then
            Console.error("moves", "what waits for %s could not be read, it is tried again: %s", person.identifier, tostring(problem))
        end
    end
    for uid, at in pairs(gone) do
        if os.time() - at > PATIENCE then
            gone[uid] = nil
        end
    end
    local ids, seen = Config.DatabaseUnfinished(M.from(os.time() - 30), 200), {}
    for _, id in ipairs(ids) do
        seen[id] = true
    end
    for id in pairs(later) do
        if not seen[id] then
            ids[#ids + 1] = id
        end
    end
    for _, id in ipairs(ids) do
        Moves.settle(id)
    end
    return #ids
end

function Moves.start()
    CreateThread(function()
        while true do
            local ok, problem = pcall(Moves.work)
            if not ok then
                Console.error("moves", "unfinished moves could not be read, they are tried again: %s", tostring(problem))
            end
            Wait(EVERY * 1000)
        end
    end)
end

return Moves
