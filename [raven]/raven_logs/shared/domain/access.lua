--@ Who opens the log page, and which parts of a player they see
local Access = {}
LogAccess = Access

local SHORTEST <const> = 24
--@ Only for somebody with a name, because it is written down who read them
local NAMED <const> = { messages = true }

Access.PARTS = { "gang", "job", "phone", "calls", "messages", "police", "money", "vehicles" }

local known <const> = {}
for _, part in ipairs(Access.PARTS) do
    known[part] = true
end

---@param config table { roles, staff, parts }
---@param keyOf fun(name: string|nil): string the key of somebody, of everybody without a name
---@return { key: string, name: string|nil, role: string, may: table<string, boolean> }[] readers, string[] problems
function Access.readers(config, keyOf)
    local out, wrong, taken = {}, {}, {}
    local roles = type(config.roles) == "table" and config.roles or {}
    local parts = type(config.parts) == "table" and config.parts or {}
    for role, may in pairs(roles) do
        if type(may) ~= "table" then
            wrong[#wrong + 1] = ("the role %s has to be a table"):format(tostring(role))
        else
            for part in pairs(may) do
                if not known[part] then
                    wrong[#wrong + 1] = ("the role %s has %s, there is no such part"):format(tostring(role), tostring(part))
                end
            end
        end
    end
    local function add(key, name, role)
        local may = {}
        for _, part in ipairs(Access.PARTS) do
            local given = type(roles[role]) == "table" and roles[role][part] == true
            may[part] = given and parts[part] == true and (name ~= nil or not NAMED[part])
        end
        taken[key] = true
        out[#out + 1] = { key = key, name = name, role = role, may = may }
    end
    local shared = keyOf(nil)
    if #shared >= SHORTEST then
        add(shared, nil, "shared")
    end
    local names = {}
    for name in pairs(type(config.staff) == "table" and config.staff or {}) do
        names[#names + 1] = tostring(name)
    end
    table.sort(names)
    for _, name in ipairs(names) do
        local role = config.staff[name]
        local key = keyOf(name)
        if not name:find("^[%w_]+$") or #name > 32 then
            wrong[#wrong + 1] = ("the name %s may only have letters, digits and _"):format(name)
        elseif role == "shared" or type(roles[role]) ~= "table" then
            wrong[#wrong + 1] = ("%s has the role %s, there is none in Config.Roles"):format(name, tostring(role))
        elseif #key < SHORTEST then
            wrong[#wrong + 1] = ("the key raven_logs_key_%s is missing or shorter than %d characters"):format(name, SHORTEST)
        elseif taken[key] then
            wrong[#wrong + 1] = ("the key of %s belongs to somebody else too, give each their own"):format(name)
        else
            add(key, name, role)
        end
    end
    table.sort(wrong)
    return out, wrong
end

--@ Takes the same time whether a letter at the start or at the end is wrong
local function same(a, b)
    if type(a) ~= "string" or #a ~= #b then
        return false
    end
    local diff = 0
    for i = 1, #a do
        diff = diff | (a:byte(i) ~ b:byte(i))
    end
    return diff == 0
end

---@return table|nil reader
function Access.find(readers, given)
    local found
    for i = 1, #readers do
        if same(given, readers[i].key) then
            found = readers[i]
        end
    end
    return found
end

return Access
