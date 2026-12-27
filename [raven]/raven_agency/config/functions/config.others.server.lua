--@ The other resources raven_agency talks to: the bank, the phone, and whoever knows what the members did. Change this file to use another one. Whatever is not running is left
--@ out: its card or its column is gone

local WAIT_MS <const> = 10000

--@ A resource that stops never answers what it was asked before that
---@param resource string
---@param name string of the export
---@param ... any the values for the %s of the text
---@return boolean answered
---@return any ... What it answered. Without an answer the mistake, nil when it is not running or took too long
function Config.Call(resource, name, ...)
    if GetResourceState(resource) ~= "started" then
        return false
    end
    local args, waiting, over = table.pack(...), promise.new(), false
    local function finish(answer)
        if not over then
            over = true
            waiting:resolve(answer)
        end
    end
    Citizen.CreateThreadNow(function()
        finish(table.pack(pcall(function()
            return exports[resource][name](exports[resource], table.unpack(args, 1, args.n))
        end)))
    end)
    if not over then
        SetTimeout(WAIT_MS, function()
            finish({ n = 1, false })
        end)
    end
    local answer = Citizen.Await(waiting)
    return table.unpack(answer, 1, answer.n)
end

Config.Bank = {}

--@ What is in an account, nil when there is none, when it is not known, or when the bank does not let this player see it
---@param playerId integer the server id of the player
---@param account string "job:police"
---@return integer|nil
function Config.Bank.balance(playerId, account)
    local answered, may = Config.Call("raven_banking", "can", playerId, account, "see")
    if not answered or may ~= true then
        return nil
    end
    local told, money = Config.Call("raven_banking", "getBalance", account)
    return told and math.tointeger(tonumber(money)) or nil
end

--@ Opens the bank for the player, where money is put in and taken out
---@param playerId integer the server id of the player
---@return boolean opened
function Config.Bank.open(playerId)
    local answered, ok = Config.Call("raven_banking", "open", playerId)
    return answered == true and ok ~= false and ok ~= nil
end

--@ The next three are for the pay

--@ Whether there is money to pay with at all
---@param account string|nil
---@return boolean|nil nil when nobody can say it right now, for example while the bank starts
---@return boolean|nil unknown the bank is there and has no such account
function Config.Bank.has(account)
    if not account or GetResourceState("raven_banking") == "missing" then
        return false
    end
    local answered, found = Config.Call("raven_banking", "getAccount", account)
    if not answered or found == false then
        return nil
    end
    return found ~= nil, found == nil
end

--@ What is in an account, no matter who asks
---@param account string the account: "money", "bank" or "black_money"
---@return integer|nil nil when it is not known
function Config.Bank.money(account)
    local answered, money = Config.Call("raven_banking", "getBalance", account)
    return answered and math.tointeger(tonumber(money)) or nil
end

--@ Pays a member out of the account, also while they are away. ref is always the same for the same line: the bank pays it once, no matter how
--@ often it is asked, but it only remembers it for 30 days
---@param account string the name of the account of the agency
---@param identifier string the identifier of the character
---@param amount integer how much
---@param ref string always the same for the same line
---@param note string what the history says
---@return string "paid", "short" when the account does not have it, "gone" when there is nobody to pay, "used" when the bank has paid something else
---   with this ref, or "wait": ask again with the same ref
---@return string|nil why
function Config.Bank.pay(account, identifier, amount, ref, note)
    local answered, ok, why = Config.Call("raven_banking", "transfer", account, "main:" .. identifier, amount, { ref = ref, note = note })
    if not answered then
        return "wait", ok and tostring(ok) or nil
    elseif ok == true then
        return "paid"
    elseif why == "no_money" then
        return "short"
    elseif why == "ref_used" then
        return "used"
    elseif why == "bad_number" and Config.Bank.has(account) then
        return "gone"
    end
    return "wait", tostring(why)
end

local warned = {}

--@ What the members did in a time, see README for what comes back
---@param work table { resource, export } from config.agencies.lua
---@param from integer the first moment, seconds since 1970
---@param to integer the last moment, seconds since 1970
---@return table[]|nil nil when nobody knows right now, then nothing is paid until it is known
function Config.Work(work, from, to)
    if GetResourceState(work.resource) == "missing" then
        return {}
    end
    local answered, list = Config.Call(work.resource, work.export, from, to)
    if answered and type(list) == "table" then
        return list
    --@ Only this one, it can be the export of another resource that is missing inside of it
    elseif not answered and tostring(list):find(("No such export %s in resource %s"):format(work.export, work.resource), 1, true) then
        if not warned[work.resource] then
            warned[work.resource] = true
            Console.warning("pay", "%s has no export %s, only the time on duty is paid. Is it an older version?", work.resource, work.export)
        end
        return {}
    end
    return nil
end

Config.Phone = {}

---@return boolean
function Config.Phone.here()
    return GetResourceState("raven_phone") == "started"
end

--@ The number of a character, also when they are away, as it is shown
---@param identifier string
---@return string|false|nil number false when they have none, nil when the phone did not answer
function Config.Phone.number(identifier)
    local answered, number = Config.Call("raven_phone", "getNumber", identifier)
    if not answered then
        return nil
    elseif not number then
        return false
    end
    local told, text = Config.Call("raven_phone", "formatNumber", number)
    return tostring(told and text or number)
end
