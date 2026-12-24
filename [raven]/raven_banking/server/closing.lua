--@ Closing accounts. An account of two can need both of them, and what is left can go to both

local Desk, Accounts, Members, Moves, People, Locks = BankDesk, BankAccounts, BankMembers, BankMoves, BankPeople, BankLocks
local M, Rights = BankMove, BankRights
local book <const> = Accounts.book
local does = Desk.does

local DAY <const> = 86400

--@ The main account of somebody as the end of a move. They get it when they come back if they are not here
local function mainOf(identifier)
    local person = People.find(identifier)
    return person and { person = person, account = Accounts.main(identifier) } or nil
end

--@ What the two got from tries to close it that stopped in the middle
---@return table<integer, integer> got By uid
---@return integer all
---@return string ref For the next one
local function paid(account)
    local got, all, count = {}, 0, 0
    while true do
        count = count + 1
        local ref = ("close:%d:%d:%d"):format(account.id, account.asked, count)
        local before = Config.DatabaseMoveOf(ref)
        if not before then
            return got, all, ref
        end
        local uid, amount = math.tointeger(before.payee), math.tointeger(before.amount)
        got[uid], all = (got[uid] or 0) + amount, all + amount
    end
end

---@return boolean ok, string|nil why
local function empty(session, member, account, to, partner)
    local rest = account.balance
    if partner and rest > 0 then
        --@ The other one first. If the rest fails after that, the next try counts what they have already
        local got, all, ref = paid(account)
        local share = math.min(rest, (rest + all) // 2 - (got[partner.uid] or 0))
        if share > 0 then
            if Config.DatabaseComing(account.id) then
                return false, "account_busy"
            end
            local other = mainOf(partner.identifier)
            if not other then
                return false, "database"
            end
            local info = Desk.infoOf(session, member, "close", 0)
            info.held, info.ref = true, ref
            local done, why = Moves.run({ account = account }, other, share, info)
            if not done then
                return false, why
            end
            rest = rest - share
        end
    end
    if rest > 0 then
        local info = Desk.infoOf(session, member, "close", 0)
        info.held, info.whole = true, true
        local done, why = Moves.run({ account = account }, to, rest, info)
        if not done then
            --@ More came in, or something is still on its way to it
            return false, why == "no_money" and "account_busy" or why
        end
    elseif not Config.DatabaseClose(account.id) then
        return false, "account_busy"
    end
    return true
end

--@ Whether the player may close it as it is right now
---@return string|nil why
---@return table|nil first Another account of the same job, what is left goes there
local function closable(session, account)
    local job = Rights.jobOf(account.owner)
    if account.kind == "main" then
        return "account_main"
    end
    local first = nil
    if job then
        --@ The first one of a job stays, what is left in another one goes to it
        first = Accounts.ofJob(job)[1]
        if not Rights.has(account.access.rights, "people") then
            return "no_right"
        elseif not first or first.id == account.id then
            return "account_job"
        end
    elseif account.access.role ~= "owner" and account.access.role ~= "partner" then
        return "no_right"
    end
    return Members.frozen(account, Desk.rulesOf(session).features) and "frozen" or nil, first
end

function does.close(playerId, session, member, player, number)
    if not Desk.rulesOf(session).close then
        return false, "not_here"
    end
    local account, why = Desk.mine(session, member, player, number)
    if not account then
        return false, why
    end
    local barred, first = closable(session, account)
    if barred then
        return false, barred
    end
    local kind = book.kind(account.kind)
    local to = first and { account = first } or { person = member.person, account = member.main }
    local ok, reason = Desk.allowed("WillClose", playerId, Desk.shown(account))
    if not ok then
        return false, reason
    end

    local closed = nil
    local result = table.pack(Locks.run({ "share:" .. account.id, "account:" .. account.id, first and "account:" .. first.id or nil }, function()
        --@ As it is now that nobody else touches it
        player = Config.FrameworkPlayer(playerId)
        if not player then
            return false, "offline"
        end
        account, why = Desk.mine(session, member, player, number)
        if not account then
            return false, why
        end
        barred = closable(session, account)
        if barred then
            return false, barred
        end
        local uid = member.person.uid
        local partner = kind.share and kind.share.equal and Members.partner(account, uid) or nil
        --@ What a second person has to agree to does not leave this way either. An account of two can have its own rule for that
        if not first and not (partner and kind.close.both) and BankApprovals.needs(session, member, account, account.balance, BankOffice.ASK.transfer) then
            return false, "approval_transfer"
        end
        if partner and kind.close.both then
            local waited = kind.close.days and account.asked > 0 and os.time() - account.asked >= kind.close.days * DAY
            if account.asker ~= uid and account.asker ~= partner.uid then
                Config.DatabaseAsk(account.id, uid, os.time())
                Members.log(account, "asked", uid)
                local there = Config.FrameworkPlayerOf(partner.identifier)
                if there then
                    Config.FrameworkNotify(there.source, "close_asked", "info", Members.named(member.person.name) or "", account.name ~= "" and account.name or kind.label)
                end
                Desk.touched(account.id, playerId)
                return true, account.number, true
            elseif account.asker == uid and not waited then
                return false, "close_waits"
            end
        end
        local balance = account.balance
        local ran, done, wrong = pcall(empty, session, member, account, to, kind.close.split and partner or nil)
        if not ran or not done then
            --@ Only the answer may have been lost
            local read, still = pcall(Accounts.find, number)
            if not read or still then
                return false, ran and wrong or "database"
            end
        end
        local forgot, problem = pcall(Config.DatabaseForget, account.id)
        if not forgot then
            Console.error("accounts", "the members of the closed account %s are still in the table: %s", tostring(number), tostring(problem))
        end
        Desk.log("Account closed", playerId, member, account, balance, 0)
        closed = Desk.shown(account)
        Desk.touched(account.id, playerId)
        if partner then
            local there = Config.FrameworkPlayerOf(partner.identifier)
            if there then
                Config.FrameworkNotify(there.source, "closed_account", "info")
            end
        end
        return true, account.number, nil, balance, 0
    end))
    --@ Afterwards, so it can use the other accounts itself
    if closed then
        RavenHooks.run("ClosedAccount", playerId, closed)
    end
    return table.unpack(result, 1, result.n)
end

--@ Either of the two takes the wish to close it back
function does.keep(playerId, session, member, player, number)
    if not Desk.rulesOf(session).close then
        return false, "not_here"
    end
    local account, why = Desk.mine(session, member, player, number)
    if not account then
        return false, why
    end
    return Locks.run({ "share:" .. account.id, "account:" .. account.id }, function()
        player = Config.FrameworkPlayer(playerId)
        if not player then
            return false, "offline"
        end
        --@ The other one may have closed it meanwhile
        account, why = Desk.mine(session, member, player, number)
        if not account then
            return false, why
        end
        if account.access.role ~= "owner" and account.access.role ~= "partner" or account.asker == 0 then
            return false, "refused"
        end
        Config.DatabaseAsk(account.id, 0, 0)
        Members.log(account, "kept", member.person.uid)
        Desk.touched(account.id, playerId)
        return true, account.number
    end)
end
