ExpireDB = {}

local ready = false

MySQL.ready(function()
    pcall(MySQL.query.await, [[
        CREATE TABLE IF NOT EXISTS `raven_expire` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `identifier` VARCHAR(60) NOT NULL,
            `kind` VARCHAR(8) NOT NULL,
            `name` VARCHAR(64) NOT NULL,
            `count` INT NOT NULL DEFAULT 1,
            `expires_at` INT NOT NULL,
            `created_at` INT NOT NULL,
            PRIMARY KEY (`id`),
            KEY `identifier` (`identifier`),
            KEY `expires_at` (`expires_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
    ready = true
end)

function ExpireDB.ready()
    return ready
end

function ExpireDB.load(identifier)
    local rows = MySQL.query.await("SELECT `id`, `kind`, `name`, `count`, `expires_at` FROM `raven_expire` WHERE `identifier` = ?", { identifier }) or {}
    local out = { item = {}, weapon = {} }
    for i = 1, #rows do
        local r = rows[i]
        local set = out[r.kind]
        if set then
            local name = r.kind == "weapon" and string.upper(r.name) or r.name
            set[name] = set[name] or {}
            local list = set[name]
            list[#list + 1] = { id = r.id, count = r.count, expires = r.expires_at }
        end
    end
    for _, set in pairs(out) do
        for _, list in pairs(set) do
            table.sort(list, function(a, b) return a.expires < b.expires end)
        end
    end
    return out
end

local function byId(list)
    local map = {}
    for i = 1, #list do
        if list[i].id then
            map[list[i].id] = list[i]
        end
    end
    return map
end

function ExpireDB.sync(identifier, kind, name, before, after)
    local old, now = byId(before), os.time()
    local seen = {}
    for i = 1, #after do
        local b = after[i]
        if b.id then
            seen[b.id] = true
            local o = old[b.id]
            if not o or o.count ~= b.count or o.expires ~= b.expires then
                MySQL.update.await("UPDATE `raven_expire` SET `count` = ?, `expires_at` = ? WHERE `id` = ?", { b.count, b.expires, b.id })
            end
        else
            b.id = MySQL.insert.await(
                "INSERT INTO `raven_expire` (`identifier`, `kind`, `name`, `count`, `expires_at`, `created_at`) VALUES (?, ?, ?, ?, ?, ?)",
                { identifier, kind, name, b.count, b.expires, now })
        end
    end
    local gone = {}
    for id in pairs(old) do
        if not seen[id] then
            gone[#gone + 1] = id
        end
    end
    if #gone > 0 then
        MySQL.update.await(("DELETE FROM `raven_expire` WHERE `id` IN (%s)"):format(string.rep("?", #gone, ",")), gone)
    end
end

function ExpireDB.removeAll(identifier, kind, name)
    return MySQL.update.await("DELETE FROM `raven_expire` WHERE `identifier` = ? AND `kind` = ? AND `name` = ?", { identifier, kind, name })
end
