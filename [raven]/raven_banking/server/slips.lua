BankSlips = {}

--@ Receipts as items. An item knows nothing about itself, so the table says which receipts a player got, and somebody with three of the
--@ item reads the last three of them. Handing the item to somebody hands over the newest receipt

local Slips, Desk, Remote, Locks, Rights, Wire = BankSlips, BankDesk, BankRemote, BankLocks, BankRights, BankWire
local book <const> = BankAccounts.book
local rule <const> = book.features.slipItem

local DAY <const> = 86400
--@ The framework may still be loading its items
local TRIES <const>, AGAIN <const> = 20, 3000

local function key(uid)
    return "slips:" .. uid
end

--@ The item is out already while the database was away
local function late(slip, at)
    for _ = 1, TRIES do
        Wait(AGAIN)
        if pcall(Config.DatabaseHandSlip, slip, at) then
            return
        end
    end
end

---@param number integer
---@param id integer The row of the history
function Desk.does.print(playerId, session, member, player, number, id)
    local features, screen = Desk.rulesOf(session).features, session.channel.screen
    if not rule or not features.slipItem or not features.slip or screen ~= "atm" and screen ~= "branch" then
        return false, "not_here"
    end
    local account, why = Desk.mine(session, member, player, number)
    if not account then
        return false, why
    end
    if math.type(id) ~= "integer" then
        Desk.odd(playerId, "slip", id)
        return false, "refused"
    end
    local uid = member.person.uid
    local row = Remote.rowOf(account, id, not Rights.has(account.access.rights, "history") and uid or nil)
    if not row then
        return false, "refused"
    end
    local ok, reason = Desk.allowed("WillPrint", playerId, Desk.shown(account))
    if not ok then
        return false, reason
    end
    return Locks.run({ key(uid) }, function()
        --@ Written down first: a receipt without its item is never read, the other way round it would be blank
        local slip = Config.DatabaseAddSlip(uid, id, os.time())
        if not Config.FrameworkGiveItem(playerId, rule.item, "Printed receipt") then
            Config.DatabaseDropSlip(slip)
            return false, "slip_full"
        end
        if not pcall(Config.DatabaseHandSlip, slip, os.time()) then
            Desk.aside(late, slip, os.time())
        end
        pcall(Config.DatabaseTrimSlips, uid, rule.most)
        return true, id, nil, 0, 0
    end)
end

--@ The receipts a player holds in their hands, the one they got last first
---@return table[] rows of Wire.slips, packed
function Slips.of(playerId, uid)
    local held = math.min(Config.FrameworkCount(playerId, rule.item), rule.most)
    local ids, rows, out = held > 0 and Config.DatabaseSlips(uid, os.time() - rule.days * DAY, held) or {}, {}, {}
    for _, row in ipairs(#ids > 0 and BankChanges.read(ids) or {}) do
        rows[row.id] = row
    end
    for _, id in ipairs(ids) do
        local row = rows[id]
        if row then
            local mine, theirs = Remote.sides(row)
            local place = book.place(row.place)
            out[#out + 1] = Wire.slips.pack({
                id = id, kind = row.kind, amount = row.amount, fee = row.fee > 0 and row.fee or nil, person = mine.person, number = mine.number, to = theirs.person, other = theirs.number,
                place = place and place.index or 0, x = row.x, y = row.y, note = row.note ~= "" and row.note or nil,
            })
        end
    end
    return out
end

local function use(playerId)
    local member = Desk.ready() and Desk.join(playerId)
    if not member then
        return Config.FrameworkNotify(playerId, "not_ready", "error")
    end
    local rows = Slips.of(playerId, member.person.uid)
    if #rows == 0 then
        return Config.FrameworkNotify(playerId, "slip_blank", "info")
    end
    TriggerClientEvent("raven_banking:slips", playerId, rows)
end

local function given(from, to, count)
    local source, target = Desk.member(from), Desk.join(to)
    if not source or not target or source == target then
        return
    end
    local a, b = source.person.uid, target.person.uid
    Locks.run({ key(a), key(b) }, function()
        Config.DatabaseGiveSlips(a, b, math.min(count, rule.most), os.time())
        Config.DatabaseTrimSlips(b, rule.most)
    end)
end

if rule then
    CreateThread(function()
        for _ = 1, TRIES do
            if Config.FrameworkUsable(rule.item, function(playerId)
                Desk.aside(use, playerId)
            end) then
                return
            end
            Wait(AGAIN)
        end
        Console.warning("config", "features.slipItem needs the item %s, and this server has no such item", rule.item)
    end)

    AddEventHandler(Config.EventRoute.itemGiven, function(from, to, _, item, count)
        count = math.tointeger(tonumber(count))
        if item == rule.item and count and count > 0 then
            Desk.aside(given, tonumber(from), tonumber(to), count)
        end
    end)
end

return Slips
