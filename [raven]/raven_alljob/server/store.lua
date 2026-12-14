local Store = {}
AllJobStore = Store

local ready = false
local rows = {}
local dirty = {}
local loading = {}
local leaving = {}
local inflight = {}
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
        leaving[identifier] = nil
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
    ok = ok and type(result) == "table"
    if ok then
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
    leaving[identifier] = nil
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

local function evict(identifier)
    if leaving[identifier] and not dirty[identifier] and not inflight[identifier] then
        leaving[identifier] = nil
        rows[identifier] = nil
    end
end

local function collect(only, all)
    local entries = {}
    for identifier, set in pairs(dirty) do
        if (not only or only == identifier) and (all or not inflight[identifier]) then
            local data = rows[identifier]
            for track in pairs(set) do
                local row = data and data[track]
                if row then
                    entries[#entries + 1] = { identifier = identifier, track = track, xp = row.xp, gathered = row.gathered }
                end
            end
            dirty[identifier] = nil
        end
    end
    return entries
end

local function settle(part, ok)
    for i = 1, #part do
        local e = part[i]
        local left = inflight[e.identifier] - 1
        inflight[e.identifier] = left > 0 and left or nil
        if not ok then
            Store.touch(e.identifier, e.track)
        end
    end
    for i = 1, #part do
        evict(part[i].identifier)
    end
end

local function upsert(part)
    local values, params = {}, {}
    for i = 1, #part do
        local e = part[i]
        values[i] = "(?, ?, ?, ?)"
        params[#params + 1] = e.identifier
        params[#params + 1] = e.track
        params[#params + 1] = e.xp
        params[#params + 1] = e.gathered
    end
    local query = "INSERT INTO `raven_alljob` (`identifier`, `track`, `xp`, `gathered`) VALUES "
        .. table.concat(values, ", ")
        .. " ON DUPLICATE KEY UPDATE `xp` = VALUES(`xp`), `gathered` = VALUES(`gathered`)"
    return query, params
end

local function failed(part, err)
    print(("^1[raven_alljob] could not save %d rows, they are kept for the next save: %s^7"):format(#part, tostring(err)))
end

local function write(part)
    local query, params = upsert(part)
    local ok, result = pcall(MySQL.query.await, query, params)
    if ok and result == nil then
        ok, result = false, "no result"
    end
    if not ok then
        failed(part, result)
    end
    settle(part, ok)
end

local function send(part)
    local query, params = upsert(part)
    local ok, err = pcall(MySQL.query, query, params, function(result)
        if result == nil then
            failed(part, "no result")
        end
        settle(part, result ~= nil)
    end)
    if not ok then
        failed(part, err)
        settle(part, false)
    end
end

local BATCH <const> = 400

function Store.flush(only, stopping)
    local entries = collect(only, stopping)
    for first = 1, #entries, BATCH do
        local part = {}
        for i = first, math.min(#entries, first + BATCH - 1) do
            local e = entries[i]
            part[#part + 1] = e
            inflight[e.identifier] = (inflight[e.identifier] or 0) + 1
        end
        if stopping then
            send(part)
        else
            CreateThread(function()
                write(part)
            end)
        end
    end
    return #entries
end

function Store.keep(identifier, data)
    local live = rows[identifier]
    if live then
        return live
    end
    rows[identifier] = data
    leaving[identifier] = true
    return data
end

function Store.forget(identifier)
    leaving[identifier] = true
    if dirty[identifier] then
        Store.flush(identifier)
    end
    evict(identifier)
end

return Store
