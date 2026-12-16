local ESX = exports.es_extended:getSharedObject()

AdminStaff = {}
local Staff = AdminStaff
local Perms, Ids = AdminPerms, AdminIds

Staff.roles = Perms.build(Config.Roles)

local rows = {}
local staffGroup = {}
for _, g in ipairs(Config.StaffGroups or {}) do
    staffGroup[g] = true
end

function Staff.load()
    local list = AdminStore.query("SELECT `license`, `role`, `name`, `added_at` FROM `raven_admin_staff`") or {}
    local fresh = {}
    for _, r in ipairs(list) do
        if Staff.roles[r.role] then
            fresh[r.license] = { role = r.role, name = r.name, added = r.added_at }
        end
    end
    rows = fresh
end

local function aceOwner(list)
    if not Config.OwnerAce then
        return false
    end
    for _, id in ipairs(list) do
        if id and IsPrincipalAceAllowed("identifier." .. id, Config.OwnerAce) then
            return true
        end
    end
    return false
end

function Staff.roleOfIds(list)
    if aceOwner(list) then
        return Config.OwnerRole
    end
    for _, id in ipairs(list) do
        local r = rows[id]
        if r then
            return r.role
        end
    end
    return nil
end

function Staff.roleOfLicense(license)
    if not license then
        return nil
    end
    local list = { license }
    local p = AdminStore.single("SELECT `license2`, `steam`, `discord`, `fivem`, `xbl`, `live` FROM `raven_admin_players` WHERE `license` = ?", { license })
    if p then
        for _, kind in ipairs(Ids.STRONG) do
            if p[kind] then
                list[#list + 1] = p[kind]
            end
        end
    end
    if aceOwner(list) then
        return Config.OwnerRole
    end
    local r = rows[license]
    return r and r.role or nil
end

function Staff.listedRole(license)
    if aceOwner({ license }) then
        return Config.OwnerRole
    end
    local r = rows[license]
    return r and r.role or nil
end

function Staff.roleOf(src)
    if src == 0 then
        return Config.OwnerRole
    end
    if Config.OwnerAce and IsPlayerAceAllowed(src, Config.OwnerAce) then
        return Config.OwnerRole
    end
    local license = AdminPlayers.license(src)
    local r = license and rows[license]
    return r and r.role or nil
end

function Staff.can(role, perm)
    return Perms.can(Staff.roles, role, perm)
end

function Staff.outranks(actor, target)
    return Perms.outranks(Staff.roles, actor, target)
end

function Staff.rank(role)
    return Perms.rank(Staff.roles, role)
end

function Staff.banHolds(target, ban)
    local byRoleNow = ban.by_rank == nil and Staff.roleOfLicense(ban.by_license) or nil
    return Perms.banHolds(Staff.roles, target, Config.OwnerRole, ban.by_rank, byRoleNow)
end

function Staff.canAssign(actor, role)
    return Perms.canAssign(Staff.roles, actor, role)
end

function Staff.count()
    local n = 0
    for _ in pairs(rows) do
        n = n + 1
    end
    return n
end

function Staff.list()
    local out = {}
    for license, r in pairs(rows) do
        local def = Staff.roles[r.role]
        out[#out + 1] = { license = license, role = r.role, label = def.label, rank = def.rank, name = r.name, added = r.added, online = AdminPlayers.src(license) }
    end
    table.sort(out, function(a, b)
        if a.rank ~= b.rank then
            return a.rank > b.rank
        end
        return (a.name or "") < (b.name or "")
    end)
    return out
end

function Staff.applyGroup(src, previous)
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then
        return
    end
    local role = Staff.roles[Staff.roleOf(src)]
    local current = xPlayer.getGroup()
    if role and role.group then
        if current ~= role.group then
            xPlayer.setGroup(role.group)
        end
        return
    end
    local old = previous and Staff.roles[previous]
    if (old and old.group and current == old.group) or staffGroup[current] then
        xPlayer.setGroup("user")
    end
end

function Staff.set(license, role, name, by)
    local previous = rows[license] and rows[license].role
    if role then
        local now = os.time()
        local ok = AdminStore.query([[
            INSERT INTO `raven_admin_staff` (`license`, `role`, `name`, `added_by`, `added_at`) VALUES (?, ?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE `role` = VALUES(`role`), `name` = VALUES(`name`), `added_by` = VALUES(`added_by`)
        ]], { license, role, name, by, now })
        if not ok then
            return false
        end
        rows[license] = { role = role, name = name, added = rows[license] and rows[license].added or now }
    else
        if not AdminStore.update("DELETE FROM `raven_admin_staff` WHERE `license` = ?", { license }) then
            return false
        end
        rows[license] = nil
    end
    local src = AdminPlayers.src(license)
    if src then
        Staff.applyGroup(src, previous)
        TriggerEvent("raven_admin:roleChanged", src)
        TriggerClientEvent("raven_admin:role", src)
    end
    local old = previous and Staff.roles[previous]
    local new = role and Staff.roles[role]
    if old and old.group and (not new or new.group ~= old.group) then
        AdminStore.update("UPDATE `users` SET `group` = 'user' WHERE `group` = ? AND `identifier` IN (SELECT `identifier` FROM `raven_admin_chars` WHERE `license` = ?)", { old.group, license })
    end
    return true, previous
end
