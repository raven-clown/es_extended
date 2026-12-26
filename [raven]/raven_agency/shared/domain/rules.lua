AgencyRules = {}

--@ Who may do what to whom. Every answer is true, or false and the key of a text

local Rules = AgencyRules

---@param agency table of AgencySettings
---@param right string
---@return boolean
function Rules.has(agency, grade, right)
    local least = agency.rights[right]
    return least ~= nil and grade ~= nil and grade >= least
end

--@ Rights as one number for the window, the bit of each is its place in AgencySettings.RIGHTS
---@return integer
function Rules.bits(agency, grade)
    local out = 0
    for i, right in ipairs(AgencySettings.RIGHTS) do
        if Rules.has(agency, grade, right) then
            out = out | 1 << (i - 1)
        end
    end
    return out
end

--@ Whether somebody may touch somebody else at all
---@param actor table|nil { identifier, job, grade }
---@param target table|nil { identifier, job, grade }
local function over(agency, actor, target, right)
    if not actor or actor.job ~= agency.name then
        return false, "no_agency"
    elseif not Rules.has(agency, actor.grade, right) then
        return false, "no_right"
    elseif not target or target.job ~= agency.name then
        return false, "not_here"
    elseif actor.identifier == target.identifier then
        return false, "not_self"
    elseif actor.grade <= target.grade then
        return false, "too_high"
    end
    return true
end

---@param grades table<integer, boolean> the grades there are
---@param actor table|nil nil for a script, which is only held to what exists
---@return boolean ok, string|nil why
function Rules.rank(agency, grades, actor, target, grade, script)
    if not script then
        local ok, why = over(agency, actor, target, "rank")
        if not ok then
            return false, why
        end
    elseif not target or target.job ~= agency.name then
        return false, "not_here"
    end
    if not grade or not grades[grade] then
        return false, "no_rank"
    elseif target.grade == grade then
        return false, "same_rank"
    elseif not script and grade >= actor.grade then
        return false, "too_high"
    end
    return true
end

---@return boolean ok, string|nil why
function Rules.kick(agency, actor, target, script)
    if script then
        if not target or target.job ~= agency.name then
            return false, "not_here"
        end
        return true
    end
    return over(agency, actor, target, "kick")
end

--@ A bonus or a deduction in the pay of somebody. already is how much of the same kind they got by hand since the last time to pay. Both
--@ are counted on their own, so taking one off again gives no room for the next
---@param most integer
---@return boolean ok, string|nil why
function Rules.extra(agency, actor, target, amount, already, most, script)
    if not script then
        local ok, why = over(agency, actor, target, "pay")
        if not ok then
            return false, why
        end
    elseif not target or target.job ~= agency.name then
        return false, "not_here"
    end
    if not amount or amount == 0 then
        return false, "no_amount"
    elseif amount > most or amount < -most or already + (amount < 0 and -amount or amount) > most then
        return false, "too_much"
    end
    return true
end

--@ Asking somebody, and again when they say yes. count is how many members there are, nil when it was not counted yet
---@param grade integer the one they start with
---@param isAgency boolean the job of the target is an agency
---@return boolean ok, string|nil why
function Rules.invite(agency, actor, target, grade, isAgency, poach, count, script)
    if not script then
        if not actor or actor.job ~= agency.name then
            return false, "no_agency"
        elseif not Rules.has(agency, actor.grade, "invite") then
            return false, "no_right"
        elseif target and actor.identifier == target.identifier then
            return false, "not_self"
        elseif grade >= actor.grade then
            return false, "too_high"
        end
    end
    if not target then
        return false, "nobody"
    elseif target.job == agency.name then
        return false, "already"
    elseif isAgency and not poach then
        return false, "elsewhere"
    elseif agency.most and count and count >= agency.most then
        return false, "full"
    end
    return true
end

--@ Gear: what is still owed is not given again until enough time went by
---@param want integer
---@param owed table|nil { count, at }
---@return integer give
function Rules.gear(want, owed, now, again)
    if not owed or now - owed[2] >= again then
        return want
    end
    return math.max(0, want - owed[1])
end

return Rules
