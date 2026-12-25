GangCouncil = {}

--@ The rights of the council by job and grade

local Council = GangCouncil

Council.RIGHTS = { "see", "create", "edit", "disband", "restore", "add", "kick", "rank", "wait", "protect", "log", "story", "score", "points", "reset", "prize", "logo",
    "ask", "edit_name", "edit_tag", "edit_color", "edit_shape", "edit_logo" }

--@ The switch a right belongs to
local FEATURE <const> = { wait = "wait", protect = "protect", story = "story", score = "story", points = "ranking", reset = "ranking", prize = "prizes", edit_logo = "logo" }

--@ The rights that do nothing on this server
---@param kinds table From GangKinds.build
---@return string[] names
function Council.off(kinds)
    local out = {}
    for _, name in ipairs(Council.RIGHTS) do
        local on = not FEATURE[name] or kinds.features[FEATURE[name]]
        if name == "ask" then
            on = next(kinds.asks) ~= nil
        elseif name == "logo" then
            on = kinds.asks.logo
        end
        if not on then
            out[#out + 1] = name
        end
    end
    return out
end

---@param key any A field as a window sends it
---@return string|nil right That is enough to change it. nil needs the right edit
function Council.field(key)
    local name = type(key) == "string" and "edit_" .. key or nil
    return GangFields.known(key) and name or nil
end

--@ One of these is needed to change anything
function Council.fields()
    local out = { "edit" }
    for _, field in ipairs(GangFields.LIST) do
        out[#out + 1] = Council.field(field)
    end
    return out
end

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
