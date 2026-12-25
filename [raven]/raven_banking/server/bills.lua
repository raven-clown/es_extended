--@ Paying a bill out of an account for a player. The bank only takes the money and says that it is gone, whose bill it is and who gets
--@ it is up to the script that calls

local Remote, Accounts, Desk, Members, Places, Moves = BankRemote, BankAccounts, BankDesk, BankMembers, BankPlaces, BankMoves
local M, Rights, Wire, Limits = BankMove, BankRights, BankWire, BankLimits
local book <const> = Accounts.book

local HARD_MOST <const> = 1000000000000

--@ Whether a reference stood for this very bill
local function same(move, uid, account, amount)
    if move.kind ~= M.KIND.bill or move.uid ~= uid or move.amount ~= amount or not move.source then
        return false
    end
    --@ The account of a gang that is gone is not found by the name of the gang any more
    return Remote.idOf(account) == move.source or Config.DatabaseOwnerOf(move.source) == account
end

--@ The account as it is right now, or what stops this payment
---@param sums boolean With what they took out today
---@return table|nil account, string|nil why, any
local function payable(playerId, member, number, amount, sums)
    local player = Config.FrameworkPlayer(playerId)
    if not player or player.identifier ~= member.person.identifier then
        return nil, "offline"
    end
    local account = Members.find(number, Members.who(member.person, player), book.features)
    if not account then
        return nil, "not_yours"
    end
    local access = account.access
    if not Rights.pays(access) then
        return nil, access.why or "no_right"
    end
    if Members.frozen(account, book.features) then
        return nil, "frozen"
    end
    local why, extra = Rights.problem(access, amount, sums and access.day and Config.DatabaseTook(account.id, member.person.uid, Desk.today()) or 0)
    if why then
        return nil, why, extra
    end
    --@ A bill can not wait for a second person
    if BankApprovals.needs({ rules = { features = book.features } }, member, account, amount, BankOffice.ASK.transfer) then
        return nil, "approval_transfer"
    end
    return account
end

--@ Takes the money for a bill. There is no fee, nothing to confirm and no limit of a channel, only the limits of the person in that account
---@param account integer|string The number of an account of getAccounts with bill = true, "main:<identifier>", "job:police" or "gang:12"
---@param options table { ref = the same bill again does nothing and answers like the first time, it can not be left out,
---@   note = what the history says, channel = "phone" where they pay }
---@return boolean ok, integer|string id or why, any After false what belongs to why, after true whether the money is still on its way
Remote.export("payBill", function(caller, playerId, account, amount, options)
    playerId, options = tonumber(playerId), type(options) == "table" and options or {}
    local ref, fine = Remote.refOf(caller, options.ref)
    if not ref or not fine then
        return false, "ref_used"
    end
    local value = Limits.amount(amount, HARD_MOST)
    if not value then
        return false, "bad_amount"
    end
    local member = playerId and Desk.join(playerId)
    if not member then
        return false, "not_ready"
    end
    return Desk.alone(member.person.identifier, function()
        local before = Moves.of(ref)
        if before then
            if not same(before, member.person.uid, account, value) then
                return false, "ref_used"
            elseif not Moves.took(before) then
                return false, "database"
            end
            return true, before.id, before.state == M.BEGUN or nil
        end
        local player = Config.FrameworkPlayer(playerId)
        if not player then
            return false, "offline"
        end
        local barred, minutes = Places.barred(playerId, player)
        if barred then
            return false, barred, minutes
        end
        local there = Accounts.read(account)
        if not there then
            return false, "bad_number"
        end
        local found, why, extra = payable(playerId, member, there.number, value)
        if not found then
            return false, why, extra
        end
        local ok, no = Desk.allowed("WillMove", playerId, "bill", Desk.shown(found), value, nil)
        if not ok then
            return false, no
        end
        local channel = book.channel(options.channel)
        local info = {
            kind = M.KIND.bill, fee = 0, uid = member.person.uid, channel = channel and channel.index, note = Wire.text(options.note, Config.NoteMost), ref = ref, own = true,
        }
        --@ Somebody may have been faster, or taken their rights away
        function info.check()
            local now, problem, more = payable(playerId, member, found.number, value, true)
            if not now then
                return problem, more
            end
        end
        local done, id, pending = Moves.run(Desk.endOf(member, found), nil, value, info)
        if not done then
            return false, Desk.quietly(found, id), pending
        end
        Desk.refresh(member.person.identifier)
        Desk.touched(found.id, playerId)
        Desk.log("Bill paid", playerId, member, found, value, 0, { { name = "Note", value = info.note or "-" } })
        Desk.taken(playerId, { rules = { features = book.features } }, member, found, value)
        RavenHooks.run("Moved", playerId, "bill", Desk.shown(found), value, 0, nil)
        return true, id, pending
    end)
end)
