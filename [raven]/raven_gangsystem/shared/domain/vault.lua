GangVault = {}

--@ Who opens which vault of a gang, and how much a member takes out in a day

local Vault = GangVault

--@ The kinds of raven_vault and their names in the config and the database
local KINDS <const> = { items = "items", weapon = "weapons", accounts = "accounts" }
Vault.PARTS = { "items", "weapons", "accounts" }

---@return string|nil part
function Vault.part(kind)
    return KINDS[kind]
end

--@ Whether the rank lets a member open this vault. The right vault_open is asked for beside it
function Vault.may(kind, key, member)
    local entry = kind.vaults[kind.vaultOf[key] or 0]
    if not entry then
        return false
    end
    return not entry.least or not member.reserve and member.rank <= entry.least
end

--@ Reads Config.Vault.perDay. A wrong number is 0, so nobody takes more than was meant
---@param ranks table<string, boolean> The names of every rank of every type
---@return table limits { [rank name or "reserve"] = { items, weapons, accounts } }, string[] problems
function Vault.limits(given, ranks)
    local out, problems = {}, {}
    if given ~= nil and type(given) ~= "table" then
        out.reserve = { items = 0, weapons = 0, accounts = 0 }
        for name in pairs(ranks) do
            out[name] = { items = 0, weapons = 0, accounts = 0 }
        end
        return out, { "Config.Vault.perDay has to be a table, nobody takes anything out until it is" }
    end
    for name, limit in pairs(given or {}) do
        if type(limit) ~= "table" then
            problems[#problems + 1] = ("Config.Vault.perDay.%s has to be a table like { items = 50 }, nothing goes out until it is"):format(tostring(name))
            limit = { items = 0, weapons = 0, accounts = 0 }
        end
        if name ~= "reserve" and not ranks[name] then
            problems[#problems + 1] = ("Config.Vault.perDay has a rank that does not exist: %s"):format(tostring(name))
        end
        local entry = {}
        for part, most in pairs(limit) do
            if part ~= "items" and part ~= "weapons" and part ~= "accounts" then
                problems[#problems + 1] = ("Config.Vault.perDay.%s has something that is not items, weapons or accounts: %s"):format(tostring(name), tostring(part))
            elseif math.type(most) ~= "integer" or most < 0 then
                problems[#problems + 1] = ("Config.Vault.perDay.%s.%s has to be a whole number, 0 is used"):format(tostring(name), part)
                entry[part] = 0
            else
                entry[part] = most
            end
        end
        out[name] = entry
    end
    table.sort(problems)
    return out, problems
end

--@ The limit of a member, nil without one
function Vault.limitOf(limits, kind, member)
    return limits[member.reserve and "reserve" or kind.ranks[member.rank].name]
end

---@param limit table|nil, taken table|nil { items, weapons, accounts } of today
---@return integer|false left false is no limit
function Vault.left(limit, taken, part)
    local most = limit and limit[part]
    if not most then
        return false
    end
    return math.max(0, most - (taken and taken[part] or 0))
end

--@ Reads Config.Vault.blocked
---@return table[]|nil zones { coords, radius }, nil when one of them is wrong
function Vault.zones(given)
    if given == nil then
        return {}
    end
    if type(given) ~= "table" then
        return nil
    end
    local count, out = 0, {}
    for _ in pairs(given) do
        count = count + 1
    end
    for i, zone in ipairs(given) do
        local coords = type(zone) == "table" and zone.coords
        local kind = type(coords)
        if not (kind == "vector3" or kind == "vector4" or kind == "table" and coords.x) or type(zone.radius) ~= "number" or not (zone.radius > 0) then
            return nil
        end
        out[i] = { coords = kind == "vector4" and coords.xyz or coords, radius = zone.radius }
    end
    return #out == count and out or nil
end

return Vault
