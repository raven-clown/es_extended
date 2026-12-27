--@ The jobs somebody had, out of the logs of the framework and the logs that say who did it
local Career = {}
LogCareer = Career

--@ Seconds between the two logs of one change
local TOGETHER <const> = 10

---@param changes { at: integer, moved: boolean, job: string, grade: integer, before: string, gradeBefore: integer }[] what the framework said
---@param told { at: integer, kind: string, job: string|nil, grade: integer|nil, name: string|nil, identifier: string|nil, reason: string|nil }[] who did what
---@return table[] rows the newest first. A change nobody told about has no by, one of somebody who was away has no before
function Career.read(changes, told)
    local out, used = {}, {}
    for i, c in ipairs(changes) do
        local row = { at = c.at, kind = c.moved and "job" or "rank", job = c.job, grade = c.grade, before = c.before, gradeBefore = c.gradeBefore }
        local best
        for k, t in ipairs(told) do
            local gap = math.abs(t.at - c.at)
            if not used[k] and gap <= TOGETHER and (not best or gap < math.abs(told[best].at - c.at)) then
                best = k
            end
        end
        if best then
            local t = told[best]
            used[best] = true
            row.how, row.by, row.byIdentifier, row.reason = t.kind, t.name, t.identifier, t.reason
        end
        out[i] = row
    end
    for k, t in ipairs(told) do
        if not used[k] then
            local gone = t.kind == "kicked" or t.kind == "left"
            out[#out + 1] = {
                at = t.at, kind = t.kind == "rank" and "rank" or "job", how = t.kind, by = t.name, byIdentifier = t.identifier, reason = t.reason,
                job = not gone and t.job or nil, grade = not gone and t.grade or nil, before = gone and t.job or nil,
            }
        end
    end
    table.sort(out, function(a, b)
        return a.at > b.at
    end)
    return out
end

return Career
