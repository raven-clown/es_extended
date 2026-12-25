BillBank = {}

--@ Every question to the bank. It is another resource, and one that stops in the middle of an answer never gives it. Nobody waits for
--@ longer than this, in ms

local Bank = BillBank
local PATIENCE <const> = 20000

---@return boolean ok, any answer
local function ask(run, ...)
    local waiting, over = promise.new(), false
    local function finish(ok, answer)
        if not over then
            over = true
            waiting:resolve({ ok = ok, answer = answer })
        end
    end
    local args = table.pack(...)
    Citizen.CreateThreadNow(function()
        finish(pcall(run, table.unpack(args, 1, args.n)))
    end)
    if not over then
        SetTimeout(PATIENCE, function()
            finish(false, "there was no answer")
        end)
    end
    local result = Citizen.Await(waiting)
    return result.ok, result.answer
end

---@param again boolean Whether it was asked before with this reference
---@return boolean|nil ok nil when nobody knows
function Bank.change(account, amount, ref, note, again)
    local ok, answer = ask(Config.Bank.change, account, amount, ref, note, again)
    if not ok then
        Console.error("payments", "the bank failed at %s: %s", ref, tostring(answer))
        return nil
    end
    return answer
end

---@return boolean
function Bank.has(account)
    local ok, there = ask(Config.Bank.has, account)
    return ok and there == true
end

---@return table[] accounts { number, name, balance }, boolean known false when the bank could not say it
function Bank.accounts(playerId, kinds)
    local ok, list = ask(Config.Bank.accounts, playerId, kinds)
    if not ok then
        Console.error("payments", "the accounts of %d could not be read: %s", playerId, tostring(list))
    end
    if ok and type(list) == "table" then
        return list, true
    end
    return {}, false
end

return Bank
