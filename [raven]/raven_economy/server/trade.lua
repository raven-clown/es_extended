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
        local moved, why = (sign > 0 and player.addTickets or player.removeTickets)(e.count)
        if type(moved) ~= "number" or not math.tointeger(moved) or moved < 0 or moved > e.count then
            return nil, "unclear"
        end
        return moved, why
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

local function left(player)
    return player.gone ~= nil and player.gone()
end

--@ Rewards are taken back before anything given returns. When tickets can not be taken back, or nobody knows how many were added,
--@ what was given for them stays away and is reported
local function undo(player, done, reason)
    local broken, kept = {}, false
    local function back(step)
        local e = { t = step.e.t, name = step.e.name, count = step.moved }
        local ok, moved
        if e.t == "tickets" or not kept and not left(player) then
            ok, moved = pcall(apply, player, e, -step.sign, reason, true)
        end
        moved = ok and moved or 0
        if not same(moved, e.count) then
            broken[#broken + 1] = { t = e.t, name = e.name, count = e.count - moved, sign = -step.sign }
            kept = kept or e.t == "tickets"
        end
    end
    for i = #done, 1, -1 do
        local step = done[i]
        if step.unclear then
            kept = true
            broken[#broken + 1] = { t = step.e.t, name = step.e.name, count = step.e.count, sign = -step.sign }
        elseif step.moved > 0 then
            back(step)
        end
    end
    return broken
end

local REASONS <const> = { limit = "full", tickets_full = "tickets_full", unclear = "unclear" }

--@ Takes give and hands out get as one unit. On any failure everything already moved is put back, past the item limit if needed.
--@ Every step is checked by reading the count or balance before and after, not by return values.
--@ A give the core refuses for the item limit fails as "full".
--@ Tickets are the only step that waits, so they come before the other rewards: nobody has a reward in the hand that can still
--@ be undone. player.addTickets and player.removeTickets answer how many moved, player.gone is true once nothing can be put into
--@ the hands of the player any more. The gang keeps its tickets when the player left meanwhile.
--@ Returns true or false, a reason, the name it failed on and what the player still has to get or give back
function EconomyTrade.run(player, give, get, items, reason)
    local why, name = EconomyTrade.check(player, give, get, items)
    if why then
        return false, why, name
    end

    local done = {}
    local steps, rest = {}, {}
    for i = 1, #give do
        steps[#steps + 1] = { e = give[i], sign = -1 }
    end
    for i = 1, #get do
        if get[i].t == "tickets" then
            steps[#steps + 1] = { e = get[i], sign = 1 }
        else
            rest[#rest + 1] = get[i]
        end
    end
    for i = 1, #rest do
        steps[#steps + 1] = { e = rest[i], sign = 1 }
    end

    local function fail(because, which)
        return false, because, which, undo(player, done, (reason or "Trade") .. " (refund)")
    end

    for i = 1, #steps do
        local step = steps[i]
        local ok, moved, refused = pcall(apply, player, step.e, step.sign, reason)
        step.moved, step.unclear = ok and moved or 0, ok and refused == "unclear"
        done[#done + 1] = step
        if not ok or not same(step.moved, step.e.count) then
            return fail(ok and REASONS[refused] or "failed", step.e.name)
        end
        if step.e.t == "tickets" and #rest > 0 then
            if left(player) then
                local missing = {}
                for n = 1, #rest do
                    missing[n] = { t = rest[n].t, name = rest[n].name, count = rest[n].count, sign = 1 }
                end
                return true, nil, nil, missing
            end
            why, name = EconomyTrade.check(player, {}, rest, items)
            if why then
                return fail(why, name)
            end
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
