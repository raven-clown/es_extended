AdminBans = {}
local Bans = AdminBans
local Ids, Sql = AdminIds, AdminSql

local OPTS <const> = { TokenMatch = Config.Bans.TokenMatch, BanIp = Config.Bans.Ip }

function Bans.message(ban)
    local untilText = ban.expires_at and os.date("!%Y-%m-%d %H:%M UTC", ban.expires_at) or Config.Bans.Permanent
    local fill = { id = tostring(ban.id), reason = tostring(ban.reason), ["until"] = untilText, by = tostring(ban.by_name or "-") }
    return (Config.Bans.Message:gsub("{(%w+)}", function(k)
        return fill[k]
    end))
end

function Bans.find(values)
    local sql, params = Sql.banLookup(values, os.time())
    if not sql then
        return nil
    end
    local rows = Config.DatabaseQuery(sql, params)
    if not rows or #rows == 0 then
        return nil
    end
    local list = Ids.matches(rows, OPTS)
    for _, match in ipairs(list) do
        match.have = {}
        for _, r in ipairs(rows) do
            if tonumber(r.ban_id) == match.id then
                match.have[r.value] = true
            end
        end
    end
    return list
end

function Bans.get(id)
    return AdminStore.single("SELECT * FROM `raven_admin_bans` WHERE `id` = ?", { id })
end

local function log(event, title, message, target, fields)
    Config.FrameworkLog({ event = event, title = title, message = message, target = target, fields = fields }, "system")
end

local function dropHolders(id, add, except)
    local wanted = {}
    for _, v in ipairs(add) do
        if Ids.IS_STRONG[v[1]] then
            wanted[v[2]] = true
        end
    end
    if not next(wanted) then
        return
    end
    local ban = Bans.get(id)
    for _, pid in ipairs(GetPlayers()) do
        local other = tonumber(pid)
        if other ~= except then
            for _, ident in ipairs(GetPlayerIdentifiers(other)) do
                if wanted[ident] then
                    DropPlayer(pid, ban and Bans.message(ban) or "Banned")
                    break
                end
            end
        end
    end
end

function Bans.check(src)
    local list = GetPlayerIdentifiers(src)
    local ids = Ids.parse(list)
    local values = Ids.values(ids, AdminPlayers.tokens(src), OPTS)
    local role = AdminStaff.roleOfIds(list)
    local ban, match
    --@ One that does not hold for this player must not hide another one that does
    for _, found in ipairs(Bans.find(values) or {}) do
        local one = Bans.get(found.id)
        if one and role and not AdminStaff.banHolds(role, one) then
            log("admin:ban_skipped", "Ban skipped for staff", ("Ban #%d matched %s, who is staff ranked at or above the person who gave it"):format(found.id, tostring(GetPlayerName(src) or "?")), ids.license,
                { { name = "Ban", value = "#" .. found.id, inline = true } })
        elseif one then
            ban, match = one, found
            break
        end
    end
    if not ban then
        return nil
    end
    local id = match.id
    if Config.Bans.Link and match.link then
        local add = Ids.missing(match.have, values)
        if #add > 0 then
            local sql, params = Sql.banIds(id, add)
            local n = AdminStore.update(sql, params)
            if n and n > 0 then
                local kinds = {}
                for i, v in ipairs(add) do
                    kinds[i] = v[1] == "token" and "hardware id" or v[2]
                end
                log("admin:ban_linked", "Ban evasion matched", ("Ban #%d matched a new account. Added %d identifiers"):format(id, n), ids.license,
                    { { name = "Ban", value = "#" .. id, inline = true }, { name = "Name", value = tostring(GetPlayerName(src) or "?"), inline = true }, { name = "Added", value = table.concat(kinds, "\n"):sub(1, 1000) } })
                dropHolders(id, add, src)
            end
        end
    end
    return ban
end

local RECHECK_MS <const> = 15000
local FORGET_AFTER <const> = 300
local unchecked = {}
local rechecking = false

function Bans.pending()
    local n = 0
    for _ in pairs(unchecked) do
        n = n + 1
    end
    return n
end

