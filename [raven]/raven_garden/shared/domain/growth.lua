GardenGrowth = {}

--@ How far a plant is, worked out from the time that went by. A plant keeps three numbers: at, the second they were written down,
--@ grown, and water, the seconds it still lasts. Everything is whole numbers, so it does not matter how often somebody looks: a
--@ plant that was asked a thousand times stands exactly where one stands that was never asked.
--@ grown counts UNIT for every second with water at the usual speed

local Growth = GardenGrowth

Growth.UNIT = 1000

--@ The first span that is not over at t
local function after(spans, t)
    local low, high = 1, #spans + 1
    while low < high do
        local middle = (low + high) // 2
        local till = spans[middle].till
        if till and till <= t then
            low = middle + 1
        else
            high = middle
        end
    end
    return low
end

---@param at integer When grown and water were written down
---@param now integer
---@param need integer What grown has to reach
---@param rate integer Units each second with water
---@param full integer Seconds of water after a watering
---@param spans table[] { from, till }, times with rain in order. The last one has no till while it rains
---@return integer grown, integer water
function Growth.at(at, grown, water, now, need, rate, full, spans)
    local t = at
    local i = after(spans, t)
    while t < now and grown < need do
        local span = spans[i]
        while span and span.till and span.till <= t do
            i = i + 1
            span = spans[i]
        end
        local rains = span ~= nil and span.from <= t
        local stop = now
        if rains then
            water = full
            stop = math.min(now, span.till or now)
        elseif span then
            stop = math.min(now, span.from)
        end
        local wet = rains and stop - t or math.min(stop - t, water)
        local missing = (need - grown + rate - 1) // rate
        if missing <= wet then
            return need, rains and full or water - missing
        end
        grown = grown + wet * rate
        water = rains and full or water - wet
        t = stop
    end
    return math.min(grown, need), water
end

--@ Seconds until it is grown when it never runs dry
---@return integer
function Growth.left(grown, need, rate)
    return math.max(0, (need - grown + rate - 1) // rate)
end

--@ Which stage of its kind it looks like
---@param stages table[] { { at }, ... } from 0 to 1, in order
---@return integer
function Growth.stage(stages, grown, need)
    local part, found = grown / need, 1
    for i = 2, #stages do
        if part >= stages[i].at then
            found = i
        end
    end
    return found
end

--@ Whole percent, 100 only when it is grown
---@return integer
function Growth.percent(grown, need)
    return grown >= need and 100 or math.min(99, grown * 100 // need)
end

return Growth
