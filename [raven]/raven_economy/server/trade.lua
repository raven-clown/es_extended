EconomyTrade = {}

local MAX_TOTAL <const> = 1000000000
local EPSILON <const> = 0.005

local function same(a, b)
    return math.abs(a - b) < EPSILON
end

local function current(player, e)
    if e.t == "item" then
        return player.count(e.name)
    end
    return player.money(e.name) or 0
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
function EconomyTrade.check(player, give, get, items)
    local taken = {}
    for i = 1, #give do
        local e = give[i]
        if e.t == "item" then
            if not items[e.name] then
                return "failed", e.name
            end
            if player.count(e.name) < e.count then
                return "missing", e.name
            end
            taken[e.name] = e.count
        else
            local money = player.money(e.name)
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
            if limit and limit >= 0 and player.count(e.name) - (taken[e.name] or 0) + e.count > limit then
                return "full", e.name
            end
        elseif e.t == "tickets" then
            if not player.addTickets then
                return "failed", e.name
            end
        elseif not player.money(e.name) then
            return "failed", e.name
        end
    end
    if delta > 0 and player.weight() + delta > player.maxWeight() then
        return "full"
    end
    return nil
end

local function apply(player, e, sign, reason, force)
    if e.t == "tickets" then
        return (sign > 0 and player.addTickets or player.removeTickets)(e.count)
    end
    local before = current(player, e)
    local why
    if e.t == "item" then
        if sign < 0 then
            player.removeItem(e.name, e.count, reason)
        else
            why = player.addItem(e.name, e.count, reason, force)
        end
    elseif sign < 0 then
        player.removeMoney(e.name, e.count, reason)
    else
        player.addMoney(e.name, e.count, reason)
    end
    return (current(player, e) - before) * sign, why
end

local function undo(player, done, reason)
    local broken = {}
    local gone = player.gone ~= nil and player.gone()
    local function back(step)
        local e = { t = step.e.t, name = step.e.name, count = step.moved }
        local ok, moved
        if e.t == "tickets" or not gone then
            ok, moved = pcall(apply, player, e, -step.sign, reason, true)
        end
        moved = ok and moved or 0
        if not same(moved, step.moved) then
            broken[#broken + 1] = { t = e.t, name = e.name, count = step.moved - moved, sign = -step.sign }
        end
    end
    --@ Tickets have to wait for the gang system, the player gets everything else back before that
    for _, late in ipairs({ false, true }) do
        for i = #done, 1, -1 do
            if done[i].moved > 0 and (done[i].e.t == "tickets") == late then
                back(done[i])
            end
        end
    end
    return broken
end

local REASONS <const> = { limit = "full", tickets_full = "tickets_full" }

--@ Takes give and hands out get as one unit. On any failure everything already moved is put back, past the item limit if needed.
--@ Every step is checked by reading the count or balance before and after, not by return values.
--@ A give the core refuses for the item limit fails as "full".
--@ Tickets come last, they are the only step that waits. player.addTickets and player.removeTickets answer how many moved,
--@ player.gone is true once nothing can be put into the hands of the player any more.
--@ Returns true, or false, a reason, the name it failed on and the steps that could not be put back
function EconomyTrade.run(player, give, get, items, reason)
    local why, name = EconomyTrade.check(player, give, get, items)
    if why then
        return false, why, name
    end

    local done = {}
    local steps = {}
    for i = 1, #give do
        steps[#steps + 1] = { e = give[i], sign = -1 }
    end
    for _, late in ipairs({ false, true }) do
        for i = 1, #get do
            if (get[i].t == "tickets") == late then
                steps[#steps + 1] = { e = get[i], sign = 1 }
            end
        end
    end

    for i = 1, #steps do
        local step = steps[i]
        local ok, moved, why = pcall(apply, player, step.e, step.sign, reason)
        moved = ok and moved or 0
        step.moved = moved
        done[#done + 1] = step
        if not ok or not same(moved, step.e.count) then
            local broken = undo(player, done, (reason or "Trade") .. " (refund)")
            return false, ok and REASONS[why] or "failed", step.e.name, broken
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