function Bans.recheck()
    if not AdminStore.ready then
        return
    end
    local now = os.time()
    local list = {}
    for license, since in pairs(unchecked) do
        list[#list + 1] = { license, since }
    end
    for _, entry in ipairs(list) do
        local license, since = entry[1], entry[2]
        local src = AdminPlayers.src(license)
        if not src then
            if now - since > FORGET_AFTER then
                unchecked[license] = nil
            end
        else
            local ok, ban = pcall(Bans.check, src)
            if ok then
                unchecked[license] = nil
                if ban then
                    DropPlayer(tostring(src), Bans.message(ban))
                    log("admin:ban_late", "Ban caught after join", ("Ban #%d matched %s, who joined while the ban check could not run"):format(ban.id, tostring(GetPlayerName(src) or "?")), license,
                        { { name = "Ban", value = "#" .. ban.id, inline = true } })
                end
            end
        end
    end
end

function Bans.remember(src)
    local license = GetPlayerIdentifierByType(src, "license")
    if not license then
        return
    end
    unchecked[license] = os.time()
    if rechecking then
        return
    end
    rechecking = true
    CreateThread(function()
        while next(unchecked) do
            Wait(RECHECK_MS)
            Bans.recheck()
        end
        rechecking = false
    end)
end

AddEventHandler("playerConnecting", function(_, _, deferrals)
    local src = source
    deferrals.defer()
    Wait(0)
    deferrals.update("Checking bans...")
    local waited = 0
    while not AdminStore.ready and waited < (Config.Bans.Wait or 10) * 1000 do
        Wait(250)
        waited = waited + 250
    end
    if not AdminStore.ready then
        if Config.Bans.LetIn == false then
            Console.warning("bans", "the database is not ready, %s was turned away", GetPlayerName(src) or src)
            return deferrals.done(Config.Bans.Closed or "The server is still starting.")
        end
        Console.warning("bans", "the database is not ready, %s came in and is checked for a ban once it is", GetPlayerName(src) or src)
        Bans.remember(src)
        return deferrals.done()
    end
    local ok, ban = pcall(Bans.check, src)
    if not ok and Config.Bans.LetIn == false then
        Console.error("bans", "the ban check of %s failed, they were turned away: %s", GetPlayerName(src) or src, tostring(ban))
        return deferrals.done(Config.Bans.Closed or "The server is still starting.")
    end
    if not ok then
        Console.error("bans", "the ban check of %s failed, it is done again after they joined: %s", GetPlayerName(src) or src, tostring(ban))
        Bans.remember(src)
        return deferrals.done()
    end
    if ban then
        return deferrals.done(Bans.message(ban))
    end
    deferrals.done()
end)

function Bans.valuesFor(license)
    local p = AdminStore.single("SELECT * FROM `raven_admin_players` WHERE `license` = ?", { license })
    local list = { license }
    if p then
        for _, kind in ipairs(Ids.STRONG) do
            if p[kind] then
                list[#list + 1] = p[kind]
            end
        end
        if p.ip then
            list[#list + 1] = p.ip
        end
    end
    local tokens = {}
    for _, r in ipairs(AdminStore.query("SELECT `token` FROM `raven_admin_tokens` WHERE `license` = ? ORDER BY `last_seen` DESC LIMIT 32", { license }) or {}) do
        tokens[#tokens + 1] = r.token
    end
    local src = AdminPlayers.src(license)
    if src then
        for _, id in ipairs(GetPlayerIdentifiers(src)) do
            list[#list + 1] = id
        end
        for _, t in ipairs(AdminPlayers.tokens(src)) do
            tokens[#tokens + 1] = t
        end
    end
    return Ids.values(Ids.parse(list), tokens, OPTS), p
end

function Bans.create(license, reason, seconds, by)
    local values, p = Bans.valuesFor(license)
    local now = os.time()
    local id = AdminStore.insert(
        "INSERT INTO `raven_admin_bans` (`license`, `name`, `reason`, `by_license`, `by_name`, `by_rank`, `created_at`, `expires_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        { license, p and p.name or nil, reason, by.license, by.name, by.role and AdminStaff.rank(by.role) or nil, now, seconds and now + seconds or nil })
    if not id then
        return nil
    end
    local sql, params = Sql.banIds(id, values)
    --@ Without these the ban matches nobody, so it counts as not given
    if not AdminStore.update(sql, params) then
        AdminStore.update("DELETE FROM `raven_admin_bans` WHERE `id` = ?", { id })
        return nil
    end
    local ban = Bans.get(id)
    local src = AdminPlayers.src(license)
    if src and ban then
        DropPlayer(tostring(src), Bans.message(ban))
    end
    if ban then
        RavenHooks.run("OnBan", ban)
    end
    local hwid = 0
    for _, v in ipairs(values) do
        if v[1] == "token" then
            hwid = hwid + 1
        end
    end
    return id, #values, hwid
end

function Bans.revoke(id, by, reason)
    return AdminStore.update("UPDATE `raven_admin_bans` SET `revoked_at` = ?, `revoked_by` = ?, `revoke_reason` = ? WHERE `id` = ? AND `revoked_at` IS NULL",
        { os.time(), by.name, reason, id })
end

function Bans.forLicense(license)
    return AdminStore.query([[
        SELECT b.* FROM `raven_admin_bans` b WHERE b.`license` = ?
        UNION
        SELECT b.* FROM `raven_admin_ban_ids` i JOIN `raven_admin_bans` b ON b.`id` = i.`ban_id` WHERE i.`value` = ?
        ORDER BY `id` DESC LIMIT 50
    ]], { license, license }) or {}
end
