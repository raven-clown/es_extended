--@ The account of a gang, for what a new logo costs. Out of the box it is the one of raven_banking. For another bank change these two
--@ functions, or set from in config.logo.lua to an account of the player

local RESOURCE <const> = "raven_banking"
local TRIES <const> = 3
--@ Other changes of gangs wait behind this, so an answer that never comes may not hold them up
local ANSWER_MS <const> = 5000
--@ When a bank that could not say whether the money left is asked again, in seconds
local LATER <const> = { 10, 30, 60, 300, 900 }

---@return boolean|nil ok nil when there was no answer in time
local function ask(name, ...)
    local given, answer = table.pack(...), nil
    CreateThread(function()
        answer = table.pack(pcall(function()
            return exports[RESOURCE][name](exports[RESOURCE], table.unpack(given, 1, given.n))
        end))
    end)
    local ends = GetGameTimer() + ANSWER_MS
    while not answer and GetGameTimer() < ends do
        Wait(0)
    end
    if answer then
        return table.unpack(answer, 1, answer.n)
    end
end

---@return integer|nil balance nil when there is no account, or no bank
function Config.BankBalance(gangId)
    if GetResourceState(RESOURCE) ~= "started" then
        return nil
    end
    local ok, balance = ask("getBalance", "gang:" .. gangId)
    return ok and tonumber(balance) or nil
end

--@ The same ref never takes twice
---@param ref string
---@return boolean paid, string|nil why "no_money" or "no_bank"
function Config.BankTake(gangId, amount, note, ref)
    --@ Once the bank was asked and did not know, only a yes or an empty account says for sure what happened
    local unsure = false
    ---@return boolean|nil paid nil when nobody knows
    local function take()
        local ok, paid, why
        if GetResourceState(RESOURCE) == "started" then
            ok, paid, why = ask("remove", "gang:" .. gangId, amount, { note = note, ref = ref })
            if ok and paid == true then
                return true
            elseif ok and why == "no_money" then
                return false, why
            elseif ok == nil or ok and why == "database" then
                unsure = true
                return nil, ok == nil and "late" or nil
            end
        end
        if unsure then
            return nil
        end
        return false, "no_bank"
    end

    for _ = 1, TRIES do
        local paid, why = take()
        if paid ~= nil then
            return paid, why
        elseif why == "late" then
            break
        end
        Wait(500)
    end
    --@ The gang has its logo now and pays as soon as the bank answers
    CreateThread(function()
        for _, seconds in ipairs(LATER) do
            Wait(seconds * 1000)
            local paid = take()
            if paid then
                return
            elseif paid == false then
                break
            end
        end
        Console.warning("logos", "the gang %d has a new logo and did not pay %d for it, the bank gave no answer in time (%s)", gangId, amount, ref)
    end)
    return true
end
