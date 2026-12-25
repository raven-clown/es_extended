--@ The account of a gang, for what a new logo costs. Out of the box it is the one of raven_banking. For another bank change these two
--@ functions, or set from in config.logo.lua to an account of the player

local RESOURCE <const> = "raven_banking"
local TRIES <const> = 3

---@return integer|nil balance nil when there is no account, or no bank
function Config.BankBalance(gangId)
    if GetResourceState(RESOURCE) ~= "started" then
        return nil
    end
    local ok, balance = pcall(function()
        return exports[RESOURCE]:getBalance("gang:" .. gangId)
    end)
    return ok and tonumber(balance) or nil
end

--@ The same ref never takes twice
---@param ref string
---@return boolean paid, string|nil why "no_money" or "no_bank"
function Config.BankTake(gangId, amount, note, ref)
    for _ = 1, TRIES do
        if GetResourceState(RESOURCE) ~= "started" then
            return false, "no_bank"
        end
        local ok, paid, why = pcall(function()
            return exports[RESOURCE]:remove("gang:" .. gangId, amount, { note = note, ref = ref })
        end)
        if ok and paid == true then
            return true
        elseif not ok or why ~= "database" then
            return false, why == "no_money" and why or "no_bank"
        end
        Wait(500)
    end
    --@ The bank can not say whether the money left. Nobody pays for a logo they do not get, so this counts as paid
    Console.warning("logos", "the bank did not answer whether the gang %d paid %d (%s)", gangId, amount, ref)
    return true
end
