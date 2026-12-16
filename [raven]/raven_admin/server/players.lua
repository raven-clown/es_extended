local ESX = exports.es_extended:getSharedObject()

AdminPlayers = {}
local Players = AdminPlayers
local Ids = AdminIds

local bySrc = {}
local byLicense = {}

function Players.tokens(src)
    local out = {}
    local n = GetNumPlayerTokens(src) or 0
    for i = 0, n - 1 do
        local t = GetPlayerToken(src, i)
        if t and t ~= "" then
            out[#out + 1] = t
        end
    end
    return out
end

function Players.ids(src)
    return Ids.parse(GetPlayerIdentifiers(src))
end

function Players.license(src)
    local p = bySrc[src]
    if p then
        return p.license
    end
    return GetPlayerIdentifierByType(src, "license")
end

function Players.src(license)
    return license and byLicense[license] or nil
end

function Players.joined(src)
    local p = bySrc[src]
    return p and p.joined or nil
end

function Players.each()
    return pairs(bySrc)
end

function Players.char(src)
    local p = bySrc[src]
    return p and p.char or nil
end

local function seen(license, kind, name, now)
    name = AdminInput.text(name, 1, 64)
    if not name then
        return
    end
    AdminStore.query([[
        INSERT INTO `raven_admin_names` (`license`, `kind`, `name`, `first_seen`, `last_seen`) VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `last_seen` = VALUES(`last_seen`)
    ]], { license, kind, name, now, now })
end

local function save(src, ids, tokens, name, now)
    seen(ids.license, "name", name, now)
    AdminStore.query([[
        INSERT INTO `raven_admin_players` (`license`, `name`, `license2`, `steam`, `discord`, `fivem`, `xbl`, `live`, `ip`, `first_seen`, `last_seen`)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `name` = VALUES(`name`),
            `license2` = COALESCE(VALUES(`license2`), `license2`), `steam` = COALESCE(VALUES(`steam`), `steam`),
            `discord` = COALESCE(VALUES(`discord`), `discord`), `fivem` = COALESCE(VALUES(`fivem`), `fivem`),
            `xbl` = COALESCE(VALUES(`xbl`), `xbl`), `live` = COALESCE(VALUES(`live`), `live`),
            `ip` = COALESCE(VALUES(`ip`), `ip`), `last_seen` = VALUES(`last_seen`)
    ]], { ids.license, name, ids.license2, ids.steam, ids.discord, ids.fivem, ids.xbl, ids.live, ids.ip, now, now })
    if #tokens > 0 then
        local rows, params = {}, {}
        for i, t in ipairs(tokens) do
            rows[i] = "(?, ?, ?)"
            params[#params + 1] = ids.license
            params[#params + 1] = t:sub(1, 100)
            params[#params + 1] = now
        end
        AdminStore.query("INSERT INTO `raven_admin_tokens` (`license`, `token`, `last_seen`) VALUES " .. table.concat(rows, ", ")
            .. " ON DUPLICATE KEY UPDATE `last_seen` = VALUES(`last_seen`)", params)
    end
end

function Players.remember(src)
    local ids = Players.ids(src)
    if not ids.license then
        return
    end
    local name = AdminInput.text(GetPlayerName(src), 1, 64) or "?"
    local now = os.time()
    local online = math.floor(tonumber(GetPlayerTimeOnline(tostring(src))) or 0)
    local joined = now - math.max(0, online)
    bySrc[src] = { license = ids.license, name = name, joined = joined }
    byLicense[ids.license] = src
    save(src, ids, Players.tokens(src), name, now)
end

function Players.forget(src)
    local p = bySrc[src]
    if not p then
        return
    end
    bySrc[src] = nil
    if byLicense[p.license] == src then
        byLicense[p.license] = nil
    end
    local played = os.time() - p.joined
    if played > 0 then
        AdminStore.update("UPDATE `raven_admin_players` SET `playtime` = `playtime` + ?, `last_seen` = ? WHERE `license` = ?", { played, os.time(), p.license })
    end
end

function Players.loaded(src, xPlayer)
    local p = bySrc[src]
    if not p or not xPlayer then
        return
    end
    local name = xPlayer.getName and xPlayer.getName() or nil
    p.char = name
    p.identifier = xPlayer.identifier
    AdminStore.query([[
        INSERT INTO `raven_admin_chars` (`identifier`, `license`, `char_name`, `last_seen`) VALUES (?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE `license` = VALUES(`license`), `char_name` = VALUES(`char_name`), `last_seen` = VALUES(`last_seen`)
    ]], { xPlayer.identifier, p.license, name and AdminInput.text(tostring(name), 1, 64) or nil, os.time() })
    seen(p.license, "char", name and tostring(name) or nil, os.time())
end

function Players.identifier(src)
    local p = bySrc[src]
    return p and p.identifier or nil
end

function Players.count()
    local n = 0
    for _ in pairs(bySrc) do
        n = n + 1
    end
    return n
end

AddEventHandler("playerJoining", function()
    local src = source
    CreateThread(function()
        Players.remember(src)
    end)
end)

AddEventHandler("playerDropped", function()
    local src = source
    CreateThread(function()
        Players.forget(src)
    end)
end)

AddEventHandler("esx:playerLoaded", function(src, xPlayer)
    CreateThread(function()
        Players.loaded(src, xPlayer)
        AdminStaff.applyGroup(src)
    end)
end)

function Players.boot()
    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id)
        Players.remember(src)
        local xPlayer = ESX.GetPlayerFromId(src)
        if xPlayer then
            Players.loaded(src, xPlayer)
        end
    end
end
