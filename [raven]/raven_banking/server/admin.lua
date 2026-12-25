BankAdmin = {}

--@ The window of staff: finding any account, looking into it and freezing it. No money moves here. Whoever asks needs the ace of the
--@ command, and it is checked again for every request

local Admin, Desk, Accounts, Members, Freeze = BankAdmin, BankDesk, BankAccounts, BankMembers, BankFreeze
local Wire, Search, Number, Rights, M = BankWire, BankSearch, BankNumber, BankRights, BankMove
local book <const> = Accounts.book
local rule <const> = book.features.admin

local COMMAND <const> = type(Config.AdminCommand) == "string" and Config.AdminCommand ~= "" and Config.AdminCommand or nil
--@ The ace when only the export opens the window
local ACE <const> = "command." .. (COMMAND or "bankadmin")
local REASON_MOST <const> = 120

local kinds <const> = {}
for i, kind in ipairs(book.kinds) do
    kinds[i] = kind.name
end

--@ Who has the window open: { who, uid, looked = number of the account they saw last, seen = { [number] = true }, find, freeze = one is running }
local open = {}
--@ Who had it since they joined. A late request of theirs is no cheating, also when the right is gone
local had = {}
--@ These run once at a time for each of the staff
local ALONE <const> = { find = true, freeze = true }

--@ The native answers 1 and not true
local function may(playerId)
    return IsPlayerAceAllowed(playerId, ACE) and true or false
end

local function whoIs(playerId)
    local member = Desk.member(playerId)
    if member then
        return ("%s, %s"):format(member.person.name, member.person.identifier), member.person.uid
    end
    return ("%s, id %d"):format(GetPlayerName(playerId) or "?", playerId), nil
end

--@ Who of the owners is here, and what is in the main accounts, also of those who are not
---@param rows table[]
local function complete(rows)
    local away = {}
    for _, row in ipairs(rows) do
        Accounts.tidy(row)
        row.player = not Rights.isGroup(row.owner) and Config.FrameworkPlayerOf(row.owner) or nil
        if row.kind == "main" then
            row.balance = row.player and row.player.money(false) or nil
            away[#away + 1] = not row.player and row.owner or nil
        end
    end
    local money = #away > 0 and Config.DatabaseMoney(away) or {}
    for _, row in ipairs(rows) do
        if row.kind == "main" and not row.player then
            row.balance = money[row.owner]
        end
    end
end

--@ A closed account keeps its reason in the table, but there is nothing left to hold
local function heldOf(row)
    return row.state ~= M.CLOSED and Members.frozen(row, book.features)
end

local function packed(row)
    local frozen = heldOf(row)
    return Wire.found.pack({
        number = row.number, kind = book.kind(row.kind).index, color = row.color, balance = row.balance, name = row.name ~= "" and row.name or nil, person = row.person,
        owner = row.owner, id = row.player and row.player.source or nil, frozen = frozen and row.reason or nil, since = frozen and row.frozen or nil,
        opened = math.tointeger(row.created), coded = row.coded or nil, closed = row.state == M.CLOSED or nil,
    })
end

--@ Accounts that fit what was typed, every frozen one without a text
---@return table[] rows, boolean more
local function find(text)
    local want = Search.read(text, Wire.text)
    if want then
        local player = want.id and Config.FrameworkPlayer(want.id)
        want.owner, want.owners = player and player.identifier or nil, Search.jobs(book.kinds, want.text)
    elseif not book.features.freeze then
        return {}, false
    end
    local rows = Config.DatabaseFind(want, kinds, rule.most + 1)
    local more = #rows > rule.most
    rows[rule.most + 1] = nil
    complete(rows)
    return rows, more
end

---@return table|nil account
local function seen(number)
    local row = math.type(number) == "integer" and Config.DatabaseSeen(number)
    if not row or not book.kind(row.kind) then
        return nil
    end
    complete({ row })
    return row
end

local asks = {}

function asks.find(_, _, text)
    if text ~= nil and type(text) ~= "string" then
        return false, "refused"
    end
    local rows, more = find(text)
    for i, row in ipairs(rows) do
        rows[i] = packed(row)
    end
    return true, rows, more
end

--@ Rows of the owner carry no name, and whole names are fine for staff
local function readerOf(account)
    return { uid = account.uid, identifier = account.owner, all = true, sees = true, full = true }
end

function asks.look(playerId, session, number)
    local account = seen(number)
    if not account then
        return false, "bad_number"
    end
    --@ Before anything else is read, so closing the window at once does not get around it
    if rule.looks and session.looked ~= account.number then
        Config.FrameworkLog("Account looked at", session.who, playerId, {
            { name = "Account", value = Number.show(account.number, Config.NumberFormat) },
            { name = "Owner", value = account.owner },
        }, { account = account.number, owner = account.owner })
    end
    session.looked, session.seen[account.number] = account.number, true
    local people, grades = Desk.peopleOf(account, book.kind(account.kind), { full = true }, true)
    local log = Desk.logOf(account, { full = true })
    return true, packed(account), people, grades, log, Desk.pageOf(account, nil, readerOf(account))
end

--@ Older rows, only of an account they looked into
function asks.history(_, session, number, before)
    if math.type(before) ~= "integer" or before < 1 or not session.seen[number or 0] then
        return false, "refused"
    end
    local account = seen(number)
    if not account then
        return false, "bad_number"
    end
    return true, Desk.pageOf(account, before, readerOf(account))
end

---@param reason string|nil nil lets the money go again
function asks.freeze(playerId, session, number, reason)
    if not rule.freeze then
        return false, "not_here"
    end
    local text = Wire.text(reason, REASON_MOST)
    if reason ~= nil and not text then
        return false, "freeze_why"
    end
    local account = math.type(number) == "integer" and Accounts.find(number)
    if not account or not book.kind(account.kind) then
        return false, "bad_number"
    end
    local ok, why = Freeze.set(account, text or false, session.uid, session.who, playerId)
    if not ok then
        return false, why
    end
    Console.staff("freeze", "%s: account %s of %s is %s", session.who, tostring(account.number), account.owner, text and "frozen" or "not frozen any more")
    --@ It is done, so a database that fails now does not make it a no
    local read, now, log = pcall(function()
        local row = seen(number)
        return row and packed(row) or nil, Desk.logOf(account, { full = true })
    end)
    if not read then
        Console.error("admin", "%s", tostring(now))
        return true
    end
    return true, now, log
end

--@ Opens the window for somebody who may use it
---@return boolean ok, string|nil why
function Admin.open(playerId)
    if not rule then
        return false, "not_here"
    end
    if not playerId or not GetPlayerName(playerId) or not may(playerId) then
        return false, "no_access"
    end
    if not Desk.ready() then
        return false, "not_ready"
    end
    Desk.away(playerId)
    local who, uid = whoIs(playerId)
    open[playerId], had[playerId] = { who = who, uid = uid, seen = {} }, true
    TriggerClientEvent("raven_banking:admin", playerId)
    return true
end

--@ The same search for another script, with plain fields
---@return table[]
function Admin.find(text)
    local out = {}
    for i, row in ipairs((find(text))) do
        out[i] = {
            number = row.number, kind = row.kind, name = row.name, owner = row.owner, person = row.person, balance = row.balance, closed = row.state == M.CLOSED,
            frozen = heldOf(row) and row.reason or nil, source = row.player and row.player.source or nil,
        }
    end
    return out
end

if not rule then
    return Admin
end

function Desk.left(playerId)
    open[playerId] = nil
end

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    open[playerId], had[playerId] = nil, nil
end)

