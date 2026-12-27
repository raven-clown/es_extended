--@ The jobs somebody had, out of the logs of the framework and the logs that say who did it
local Career = {}
LogCareer = Career

--@ Seconds between the logs of one change
local TOGETHER <const> = 10

local function gone(t)
    return t.kind == "kicked" or t.kind == "left"
end

--@ Leaving is about the job before, everything else about the new one
local function fits(t, c)
    local job = c.job
    if gone(t) then
        job = c.before
    end
    return not t.job or not job or t.job == job
end

--@ One change can have several logs: the staff member who set the job, the old agency and the new one. The one that says the most wins
local function weight(t)
    return (t.kind == "set" and 4 or 0) + (t.name and 2 or 0) + (gone(t) and 0 or 1)
end

---@param changes { at: integer, moved: boolean, job: string, grade: integer, before: string, gradeBefore: integer }[] what the framework said
---@param told { at: integer, kind: string, job: string|nil, grade: integer|nil, name: string|nil, identifier: string|nil, reason: string|nil }[] who did what
---@return table[] rows the newest first. A change nobody told about has no how, one of somebody who was away has no before
function Career.read(changes, told)
    local out, best = {}, {}
    for _, t in ipairs(told) do
        local near, least
        for i, c in ipairs(changes) do
            local gap = math.abs(t.at - c.at)
            if gap <= TOGETHER and fits(t, c) and (not least or gap < least) then
                near, least = i, gap
            end
        end
        if near then
            if not best[near] or weight(t) > weight(best[near]) then
                best[near] = t
            end
        else
            out[#out + 1] = {
                at = t.at, kind = t.kind == "rank" and "rank" or "job", how = t.kind, by = t.name, byIdentifier = t.identifier, reason = t.reason,
                job = not gone(t) and t.job or nil, grade = not gone(t) and t.grade or nil, before = gone(t) and t.job or nil,
            }
        end
    end
    for i, c in ipairs(changes) do
        local t = best[i] or {}
        out[#out + 1] = {
            at = c.at, kind = c.moved and "job" or "rank", job = c.job, grade = c.grade, before = c.before, gradeBefore = c.gradeBefore,
            how = t.kind, by = t.name, byIdentifier = t.identifier, reason = t.reason,
        }
    end
    table.sort(out, function(a, b)
        return a.at > b.at
    end)
    return out
end

return Career
