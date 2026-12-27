--@ The account of a gang, for what a change of its name, badge or logo costs. Out of the box it is the one of raven_banking. For
--@ another bank change these two functions, or set from in config.fields.lua to an account of the player

local RESOURCE <const> = "raven_banking"
local TRIES <const> = 3
--@ Other changes of gangs wait behind this, so an answer that never comes may not hold them up
local ANSWER_MS <const> = 5000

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

---@param gangId integer the id of the gang
---@return integer|nil balance nil when there is no account, or no bank
function Config.BankBalance(gangId)
    if GetResourceState(RESOURCE) ~= "started" then
        return nil
    end
    local ok, balance = ask("getBalance", "gang:" .. gangId)
    return ok and tonumber(balance) or nil
end

--@ The same ref never takes twice, also after a restart. It is asked again with it when nobody knows whether the money left
---@param gangId integer the id of the gang
---@param amount integer how much
---@param note string what the history of the bank says
---@param ref string
---@return boolean paid, string|nil why "no_money" or "no_bank" with false. "later" with true: the gang keeps its change for now, and
--- this is called again until the answer is certain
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
    return true, "later"
end
