--@ The other resources raven_ambulance talks to: bills, the bank, gangs and carrying. Change this file to use another one. Whatever is not
--@ running is left out: its button or its entry in the menu is gone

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

local function installed(resource)
    local state = GetResourceState(resource)
    return state ~= "missing" and state ~= "unknown"
end

Config.Bills = {}

--@ Whether fees go out as bills. A resource that is there but not running right now counts, its bills wait
---@return boolean
function Config.Bills.here()
    return installed("raven_billing")
end

--@ Writes a bill. The same ref again has to write nothing and answer like the first time, that is how a bill is never written twice
---@param identifier string who has to pay, also when they are not here
---@param amount integer how much
---@param reason string what stands on the bill
---@param ref string
---@param agency string the job that gets the money
---@param minutes integer the time in minutes
---@return integer|false|nil bill its number, false when there will never be one, nil when nobody knows, then it is asked again
---@return string|nil why
function Config.Bills.write(identifier, amount, reason, ref, agency, minutes)
    local answered, ok, value = Config.Call("raven_billing", "create", identifier, { amount = amount, reason = reason, agency = agency, minutes = minutes, ref = ref })
    if not answered then
        return nil, ok
    end
    if ok then
        return math.tointeger(tonumber(value)) or 0
    end
    if value == "database" or value == "not_ready" or value == "offline" or value == nil then
        return nil, value
    end
    return false, value
end

--@ What a bill costs and what was paid of it, both 0 when it was cancelled or declined
---@param bill table as raven_billing shows it, in its events and in getBill
---@return { fee: integer, paid: integer }
function Config.Bills.sums(bill)
    if bill.state == "cancelled" or bill.state == "declined" then
        return { fee = 0, paid = 0 }
    end
    return { fee = math.max(0, math.floor(tonumber(bill.amount) or 0)), paid = math.max(0, math.floor(tonumber(bill.paid) or 0)) }
end

--@ The same for the number of a bill, as it is now
---@param bill integer
---@return { fee: integer, paid: integer }|false|nil bill false when there is no such bill any more, nil when nobody knows, then it is asked again
function Config.Bills.of(bill)
    local answered, found = Config.Call("raven_billing", "getBill", bill)
    if not answered or found == false then
        return nil
    elseif type(found) ~= "table" then
        return false
    end
    return Config.Bills.sums(found)
end

Config.Bank = {}

--@ Puts money into an account. The same ref again has to do nothing and answer like the first time
---@param account string the account: "money", "bank" or "black_money"
---@param amount integer how much
---@param ref string the same one never counts twice
---@param note string what the history says
---@return boolean|nil ok false when it will never work, nil when nobody knows, then it is asked again
function Config.Bank.add(account, amount, ref, note)
    if not installed("raven_banking") then
        return false
    end
    local answered, ok, why = Config.Call("raven_banking", "add", account, amount, { ref = ref, note = note })
    if not answered or not ok and (why == "database" or why == "not_ready" or why == nil) then
        return nil
    end
    return ok and true or false
end

Config.Gang = {}

--@ The members of the player's gangs who are here, without the player
---@param playerId integer the server id of the player
---@param types string[]
---@return integer[]|nil members player ids, nil without a gang
function Config.Gang.members(playerId, types)
    local out, seen, found = {}, { [playerId] = true }, false
    for _, kind in ipairs(types) do
        local answered, gang = Config.Call("raven_gangsystem", "getGang", playerId, kind)
        if answered and type(gang) == "table" and gang.id then
            found = true
            local told, list = Config.Call("raven_gangsystem", "getOnline", gang.id)
            for _, id in ipairs(told and type(list) == "table" and list or {}) do
                if not seen[id] then
                    seen[id] = true
                    out[#out + 1] = id
                end
            end
        end
    end
    return found and out or nil
end

Config.Phone = {}

---@return boolean
function Config.Phone.here()
    return GetResourceState("raven_phone") == "started"
end

--@ The number of somebody who called, for the window of the medics. nil shows none
---@param identifier string
---@return string|nil
function Config.Phone.number(identifier)
    local answered, number = Config.Call("raven_phone", "getNumber", identifier)
    if not answered or not number then
        return nil
    end
    local told, text = Config.Call("raven_phone", "formatNumber", number)
    return tostring(told and text or number)
end

--@ What a medic chose for one of their work notifications on the phone. Waits for the answer
---@param playerId integer the server id of the player
---@param row string "queue" is the question of the queue
---@return table|nil { off = boolean, quiet = os.time until when they turned everything off }, nil when no phone knows
function Config.Phone.work(playerId, row)
    local answered, rows = Config.Call("raven_phone", "getWork", playerId, { row })
    local found = answered and type(rows) == "table" and rows[row] or nil
    return found and { off = found.bits & 1 ~= 0, quiet = found.quiet } or nil
end

---@param changed fun(playerId: integer) somebody changed their work notifications
---@param gone fun() the phone does not run any more
function Config.Phone.watch(changed, gone)
    AddEventHandler("raven_phone:workChanged", function(playerId)
        changed(tonumber(playerId))
    end)
    AddEventHandler("onResourceStop", function(name)
        if name == "raven_phone" then
            gone()
        end
    end)
end

Config.Carry = {}

---@return boolean
function Config.Carry.here()
    return GetResourceState("raven_hold") == "started"
end

---@param medicId integer the server id of the medic
---@param targetId integer the server id of the other player
---@param pose string the key of the pose
---@return boolean done, string|nil why
function Config.Carry.pick(medicId, targetId, pose)
    local answered, ok, why = Config.Call("raven_hold", "carry", medicId, targetId, pose)
    return answered == true and ok ~= false and ok ~= nil, why
end

---@param medicId integer the server id of the medic
---@return boolean done
function Config.Carry.drop(medicId)
    local answered, ok = Config.Call("raven_hold", "release", medicId)
    return answered == true and ok ~= false and ok ~= nil
end

--@ True while somebody carries the player, then their body is not moved
---@param playerId integer the server id of the player
---@return boolean carried, integer|nil by
function Config.Carry.carried(playerId)
    if not Config.Carry.here() then
        return false
    end
    local answered, is, by = Config.Call("raven_hold", "isCarried", playerId)
    return answered == true and is ~= nil and is ~= false, by
end

--@ Whoever carries the player lets go, before they are taken somewhere else
---@param playerId integer the server id of the player
function Config.Carry.free(playerId)
    local carried, by = Config.Carry.carried(playerId)
    if carried and by then
        Config.Carry.drop(by)
    end
end
