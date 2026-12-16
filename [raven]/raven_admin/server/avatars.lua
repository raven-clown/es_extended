AdminAvatars = {}
local Avatars = AdminAvatars
local Store = AdminStore

local STALE <const> = (Config.Avatars and Config.Avatars.Days or 3) * 86400
local steamKey = GetConvar("raven_admin_steam_key", "")
local discordToken = GetConvar("raven_admin_discord_token", "")

local busy = {}

local function safe(url)
    if type(url) ~= "string" or #url > 255 then
        return nil
    end
    if url:match("^https://avatars%.steamstatic%.com/[%w_%-%.]+$")
        or url:match("^https://avatars%.akamai%.steamstatic%.com/[%w_%-%.]+$")
        or url:match("^https://avatars%.cloudflare%.steamstatic%.com/[%w_%-%.]+$")
        or url:match("^https://cdn%.discordapp%.com/[%w_%-%./%?=]+$") then
        return url
    end
    return nil
end

local function steam64(hex)
    local h = type(hex) == "string" and hex:match("^steam:(%x+)$")
    local n = h and tonumber(h, 16)
    return n and ("%d"):format(n) or nil
end

local function request(url, headers)
    local p = promise.new()
    PerformHttpRequest(url, function(status, body)
        p:resolve({ status = status, body = body })
    end, "GET", "", headers or {})
    SetTimeout(8000, function()
        p:resolve({ status = 0 })
    end)
    return Citizen.Await(p)
end

local function fetchSteam(hex)
    local id = steam64(hex)
    if not id then
        return nil
    end
    if steamKey ~= "" then
        local r = request(("https://api.steampowered.com/ISteamUser/GetPlayerSummaries/v2/?key=%s&steamids=%s"):format(steamKey, id))
        if r.status == 200 and r.body then
            local ok, data = pcall(json.decode, r.body)
            local p = ok and type(data) == "table" and data.response and data.response.players and data.response.players[1]
            return p and safe(p.avatarfull or p.avatarmedium) or nil
        end
        return nil
    end
    local r = request(("https://steamcommunity.com/profiles/%s/?xml=1"):format(id))
    if r.status == 200 and type(r.body) == "string" then
        return safe(r.body:match("<avatarFull><!%[CDATA%[(.-)%]%]></avatarFull>"))
    end
    return nil
end

local function fetchDiscord(value)
    local id = type(value) == "string" and value:match("^discord:(%d+)$")
    if not id or discordToken == "" then
        return nil
    end
    local r = request(("https://discord.com/api/v10/users/%s"):format(id), { Authorization = "Bot " .. discordToken })
    if r.status ~= 200 or not r.body then
        return nil
    end
    local ok, data = pcall(json.decode, r.body)
    if not ok or type(data) ~= "table" or type(data.avatar) ~= "string" or not data.avatar:match("^[%w_]+$") then
        return nil
    end
    local ext = data.avatar:sub(1, 2) == "a_" and "gif" or "png"
    return safe(("https://cdn.discordapp.com/avatars/%s/%s.%s?size=128"):format(id, data.avatar, ext))
end

local function pick(row)
    if not row then
        return nil
    end
    return row.steam or row.discord
end

function Avatars.cached(licenses)
    local out = {}
    if #licenses == 0 then
        return out
    end
    local marks = {}
    for i = 1, #licenses do
        marks[i] = "?"
    end
    for _, r in ipairs(Store.query("SELECT `license`, `steam`, `discord` FROM `raven_admin_avatars` WHERE `license` IN (" .. table.concat(marks, ", ") .. ")", licenses) or {}) do
        out[r.license] = pick(r)
    end
    return out
end

local function refresh(license, player, tell)
    if busy[license] then
        return
    end
    busy[license] = true
    CreateThread(function()
        local steam = player.steam and fetchSteam(player.steam) or nil
        local discord = player.discord and fetchDiscord(player.discord) or nil
        Store.query([[
            INSERT INTO `raven_admin_avatars` (`license`, `steam`, `discord`, `fetched_at`) VALUES (?, ?, ?, ?)
            ON DUPLICATE KEY UPDATE `steam` = VALUES(`steam`), `discord` = VALUES(`discord`), `fetched_at` = VALUES(`fetched_at`)
        ]], { license, steam, discord, os.time() })
        busy[license] = nil
        local url = steam or discord
        if url and tell and GetPlayerName(tell) then
            TriggerClientEvent("raven_admin:avatar", tell, license, url)
        end
    end)
end

function Avatars.lookup(license, player, tell)
    local row = Store.single("SELECT `steam`, `discord`, `fetched_at` FROM `raven_admin_avatars` WHERE `license` = ?", { license })
    if not row or os.time() - row.fetched_at > STALE then
        refresh(license, player, tell)
    end
    return pick(row)
end

function Avatars.warm(licenses)
    if steamKey == "" or #licenses == 0 then
        return
    end
    CreateThread(function()
        local marks = {}
        for i = 1, #licenses do
            marks[i] = "?"
        end
        local params = { table.unpack(licenses) }
        params[#params + 1] = os.time() - STALE
        local rows = Store.query(("SELECT p.`license`, p.`steam` FROM `raven_admin_players` p LEFT JOIN `raven_admin_avatars` a ON a.`license` = p.`license` WHERE p.`license` IN (%s) AND p.`steam` IS NOT NULL AND (a.`license` IS NULL OR a.`fetched_at` < ?) LIMIT 100"):format(table.concat(marks, ", ")), params) or {}
        if #rows == 0 then
            return
        end
        local ids, byId = {}, {}
        for _, r in ipairs(rows) do
            local id = steam64(r.steam)
            if id and not busy[r.license] then
                ids[#ids + 1] = id
                byId[id] = r.license
                busy[r.license] = true
            end
        end
        if #ids == 0 then
            return
        end
        local res = request(("https://api.steampowered.com/ISteamUser/GetPlayerSummaries/v2/?key=%s&steamids=%s"):format(steamKey, table.concat(ids, ",")))
        local now = os.time()
        local found = {}
        if res.status == 200 and res.body then
            local ok, data = pcall(json.decode, res.body)
            for _, p in ipairs(ok and type(data) == "table" and data.response and data.response.players or {}) do
                if byId[p.steamid] then
                    found[byId[p.steamid]] = safe(p.avatarfull or p.avatarmedium)
                end
            end
        end
        for _, license in pairs(byId) do
            if res.status == 200 then
                Store.query([[
                    INSERT INTO `raven_admin_avatars` (`license`, `steam`, `fetched_at`) VALUES (?, ?, ?)
                    ON DUPLICATE KEY UPDATE `steam` = VALUES(`steam`), `fetched_at` = VALUES(`fetched_at`)
                ]], { license, found[license], now })
            end
            busy[license] = nil
        end
    end)
end
