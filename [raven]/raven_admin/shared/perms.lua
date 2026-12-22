local Perms = {}
AdminPerms = Perms

function Perms.build(def)
    local roles = {}
    for name, r in pairs(def or {}) do
        local set, list = {}, {}
        for _, p in ipairs(r.perms or {}) do
            if type(p) == "string" and not set[p] then
                set[p] = true
                list[#list + 1] = p
            end
        end
        table.sort(list)
        roles[name] = {
            name = name,
            rank = math.floor(tonumber(r.rank) or 0),
            all = r.all == true,
            set = set,
            perms = list,
            label = type(r.label) == "string" and r.label or name,
            group = type(r.group) == "string" and r.group or nil,
        }
    end
    return roles
end

function Perms.rank(roles, role)
    local r = role and roles[role]
    return r and r.rank or 0
end

function Perms.can(roles, role, perm)
    local r = role and roles[role]
    if not r then
        return false
    end
    return r.all or r.set[perm] == true
end

function Perms.outranks(roles, actor, target)
    return Perms.rank(roles, actor) > Perms.rank(roles, target)
end

function Perms.banHolds(roles, target, ownerRole, byRank, byRoleNow)
    if target == nil or not roles[target] then
        return true
    end
    if target == ownerRole then
        return false
    end
    local banner = tonumber(byRank)
    if not banner and byRoleNow and roles[byRoleNow] then
        banner = roles[byRoleNow].rank
    end
    if not banner then
        return true
    end
    return roles[target].rank < banner
end

function Perms.canAssign(roles, actor, role)
    if role == nil then
        return true
    end
    if not roles[role] then
        return false
    end
    return Perms.rank(roles, actor) > Perms.rank(roles, role)
end

function Perms.list(roles)
    local out = {}
    for _, r in pairs(roles) do
        out[#out + 1] = { name = r.name, label = r.label, rank = r.rank, all = r.all, perms = r.perms }
    end
    table.sort(out, function(a, b)
        if a.rank ~= b.rank then
            return a.rank > b.rank
        end
        return a.name < b.name
    end)
    return out
end

return Perms
