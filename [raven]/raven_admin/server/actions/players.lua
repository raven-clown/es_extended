local Core, A = AdminCore, AdminActions
local Input, Sql = AdminInput, AdminSql
local Staff, Players, Bans, Store = AdminStaff, AdminPlayers, AdminBans, AdminStore
local fail, online = Core.fail, Core.online

local catalog = { at = -math.huge }
local listed, version = nil, os.time()

AddEventHandler(Config.EventRoute.itemsRefreshed, function()
    catalog.at = -math.huge
end)

local function byLabel(a, b)
    if a.label ~= b.label then
        return a.label < b.label
    end
    return a.name < b.name
end

function Core.catalog()
    local now = GetGameTimer()
    if now - catalog.at < 60000 then
        return catalog
    end
    local items, itemSet, itemLabels = {}, {}, {}
    for name, item in pairs(Config.FrameworkItems()) do
        --@ The used pieces of an item with uses are not in the list, its main name gives a new one
        if not item.base or item.base == name then
            items[#items + 1] = { name = name, label = item.label or name }
        end
        itemSet[name], itemLabels[name] = true, item.label or name
    end
    table.sort(items, byLabel)
    local weapons, weaponSet = {}, {}
    for _, w in ipairs(Config.FrameworkWeapons()) do
        if w.name and w.name ~= "WEAPON_UNARMED" then
            weapons[#weapons + 1] = { name = w.name, label = w.label or w.name, ammo = w.ammo ~= nil }
            weaponSet[w.name] = true
        end
    end
    table.sort(weapons, byLabel)
    local accounts, accountSet = {}, {}
    for _, a in ipairs(Config.FrameworkAccounts()) do
        accounts[#accounts + 1] = { name = a.name, label = a.label or a.name }
        accountSet[a.name] = true
    end
    local jobs = {}
    for name, job in pairs(Config.FrameworkJobs()) do
        local grades = {}
        for g, grade in pairs(job.grades or {}) do
            grades[#grades + 1] = { grade = tonumber(g), label = grade.label or tostring(g) }
        end
        table.sort(grades, function(a, b) return a.grade < b.grade end)
        jobs[#jobs + 1] = { name = name, label = job.label or name, grades = grades }
    end
    table.sort(jobs, byLabel)
    local accountLabels = {}
    for _, a in ipairs(accounts) do
        accountLabels[a.name] = a.label
    end
    local encoded = json.encode({ items, weapons, accounts, jobs })
    if encoded ~= listed then
        listed, version = encoded, version + 1
    end
    catalog = {
        at = now,
        items = items, weapons = weapons, accounts = accounts, jobs = jobs,
        sets = { items = itemSet, weapons = weaponSet, accounts = accountSet },
        labels = { items = itemLabels, accounts = accountLabels },
        --@ The panel keeps the lists, they are only sent again when this number changed
        version = version,
    }
    return catalog
end

local function itemLabel(name)
    return Core.catalog().labels.items[name] or name
end

local function weaponLabel(name)
    local ok, label = pcall(Config.FrameworkWeaponLabel, name)
    return ok and label or name
end

Core.weaponLabel = weaponLabel

local function jobLabel(name, grade)
    for _, job in ipairs(Core.catalog().jobs) do
        if job.name == name then
            for _, g in ipairs(job.grades) do
                if g.grade == tonumber(grade) then
                    return ("%s, %s"):format(job.label, g.label)
                end
            end
            return job.label
        end
    end
    return name
end

local function decode(s)
    if type(s) ~= "string" or s == "" then
        return {}
    end
    local ok, v = pcall(json.decode, s)
    return ok and type(v) == "table" and v or {}
end

local function charData(identifier, src)
    local out = { identifier = identifier, accounts = {}, items = {}, weapons = {}, vehicles = {} }
    local player = src and Config.FrameworkPlayer(src)
    if player and player.identifier == identifier then
        out.live = true
        for _, a in ipairs(player.accounts()) do
            out.accounts[#out.accounts + 1] = { name = a.name, label = a.label, money = a.money }
        end
        for _, it in ipairs(player.items()) do
            out.items[#out.items + 1] = { name = it.name, label = it.label, count = it.count }
        end
        for _, w in ipairs(player.weapons()) do
            out.weapons[#out.weapons + 1] = { name = w.name, label = w.label or weaponLabel(w.name), ammo = w.ammo }
        end
        out.job = jobLabel(player.job.name, player.job.grade)
        out.jobName, out.jobGrade = player.job.name, player.job.grade
        out.group = player.group()
    else
        local u = Store.run(Config.DatabaseCharacter, identifier)
        if u then
            local labels = {}
            for _, a in ipairs(Core.catalog().accounts) do
                labels[a.name] = a.label
            end
            for name, money in pairs(decode(u.accounts)) do
                out.accounts[#out.accounts + 1] = { name = name, label = labels[name] or name, money = tonumber(money) or 0 }
            end
            for name, count in pairs(decode(u.inventory)) do
                local n = tonumber(count)
                if n and n > 0 then
                    out.items[#out.items + 1] = { name = name, label = itemLabel(name), count = n }
                end
            end
            for name, w in pairs(decode(u.loadout)) do
                out.weapons[#out.weapons + 1] = { name = name, label = weaponLabel(name), ammo = type(w) == "table" and tonumber(w.ammo) or 0 }
            end
            out.job = jobLabel(u.job, u.job_grade)
            out.jobName, out.jobGrade = u.job, u.job_grade
            out.group = u.group
        end
    end
    table.sort(out.accounts, function(a, b) return a.name < b.name end)
    table.sort(out.items, function(a, b) return a.label < b.label end)
    table.sort(out.weapons, function(a, b) return a.label < b.label end)
    out.vehicles = Store.run(Config.DatabaseVehicles, identifier) or {}
    return out
end

Core.charData = charData

local function summaries(ctx, licenses)
    if #licenses == 0 then
        return {}
    end
    local marks = {}
    for i = 1, #licenses do
        marks[i] = "?"
    end
    local inList = table.concat(marks, ", ")
    local rows = Store.query("SELECT `license`, `name`, `last_seen`, `playtime` FROM `raven_admin_players` WHERE `license` IN (" .. inList .. ")", licenses) or {}
    local chars = Store.query("SELECT `license`, `char_name` FROM `raven_admin_chars` WHERE `license` IN (" .. inList .. ") ORDER BY `last_seen` DESC", licenses) or {}
    local charOf = {}
    for _, c in ipairs(chars) do
        if not charOf[c.license] then
            charOf[c.license] = c.char_name
        end
    end
    local byLicense = {}
    for _, r in ipairs(rows) do
        byLicense[r.license] = r
    end
    local offline = Staff.can(ctx.role, "players.offline")
    local pictures = AdminAvatars.cached(licenses)
    local out = {}
    for _, license in ipairs(licenses) do
        local r = byLicense[license]
        local src = online(license)
        if r and (src or offline) then
            local role = src and Staff.roleOf(src) or Staff.listedRole(license)
            out[#out + 1] = {
                license = license, name = r.name, char = (src and Players.char(src)) or charOf[license],
                online = src, last = r.last_seen, staff = role and Staff.roles[role].label or nil, avatar = pictures[license],
            }
        end
    end
    return out
end

--@ Only what the client can not know. Labels of roles, limits, reasons and the rest of config.general.lua are added there
A.open = { perm = "panel", run = function(ctx, p)
    local c = Core.catalog()
    local known = p.version == c.version
    return {
        ok = true,
        license = ctx.license,
        role = ctx.role,
        version = c.version,
        items = not known and c.items or nil,
        weapons = not known and c.weapons or nil,
        accounts = not known and c.accounts or nil,
        jobs = not known and c.jobs or nil,
        dimensions = Core.dimensions(),
        myBucket = Core.bucketOf(ctx.src),
        boxes = { vault = Config.Vault.running(), trunk = Config.Trunk.running(), garage = Config.Garage.running(), city = Core.city(), clothes = Core.clothes() },
        world = AdminWorld.public(),
        tools = AdminSelf.active(ctx.src),
        duty = AdminDuty.since(ctx.license),
        now = os.time(),
        counts = { online = Players.count(), staff = Staff.count(), reports = Staff.can(ctx.role, "reports") and AdminReports.openCount() or 0 },
    }
end }

A.online = { perm = "panel", run = function(_, p)
    local filter = Input.text(p.filter, 1, 32)
    filter = filter and filter:lower()
    local rows = {}
    for src, info in Players.each() do
        local char = info.char
        if not filter or tostring(src) == filter or info.name:lower():find(filter, 1, true) or (char and char:lower():find(filter, 1, true)) then
            rows[#rows + 1] = { id = src, name = info.name, char = char, license = info.license }
        end
    end
    table.sort(rows, function(a, b) return a.id < b.id end)
    local size = 100
    local pages = math.max(1, math.ceil(#rows / size))
    local page = math.min(pages, math.max(1, math.floor(tonumber(p.page) or 1)))
    local out, licenses = {}, {}
    for i = (page - 1) * size + 1, math.min(#rows, page * size) do
        local r = rows[i]
        local role = Staff.roleOf(r.id)
        r.staff = role and Staff.roles[role].label or nil
        out[#out + 1] = r
        licenses[#licenses + 1] = r.license
    end
    local pictures = AdminAvatars.cached(licenses)
    for _, r in ipairs(out) do
        r.avatar = pictures[r.license]
    end
    AdminAvatars.warm(licenses)
    return { ok = true, total = #rows, page = page, pages = pages, rows = out }
end }

A.search = { perm = "panel", run = function(ctx, p)
    local q = Sql.classify(p.text)
    if not q then
        return { ok = true, rows = {} }
    end
    local licenses, seen = {}, {}
    local function add(l)
        if l and not seen[l] and #licenses < Sql.LIMIT then
            seen[l] = true
            licenses[#licenses + 1] = l
        end
    end
    local offline = Staff.can(ctx.role, "players.offline")
    if q.ban then
        local ban = Bans.get(q.ban)
        if ban then
            add(ban.license)
        end
    elseif q.online then
        if GetPlayerName(q.online) then
            add(Players.license(q.online))
        end
    elseif q.column then
        local sql, params = Sql.byColumn(q.column, q.value)
        for _, r in ipairs(Store.query(sql, params) or {}) do
            add(r.license)
        end
    else
        local low = q.name:lower()
        for _, info in Players.each() do
            if info.name:lower():find(low, 1, true) or (info.char and info.char:lower():find(low, 1, true)) then
                add(info.license)
            end
        end
        if offline then
            local sql, params = Sql.byName(q.name)
            for _, r in ipairs(Store.query(sql, params) or {}) do
                add(r.license)
            end
        end
        if q.plate then
            local rows = Store.run(Config.DatabasePlateOwners, q.plate) or {}
            for _, r in ipairs(rows) do
                add(r.license)
            end
        end
    end
    return { ok = true, rows = summaries(ctx, licenses) }
end }

A.profile = { perm = "panel", run = function(ctx, p)
    local license = Input.license(p.license)
    if not license then
        return fail("bad")
    end
    local row = Store.single("SELECT * FROM `raven_admin_players` WHERE `license` = ?", { license })
    if not row then
        return fail("missing")
    end
    local src = online(license)
    if not src and not Staff.can(ctx.role, "players.offline") then
        return fail("denied")
    end
    local role = src and Staff.roleOf(src) or Staff.roleOfLicense(license)
    local chars = Store.query("SELECT `identifier`, `char_name`, `last_seen` FROM `raven_admin_chars` WHERE `license` = ? ORDER BY `last_seen` DESC LIMIT 20", { license }) or {}
    local current = src and Players.identifier(src)
    local selected
    if type(p.identifier) == "string" then
        for _, c in ipairs(chars) do
            if c.identifier == p.identifier then
                selected = c.identifier
            end
        end
    end
    selected = selected or current or (chars[1] and chars[1].identifier)
    local joined = src and Players.joined(src)
    local ids = {}
    for _, kind in ipairs(AdminIds.STRONG) do
        ids[#ids + 1] = { kind = kind, value = row[kind] }
    end
    if Staff.can(ctx.role, "ip") and row.ip then
        ids[#ids + 1] = { kind = "ip", value = row.ip }
    end
    local self = license == ctx.license
    local hw = Store.single("SELECT COUNT(*) AS `n` FROM `raven_admin_tokens` WHERE `license` = ?", { license })
    local state = src and Player(src).state
    return {
        ok = true,
        player = {
            license = license,
            name = row.name,
            first = row.first_seen,
            last = row.last_seen,
            playtime = row.playtime + (joined and os.time() - joined or 0),
            online = src,
            role = role,
            roleLabel = role and Staff.roles[role].label or nil,
            self = self,
            canAct = not self and Staff.outranks(ctx.role, role),
            ids = ids,
            hwid = hw and tonumber(hw.n) or 0,
            avatar = AdminAvatars.lookup(license, row, ctx.src),
            frozen = state and state.raven_admin_frozen == true or false,
            ping = src and GetPlayerPing(tostring(src)) or nil,
            bucket = src and Core.bucketOf(src) or nil,
            dimension = src and Core.dimensionLabel(Core.bucketOf(src)) or nil,
        },
        chars = chars,
        current = current,
        char = selected and charData(selected, src) or nil,
        notes = Store.query("SELECT `id`, `kind`, `text`, `by_name`, `created_at` FROM `raven_admin_notes` WHERE `license` = ? ORDER BY `id` DESC LIMIT 100", { license }) or {},
        bans = Bans.forLicense(license),
    }
end }

A.staffList = { perm = "staff.manage", run = function()
    local rows = Staff.list()
    local licenses = {}
    for i, r in ipairs(rows) do
        licenses[i] = r.license
    end
    local pictures = AdminAvatars.cached(licenses)
    for _, r in ipairs(rows) do
        r.avatar = pictures[r.license]
    end
    return { ok = true, rows = rows }
end }

A.staff = { perm = "staff.manage", run = function(ctx, p)
    local license, _, err = Core.reach(ctx, p.license)
    if not license then
        return fail(err)
    end
    local role = p.role
    if role == false or role == "" then
        role = nil
    end
    if role ~= nil and (type(role) ~= "string" or not Staff.roles[role]) then
        return fail("bad")
    end
    if not Staff.canAssign(ctx.role, role) then
        return fail("rank")
    end
    local row = Store.single("SELECT `name` FROM `raven_admin_players` WHERE `license` = ?", { license })
    if not row then
        return fail("missing")
    end
    local ok, previous = Staff.set(license, role, row.name, ctx.license)
    if not ok then
        return fail("failed")
    end
    Core.log(ctx, "staff", "Staff role", ("%s -> %s"):format(previous or "none", role or "none"), online(license) or license)
    return { ok = true }
end }

local LINK_KINDS <const> = { "license2", "steam", "discord", "fivem", "xbl", "live" }

A.history = { perm = "players.history", run = function(ctx, p)
    local license = Input.license(p.license)
    if not license then
        return fail("bad")
    end
    local me = Store.single("SELECT * FROM `raven_admin_players` WHERE `license` = ?", { license })
    if not me then
        return fail("missing")
    end
    if not online(license) and not Staff.can(ctx.role, "players.offline") then
        return fail("denied")
    end
    local withIp = Staff.can(ctx.role, "ip")
    local ors, params = {}, { license }
    for _, kind in ipairs(LINK_KINDS) do
        if me[kind] then
            ors[#ors + 1] = ("`%s` = ?"):format(kind)
            params[#params + 1] = me[kind]
        end
    end
    if withIp and me.ip then
        ors[#ors + 1] = "`ip` = ?"
        params[#params + 1] = me.ip
    end
    local peers = {}
    if #ors > 0 then
        peers = Store.query("SELECT `license`, `name`, `license2`, `steam`, `discord`, `fivem`, `xbl`, `live`, `ip`, `last_seen` FROM `raven_admin_players` WHERE `license` <> ? AND (" .. table.concat(ors, " OR ") .. ") LIMIT 50", params) or {}
    end
    local hw = Store.query([[
        SELECT o.`license`, COUNT(*) AS `n` FROM `raven_admin_tokens` m
        JOIN `raven_admin_tokens` o ON o.`token` = m.`token` AND o.`license` <> m.`license`
        WHERE m.`license` = ? GROUP BY o.`license` ORDER BY `n` DESC LIMIT 50
    ]], { license }) or {}
    local names = {}
    local missing = {}
    for _, row in ipairs(hw) do
        missing[#missing + 1] = row.license
    end
    if #missing > 0 then
        for _, row in ipairs(Store.query("SELECT `license`, `name`, `last_seen` FROM `raven_admin_players` WHERE `license` IN (?)", { missing }) or {}) do
            names[row.license] = row
        end
    end
    local links = AdminLinks.collect(me, peers, hw, names, withIp)
    if #links > 0 then
        local list, index = {}, {}
        for i, l in ipairs(links) do
            list[i] = l.license
            index[l.license] = l
        end
        local now = os.time()
        for _, row in ipairs(Store.query("SELECT DISTINCT `license` FROM `raven_admin_bans` WHERE `license` IN (?) AND `revoked_at` IS NULL AND (`expires_at` IS NULL OR `expires_at` > ?)", { list, now }) or {}) do
            index[row.license].banned = true
        end
        for _, l in ipairs(links) do
            l.online = online(l.license)
        end
    end
    local rows = Store.query("SELECT `kind`, `name`, `first_seen`, `last_seen` FROM `raven_admin_names` WHERE `license` = ? ORDER BY `last_seen` DESC LIMIT 60", { license }) or {}
    return { ok = true, names = AdminLinks.names(rows), links = links }
end }
