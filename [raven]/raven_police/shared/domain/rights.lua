PoliceRights = {}

--@ Who may do what, out of Config.Jobs. A higher grade has everything of the lower ones

local Rights = PoliceRights

Rights.NAMES = { "card", "cuff", "escort", "vehicle", "search", "owner", "impound", "board", "take", "history", "charge", "change", "records", "wanted", "release", "curfew", "chase" }

local KNOWN <const> = {}
for _, name in ipairs(Rights.NAMES) do
    KNOWN[name] = true
end

---@param raw any Config.Jobs
---@param say fun(text: string, ...: any)
---@return table<string, table[]> { [job] = { { grade, rights = { [right] = true } }, ... } } the lowest grade first
function Rights.read(raw, say)
    local out = {}
    if type(raw) ~= "table" then
        say("Jobs has to be a table, nobody may do anything until it is")
        return out
    end
    for job, grades in pairs(raw) do
        if type(job) ~= "string" or type(grades) ~= "table" then
            say("Jobs.%s has to be a table of grades, it is left out", tostring(job))
        else
            local steps = {}
            for grade, list in pairs(grades) do
                if not math.tointeger(grade) or type(list) ~= "table" then
                    say("Jobs.%s: %s has to be a grade with a list of rights, it is left out", job, tostring(grade))
                else
                    local rights = {}
                    for _, right in ipairs(list) do
                        if KNOWN[right] then
                            rights[right] = true
                        else
                            say("Jobs.%s[%d] does not know the right %s", job, grade, tostring(right))
                        end
                    end
                    steps[#steps + 1] = { grade = math.tointeger(grade), rights = rights }
                end
            end
            table.sort(steps, function(a, b)
                return a.grade < b.grade
            end)
            for i = 2, #steps do
                for right in pairs(steps[i - 1].rights) do
                    steps[i].rights[right] = true
                end
            end
            if #steps > 0 then
                out[job] = steps
            end
        end
    end
    return out
end

---@param jobs table what Rights.read returned
---@return table<string, boolean>|nil rights nil when the job or the grade has none
function Rights.of(jobs, job, grade)
    local steps = job and jobs[job]
    local found = nil
    for _, step in ipairs(steps or {}) do
        if (tonumber(grade) or 0) >= step.grade then
            found = step.rights
        end
    end
    return found and next(found) and found or nil
end

---@return boolean
function Rights.has(jobs, job, grade, right)
    local rights = Rights.of(jobs, job, grade)
    return rights ~= nil and rights[right] == true
end

return Rights
