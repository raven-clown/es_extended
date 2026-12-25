BankGangs = {}

--@ What happens to the account of a gang when the gang changes. While it can come back nobody gets at the money, because nobody is in it.
--@ When it is gone for good, what is left goes to whoever led it last. The bank remembers name and leader itself, a gang that is gone
--@ can not be asked any more

local Gangs, Desk, Accounts, Members, Moves, People, Locks = BankGangs, BankDesk, BankAccounts, BankMembers, BankMoves, BankPeople, BankLocks
local M, Rights = BankMove, BankRights
local book <const> = Accounts.book

local DAY <const> = 86400
local SOON <const> = 300
local PART <const> = 200
--@ Since when a gang is gone that will never come back
local FOREVER <const> = 1
--@ How often the money of a gang is tried again that could not leave yet
local AGAIN <const> = 600000

local waiting, late = {}, false
--@ Gangs that will never come back and where that is not written down yet
local removed = {}

---@return table|false|nil gang false when there is none, nil when nobody can say
local function ask(id)
    return RavenHooks.ask("Gang", nil, id)
end

local function accountOf(id)
    return Accounts.tidy(Config.DatabaseAccounts(Rights.gangOwner(id))[1])
end

---@param run fun(account: table) With the account as it is now, only when there is one
local function alone(id, run, other)
    local account = accountOf(id)
    if not account then
        return nil
    end
    return Locks.run({ "share:" .. account.id, "account:" .. account.id, other and "account:" .. other or nil }, function()
        local now = accountOf(id)
        if now and now.id == account.id then
            return run(now)
        end
    end)
end

--@ Keeps the name and the leader the gang has now
function Gangs.follow(id)
    alone(id, function(account)
        local gang, owner = ask(id), Rights.gangOwner(id)
        if not gang then
            return
        end
        local row, leader = Config.DatabasePerson(owner), gang.leader and People.find(gang.leader)
        if row and gang.name and row.name ~= gang.name then
            Config.DatabaseNamePerson(math.tointeger(row.uid), gang.name)
            Desk.touched(account.id)
        end
        local uid = leader and leader.uid or account.asker
        --@ It may have been disbanded while the database answered
        if (uid ~= account.asker or account.asked ~= 0) and ask(id) then
            Config.DatabaseAsk(account.id, uid, 0)
        end
    end)
end

---@param at integer
---@param leader string|nil
local function gone(id, at, leader)
    alone(id, function(account)
        local person = leader and People.find(leader)
        --@ It is back already, or it was written down before
        if ask(id) or account.asked == at then
            return
        end
        Config.DatabaseAsk(account.id, person and person.uid or account.asker, at)
        Desk.touched(account.id)
    end)
end

local function tell(account, text, ...)
    Console.warning("gangs", "account %s of %s: " .. text, tostring(account.number), account.owner, ...)
end

--@ Pays out what is left and closes the account, both in one step
---@param over integer Only when it is gone since then or longer
---@return boolean done false when it is worth another try soon. A frozen account and one without an heir wait for the next day
function Gangs.settle(id, over)
    if book.gangs.gangs.rest == false then
        return true
    end
    local account = accountOf(id)
    if not account then
        return true
    end
    local to = account.balance > 0 and Accounts.heir(account.asker) or nil
    return alone(id, function(now)
        local gang = ask(id)
        if gang or now.asked == 0 or now.asked > over then
            return true
        end
        if gang == nil or not RavenHooks.ask("GangsReady", false) then
            return false
        end
        if Members.frozen(now, book.features) then
            tell(now, "%d are left, but it is frozen", now.balance)
            return true
        end
        local rest, done, why = now.balance, nil, nil
        --@ Money or another leader came in between
        if now.asker ~= account.asker or rest > 0 and account.balance == 0 then
            return false
        end
        if rest > 0 then
            if not to or to.id == now.id then
                tell(now, "nobody is known who could get the %d that are left", rest)
                return true
            end
            local info = { kind = M.KIND.close, fee = 0, held = true, whole = true, ref = "gang:" .. now.id }
            done, why = Moves.run({ account = now }, { person = to.kind == "main" and People.find(to.owner) or nil, account = to }, rest, info)
        else
            done, why = Config.DatabaseClose(now.id), "account_busy"
        end
        if not done then
            --@ Only the answer may have been lost
            local read, still = pcall(accountOf, id)
            if not read or still then
                tell(now, "the %d that are left could not leave yet: %s", rest, tostring(why))
                return false
            end
        end
        --@ It is closed, so nobody looks at it again and nothing that goes wrong from here on may stop the rest
        for _, write in ipairs({
            function() Config.DatabaseForget(now.id) end,
            function() Members.log(now, "gone", nil, now.asker > 0 and now.asker or nil, nil, tostring(rest)) end,
        }) do
            local written, problem = pcall(write)
            if not written then
                Console.error("gangs", "the account %s of %s is closed, but not everything about it could be written down: %s", tostring(now.number), now.owner, tostring(problem))
            end
        end
        Config.FrameworkLog("Gang account closed", ("%s: %d to %s"):format(now.owner, rest, to and to.owner or "-"), nil, {
            { name = "Account", value = BankNumber.show(now.number, Config.NumberFormat) },
            { name = "Amount", value = Config.Currency .. rest },
            { name = "To", value = to and BankNumber.show(to.number, Config.NumberFormat) or "-" },
        }, { account = now.number, amount = rest })
        Desk.touched(now.id)
        if to then
            Desk.refresh(to.owner)
            Desk.touched(to.id)
        end
        return true
    end, to and to.kind ~= "main" and to.id or nil) ~= false
