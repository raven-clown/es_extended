--@ The other resources raven_agency talks to: the bank and the phone. Change this file to use another one. Whatever is not running is left
--@ out: its card or its column is gone

local WAIT_MS <const> = 10000

--@ A resource that stops never answers what it was asked before that
---@param resource string
---@param name string of the export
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
---@return boolean opened
function Config.Bank.open(playerId)
    local answered, ok = Config.Call("raven_banking", "open", playerId)
    return answered == true and ok ~= false and ok ~= nil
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
