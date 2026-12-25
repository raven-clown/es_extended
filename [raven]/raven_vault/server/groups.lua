Groups = {}

--@ Vaults that belong to a group such as a gang. Who is in it, what they may do and how big it is comes from
--@ config.groups.server.lua and is asked again every time, so nothing about it is kept here or in the database

local Owned = OwnedRules

local function front(v)
    return (v.cfg.id or v.key) .. ":"
end

function Groups.id(v, group)
    return front(v) .. group
end

---@return string|nil group The one a storage id belongs to
local function groupOf(v, id)
    local start = front(v)
    return type(id) == "string" and #id > #start and id:sub(1, #start) == start and id:sub(#start + 1) or nil
end

local function levelOf(v, group)
    local level = tonumber(RavenHooks.ask("GroupLevel", 0, group, v.key)) or 0
    return math.max(0, math.tointeger(level) or 0)
end

--@ Asks again what this character may do. Without rights the vault does not open
function Groups.look(v, record, identifier)
    local rights = RavenHooks.ask("GroupRights", nil, record.group, identifier, v.key)
    record.rights = type(rights) == "table" and Owned.bits(rights) or nil
    record.level = levelOf(v, record.group)
end

local function make(v, group, name)
    return { id = Groups.id(v, group), key = v.key, owner = group, group = group, name = type(name) == "string" and name or nil, level = 0, members = {} }
end

--@ The vaults of this kind a character may open, one for each of their groups
---@return table[] records
function Groups.records(v, identifier)
    local out = {}
    local groups = v.kind.group and RavenHooks.ask("GroupsOf", nil, identifier)
    for _, group in ipairs(type(groups) == "table" and groups or {}) do
        for _, key in ipairs(type(group.id) == "string" and group.id ~= "" and group.vaults or {}) do
            if key == v.key then
                local record = make(v, group.id, group.name)
                Groups.look(v, record, identifier)
                if record.rights then
                    out[#out + 1] = record
                end
                break
            end
        end
    end
    return out
end

---@param id string|nil nil is the first one
---@return table|nil record
function Groups.record(v, identifier, id)
    for _, record in ipairs(Groups.records(v, identifier)) do
        if id == nil or record.id == id then
            return record
        end
    end
end

--@ Whoever asks, for staff and scripts
---@return table|nil record
function Groups.any(v, id)
    local group = groupOf(v, id)
    if not group then
        return nil
    end
    local record = make(v, group)
    record.level = levelOf(v, group)
    return record
end

---@return integer|nil left How much of it they may still take out by hand, nil for no limit
function Groups.left(record, identifier, kind, name)
    local left = RavenHooks.ask("LeftInGroup", 0, record.group, identifier, record.key, kind, name)
    if left == false then
        return nil
    end
    return math.max(0, math.floor(tonumber(left) or 0))
end

--@ For the script behind the groups: AddEventHandler("raven_vault:group", function(group, vaultName) end)
function Groups.moved(v, id)
    local group = v.kind.group and groupOf(v, id)
    if group then
        TriggerEvent("raven_vault:group", group, v.key)
    end
end

function Groups.took(record, identifier, kind, name, amount)
    RavenHooks.run("TookFromGroup", record.group, identifier, record.key, kind, name, amount)
end
