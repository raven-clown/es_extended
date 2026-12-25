BankChanges = {}

--@ Tells other scripts that an account changed, with the event raven_banking:changed. A handler that shows it to the player itself
--@ cancels the event, then the bank keeps its own message

local Changes, Accounts, Members, People, Rights, M, Envelope = BankChanges, BankAccounts, BankMembers, BankPeople, BankRights, BankMove, BankEnvelope
local book <const> = Accounts.book

local EVENT <const> = "raven_banking:changed"
--@ The money moved already, so the message is worth another try when the database is away
local READS <const>, AGAIN <const> = 3, 2000

--@ Money of an envelope has no other side to show
local function hasOther(kind)
    return kind ~= M.KIND.envelope and kind ~= M.KIND.refund
end

--@ Who is on the other side of a row, for others to read
---@param row table of DatabaseHistory
---@param reader string|nil The identifier of whoever reads, their own accounts have no person
---@param full boolean|nil
function Changes.person(row, reader, full)
    if not hasOther(row.kind) then
        return row.amount > 0 and row.kind == M.KIND.envelope and row.who and Members.named(row.who, full) or nil
    end
    if row.owner then
        return row.owner ~= reader and Members.whose(nil, row.owner, row.person, row.title, full) or nil
    end
    return row.who and row.who ~= "" and Members.named(row.who, full) or nil
end

function Changes.number(row)
    return hasOther(row.kind) and row.number and math.tointeger(row.number) or nil
end

--@ Who is at the sign somebody paid at: everybody of the job it belongs to, or whoever sees the account
local function tellSign(row, players)
    local place = row.place and row.place ~= "" and book.place(row.place)
    local reach = place and place.pays and row.amount > 0 and place.rules.features.signs and place.rules.features.signs.tell
    if not reach then
        return
    end
    local job, at = Rights.jobOf(row.holder), vector3(row.x + 0.0, row.y + 0.0, 0.0)
    for _, playerId in ipairs(job and Config.FrameworkAtJob(job) or players) do
        local player, ped = Config.FrameworkPlayer(playerId), GetPlayerPed(playerId)
        local coords = ped ~= 0 and GetEntityCoords(ped)
        --@ The owner heard it already, and whoever paid knows it
        local person = player and player.identifier ~= row.holder and People.find(player.identifier)
        if person and person.uid ~= row.uid and coords and #(vector3(coords.x, coords.y, 0.0) - at) <= reach then
            Config.FrameworkNotify(playerId, "paid_here", "success", Members.named(row.who or "") or "", row.amount)
        end
    end
end

--@ What came back from an envelope is news for whoever sent it
local function tellSender(row, canceled)
    local person = row.uid and People.of(row.uid)
    local player = person and not (canceled and person.identifier == row.holder) and Config.FrameworkPlayerOf(person.identifier)
    if player then
        Config.FrameworkNotify(player.source, "envelope_back", "info", row.amount)
    end
end

local function tellOwner(row)
    if row.amount < 1 or row.kind == M.KIND.envelope then
        return
    end
    local owner = Config.FrameworkPlayerOf(row.holder)
    local person = owner and People.find(row.holder)
    if not person then
        return
    end
    if row.uid == person.uid then
        return
    end
    if row.who and row.who ~= "" then
        return Config.FrameworkNotify(owner.source, "received", "success", row.amount, Members.named(row.who))
    end
    Config.FrameworkNotify(owner.source, "received_nameless", "success", row.amount)
end

---@param row table { id, kind = number, amount, after, fee, note, uid, who, place, x, y, number, owner, person, title,
---@   account = number of the account that changed, account_kind, holder = its owner }
local function tell(row)
    if row.account_kind == Envelope.KIND then
        return
    end
    local holder = People.find(row.holder)
    local players = Members.watchers({ id = row.account_id, kind = row.account_kind, owner = row.holder })
    TriggerEvent(EVENT, {
        id = row.id, at = row.id and M.at(row.id) or os.time(), account = row.account, owner = row.holder, identifier = not Rights.isGroup(row.holder) and row.holder or nil,
        kind = M.KINDS[row.kind], amount = row.amount, fee = row.fee or 0, after = row.after, note = row.note ~= "" and row.note or nil,
        number = Changes.number(row), person = Changes.person(row, row.holder), players = players,
        own = holder ~= nil and holder.uid == row.uid and row.kind ~= M.KIND.refund,
    })
    local canceled = WasEventCanceled()
    if row.kind == M.KIND.refund then
        tellSender(row, canceled)
    elseif not canceled then
        tellOwner(row)
    end
    tellSign(row, players)
end

local function aside(run, ...)
    local args = table.pack(...)
    CreateThread(function()
        local ok, problem = pcall(run, table.unpack(args, 1, args.n))
        if not ok then
            Console.error("changes", "%s", tostring(problem))
        end
    end)
end

local function whole(row, names)
    for _, name in ipairs(names) do
        row[name] = row[name] and math.tointeger(row[name]) or nil
    end
end

local NUMBERS <const> = { "id", "kind", "amount", "after", "fee", "uid", "account", "account_id", "number", "x", "y", "channel" }

--@ Rows of the history with both sides, see DatabaseRows
---@param ids integer[]
function Changes.read(ids)
    local rows = Config.DatabaseRows(ids)
    for _, row in ipairs(rows) do
        whole(row, NUMBERS)
    end
    return rows
end

--@ Rows of the history that were just written
---@param ids integer[]
function Changes.rows(ids)
    aside(function()
        local ok, rows
        for try = 1, READS do
            ok, rows = pcall(Changes.read, ids)
            if ok then
                break
            end
            Wait(AGAIN * try)
        end
        if not ok then
            error(rows, 0)
        end
        for _, row in ipairs(rows) do
            if row.amount < 0 and row.after then
                row.after = row.after - (row.fee or 0)
            end
            --@ One that fails must not take the next one with it
            local told, problem = pcall(tell, row)
            if not told then
                Console.error("changes", "%s", tostring(problem))
            end
        end
    end)
end

--@ The main account of somebody who is here, what is in the row is known already
---@param main table { account = id, number, owner }
function Changes.main(main, row)
    row.account_id, row.account, row.holder, row.account_kind = main.account, main.number, main.owner, "main"
    aside(tell, row)
end

--@ What another script did to a main account. That script tells the player itself, so there is only the event
function Changes.other(main, row)
    TriggerEvent(EVENT, {
        at = os.time(), account = main.number, owner = main.owner, identifier = main.owner, kind = M.KINDS[row.kind], amount = row.amount, fee = 0, after = row.after, own = false,
        note = row.note ~= "" and row.note or nil, players = { main.source },
    })
end

return Changes
