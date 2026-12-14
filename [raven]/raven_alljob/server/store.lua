local Store = {}
AllJobStore = Store

local ready = false
local rows = {}
local dirty = {}
local loading = {}
local OFFLINE <const> = type(Config.Levels) == "table" and Config.Levels.enabled == false

Store.offline = OFFLINE

function Store.init()
    if OFFLINE then
        ready = true
        return
    end
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `raven_alljob` (
            `identifier` VARCHAR(64) NOT NULL,
            `track` VARCHAR(32) NOT NULL,
            `xp` INT UNSIGNED NOT NULL DEFAULT 0,
            `gathered` INT UNSIGNED NOT NULL DEFAULT 0,
            `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`identifier`, `track`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
    ready = true
end

function Store.get(identifier)
    local hit = rows[identifier]
    if hit then
        return hit
    end
    if OFFLINE then
        rows[identifier] = {}
        return rows[identifier]
    end
    if loading[identifier] then
        local p = loading[identifier]
        return Citizen.Await(p)
    end
    local p = promise.new()
    loading[identifier] = p
    while not ready do
        Wait(100)
    end
    local data = {}
    local ok, result = pcall(MySQL.query.await, "SELECT `track`, `xp`, `gathered` FROM `raven_alljob` WHERE `identifier` = ?", { identifier })
    if ok and type(result) == "table" then
        for i = 1, #result do
            local r = result[i]
            data[r.track] = { xp = tonumber(r.xp) or 0, gathered = tonumber(r.gathered) or 0 }
        end
    end
    if not ok then
        loading[identifier] = nil
        p:resolve(nil)
        return nil
    end
    rows[identifier] = rows[identifier] or data
    loading[identifier] = nil
    p:resolve(rows[identifier])
    return rows[identifier]
end

function Store.peek(identifier)
    return rows[identifier]
end

function Store.row(identifier, track)
    local data = rows[identifier]
    if not data then
        return nil
    end
    local row = data[track]
    if not row then
        row = { xp = 0, gathered = 0 }
        data[track] = row
    end
    return row
end

function Store.touch(identifier, track)
    if OFFLINE then
        return
    end
    local set = dirty[identifier]
    if not set then
        set = {}
        dirty[identifier] = set
    end
    set[track] = true
end

local function collect(only)
    local params, values = {}, {}
    for identifier, set in pairs(dirty) do
        if not only or only == identifier then
            local data = rows[identifier]
            for track in pairs(set) do
                local row = data and data[track]
                if row then
                    values[#values + 1] = "(?, ?, ?, ?)"
                    params[#params + 1] = identifier
                    params[#params + 1] = track
                    params[#params + 1] = row.xp
                    params[#params + 1] = row.gathered
                end
            end
            dirty[identifier] = nil
        end
    end
    return values, params
end

local BATCH <const> = 400

function Store.flush(only, sync)
    local values, params = collect(only)
    for first = 1, #values, BATCH do
        local last = math.min(#values, first + BATCH - 1)
        local part = {}
        for i = (first - 1) * 4 + 1, last * 4 do
            part[#part + 1] = params[i]
        end
        local query = "INSERT INTO `raven_alljob` (`identifier`, `track`, `xp`, `gathered`) VALUES "
            .. table.concat(values, ", ", first, last)
            .. " ON DUPLICATE KEY UPDATE `xp` = VALUES(`xp`), `gathered` = VALUES(`gathered`)"
        if sync then
            MySQL.query.await(query, part)
        else
            MySQL.query(query, part)
        end
    end
    return #values
end

function Store.forget(identifier)
    Store.flush(identifier)
    rows[identifier] = nil
end

return Store
