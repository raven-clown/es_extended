BankGoals = {}

--@ What somebody saves for in an account. It is only shown, no money is held back for it

local Goals, Desk, Accounts, Members, Rights = BankGoals, BankDesk, BankAccounts, BankMembers, BankRights
local book <const> = Accounts.book

local MOST <const> = tonumber(Config.AmountMost) or 1000000000

local function covers(rule, account)
    if not rule then
        return false
    end
    if not rule.kinds then
        return account.kind ~= "main"
    end
    for _, name in pairs(rule.kinds) do
        if name == account.kind then
            return true
        end
    end
    return false
end

---@return integer|nil goal 0 without one, nil when this account can not have one
function Goals.of(features, account)
    return covers(features.goal, account) and account.goal or nil
end

--@ Whether a new goal can be saved
---@return boolean ok, string|nil why
function Goals.fits(playerId, session, account, goal)
    if not covers(Desk.rulesOf(session).features.goal, account) then
        return false, "not_here"
    end
    if not Rights.has(account.access.rights, "see") then
        return false, "no_right"
    end
    if math.type(goal) ~= "integer" or goal < 0 then
        if not session.script then
            Desk.odd(playerId, "goal", goal)
        end
        return false, "bad_amount"
    end
    if goal > MOST then
        return false, "bad_amount"
    end
    return true
end

function Goals.save(account, goal)
    Config.DatabaseGoal(account.id, goal)
    account.goal = goal
    Desk.goal(account.id, goal)
end

--@ What a player saves for in one of their accounts, 0 takes it away
---@param account integer|string
BankRemote.export("setGoal", function(_, playerId, account, goal, channelName)
    playerId = tonumber(playerId)
    local session, member, player = BankRemote.enter(playerId, channelName)
    if not session then
        return false, member
    end
    local source = Accounts.read(account)
    local found, why = Desk.mine(session, member, player, source and source.number, "settings")
    if not found then
        return false, why
    end
    goal = math.tointeger(tonumber(goal))
    local ok, wrong = Goals.fits(playerId, session, found, goal)
    if not ok then
        return false, wrong
    end
    if goal ~= found.goal then
        Goals.save(found, goal)
        local kind = book.kind(found.kind)
        if kind.share or kind.jobs or kind.gangs then
            Members.log(found, "settings", member.person.uid, nil, nil, found.name)
        end
        Desk.touched(found.id)
    end
    return true, found.number
end)

return Goals
