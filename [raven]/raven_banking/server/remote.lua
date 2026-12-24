BankRemote = {}

--@ The bank without its window: what a phone or another script asks for a player. The same rights, limits and hooks hold as at an ATM,
--@ with the rules of the channel it names

local Remote, Accounts, Desk, Members, Changes, Places, History = BankRemote, BankAccounts, BankDesk, BankMembers, BankChanges, BankPlaces, BankHistory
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
    mine[channel.name] = mine[channel.name] or { channel = channel, rules = channel.rules, answers = {}, order = {}, has = {}, known = {} }
    return mine[channel.name], member, player
end

local function numberOf(value)
    local account = type(value) == "string" and value:find(":", 1, true) and Accounts.read(value) or nil
    return account and account.number or Number.read(value)
end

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
            label = kind.jobs and Members.whose(account.kind, account.owner) or kind.label, color = book.colors[account.color] and book.colors[account.color].hex,
            role = access.role, rights = rights, once = access.once, day = access.day, frozen = Members.frozen(account, session.rules.features) and account.reason or nil,
            person = access.role ~= "owner" and Members.whose(account.kind, account.owner, account.person) or nil,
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

--@ Who gets the money, before it is sent. Wrong numbers and ids count, and too many of them close this for a while
---@param to string|integer|table The number of an account, "main:<identifier>", "job:police", or { id = 12 } for the id of a player
---@param options table|nil { from = number, amount, channel }. With from and amount the fee comes too
---@return table|false found { number, person, own = one of their own, fee }, string|nil why, any
open("lookup", function(_, playerId, to, options)
    playerId, options = tonumber(playerId), type(options) == "table" and options or {}
    local session, member, player = Remote.enter(playerId, options.channel)
    if not session then
        return false, member
    end
    local number, person, extra = find(playerId, session, member, player, to)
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

--@ What the same reference did before
---@return boolean|nil ok nil when there was nothing, string|integer why or id, boolean|nil pending, integer|nil fee, integer|nil row
local function before(ref, member)
    local move = ref and Config.DatabaseMoveOf(ref)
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
    return true, move.id, move.state == M.BEGUN or nil, move.fee, move.source and Config.DatabaseRowOf(move.source, move.id) or nil
end

--@ A transfer of a player, like the window does it
---@param from integer|string The number of an account they may send from
---@param to string|integer|table|nil Like lookup, nil at a sign
---@param options table|nil { note, channel, ref = the same one again does nothing and answers like the first time,
---@   sign = true pays at the sign they stand at }
---@return boolean ok, integer|string why, boolean|nil pending, integer|nil fee, integer|nil row After false what belongs to why.
---@   row is the one in the history of from, for getSlip. It is missing while the payment is pending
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
        local ok, id, pending, fee, row = before(ref, member)
        if ok ~= nil then
            return ok, id, pending, fee, row
        end
        local value = math.tointeger(tonumber(amount))
        if not value or value < 1 then
            return false, "bad_amount"
        end
        local place, coords
        if options.sign then
            place, coords = Places.sign(playerId)
        end
        local why, minutes = Places.barred(playerId, player, place and { place = place, coords = coords, radius = place.rules.features.signs.reach } or nil)
        if why then
            return false, why, minutes
        end
        local number, reason, extra
        if options.sign then
            local account = place and Accounts.read(place.pays)
            if not account then
                return false, "too_far"
            end
            if place.amount and place.amount ~= value then
                return false, "bad_amount"
            end
            number = account.number
            session = setmetatable({ payee = number, sum = place.amount, mark = { place = place, coords = coords } }, { __index = session })
        else
            number, reason, extra = find(playerId, session, member, player, to)
        end
        if not number then
            return false, reason, extra
        end
        local done, moved, more, _, cost = Desk.transfer(playerId, session, member, player, numberOf(from), value, number, options.note, ref)
        if not done then
            return false, moved, more
        end
        Desk.refresh(member.person.identifier)
        --@ The money is gone already, so a database that fails here must not say no
        local source = Accounts.read(numberOf(from))
        local fine, line = pcall(Config.DatabaseRowOf, source and source.id or 0, moved)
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
    if found.kind == "main" then
        History.flush(true)
    end
    local row = id and Changes.read({ id })[1]
    if not row or row.account_id ~= found.id or own and row.uid ~= own then
        return false, "refused"
    end
    local place, channel, other = book.place(row.place), book.channels[row.channel], Changes.number(row)
    local mine = { person = Members.whose(row.account_kind, row.holder, row.holder_person, row.account_name), number = Number.masked(row.account, Config.NumberFormat) }
    local theirs = { person = Changes.person(row), number = other and Number.masked(other, Config.NumberFormat) or nil }
    local out = row.amount < 0
    return {
        id = id, at = M.at(id), kind = M.KINDS[row.kind], amount = math.abs(row.amount), fee = row.fee, from = out and mine or theirs, to = out and theirs or mine,
        note = row.note ~= "" and row.note or nil, place = place and place.label or channel and channel.label or nil,
    }
end)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    sessions[playerId] = nil
end)

return Remote
