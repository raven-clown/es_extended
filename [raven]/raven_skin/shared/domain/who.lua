SkinWho = {}

--@ Who may use a shop or wear a locked piece. In a config it is written as
--@ { jobs = { police = 2 }, gangs = { "HWK" }, ranks = { vip = 1 }, items = { "gold_ticket" }, nobody = true, all = true }, inside it is a
--@ list of { kind, name, level, label }

local Who = SkinWho

--@ Only add new ones at the end, their places travel and are saved
Who.KINDS = { "job", "gang", "rank", "item", "nobody" }
Who.MOST = 12

local FIELDS <const> = { jobs = "job", gangs = "gang", ranks = "rank", items = "item" }
local ORDER <const> = { "jobs", "gangs", "ranks", "items" }
local NAME_MOST <const> = 60

local isKind = {}
for i, kind in ipairs(Who.KINDS) do
    isKind[kind] = i
end

--@ police_chief as Police chief, when nobody gave it a better name
function Who.pretty(name)
    local text = tostring(name):gsub("_", " ")
    return text:sub(1, 1):upper() .. text:sub(2)
end

local function sorted(map)
    local names = {}
    for name in pairs(map) do
        names[#names + 1] = name
    end
    table.sort(names, function(a, b)
        return tostring(a) < tostring(b)
    end)
    return names
end

---@param raw table|nil
---@param say fun(text: string, ...: any)
---@return table|nil who nil for everybody. A rule with only mistakes in it lets nobody in
function Who.config(raw, say)
    if raw == nil then
        return nil
    elseif type(raw) ~= "table" then
        say("who has to be a table, nobody can use it until it is")
        return { { kind = "nobody" } }
    end
    local out = {}
    for name in pairs(raw) do
        if not FIELDS[name] and name ~= "nobody" and name ~= "all" and name ~= "duty" then
            say("who does not know %s", tostring(name))
        end
    end
    for _, field in ipairs(ORDER) do
        local value, kind = raw[field], FIELDS[field]
        if type(value) == "string" or math.type(value) == "integer" then
            value = { value }
        end
        if value ~= nil and type(value) ~= "table" then
            say("%s in who has to be a table", field)
        end
        for _, key in ipairs(type(value) == "table" and sorted(value) or {}) do
            local level = value[key]
            local name = key
            if type(key) == "number" and (type(level) == "string" or kind == "gang" and math.type(level) == "integer") then
                name, level = level, nil
            end
            if level == true or level == nil then
                level = kind == "job" and 0 or 1
            end
            local grades = nil
            if type(level) == "table" and kind == "job" then
                grades = {}
                for _, grade in ipairs(level) do
                    grades[#grades + 1] = math.tointeger(grade)
                end
                level = grades[1]
            end
            if math.type(level) == "integer" and level >= 0 and (type(name) == "string" and name ~= "" or kind == "gang" and math.type(name) == "integer") then
                out[#out + 1] = { kind = kind, name = name, level = level, grades = grades, label = Who.pretty(name) }
            elseif level ~= false then
                say("%s in who does not know %s = %s", field, tostring(name), tostring(level))
            end
        end
    end
    if raw.nobody == true or #out == 0 and raw.duty ~= true then
        if raw.nobody ~= true then
            say("who names nobody, so nobody can use it")
        end
        return { { kind = "nobody" } }
    end
    out.all, out.duty = raw.all == true or nil, raw.duty == true or nil
    return out
end

--@ What a staff member picked, out of a list of { place of the kind, name, level }
---@return table|nil who
function Who.read(raw)
    if type(raw) ~= "table" or #raw == 0 or #raw > Who.MOST then
        return nil
    end
    local out = {}
    for i = 1, #raw do
        local row = raw[i]
        local kind = type(row) == "table" and Who.KINDS[row[1]]
        if kind == "nobody" then
            return { { kind = "nobody" } }
        end
        local name, level = kind and row[2], kind and row[3]
        local named = type(name) == "string" and #name > 0 and #name <= NAME_MOST or kind == "gang" and math.type(name) == "integer"
        if not kind or not named or math.type(level) ~= "integer" or level < 0 or level > 1000000 then
            return nil
        end
        out[i] = { kind = kind, name = name, level = level }
    end
    return out
end

--@ Whether Who.pack keeps all of it
---@return boolean
function Who.saves(who)
    for _, entry in ipairs(who) do
        if entry.grades then
            return false
        end
    end
    return #who > 0 and not who.all and not who.duty
end

---@return table[] { { place of the kind, name, level, label }, ... } for the wire and the table
function Who.pack(who)
    local out = {}
    for i, entry in ipairs(who) do
        out[i] = { isKind[entry.kind], entry.name or "", entry.level or 0, entry.label }
    end
    return out
end

---@return table|nil who
function Who.unpack(rows)
    local out = {}
    for i, row in ipairs(type(rows) == "table" and rows or {}) do
        local kind = Who.KINDS[math.tointeger(tonumber(row[1])) or 0]
        if not kind then
            return nil
        end
        out[i] = { kind = kind, name = math.tointeger(row[2]) or row[2], level = math.tointeger(tonumber(row[3])) or 0, label = row[4] }
    end
    return #out > 0 and out or nil
end

local tests = {}

function tests.job(entry, person)
    if person.job ~= entry.name then
        return false
    elseif entry.grades then
        for _, grade in ipairs(entry.grades) do
            if grade == person.grade then
                return true
            end
        end
        return false
    end
    return (person.grade or 0) >= entry.level
end

function tests.gang(entry, person)
    for _, gang in ipairs(person.gangs()) do
        if gang.id == entry.name or gang.tag ~= nil and gang.tag == entry.name then
            return true
        end
    end
    return false
end

function tests.rank(entry, person)
    return person.rank(entry.name) >= math.max(1, entry.level)
end

function tests.item(entry, person)
    return person.item(entry.name) >= math.max(1, entry.level)
end

function tests.nobody()
    return false
end

--@ The same person who is asked for each rank and item only once, for one look at many locks
function Who.once(person)
    local out = setmetatable({}, { __index = person })
    for _, name in ipairs({ "rank", "item" }) do
        local known = {}
        out[name] = function(what)
            if known[what] == nil then
                known[what] = person[name](what)
            end
            return known[what]
        end
    end
    return out
end

--@ One of them is enough, with all = true every one counts
---@param who table|nil
---@param person table { job, grade, duty, gangs() = { { id, tag }, ... }, rank(name), item(name) }
---@return boolean
function Who.passes(who, person)
    if not who then
        return true
    elseif who.duty and not person.duty then
        return false
    elseif #who == 0 then
        return true
    end
    for _, entry in ipairs(who) do
        local ok = tests[entry.kind](entry, person)
        if ok and not who.all then
            return true
        elseif not ok and who.all then
            return false
        end
    end
    return who.all == true
end

return Who
