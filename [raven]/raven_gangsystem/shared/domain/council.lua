GangCouncil = {}

--@ The rights of the council by job and grade

local Council = GangCouncil

Council.RIGHTS = { "see", "create", "edit", "disband", "restore", "add", "kick", "rank", "wait", "protect", "log", "story", "score", "points", "reset", "prize", "logo" }

--@ The switch a right belongs to
Council.FEATURE = { wait = "wait", protect = "protect", story = "story", score = "story", points = "ranking", reset = "ranking", prize = "prizes", logo = "logoAsk" }

local known = {}
for i, name in ipairs(Council.RIGHTS) do
    known[name] = i
end

---@return table jobs { [job] = { least, grades = { { grade, rights }, ... } } }, string[] problems
function Council.read(given)
    local jobs, problems = {}, {}
    if type(given) ~= "table" then
        return jobs, { "Config.Council.jobs has to be a table, nobody is in the council" }
    end
    for job, grades in pairs(given) do
        local list = {}
        for grade, rights in pairs(type(grades) == "table" and grades or {}) do
            if math.type(grade) == "integer" and (rights == "all" or type(rights) == "table") then
                local set = {}
                for _, name in ipairs(rights == "all" and Council.RIGHTS or rights) do
                    if known[name] then
                        set[name] = true
                    else
                        problems[#problems + 1] = ("Config.Council.jobs.%s has a right that does not exist: %s"):format(tostring(job), tostring(name))
                    end
                end
                list[#list + 1] = { grade = grade, rights = set }
            else
                problems[#problems + 1] = ("Config.Council.jobs.%s has to look like { [0] = { \"see\" } }"):format(tostring(job))
            end
        end
        table.sort(list, function(a, b)
            return a.grade < b.grade
        end)
        if #list > 0 then
            jobs[job] = list
        end
    end
    return jobs, problems
end

---@return table<string, boolean>|nil rights nil for somebody who is not in the council
function Council.rights(jobs, job, grade)
    local list = jobs[job or ""]
    if not list then
        return nil
    end
    local out
    for _, step in ipairs(list) do
        if step.grade <= (grade or 0) then
            out = out or {}
            for name in pairs(step.rights) do
                out[name] = true
            end
        end
    end
    return out and out.see and out or nil
end

function Council.all()
    local out = {}
    for _, name in ipairs(Council.RIGHTS) do
        out[name] = true
    end
    return out
end

function Council.mask(rights)
    local mask = 0
    for i, name in ipairs(Council.RIGHTS) do
        if rights and rights[name] then
            mask = mask | 1 << i - 1
        end
    end
    return mask
end

return Council
