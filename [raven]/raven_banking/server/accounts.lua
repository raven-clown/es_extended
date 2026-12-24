BankAccounts = {}

--@ The accounts themselves: finding, opening and closing them. Money is moved in server/moves.lua

local Accounts, Number, Locks, M, Rights = BankAccounts, BankNumber, BankLocks, BankMove, BankRights
local book <const> = BankBook.new(Config, function(what, text)
    Console.warning("config", "%s %s", what, text)
end)
Accounts.book = book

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
    for _, name in ipairs({ "frozen", "notice", "asker", "asked" }) do
        row[name] = row[name] and math.tointeger(row[name]) or 0
    end
    return row
end
local tidy <const> = Accounts.tidy

--@ A new account with a number nobody has
---@return table account
function Accounts.add(owner, kind, name, color, state)
    local entry = book.kind(kind)
    local room = Number.room(entry.prefix)
    for try = 1, TRIES do
        local number = Number.make(entry.prefix, math.random(0, room - 1))
        if not Config.DatabaseNumber(number) then
            local account = { number = number, kind = kind, owner = owner, name = name or "", color = color or entry.color, balance = 0, state = state or M.OPEN, frozen = 0, reason = "", notice = 0, asker = 0, asked = 0 }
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
    return tidy(Config.DatabaseAccount(number))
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
