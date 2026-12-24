BankFavorites = {}

--@ People somebody pays often, with a name of their own for them. Nobody else ever sees these

local Favorites, Desk, Accounts, Members, Locks, Wire = BankFavorites, BankDesk, BankAccounts, BankMembers, BankLocks, BankWire

local NAMELESS <const> = Desk.NAMELESS

---@return table[] rows { number, person, name }
local function of(session, member)
    local out = {}
    if not Desk.rulesOf(session).features.favorites then
        return out
    end
    for i, row in ipairs(Config.DatabaseFavorites(member.person.uid)) do
        session.known[row.number] = session.known[row.number] or (row.nameless and NAMELESS or true)
        out[i] = {
            number = row.number, person = session.known[row.number] ~= NAMELESS and Members.whose(nil, row.owner, row.person, row.title) or "", name = row.name ~= "" and row.name or nil,
        }
    end
    return out
end

--@ For the window
function Favorites.packed(session, member)
    return Wire.people.packAll(of(session, member))
end

--@ Pins somebody or changes what they are called
---@param target any The number of their account
---@param name string|boolean|nil false takes them off the list
---@return boolean ok, integer|string why, any
local function set(playerId, session, member, target, name)
    local rule = Desk.rulesOf(session).features.favorites
    if not rule or not Desk.rulesOf(session).transfer then
        return false, "not_here"
    end
    local uid = member.person.uid
    return Locks.run({ "favorites:" .. uid }, function()
        local list, number = Config.DatabaseFavorites(uid), BankNumber.read(target)
        local pinned = nil
        for _, row in ipairs(list) do
            pinned = row.number == number and row or pinned
        end
        if name == false then
            local account = pinned and Accounts.find(number)
            if account then
                Config.DatabaseDropFavorite(uid, account.id)
            end
            return true, number, nil, 0, 0
        end
        if not pinned and #list >= rule.most then
            return false, "favorite_most", rule.most
        end
        if pinned then
            session.known[number] = session.known[number] or (pinned.nameless and NAMELESS or true)
        end
        local account, why, extra = Desk.targetOf(playerId, session, member, target)
        if not account then
            return false, why, extra
        end
        if account.owner == member.person.identifier then
            return false, "favorite_own"
        end
        Config.DatabaseSetFavorite(uid, account.id, Wire.text(name, Config.NameMost) or "", session.known[number] == NAMELESS, os.time())
        return true, number, nil, 0, 0
    end)
end

function Desk.does.favorite(playerId, session, member, _, number, name)
    if math.type(number) ~= "integer" or name ~= false and type(name) ~= "string" then
        Desk.odd(playerId, "favorite", number)
        return false, "refused"
    end
    return set(playerId, session, member, number, name)
end

--@ The people a player pinned: { { number, person, name = what the player calls them }, ... }
BankRemote.export("getFavorites", function(_, playerId, channelName)
    local session, member = BankRemote.enter(tonumber(playerId), channelName)
    return session and of(session, member) or {}
end)

--@ Pins the account of somebody, or gives them another name
---@param name string|boolean|nil What the player calls them, false takes them off the list
BankRemote.export("setFavorite", function(_, playerId, number, name, channelName)
    playerId = tonumber(playerId)
    local session, member = BankRemote.enter(playerId, channelName)
    if not session then
        return false, member
    end
    if name ~= nil and name ~= false and type(name) ~= "string" then
        return false, "refused"
    end
    local ok, why, extra = set(playerId, session, member, number, name)
    return ok, why, extra
end)

return Favorites
