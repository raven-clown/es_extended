BankApprovals = {}

--@ A large amount leaves the account of a job only after a second person said yes. What was asked is a row in the database. The money
--@ moves with a reference of its own, so two people who confirm at once, or a crash in between, never send it twice

local Approvals, Desk, Accounts, Members, People, Moves = BankApprovals, BankDesk, BankAccounts, BankMembers, BankPeople, BankMoves
local History, Rights, Locks, Wire, Number, Office = BankHistory, BankRights, BankLocks, BankWire, BankNumber, BankOffice
local book <const> = Accounts.book

local SHOWN <const> = 50

--@ What starts when somebody said yes to something else than a single move: { [kind] = function(row, player id who confirms) }
Approvals.starts = {}
--@ And what happens to it when they said no: { [kind] = function(row) }, false when it started already
Approvals.stops = {}

local function refOf(row)
    return row.ref and row.ref ~= "" and row.ref or "approval:" .. row.id
end

--@ Whether the feature is about this account at all
local function covers(rule, account)
    local kind = book.kind(account.kind)
    return kind ~= nil and (kind.jobs ~= nil or rule.shared and kind.share ~= nil)
end

--@ What somebody needs on the account to say yes
local function rightOf(rule, kind)
    if rule.bosses then
        return "people"
    end
    return kind == Office.ASK.withdraw and "withdraw" or "transfer"
end

--@ Whether this much needs a second person
---@param more integer|nil What the same person sends from it anyway
function Approvals.needs(session, member, account, amount, more)
    local rule = Desk.rulesOf(session).features.approve
    if not rule or not covers(rule, account) then
        return false
    end
    if amount >= rule.from then
        return true
    end
    local taken = rule.split and Config.DatabaseTook(account.id, member.person.uid, Desk.today()) or 0
    return amount + taken + (rule.split and more or 0) >= rule.from
end

--@ Everybody here who can say yes hears about it
local function tell(rule, account, kind, member, amount)
    local name = account.name ~= "" and account.name or book.kind(account.kind).label
    for _, playerId in ipairs(Members.watchers(account, rightOf(rule, kind))) do
        local other = Desk.member(playerId)
        if other and other.person.uid ~= member.person.uid then
            Config.FrameworkNotify(playerId, "approval_new", "info", Members.named(member.person.name) or "", amount, name)
        end
    end
end

---@param ask table { kind, amount, target, about, note, ref }
---@return false ok, string why, any
function Approvals.ask(playerId, session, member, account, ask)
    local rule, uid, now = Desk.rulesOf(session).features.approve, member.person.uid, os.time()
    local before = ask.ref and Config.DatabaseApprovalOf(ask.ref)
    if before then
        if before.uid ~= uid or before.account ~= account.id or before.amount ~= ask.amount or before.target ~= (ask.target or 0) then
            return false, "ref_used"
        end
        return false, before.state == Office.NO and "approval_refused" or before.state == Office.WAITING and before.till <= now and "approval_over" or "approval_asked"
    end
    if Config.DatabaseCountApprovals(account.id, uid, now) >= rule.open then
        return false, "approval_most"
    end
    local spot = session.spot
    Config.DatabaseAddApproval({
        id = History.stamp(), kind = ask.kind, account = account.id, uid = uid, amount = ask.amount, target = ask.target, about = ask.about, note = ask.note,
        channel = session.channel.name, place = spot and spot.place.name or nil, till = now + rule.hours * 3600, ref = ask.ref,
    })
    Members.log(account, "waits", uid, nil, nil, tostring(ask.amount))
    Desk.touched(account.id, playerId)
    Desk.aside(tell, rule, account, ask.kind, member, ask.amount)
    Desk.log("Approval", playerId, member, account, ask.amount, 0, { { name = "What", value = "asked for " .. Office.ASKS[ask.kind] } })
    return false, "approval_asked"
end

--@ Asked by the desk before a withdrawal or a transfer
---@return boolean waits, string|nil why, any
Desk.second = function(playerId, session, member, account, action, amount, other, note, ref)
    if session.approved or not Approvals.needs(session, member, account, amount) then
        return false
    end
    local _, why, extra = Approvals.ask(playerId, session, member, account, { kind = Office.ASK[action], amount = amount, target = other and other.number, note = note, ref = ref })
    return true, why, extra
end