end

--@ A gang that will never come back
---@return boolean done
local function forget(id)
    gone(id, FOREVER)
    removed[id] = nil
    return Gangs.settle(id, FOREVER)
end

--@ Every account once: names and leaders that changed, gangs that disappeared, and money that could not leave
---@return boolean done
function Gangs.sweep()
    if not RavenHooks.ask("GangsReady", false) then
        return true
    end
    local days = book.gangs.gangs.days
    local after, done, over, silent = 0, true, os.time() - days * DAY, 0
    while after do
        local rows = Config.DatabaseOfKind(book.gangs.name, after, PART)
        for _, row in ipairs(rows) do
            Accounts.tidy(row)
            local id = Rights.gangOf(row.owner)
            local gang = id and ask(id)
            if gang then
                removed[id] = nil
                Gangs.follow(id)
            elseif id and removed[id] then
                done = forget(id) and done
            elseif id and gang == nil then
                silent = silent + 1
                --@ Its money should have left already
                done = done and (row.asked == 0 or row.asked > over or book.gangs.gangs.rest == false)
            elseif id and row.asked == 0 then
                gone(id, os.time())
                if book.gangs.gangs.rest ~= false then
                    tell(row, "there is no such gang any more. If it is not back in %d days the account closes and what is left goes out", days)
                end
            elseif id and row.asked <= over then
                done = Gangs.settle(id, over) and done
            end
        end
        after = #rows == PART and math.tointeger(rows[#rows].id) or nil
    end
    if silent > 0 then
        Console.warning("gangs", "%d gangs with an account could not be asked for, nothing happens to their money until that works again", silent)
    end
    return done
end

---@param run fun(...): boolean What was not done is tried again with a look at everything
local function sure(run, ...)
    local ok, done = pcall(run, ...)
    if not ok then
        Console.error("gangs", "the accounts of gangs could not be looked at, it is tried again: %s", tostring(done))
    end
    if ok and done or late then
        return
    end
    late = true
    Desk.aside(function()
        Wait(AGAIN)
        late = false
        sure(Gangs.sweep)
    end)
end

--@ A gang can change many times in a moment, that is one look
local function soon(id)
    if waiting[id] then
        return
    end
    waiting[id] = true
    Desk.aside(function()
        Wait(SOON)
        waiting[id] = nil
        Gangs.follow(id)
    end)
end

local on = {}

function on.member(id, identifier)
    local player = Config.FrameworkPlayerOf(identifier)
    if player then
        Desk.refreshSoon(player.source)
    end
    soon(id)
end

function on.changed(id)
    for _, playerId in ipairs(RavenHooks.ask("GangOnline", {}, id)) do
        Desk.refreshSoon(playerId)
    end
    soon(id)
end
on.restored = on.changed

function on.disbanded(id, leader)
    Desk.aside(gone, id, os.time(), leader)
end

function on.removed(id)
    removed[id] = true
    Desk.aside(sure, forget, id)
end

function on.ready()
    Desk.aside(sure, Gangs.sweep)
end

function Gangs.daily()
    if book.features.gang and book.gangs then
        sure(Gangs.sweep)
    end
end

function Gangs.start()
    if not book.features.gang or not book.gangs then
        return
    end
    RavenHooks.run("WatchGangs", on)
    Desk.aside(sure, Gangs.sweep)
end

return Gangs
