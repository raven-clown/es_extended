BankMain = {}

--@ The main account is the bank account of the framework: it alone knows the balance, here is only its number and its history.
--@ Everything another script adds or takes is heard and written down, what this resource does itself is not counted twice

local Main, History, Changes, M = BankMain, BankHistory, BankChanges, BankMove
--@ { [playerId] = { account = id of the main account, number, owner, balance = what it had last } }
local known = {}
local quiet = {}

function Main.join(playerId, account, balance)
    known[playerId] = { source = playerId, account = account.id, number = account.number, owner = account.owner, balance = balance }
end

--@ A change this resource made and wrote down itself
function Main.changed(playerId, row)
    if known[playerId] then
        Changes.main(known[playerId], row)
    end
end

function Main.leave(playerId)
    known[playerId], quiet[playerId] = nil, nil
end

--@ Changes in run are written down by whoever calls this. run may not wait
function Main.own(playerId, run)
    quiet[playerId] = (quiet[playerId] or 0) + 1
    local ok, answer = pcall(run)
    quiet[playerId] = quiet[playerId] > 1 and quiet[playerId] - 1 or nil
    if not ok then
        error(answer, 0)
    end
    return answer
end

local function heard(playerId, account, _, reason)
    local mine = known[playerId]
    if not mine or account ~= Config.Money.main then
        return
    end
    local before, now = mine.balance, Config.FrameworkMain(playerId)
    mine.balance = now
    if quiet[playerId] or now == before then
        return
    end
    local note = type(reason) == "string" and reason:lower() ~= "unknown" and BankWire.text(reason, Config.NoteMost) or ""
    Changes.other(mine, { kind = M.KIND.script, amount = now - before, after = now, note = note })
    if not Config.History.others then
        return
    end
    History.other(mine.account, now - before, now, note)
end

AddEventHandler(Config.EventRoute.moneyAdded, heard)
AddEventHandler(Config.EventRoute.moneyRemoved, heard)
AddEventHandler(Config.EventRoute.moneySet, heard)

return Main
