BankRemote = {}

--@ The bank without its window: what a phone or another script asks for a player. The same rights, limits and hooks hold as at an ATM,
--@ with the rules of the channel it names

local Remote, Accounts, Desk, Members, Changes, Places, History, Moves = BankRemote, BankAccounts, BankDesk, BankMembers, BankChanges, BankPlaces, BankHistory, BankMoves
local M, Number, Rights, Envelope = BankMove, BankNumber, BankRights, BankEnvelope
local book <const> = Accounts.book

local PHONE <const> = "phone"
local REF_MOST <const> = 80
local ROWS_MOST <const> = 200

--@ What a window would keep, by player and channel: { [playerId] = { [channel] = session } }
local sessions = {}

--@ run gets the name of the resource that called first, it is only known until something waits.
--@ An error in here never reaches the script that called, it gets false and "database"
function Remote.export(name, run)
    exports(name, function(...)
        local caller = GetInvokingResource() or GetCurrentResourceName()
        if not Desk.ready() then
            return false, "not_ready"
        end
        local result = table.pack(pcall(run, caller, ...))
        if not result[1] then
            Console.error("exports", "%s for %s: %s", name, caller, tostring(result[2]))
            return false, "database"
        end
        return table.unpack(result, 2, result.n)
    end)
end
local open <const> = Remote.export

--@ What belongs to one call that may come twice
---@return string|nil ref, boolean ok
function Remote.refOf(caller, ref)
    if ref == nil then
        return nil, true
    end
    ref = tostring(ref)
    if ref == "" or #ref > REF_MOST then
        return nil, false
    end
    return ("%s:%s"):format(caller, ref):sub(1, 128), true
end

local function channelOf(name)
    local channel = book.channel(name or PHONE)
    return channel and channel.screen ~= "sign" and channel or nil
end

---@return table|nil session, string|table why or member, table|nil player
function Remote.enter(playerId, channelName)
    local channel = channelOf(channelName)
    if not channel then
        return nil, "not_here"
    end
    local member = playerId and Desk.join(playerId)
    local player = member and Config.FrameworkPlayer(playerId)
    if not player then
        return nil, "not_ready"
    end
    local mine = sessions[playerId] or {}
    sessions[playerId] = mine
    mine[channel.name] = mine[channel.name] or { channel = channel, rules = channel.rules, answers = {}, order = {}, has = {}, known = {}, script = true }
    return mine[channel.name], member, player
end

local function numberOf(value)
    local account = type(value) == "string" and value:find(":", 1, true) and Accounts.read(value) or nil
    return account and account.number or Number.read(value)
end

--@ The id of an account, closed ones too, for comparing with what was done before
---@return integer|nil
function Remote.idOf(value)
    if type(value) == "string" and value:find(":", 1, true) then
        local account = Accounts.read(value)
        return account and account.id
    end
    local number = Number.read(value)
    local row = number and Config.DatabaseNumber(number)
    return row and math.tointeger(row.id) or nil
end
local idOf <const> = Remote.idOf

local function rule(raw)
    return raw and { most = raw.most, least = raw.least, day = raw.day, fee = raw.fee and { flat = raw.fee.flat, percent = raw.fee.percent } } or false
end

--@ What a script needs to draw its own window: { currency, format, note, name, amount, transfer = { most, least, day, fee } | false, history,
--@ features = { envelope = { most, shares, day, hours, random, own, now = whether it is their season } | false, slip = true | false, ... } }
open("getInfo", function(_, channelName)
    local channel = channelOf(channelName)
    local rules, features = channel and channel.rules, {}
    for name, value in pairs(rules and rules.features or {}) do
        local out = value and next(value) ~= nil and {} or value ~= false
        for option, entry in pairs(type(out) == "table" and value or {}) do
            out[option] = entry
        end
        features[name] = out
    end
    --@ The window of staff is nothing a player gets at
    features.admin, features.salary, features.slipItem = nil, nil, nil
    if features.privacy and not BankPrivacy.on() then
        features.privacy = false
    end
    if features.envelope then
        features.envelope.now = Envelope.inSeason(features.envelope.dates, os.time())
    end
    return {
        currency = Config.Currency, format = Config.NumberFormat, note = Config.NoteMost, name = Config.NameMost, amount = Config.AmountMost,
        transfer = rules and rule(rules.transfer) or false, history = rules and rules.history or false, features = features,
    }
end)

