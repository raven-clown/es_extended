MedicWait = {}

--@ How long somebody stays down. Times are seconds, till and seen are moments of os.time

local Wait = MedicWait

--@ Why the time is what it is. The number travels and is saved, only add new ones at the end
Wait.FEW, Wait.FULL, Wait.AGENCY = 1, 2, 3

---@param rule table Settings.wait
---@param job string|nil the job of the player, nil when they are off duty
---@param medics integer on duty
---@return integer seconds, integer kind
function Wait.first(rule, job, medics)
    if job and rule.agencies[job] then
        return rule.agencies[job], Wait.AGENCY
    end
    if medics >= rule.need then
        return rule.full, Wait.FULL
    end
    return rule.few, Wait.FEW
end

--@ Whether too few medics are left for somebody who waits for them. The new time is never later than the old one
---@param down table { kind, till }
---@return integer|nil till
function Wait.shorter(rule, down, medics, now)
    if not rule.shorter or down.kind ~= Wait.FULL or medics >= rule.need then
        return nil
    end
    local till = now + rule.few
    return till < down.till and till or nil
end

--@ When somebody who comes back gets up. row is what was saved: seen is the last moment the server knew them
---@param row table { till, seen }
---@return integer till
function Wait.again(rule, row, now)
    if rule.away then
        return row.till
    end
    return now + math.max(0, row.till - row.seen)
end

---@return integer seconds never below zero
function Wait.left(till, now)
    return math.max(0, till - now)
end

return Wait