--@ What waits for the accounts of a player, for their window
---@param list table[] Accounts with access
---@return table[] rows of Wire.approvals, not packed
function Approvals.of(session, member, list)
    local rule, ids, byId, out = Desk.rulesOf(session).features.approve, {}, {}, {}
    if not rule then
        return out
    end
    for _, account in ipairs(list) do
        if covers(rule, account) then
            ids[#ids + 1], byId[account.id] = account.id, account
        end
    end
    if #ids == 0 then
        return out
    end
    for _, row in ipairs(Config.DatabaseApprovals(ids, os.time(), SHOWN)) do
        local account, me = byId[row.account], row.uid == member.person.uid
        if me or Rights.has(account.access.rights, rightOf(rule, row.kind)) then
            local payall = row.kind == Office.ASK.payall
            out[#out + 1] = {
                id = row.id, kind = Office.ASKS[row.kind], number = row.number, amount = row.amount, who = not me and Members.named(row.asker) or nil, me = me or nil,
                other = not payall and row.target ~= 0 and row.target or nil, people = payall and row.target or nil,
                person = row.to_owner and Members.whose(row.to_kind, row.to_owner, row.to_person, row.to_name) or nil,
                every = row.every and Office.EVERY[row.every] or nil, note = row.note ~= "" and row.note or nil, till = row.till,
            }
        end
    end
    return out
end

--@ The withdrawal or the transfer itself, as if whoever asked did it now. Every rule is looked at again
local function move(row, account)
    local person = People.of(row.uid)
    local player = person and Config.FrameworkPlayerOf(person.identifier)
    local member = player and Desk.join(player.source)
    if not member then
        return false, "approval_away"
    end
    local channel, place = book.channel(row.channel), book.place(row.place)
    if not channel then
        return false, "not_here"
    end
    local session = { channel = channel, rules = place and place.rules or channel.rules, known = { [row.target] = true }, has = {}, unlocked = { [account.id] = true }, approved = refOf(row) }
    return Desk.alone(person.identifier, function()
        if row.kind == Office.ASK.withdraw then
            return Desk.does.withdraw(player.source, session, member, player, account.number, row.amount)
        end
        return Desk.transfer(player.source, session, member, player, account.number, row.amount, row.target, row.note ~= "" and row.note or nil, session.approved)
    end)
end

--@ The money may have left already, when the server stopped right after it
local function moved(row)
    if row.kind ~= Office.ASK.withdraw and row.kind ~= Office.ASK.transfer then
        return false
    end
    local before = Moves.of(refOf(row))
    return before ~= nil and Moves.took(before)
end

local function finish(row, account, uid, yes)
    if not Config.DatabaseJudge(row.id, yes and Office.YES or Office.NO, uid) then
        return
    end
    Members.log(account, yes and "approved" or "denied", uid, row.uid, nil, tostring(row.amount))
    local asker = row.uid ~= uid and People.of(row.uid)
    local player = asker and Config.FrameworkPlayerOf(asker.identifier)
    if player then
        Config.FrameworkNotify(player.source, yes and "approval_yes" or "approval_no", yes and "success" or "info", row.amount)
        Desk.refresh(asker.identifier)
    end
end

---@param yes boolean Whoever asked can only take it back
---@return boolean ok, string|integer why, any, integer|nil amount, integer|nil fee
function Approvals.judge(playerId, session, member, player, id, yes)
    local rule = Desk.rulesOf(session).features.approve
    if not rule then
        return false, "not_here"
    end
    if math.type(id) ~= "integer" or type(yes) ~= "boolean" then
        Desk.odd(playerId, "approval", id)
        return false, "refused"
    end
    return Locks.run({ "approval:" .. id }, function()
        local row = Config.DatabaseApproval(id)
        local account = row and Config.DatabaseAccountOf(row.account)
        if not account then
            return false, "approval_gone"
        end
        local uid = member.person.uid
        local own = row.uid == uid
        account = Desk.mine(session, member, player, math.tointeger(account.number), not own and rightOf(rule, row.kind) or nil)
        if not account then
            return false, "approval_gone"
        end
        if row.state ~= Office.WAITING then
            return false, "approval_gone"
        end
        if moved(row) then
            finish(row, account, own and 0 or uid, true)
            return true, row.id, nil, row.amount, 0
        end
        if row.till <= os.time() then
            return false, "approval_over"
        end
        if not yes then
            local stop = Approvals.stops[row.kind]
            if stop and not stop(row) then
                --@ The server stopped after a yes and before that was written down
                finish(row, account, own and 0 or uid, true)
                return true, row.id, nil, row.amount, 0
            end
            finish(row, account, uid, false)
            Desk.touched(account.id, playerId)
            Desk.log("Approval", playerId, member, account, row.amount, 0, { { name = "What", value = own and "taken back" or "refused" } })
            return true, row.id, nil, 0, 0
        end
        if own then
            return false, "approval_own"
        end
        --@ Nobody can confirm more than they could take out themselves
        local once = account.access.once or 0
        if once > 0 and row.amount > once then
            return false, "most", once
        end
        local start = Approvals.starts[row.kind]
        local ok, why, extra, _, fee = (start or move)(row, account)
        if not ok then
            return false, why, extra
        end
        --@ The money is on its way, so nothing that goes wrong from here on may say no
        local fine, problem = pcall(finish, row, account, uid, true)
        if not fine then
            Console.error("approvals", "%d was confirmed, but that could not be written down: %s", row.id, tostring(problem))
        end
        Desk.touched(account.id, playerId)
        Desk.log("Approval", playerId, member, account, row.amount, fee or 0, { { name = "What", value = "confirmed " .. Office.ASKS[row.kind] } })
        return true, row.id, nil, row.amount, fee or 0
    end)
end

function Desk.does.judge(playerId, session, member, player, id, yes)
    if session.channel.screen ~= "branch" then
        return false, "not_here"
    end
    return Approvals.judge(playerId, session, member, player, id, yes)
end

BankRemote.export("getApprovals", function(_, playerId, channelName)
    local session, member, player = BankRemote.enter(tonumber(playerId), channelName)
    return session and Approvals.of(session, member, Desk.listOf(session, member, player)) or {}
end)

BankRemote.export("answerApproval", function(_, playerId, id, yes, channelName)
    playerId = tonumber(playerId)
    local session, member, player = BankRemote.enter(playerId, channelName)
    if not session then
        return false, member
    end
    local why, extra = BankPlaces.barred(playerId, player, nil)
    if why then
        return false, why, extra
    end
    return Desk.alone(member.person.identifier, function()
        local ok, reason, more = Approvals.judge(playerId, session, member, player, math.tointeger(tonumber(id)), yes == true)
        Desk.refresh(member.person.identifier)
        return ok, reason, more
    end)
end)

return Approvals