--@ Every account the player gets at in the channel, for getAccounts
function Remote.accounts(playerId, channelName)
    local session, member, player = Remote.enter(playerId, channelName)
    if not session then
        return {}
    end
    local out = {}
    for i, account in ipairs(Desk.listOf(session, member, player)) do
        local kind, access, rights = book.kind(account.kind), account.access, {}
        for _, name in ipairs(Rights.names(access.rights)) do
            rights[name] = true
        end
        session.known[account.number] = true
        out[i] = {
            id = account.id, number = account.number, kind = account.kind, owner = account.owner, name = account.name, balance = rights.see and account.balance or nil,
            label = (kind.jobs or kind.gangs) and Members.whose(account.kind, account.owner, account.person) or kind.label, color = book.colors[account.color] and book.colors[account.color].hex,
            role = access.role, rights = rights, bill = Rights.pays(access) or nil, once = access.once, day = access.day, frozen = Members.frozen(account, session.rules.features) and account.reason or nil,
            person = access.role ~= "owner" and Members.whose(account.kind, account.owner, account.person) or nil,
            goal = rights.see and BankGoals.of(session.rules.features, account) or nil,
        }
    end
    return out
end

--@ Rows of the history for others to read
---@param reader string|nil The identifier of whoever reads
---@param own integer|nil Only the rows of this uid
---@param blind boolean|nil Without the balance
function Remote.rows(account, options, reader, own, blind)
    if account.kind == "main" then
        History.flush(true)
    end
    local out, count = {}, math.tointeger(tonumber(options.count)) or 30
    for i, row in ipairs(Config.DatabaseHistory(account.id, math.tointeger(tonumber(options.before)), math.max(1, math.min(ROWS_MOST, count)), own)) do
        local id, place, channel = math.tointeger(row.id), book.place(row.place), book.channels[math.tointeger(row.channel)]
        row.kind, row.amount = math.tointeger(row.kind), math.tointeger(row.amount)
        out[i] = {
            id = id, at = M.at(id), kind = M.KINDS[row.kind], amount = row.amount, after = not blind and row.after and math.tointeger(row.after) or nil,
            note = row.note, number = Changes.number(row), person = Changes.person(row, reader), who = row.who and row.who ~= "" and Members.named(row.who) or nil,
            channel = channel and channel.name, place = place and place.label or channel and channel.label,
        }
    end
    return out
end

--@ What a player may read, for getHistory. Without the right they get what they did themselves
function Remote.history(playerId, account, options)
    local session, member, player = Remote.enter(playerId, options.channel)
    if not session then
        return false, member
    end
    if not session.rules.history then
        return false, "not_here"
    end
    local found, why = Desk.mine(session, member, player, numberOf(account))
    if not found then
        return false, why
    end
    local rights = found.access.rights
    return Remote.rows(found, options, member.person.identifier, not Rights.has(rights, "history") and member.person.uid or nil, not Rights.has(rights, "see"))
end

--@ Who got the last transfers of a player: { { number, person }, ... }
open("getRecent", function(_, playerId, channelName)
    local session, member, player = Remote.enter(tonumber(playerId), channelName)
    if not session then
        return {}
    end
    local _, _, recent = Desk.reads.people(tonumber(playerId), session, member, player)
    local out = {}
    for i, row in ipairs(BankWire.people.unpackAll(recent)) do
        out[i] = { number = row.number, person = row.person }
    end
    return out
end)

--@ The account money should go to. A number and an id are what the player typed, everything else comes from the script itself
---@return integer|nil number, string why or person, any
local function find(playerId, session, member, player, to)
    if type(to) == "table" then
        local ok, number, person = Desk.reads.player(playerId, session, member, player, math.tointeger(tonumber(to.id)) or 0)
        return ok and number or nil, ok and person or number, person
    end
    local trusted = type(to) == "string" and to:find(":", 1, true) and Accounts.read(to)
    if trusted then
        session.known[trusted.number] = session.known[trusted.number] or true
    elseif type(to) == "string" and to:find(":", 1, true) then
        return nil, "bad_number"
    end
    local ok, number, person = Desk.reads.number(playerId, session, member, player, trusted and trusted.number or to)
    return ok and number or nil, ok and person or number, person
end

