--@ For other scripts. account is the number of an account, with or without the signs in it, "main:<identifier>", "job:police" for the
--@ first account of a job or "gang:12" for the one of a gang.
--@ player is a player id or an identifier. What moves money answers true and a number, or false and a key of config.locale.lua

local Accounts, Moves, People, Desk, Remote = BankAccounts, BankMoves, BankPeople, BankDesk, BankRemote
local M, Wire, Rights, Members = BankMove, BankWire, BankRights, BankMembers
local book <const>, open <const>, accountOf <const> = Accounts.book, Remote.export, Accounts.read

local HARD_MOST <const> = 1000000000000
local REF_MOST <const> = 80

local function identifierOf(player)
    if type(player) == "number" then
        local found = Config.FrameworkPlayer(player)
        return found and found.identifier or nil
    end
    return type(player) == "string" and player ~= "" and player or nil
end

local function endOf(account)
    if account.kind == "main" then
        local person = People.find(account.owner)
        return person and { person = person, account = account } or nil
    end
    return { account = account }
end

local function shown(account)
    local kind = book.kind(account.kind)
    return {
        id = account.id, number = account.number, kind = account.kind, owner = account.owner, name = account.name, balance = Accounts.balance(account),
        label = kind and kind.label or account.kind, color = book.colors[account.color] and book.colors[account.color].hex,
    }
end

---@param options table|nil { note = text in the history, ref = the same one again does nothing and answers like the first time }
local function move(caller, from, to, amount, options)
    local value = type(amount) == "number" and amount == amount and math.tointeger(amount) or nil
    if not value or value < 1 or value > HARD_MOST then
        return false, "bad_amount"
    end
    options = type(options) == "table" and options or {}
    local ref = options.ref
    if ref ~= nil then
        ref = tostring(ref)
        if ref == "" or #ref > REF_MOST then
            return false, "ref_used"
        end
        ref = ("%s:%s"):format(caller, ref):sub(1, 128)
    end
    local ends = {}
    for side, account in pairs({ from = from, to = to }) do
        ends[side] = endOf(account)
        if not ends[side] then
            return false, "bad_number"
        end
    end
    local info = { kind = from and to and M.KIND.transfer or M.KIND.script, fee = 0, note = Wire.text(options.note, Config.NoteMost), ref = ref }
    local ok, id, pending = Moves.run(ends.from, ends.to, value, info)
    if ok then
        for _, account in pairs({ from, to }) do
            Desk.refresh(account.owner)
            Desk.touched(account.id)
        end
        Config.FrameworkLog("Script", ("%s %d"):format(caller, value), nil, {
            { name = "From", value = from and tostring(from.number) or "-" },
            { name = "To", value = to and tostring(to.number) or "-" },
            { name = "Note", value = info.note or "-" },
        }, { from = from and from.number, to = to and to.number, amount = value })
    end
    return ok, id, pending
end

--@ { { id, number, kind, owner, name, balance, label, color }, ... }. balance of a main account is nil while its owner is not here
---@param options table|nil { channel = "phone" } also the ones of others the player gets at there, with role, rights = { transfer = true, ... } and
---@   what of them is frozen. balance is only there with the right to see it. The player has to be here
open("getAccounts", function(_, player, options)
    if type(options) == "table" and options.channel then
        return Remote.accounts(tonumber(player), options.channel)
    end
    local identifier = identifierOf(player)
    local out = {}
    for i, account in ipairs(identifier and Accounts.of(identifier) or {}) do
        out[i] = shown(account)
    end
    return out
end)

open("getAccount", function(_, account)
    account = accountOf(account)
    return account and shown(account) or nil
end)

open("getBalance", function(_, account)
    account = accountOf(account)
    return account and Accounts.balance(account) or nil
end)

--@ Money from nowhere into an account. The owner of a main account who is not here gets it when they come back
open("add", function(caller, account, amount, options)
    account = accountOf(account)
    if not account then
        return false, "bad_number"
    end
    return move(caller, nil, account, amount, options)
end)

--@ Takes money out of an account. A main account only while its owner is here
open("remove", function(caller, account, amount, options)
    account = accountOf(account)
    if not account then
        return false, "bad_number"
    end
    return move(caller, account, nil, amount, options)
end)

open("transfer", function(caller, from, to, amount, options)
    from, to = accountOf(from), accountOf(to)
    if not from or not to then
        return false, "bad_number"
    end
    if from.id == to.id then
        return false, "same_account"
    end
    return move(caller, from, to, amount, options)
end)

--@ A new account without a price and without the limit of the kind
---@param options table|nil { name, color = a name of Config.Colors }
---@return boolean ok, integer|string number
open("create", function(_, player, kind, options)
    local identifier, entry = identifierOf(player), type(kind) == "string" and book.kind(kind)
    if not entry or kind == "main" or entry.jobs or entry.gangs then
        return false, "no_access"
    end
    local person = identifier and People.find(identifier)
    if not person then
        return false, "bad_number"
    end
    options = type(options) == "table" and options or {}
    local color = nil
    for i, entry_color in ipairs(book.colors) do
        color = entry_color.name == options.color and i or color
    end
    local account = Accounts.add(identifier, kind, Wire.text(options.name, Config.NameMost), color, M.OPEN)
    Desk.refresh(identifier)
    return true, account.number
end)

--@ Closes an account that is empty
open("close", function(_, account)
    account = accountOf(account)
    if not account then
        return false, "bad_number"
    end
    if account.kind == "main" then
        return false, "account_main"
    end
    if not Config.DatabaseClose(account.id) then
        return false, "account_busy"
    end
    Config.DatabaseForget(account.id)
    Desk.refresh(account.owner)
    Desk.touched(account.id)
    return true, account.number
end)

