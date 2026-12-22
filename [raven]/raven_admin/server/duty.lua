local Core, A = AdminCore, AdminActions
local Store, Staff, Players, Math = AdminStore, AdminStaff, AdminPlayers, AdminDutyMath
local fail = Core.fail

local Duty = {}
AdminDuty = Duty

local shifts = {}

local function mark(src, on)
    if src then
        Player(src).state:set("raven_admin_duty", on or nil, false)
    end
end

function Duty.since(license)
    local s = license and shifts[license]
    return s and s.started or nil
end

function Duty.start(license, name, src)
    if shifts[license] then
        return shifts[license].started
    end
    local now = os.time()
    local s = { started = now }
    shifts[license] = s
    local id = Store.insert("INSERT INTO `raven_admin_duty` (`license`, `name`, `started_at`, `seen_at`) VALUES (?, ?, ?, ?)", { license, name, now, now })
    if not id then
        if shifts[license] == s then
            shifts[license] = nil
        end
        return nil
    end
    s.id = id
    if s.stopped then
        Store.update("UPDATE `raven_admin_duty` SET `ended_at` = ? WHERE `id` = ?", { s.stopped, id })
        return nil
    end
    mark(src, true)
    RavenHooks.run("OnDuty", license, true)
    return now
end

function Duty.stop(license, src)
    local s = shifts[license]
    if not s then
        return false
    end
    shifts[license] = nil
    mark(src, false)
    if not s.id then
        s.stopped = os.time()
        return true
    end
    Store.update("UPDATE `raven_admin_duty` SET `ended_at` = ? WHERE `id` = ?", { os.time(), s.id })
    RavenHooks.run("OnDuty", license, false)
    return true
end

CreateThread(function()
    while true do
        Wait(300000)
        local ids = {}
        for _, s in pairs(shifts) do
            if s.id then
                ids[#ids + 1] = s.id
            end
        end
        if #ids > 0 then
            Store.update("UPDATE `raven_admin_duty` SET `seen_at` = ? WHERE `id` IN (?) AND `ended_at` IS NULL", { os.time(), ids })
        end
    end
end)

A.duty = { perm = "panel", run = function(ctx, p)
    if p.on == true then
        local since = Duty.start(ctx.license, ctx.name, ctx.src)
        if not since then
            return fail("failed")
        end
        Core.log(ctx, "duty_on", "On duty", nil)
        return { ok = true, since = since, now = os.time() }
    end
    local started = Duty.since(ctx.license)
    if Duty.stop(ctx.license, ctx.src) then
        Core.log(ctx, "duty_off", "Off duty", ("%d minutes"):format(math.floor((os.time() - started) / 60)))
    end
    return { ok = true, since = nil, now = os.time() }
end }

A.dutyHours = { perm = "staff.manage", run = function(_, p)
    local days = math.tointeger(tonumber(p.days)) or 7
    days = math.max(1, math.min(31, days))
    local now = os.time()
    local from = now - days * 86400
    local rows = Store.query("SELECT `license`, `started_at`, `ended_at` FROM `raven_admin_duty` WHERE `started_at` < ? AND (`ended_at` IS NULL OR `ended_at` > ?)", { now, from }) or {}
    local totals = Math.totals(rows, from, now)
    local on = {}
    for license, s in pairs(shifts) do
        on[license] = s.started
    end
    return { ok = true, days = days, totals = totals, on = on }
end }

A.audit = { perm = "audit", run = function(_, p)
    if GetResourceState("raven_logs") ~= "started" then
        return fail("logs")
    end
    local filters = { category = Config.LogCategory, limit = 50 }
    local q = AdminInput.text(p.q, 1, 100)
    if q then
        filters.q = q
        filters.from = os.time() - 90 * 86400
    end
    filters.player = AdminInput.text(p.player, 1, 64)
    if math.tointeger(tonumber(p.before)) then
        filters.before = math.tointeger(tonumber(p.before))
    end
    local ok, rows = pcall(function()
        return exports.raven_logs:search(filters)
    end)
    if not ok or type(rows) ~= "table" then
        return fail("failed")
    end
    local out = {}
    for i, e in ipairs(rows) do
        out[i] = Math.audit(e)
    end
    return { ok = true, rows = out, more = #rows >= 50 }
end }

AddEventHandler("playerDropped", function()
    local license = Players.license(source)
    if license and shifts[license] then
        CreateThread(function()
            Duty.stop(license)
        end)
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    local now = os.time()
    for license, s in pairs(shifts) do
        if s.id then
            Config.DatabaseUpdateLater("UPDATE `raven_admin_duty` SET `ended_at` = ? WHERE `id` = ?", { now, s.id })
        end
        shifts[license] = nil
    end
end)

function Duty.boot()
    Store.update([[
        UPDATE `raven_admin_duty` d LEFT JOIN `raven_admin_players` p ON p.`license` = d.`license`
        SET d.`ended_at` = GREATEST(d.`started_at`, COALESCE(d.`seen_at`, d.`started_at`), COALESCE(p.`last_seen`, d.`started_at`))
        WHERE d.`ended_at` IS NULL
    ]])
end

exports("isOnDuty", function(src)
    local license = Players.license(tonumber(src) or -1)
    return license ~= nil and shifts[license] ~= nil
end)