--@ At a sign everything is like at the sign itself: its account, its amount, its rules, and the accounts it takes
---@param sign boolean|string true is the closest one, or the place of getSign
---@return table|nil session, string|table why or account
local function atSign(playerId, session, sign)
    local place, coords = Places.sign(playerId, type(sign) == "string" and sign or nil)
    local account = place and Accounts.read(place.pays)
    if not account then
        return nil, "too_far"
    end
    local spot = { place = place, coords = coords, radius = place.rules.features.signs.reach }
    return setmetatable({
        payee = account.number, sum = place.amount, spot = spot, channel = place.channel, rules = place.rules, sure = session.rules.features.confirm ~= false,
    }, { __index = session }), account
end

--@ Who gets the money, before it is sent. Wrong numbers and ids count, and too many of them close this for a while
---@param to string|integer|table The number of an account, "main:<identifier>", "job:police", or { id = 12 } for the id of a player
---@param options table|nil { from = number, amount, channel, sign = place of getSign, or true for the closest one }. With from and amount the fee comes too
---@return table|false found { number, person, own = one of their own, fee }, string|nil why, any
open("lookup", function(_, playerId, to, options)
    playerId, options = tonumber(playerId), type(options) == "table" and options or {}
    local session, member, player = Remote.enter(playerId, options.channel)
    if not session then
        return false, member
    end
    local number, person, extra
    if options.sign then
        local there, account = atSign(playerId, session, options.sign)
        if not there then
            return false, account
        end
        session, number, person = there, account.number, Members.whose(account.kind, account.owner, account.person, account.name)
    else
        number, person, extra = find(playerId, session, member, player, to)
    end
    if not number then
        return false, person, extra
    end
    local target = Accounts.find(number)
    local own, fee = target ~= nil and target.owner == member.person.identifier, nil
    local amount = math.tointeger(tonumber(options.amount))
    local from = options.from and amount and amount > 0 and session.rules.transfer and Desk.mine(session, member, player, numberOf(options.from), "transfer")
    if from then
        fee = Desk.price(playerId, session, "transfer", from, amount)
    end
    return { number = number, person = person, own = own, fee = fee }
end)

--@ Where a payment would go. A player who left and a sign out of reach can not be asked any more
---@return integer|nil id, boolean asked
local function goalOf(playerId, to, options)
    if options.sign then
        local place = type(options.sign) == "string" and book.place(options.sign) or options.sign == true and Places.sign(playerId) or nil
        local account = place and place.pays and Accounts.read(place.pays)
        return account and account.id or nil, account ~= nil or type(options.sign) == "string"
    elseif type(to) == "table" then
        local other = Desk.member(math.tointeger(tonumber(to.id)) or 0)
        return other and other.main.id, other ~= nil
    end
    return idOf(to), true
end

--@ What the same reference did before. For anything else than the same payment it can not be used again
---@return boolean|nil ok nil when there was nothing, string|integer why or id, boolean|nil pending, integer|nil fee, integer|nil row
local function before(ref, member, playerId, from, to, value, options)
    local move = ref and Moves.of(ref)
    if not move then
        return nil
    end
    if move.uid ~= member.person.uid then
        return false, "ref_used"
    end
    --@ It went back, because the account it was for is gone
    if move.payer and move.payee == move.payer then
        return false, "target_gone"
    end
    if move.kind ~= M.KIND.transfer or move.amount ~= value or move.source ~= idOf(from) then
        return false, "ref_used"
    end
    local goal, asked = goalOf(playerId, to, options)
    if asked and goal ~= move.target then
        return false, "ref_used"
    end
    if not Moves.took(move) then
        return false, "database"
    end
    return true, move.id, move.state == M.BEGUN or nil, move.fee, move.source and Config.DatabaseRowOf(move.source, move.id) or nil
end

