BankAccounts = {}

--@ The accounts themselves: finding, opening and closing them. Money is moved in server/moves.lua

local Accounts, Number, Locks, M = BankAccounts, BankNumber, BankLocks, BankMove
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

local function tidy(row)
    if not row then
        return nil
    end
    row.id, row.number, row.color = math.tointeger(row.id), math.tointeger(row.number), math.tointeger(row.color) or 1
    row.balance, row.state = math.tointeger(row.balance), math.tointeger(row.state)
    return row
end

--@ A new account with a number nobody has
---@return table account
function Accounts.add(owner, kind, name, color, state)
    local entry = book.kind(kind)
    local room = Number.room(entry.prefix)
    for try = 1, TRIES do
        local number = Number.make(entry.prefix, math.random(0, room - 1))
        if not Config.DatabaseNumber(number) then
            local account = { number = number, kind = kind, owner = owner, name = name or "", color = color or entry.color, balance = 0, state = state or M.OPEN }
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
    if row then
        row.uid = math.tointeger(row.uid)
    end
    return row
end

return Accounts
