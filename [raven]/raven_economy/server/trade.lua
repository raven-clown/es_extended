EconomyTrade = {}

local MAX_TOTAL <const> = 1000000000
local EPSILON <const> = 0.005

local function same(a, b)
    return math.abs(a - b) < EPSILON
end

local function itemCount(xPlayer, name)
    local it = xPlayer.getInventoryItem(name)
    return it and tonumber(it.count) or 0
end

local function balance(xPlayer, name)
    local acc = xPlayer.getAccount(name)
    return acc and tonumber(acc.money) or nil
end

local function current(xPlayer, e)
    if e.t == "item" then
        return itemCount(xPlayer, e.name)
    end
    return balance(xPlayer, e.name) or 0
end

--@ Sums one side of an offer times the amount, same names merged, in a fixed order
function EconomyTrade.totals(side, times)
    local map, order = {}, {}
    for i = 1, #side do
        local e = side[i]
        local key = e.t .. ":" .. e.name
        local n = e.count * times
        if n > MAX_TOTAL then
            return nil
        end
        if map[key] then
            map[key].count = map[key].count + n
            if map[key].count > MAX_TOTAL then
                return nil
            end
        else
            map[key] = { t = e.t, name = e.name, count = n }
            order[#order + 1] = map[key]
        end
    end
    return order
end

--@ Checks a trade without changing anything. Returns nil when it can run, or a reason and the name it failed on
function EconomyTrade.check(xPlayer, give, get, items)
    local taken = {}
    for i = 1, #give do
        local e = give[i]
        if e.t == "item" then
            if not items[e.name] then
                return "failed", e.name
            end
            if itemCount(xPlayer, e.name) < e.count then
                return "missing", e.name
            end
            taken[e.name] = e.count
        else
            local money = balance(xPlayer, e.name)
            if not money then
                return "failed", e.name
            end
            if money < e.count then
                return "missing", e.name
            end
        end
    end

    local delta = 0
    for i = 1, #give do
        local e = give[i]
        if e.t == "item" then
            delta = delta - (tonumber(items[e.name].weight) or 0) * e.count
        end
    end
    for i = 1, #get do
        local e = get[i]
        if e.t == "item" then
            local def = items[e.name]
            if not def then
                return "failed", e.name
            end
            delta = delta + (tonumber(def.weight) or 0) * e.count
            local limit = tonumber(def.limit)
            if limit and limit >= 0 and itemCount(xPlayer, e.name) - (taken[e.name] or 0) + e.count > limit then
                return "full", e.name
            end
        elseif not balance(xPlayer, e.name) then
            return "failed", e.name
        end
    end
    if delta > 0 and xPlayer.getWeight() + delta > xPlayer.getMaxWeight() then
        return "full"
    end
    return nil
end

local function apply(xPlayer, e, sign, reason, force)
    local before = current(xPlayer, e)
    local why
    if e.t == "item" then
        if sign < 0 then
            xPlayer.removeInventoryItem(e.name, e.count, reason)
        else
            local _
            _, why = xPlayer.addInventoryItem(e.name, e.count, reason, force)
        end
    elseif sign < 0 then
        xPlayer.removeAccountMoney(e.name, e.count, reason)
    else
        xPlayer.addAccountMoney(e.name, e.count, reason)
    end
    return (current(xPlayer, e) - before) * sign, why
end

local function undo(xPlayer, done, reason)
    local broken = {}
    for i = #done, 1, -1 do
        local step = done[i]
        if step.moved > 0 then
            local back = { t = step.e.t, name = step.e.name, count = step.moved }
            local ok, moved = pcall(apply, xPlayer, back, -step.sign, reason, true)
            moved = ok and moved or 0
            if not same(moved, step.moved) then
                broken[#broken + 1] = { t = back.t, name = back.name, count = step.moved - moved, sign = -step.sign }
            end
        end
    end
    return broken
end

--@ Takes give and hands out get as one unit. On any failure everything already moved is put back, past the item limit if needed.
--@ Every step is checked by reading the count or balance before and after, not by return values.
--@ A give the core refuses for the item limit fails as "full".
--@ Returns true, or false, a reason, the name it failed on and the steps that could not be put back
function EconomyTrade.run(xPlayer, give, get, items, reason)
    local why, name = EconomyTrade.check(xPlayer, give, get, items)
    if why then
        return false, why, name
    end

    local done = {}
    local steps = {}
    for i = 1, #give do
        steps[#steps + 1] = { e = give[i], sign = -1 }
    end
    for i = 1, #get do
        steps[#steps + 1] = { e = get[i], sign = 1 }
    end

    for i = 1, #steps do
        local step = steps[i]
        local ok, moved, why = pcall(apply, xPlayer, step.e, step.sign, reason)
        moved = ok and moved or 0
        step.moved = moved
        done[#done + 1] = step
        if not ok or not same(moved, step.e.count) then
            local broken = undo(xPlayer, done, (reason or "Trade") .. " (refund)")
            return false, ok and why == "limit" and "full" or "failed", step.e.name, broken
        end
    end
    return true
end

local function askInventory(src)
    return exports.raven_inventory:isLocked(src)
end

--@ True while raven_inventory holds the player (hands up, searched or robbed). Stopped or erroring never blocks
function EconomyTrade.inventoryLocked(src)
    if GetResourceState("raven_inventory") ~= "started" then
        return false
    end
    local ok, locked = pcall(askInventory, src)
    return ok and locked == true
end

return EconomyTrade