--@ A transfer of a player, like the window does it
---@param from integer|string The number of an account they may send from
---@param to string|integer|table|nil Like lookup, nil at a sign
---@param options table|nil { note, channel, ref = the same payment again does nothing and answers like the first time,
---@   sign = the place of getSign pays at that sign, true at the closest one, confirm = true after the player held a button, or their PIN }
---@return boolean ok, integer|string why, boolean|nil pending, integer|nil fee, integer|nil row After false what belongs to why.
---@   row is the one in the history of from, for getSlip. It is missing while the payment is pending.
---@   false, "confirm", { with = "hold", seconds } or { with = "pin", digits } moved nothing: ask the player and call it again with confirm
open("pay", function(caller, playerId, from, to, amount, options)
    playerId, options = tonumber(playerId), type(options) == "table" and options or {}
    local ref, fine = Remote.refOf(caller, options.ref)
    if not fine then
        return false, "ref_used"
    end
    local session, member, player = Remote.enter(playerId, options.channel)
    if not session then
        return false, member
    end
    return Desk.alone(member.person.identifier, function()
        local value = math.tointeger(tonumber(amount))
        if not value or value < 1 then
            return false, "bad_amount"
        end
        local ok, id, pending, fee, row = before(ref, member, playerId, from, to, value, options)
        if ok ~= nil then
            return ok, id, pending, fee, row
        end
        --@ Off for the phone is off, whatever a sign allows
        if not session.rules.transfer then
            return false, "not_here"
        end
        local there, sign
        if options.sign then
            there, sign = atSign(playerId, session, options.sign)
        end
        local why, minutes = Places.barred(playerId, player, there and there.spot or nil)
        if why then
            return false, why, minutes
        end
        local number, reason, extra
        if options.sign then
            if not there then
                return false, sign
            end
            if there.sum and there.sum ~= value then
                return false, "bad_amount"
            end
            number, session = sign.number, there
        else
            number, reason, extra = find(playerId, session, member, player, to)
        end
        if not number then
            return false, reason, extra
        end
        --@ A note that is no text is a mistake of the script, not of the player
        local note = type(options.note) == "string" and options.note or nil
        local done, moved, more, _, cost = Desk.transfer(playerId, session, member, player, numberOf(from), value, number, note, ref, options.confirm)
        if not done then
            return false, moved, more
        end
        Desk.refresh(member.person.identifier)
        --@ The money is gone already, so a database that fails here must not say no
        local fine, line = pcall(function()
            return Config.DatabaseRowOf(idOf(from), moved)
        end)
        return true, moved, more, cost, fine and line or nil
    end)
end)

--@ The sign a player can scan from where they stand
---@return table|nil sign { place, label, number, person, amount = the only one it takes }
open("getSign", function(_, playerId)
    local place = Places.sign(tonumber(playerId))
    local account = place and Accounts.read(place.pays)
    return account and {
        place = place.name, label = place.label, number = account.number, person = Members.whose(account.kind, account.owner, account.person, account.name), amount = place.amount,
    } or nil
end)

--@ A row of the history that somebody may show to others, out of an account they get at
---@param own integer|nil Only when this uid did it
---@return table|nil row
function Remote.rowOf(account, id, own)
    if account.kind == "main" then
        History.flush(true)
    end
    local row = id and Changes.read({ id })[1]
    return row and row.account_id == account.id and (not own or row.uid == own) and row or nil
end

--@ Both sides of a receipt that anybody can read: short names and half of the numbers
---@return table mine { person, number }, table theirs
function Remote.sides(row)
    local other = Changes.number(row)
    return { person = Members.whose(row.account_kind, row.holder, row.holder_person, row.account_name), number = Number.masked(row.account, Config.NumberFormat) },
        { person = Changes.person(row), number = other and Number.masked(other, Config.NumberFormat) or nil }
end

--@ One row of the history as a receipt that anybody can read: short names, half of the numbers, and never a balance
---@param player integer|nil Whose receipt it is. Without the right to read that row they get nothing
---@return table|false slip { id, at, kind, amount, fee, from = { person, number }, to = { person, number }, note, place }, string|nil why
open("getSlip", function(_, account, id, player, channelName)
    local found, own, why = nil, nil, nil
    if player ~= nil then
        local session, member, live = Remote.enter(tonumber(player), channelName)
        if not session then
            return false, member
        end
        if not session.rules.features.slip then
            return false, "not_here"
        end
        found, why = Desk.mine(session, member, live, numberOf(account))
        own = found and not Rights.has(found.access.rights, "history") and member.person.uid or nil
    else
        found = book.features.slip and Accounts.read(account)
        why = book.features.slip and "bad_number" or "not_here"
    end
    if not found then
        return false, why
    end
    id = math.tointeger(tonumber(id))
    local row = Remote.rowOf(found, id, own)
    if not row then
        return false, "refused"
    end
    local place, channel, out = book.place(row.place), book.channels[row.channel], row.amount < 0
    local mine, theirs = Remote.sides(row)
    return {
        id = id, at = M.at(id), kind = M.KINDS[row.kind], amount = math.abs(row.amount), fee = row.fee, from = out and mine or theirs, to = out and theirs or mine,
        note = row.note ~= "" and row.note or nil, place = place and place.label or channel and channel.label or nil,
    }
end)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    sessions[playerId] = nil
end)

return Remote