--@ Whether a player may do something with an account right now: "see", "history", "deposit", "withdraw", "transfer", "people", "settings"
--@ or "bill" for payBill. Somebody who is not here only has what they were given by name or by their gang, not what comes with a job
---@return boolean can, integer|nil once, integer|nil day What they can take out at once and a day, nil is no limit
open("can", function(_, player, account, right)
    local identifier = identifierOf(player)
    account = accountOf(account)
    local bill = right == "bill"
    local person = identifier and account and (bill or Rights.BIT[right]) and People.find(identifier)
    if not person then
        return false
    end
    local found = Members.find(account.number, Members.who(person, Config.FrameworkPlayerOf(identifier) or {}), book.features)
    if not found then
        return false
    end
    local has = Rights.pays(found.access)
    if not bill then
        has = Rights.has(found.access.rights, right)
    end
    if not has or (bill or Rights.BIT[right] & Rights.OUT ~= 0) and Members.frozen(found, book.features) then
        return false
    end
    return true, found.access.once, found.access.day
end)

--@ reason is what the owner reads, false lets the money go again. add, remove and transfer of this file still work
open("freeze", function(caller, account, reason)
    account = accountOf(account)
    if not account then
        return false, "bad_number"
    end
    return BankFreeze.set(account, reason ~= false and tostring(reason or ""), nil, caller)
end)

--@ Adds a member to a shared account or changes them, without asking them and without the limits of the kind
---@param options table|nil { set = a name of Config.RightSets, rights = { "see", ... }, once, day, days }
open("setMember", function(_, account, player, options)
    local identifier = identifierOf(player)
    account = accountOf(account)
    local kind, person = account and book.kind(account.kind), identifier and People.find(identifier)
    if not kind or not person then
        return false, "bad_number"
    end
    if not kind.share or person.identifier == account.owner then
        return false, "no_access"
    end
    options = type(options) == "table" and options or {}
    local rights = kind.share.rights
    if options.rights ~= nil then
        rights = type(options.rights) == "table" and Rights.of(options.rights)
    elseif options.set ~= nil then
        rights = book.set(options.set) and book.set(options.set).rights
    end
    local grant, why = Rights.grant({ role = "owner", rights = Rights.ALL }, {
        rights = kind.share.equal and Rights.ALL or rights or nil, once = options.once, day = options.day, days = options.days or 0,
    }, nil, 0, os.time())
    if not grant then
        return false, why
    end
    local ok, reason = BankLocks.run({ "share:" .. account.id, "account:" .. account.id }, function()
        for _, row in ipairs(kind.share.equal and Members.rows(account) or {}) do
            if row.uid ~= person.uid then
                return false, "members_full"
            end
        end
        Config.DatabaseSetMember(account.id, {
            uid = person.uid, state = Rights.MEMBER, rights = grant.rights, once = grant.once, day = grant.day, till = grant.till, bound = false, giver = 0, since = os.time(),
        })
        return true
    end)
    if not ok then
        return false, reason
    end
    Members.log(account, "added", nil, person.uid, grant.rights)
    Desk.refresh(person.identifier)
    Desk.touched(account.id)
    return true, account.number
end)

open("removeMember", function(_, account, player)
    local identifier = identifierOf(player)
    account = accountOf(account)
    local person = identifier and People.find(identifier)
    if not account or not person then
        return false, "bad_number"
    end
    local gone = BankLocks.run({ "share:" .. account.id, "account:" .. account.id }, function()
        if not Config.DatabaseRemoveMember(account.id, person.uid) then
            return false
        end
        --@ Nobody is left who could want to close it together, whoever comes next starts anew
        local kind = book.kind(account.kind)
        if kind and kind.share and kind.share.equal then
            Config.DatabaseAsk(account.id, 0, os.time())
        end
        return true
    end)
    if not gone then
        return false, "member_gone"
    end
    Members.log(account, "removed", nil, person.uid)
    Desk.refresh(person.identifier)
    Desk.touched(account.id)
    return true, account.number
end)

--@ The newest first: { { id, at = os.time(), kind, amount, after, note, number = the other account, person, who, channel, place }, ... }.
--@ person is who the other account belongs to, who is the one who did it
---@param options table|nil { count = 30, before = id of the last row you have, player = only what this player may read, a player id,
---@   channel = "phone" where they read it }
open("getHistory", function(_, account, options)
    options = type(options) == "table" and options or {}
    if options.player ~= nil then
        return Remote.history(tonumber(options.player), account, options)
    end
    account = accountOf(account)
    return account and Remote.rows(account, options, account.owner) or nil
end)

--@ Opens the window from anywhere, for a menu or somebody of your own to talk to
---@param channel string|nil A name of Config.Channels, "branch" when left out
open("open", function(_, playerId, channel)
    return Desk.open(tonumber(playerId), channel)
end)

--@ Opens the window of staff, for an admin menu. The player needs the ace of the command all the same
open("openAdmin", function(_, playerId)
    return BankAdmin.open(tonumber(playerId))
end)

--@ Accounts by a number or a part of it, the name, the identifier or the server id of the owner, or a job. Without a text every frozen one:
--@ { { number, kind, name, owner, person, balance, frozen = reason, closed, source = server id of the owner }, ... }. false, "not_here"
--@ while Config.Features.admin is off
open("findAccounts", function(_, text)
    if not book.features.admin then
        return false, "not_here"
    end
    return BankAdmin.find(text ~= nil and tostring(text) or nil)
end)
