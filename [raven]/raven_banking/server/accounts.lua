BankAccounts = {}

--@ The accounts themselves: finding, opening and closing them. Money is moved in server/moves.lua

local Accounts, Number, Locks, M, Rights, People = BankAccounts, BankNumber, BankLocks, BankMove, BankRights, BankPeople
local book <const> = BankBook.new(Config, function(what, text)
    Console.warning("config", "%s %s", what, text)
end)
Accounts.book = book

--@ Accounts of the bank itself. No player ever gets at one, and nobody can send something to it
local HELD <const> = { [BankEnvelope.KIND] = { prefix = "9999", color = 1 } }

--@ How often another number is tried when one is taken
local TRIES <const> = 25

--@ What the core has right now for the main account, what the table has for every other one
function Accounts.balance(account)
    if account.kind ~= "main" then
        return account.balance
    end
    local player = Config.FrameworkPlayerOf(account.owner)
    return player and player.money(false) or nil
end

--@ The numbers of a row as whole numbers
function Accounts.tidy(row)
    if not row then
        return nil
    end
    row.id, row.number, row.color = math.tointeger(row.id), math.tointeger(row.number), math.tointeger(row.color) or 1
    row.balance, row.state, row.uid = math.tointeger(row.balance), math.tointeger(row.state), row.uid and math.tointeger(row.uid)
    for _, name in ipairs({ "frozen", "notice", "asker", "asked", "goal" }) do
        row[name] = row[name] and math.tointeger(row[name]) or 0
    end
    --@ Only whether there is a PIN. The database answers with a number or true
    row.coded = row.coded == true or row.coded == 1
    return row
end
local tidy <const> = Accounts.tidy

--@ A new account with a number nobody has
---@return table account
function Accounts.add(owner, kind, name, color, state)
    local entry = HELD[kind] or book.kind(kind)
    local room = Number.room(entry.prefix)
    for try = 1, TRIES do
        local number = Number.make(entry.prefix, math.random(0, room - 1))
        if not Config.DatabaseNumber(number) then
            local account = { number = number, kind = kind, owner = owner, name = name or "", color = color or entry.color, balance = 0, state = state or M.OPEN, frozen = 0, reason = "", notice = 0, asker = 0, asked = 0, goal = 0 }
            local ok, id = pcall(Config.DatabaseAddAccount, account)
            if not ok or not id then
                --@ It may be there although the answer got lost. Only a number somebody else took is worth another try
                local row = Config.DatabaseNumber(number)
                if not row then
                    error(id or "the account could not be written", 0)
                end
                id = row.owner == owner and math.tointeger(row.id) or nil
            end
            if id then
                account.id = id
                return account
            end
        end
    end
    error(("no free number for %s after %d tries, give it a shorter prefix"):format(kind, TRIES), 0)
end

--@ The main account of a character, made when there is none
function Accounts.main(identifier)
    return Locks.run({ "main:" .. identifier }, function()
        return tidy(Config.DatabaseMain(identifier)) or Accounts.add(identifier, "main")
    end)
end

--@ Every open account of a character, the main one first
function Accounts.of(identifier)
    local out = {}
    for _, row in ipairs(Config.DatabaseAccounts(identifier)) do
        tidy(row)
        --@ A kind that was taken out of the config keeps its money, it only does not show
        if book.kind(row.kind) then
            table.insert(out, row.kind == "main" and 1 or #out + 1, row)
        end
    end
    return out
end

--@ An open account with its owner: uid and person come with it
function Accounts.find(number)
    local row = tidy(Config.DatabaseAccount(number))
    return row and not HELD[row.kind] and row or nil
end

--@ The account of a gang, made when there is none. Its name is a row like the name of a player, so a gang that is gone keeps it
---@return table|nil account
function Accounts.ofGang(id)
    local kind, owner = book.features.gang and book.gangs, Rights.gangOwner(id)
    if not kind then
        return nil
    end
    return tidy(Config.DatabaseAccounts(owner)[1]) or Locks.run({ "main:" .. owner }, function()
        local gang = RavenHooks.ask("Gang", nil, id)
        local row = tidy(Config.DatabaseAccounts(owner)[1])
        if row or not gang or kind.gangs.types and not kind.gangs.types[gang.type] then
            return row
        end
        if not Config.DatabasePerson(owner) then
            Config.DatabaseAddPerson(owner, gang.name or "")
        end
        local account, leader = Accounts.add(owner, kind.name), gang.leader and People.find(gang.leader)
        if leader then
            Config.DatabaseAsk(account.id, leader.uid, 0)
            account.asker = leader.uid
        end
        account.person = gang.name
        return account
    end)
end

--@ Who gets what a gang leaves behind
---@param uid integer Who led it last, 0 when nobody knows
---@return table|nil account
function Accounts.heir(uid)
    local rest = book.gangs and book.gangs.gangs.rest
    if rest and rest ~= "leader" then
        return Accounts.read(rest)
    end
    local person = rest and uid > 0 and People.of(uid)
    return person and Accounts.main(person.identifier) or nil
end

--@ What a script calls an account: a number, "main:<identifier>", "job:police" or "gang:12"
---@return table|nil account
function Accounts.read(value)
    if type(value) == "string" and value:sub(1, 5) == "main:" then
        local person = People.find(value:sub(6))
        return person and Accounts.main(person.identifier) or nil
    end
    local job = type(value) == "string" and Rights.jobOf(value)
    if job then
        return Accounts.ofJob(job)[1]
    end
    local gang = type(value) == "string" and Rights.gangOf(value)
    if gang then
        return Accounts.ofGang(gang)
    end
    local number = Number.read(value)
    return number and Accounts.find(number) or nil
end

local holders = {}

--@ The account of the bank itself that holds money of this kind, made when there is none. Everybody uses the same one, so nobody
--@ waits for it: the database looks at its balance when money leaves it, see server/moves.lua
function Accounts.held(kind)
    if not holders[kind] then
        holders[kind] = Locks.run({ "main:" .. kind }, function()
            local row = holders[kind] or tidy(Config.DatabaseAccounts(kind)[1]) or Accounts.add(kind, kind)
            row.held = true
            return row
        end)
    end
    return holders[kind]
end

--@ Where money goes that belongs to an account, also after it was closed: the main account of its owner, the first one of the job, or
--@ whoever got the rest of the gang
---@return table|nil account
function Accounts.instead(id)
    local owner, asker = Config.DatabaseOwnerOf(id)
    if owner and Rights.isGroup(owner) then
        return tidy(Config.DatabaseAccounts(owner)[1]) or Rights.gangOf(owner) and Accounts.heir(math.tointeger(asker) or 0) or nil
    end
    return owner and People.find(owner) and Accounts.main(owner) or nil
end

--@ The open accounts of a job, the one that was made at the start first
function Accounts.ofJob(job)
    local kind, out = book.kindOfJob(job), {}
    for _, row in ipairs(kind and Config.DatabaseAccounts(Rights.jobOwner(job)) or {}) do
        if row.kind == kind.name then
            out[#out + 1] = tidy(row)
        end
    end
    return out
end

--@ Every job in the config gets its account, once
function Accounts.jobs()
    for _, kind in ipairs(book.features.agency and book.kinds or {}) do
        for job in pairs(kind.jobs or {}) do
            if not Config.FrameworkGrades(job) then
                Console.warning("config", "Config.Accounts.%s: there is no job %s on this server, it gets no account", kind.name, job)
            elseif Config.DatabaseCountAccounts(Rights.jobOwner(job), kind.name) == 0 then
                Accounts.add(Rights.jobOwner(job), kind.name)
            end
        end
    end
end

return Accounts