local function answer(playerId, request, ok, ...)
    TriggerClientEvent("raven_banking:answer", playerId, request, ok, ...)
end

Config.FrameworkEvent("raven_banking:adminAsk", function(playerId, request, what, ...)
    local name = math.type(what) == "integer" and Wire.ADMIN[what]
    if math.type(request) ~= "integer" or not name then
        return Desk.odd(playerId, "admin", what)
    end
    local session = open[playerId]
    if not session then
        --@ Only the server opens this window
        if not had[playerId] and not may(playerId) then
            return Desk.odd(playerId, "admin", name)
        end
        return TriggerClientEvent("raven_banking:close", playerId)
    end
    if not may(playerId) then
        open[playerId] = nil
        TriggerClientEvent("raven_banking:close", playerId)
        return Config.FrameworkNotify(playerId, "no_access", "error")
    end
    if ALONE[name] and session[name] then
        return answer(playerId, request, false, Config.FrameworkMessage("busy", "error"))
    end
    session[name] = true
    local result = table.pack(pcall(asks[name], playerId, session, ...))
    session[name] = nil
    if not result[1] then
        Console.error("admin", "%s", tostring(result[2]))
    end
    --@ The window closed or another one opened while the database worked
    if open[playerId] ~= session then
        return
    end
    if not result[1] then
        return answer(playerId, request, false, Config.FrameworkMessage("staff_database", "error"))
    end
    if result[2] then
        return answer(playerId, request, true, table.unpack(result, 3, result.n))
    end
    answer(playerId, request, false, Config.FrameworkMessage(result[3], "error"))
end, nil, true)

if COMMAND then
    RegisterCommand(COMMAND, function(playerId)
        if playerId == 0 then
            return Console.reply(Config.Locale.scan_player)
        end
        local ok, why = Admin.open(playerId)
        if not ok then
            Config.FrameworkNotify(playerId, why, "error")
        end
    end, true)
end

return Admin
