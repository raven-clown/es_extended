local Core, A = AdminCore, AdminActions
local Store, Staff, Players, Rules = AdminStore, AdminStaff, AdminPlayers, AdminReportRules
local fail = Core.fail
local cfg = Config.Reports or {}
local state = Rules.new()

local Reports = {}
AdminReports = Reports

function Reports.staff(perm)
    local out = {}
    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id)
        local role = src and Staff.roleOf(src)
        if role and Staff.can(role, "panel") and Staff.can(role, perm) then
            out[#out + 1] = src
        end
    end
    return out
end

local tell = Config.FrameworkNotify
local KIND <const> = AdminWire.REPORT

local function changed(kind, id, name, player)
    for _, src in ipairs(Reports.staff("reports")) do
        TriggerClientEvent("raven_admin:report", src, kind, id, name, player)
    end
end

function Reports.openCount()
    local row = Store.single("SELECT COUNT(*) AS `n` FROM `raven_admin_reports` WHERE `closed_at` IS NULL")
    return row and tonumber(row.n) or 0
end

local function report(src, raw)
    if cfg.Enabled == false or src <= 0 then
        return
    end
    local license = Players.license(src)
    if not license or not Store.ready then
        return tell(src, "ReportFailed", "error")
    end
    local now = os.time()
    local text, err, wait = Rules.check(state, license, now, raw, nil, cfg)
    if not text then
        if err == "cooldown" then
            return tell(src, "ReportCooldown", "error", math.ceil(wait))
        end
        return tell(src, "ReportShort", "error")
    end
    --@ Held before anything that can wait, so a second report in that time is refused
    local prev = Rules.hold(state, license, now)
    local go, why = RavenHooks.allow("WillReport", src, text)
    if not go then
        Rules.undo(state, license, prev)
        return tell(src, why or "ReportFailed", "error")
    end
    local open = Store.single("SELECT COUNT(*) AS `n` FROM `raven_admin_reports` WHERE `license` = ? AND `closed_at` IS NULL", { license })
    if not open then
        Rules.undo(state, license, prev)
        return tell(src, "ReportFailed", "error")
    end
    if (tonumber(open.n) or 0) >= (cfg.MaxOpen or 3) then
        Rules.undo(state, license, prev)
        return tell(src, "ReportOpen", "error")
    end
    local name = Rules.cut(GetPlayerName(src) or "?", 64)
    local id = Store.insert("INSERT INTO `raven_admin_reports` (`license`, `name`, `text`, `created_at`) VALUES (?, ?, ?, ?)", { license, name, text, now })
    if not id then
        Rules.undo(state, license, prev)
        return tell(src, "ReportFailed", "error")
    end
    tell(src, "ReportSent", "success", id)
    changed(KIND.new, id, name, src)
    Core.log({ src = src, name = name, license = license }, "report", "Player report", text, nil, { { name = "Report", value = "#" .. id, inline = true } })
    RavenHooks.run("OnReport", id, src, text)
end

if cfg.Enabled ~= false then
    RegisterCommand(cfg.Command or "report", function(src, _, raw)
        report(src, (raw or ""):match("^%S+%s+(.+)$"))
    end, false)
end

local function row(r)
    return {
        id = r.id,
        license = r.license,
        name = r.name,
        text = r.text,
        created = r.created_at,
        claimedBy = r.claimed_name,
        mine = r.claimed_by ~= nil and r.claimed_by == r._me or nil,
        closed = r.closed_at,
        closedBy = r.closed_name,
        answer = r.answer,
        online = Core.online(r.license),
    }
end

A.reports = { perm = "reports", run = function(ctx, p)
    local rows
    if p.closed == true then
        rows = Store.query("SELECT * FROM `raven_admin_reports` WHERE `closed_at` IS NOT NULL ORDER BY `closed_at` DESC LIMIT 50") or {}
    else
        rows = Store.query("SELECT * FROM `raven_admin_reports` WHERE `closed_at` IS NULL ORDER BY `id` ASC LIMIT 100") or {}
    end
    local out = {}
    for i, r in ipairs(rows) do
        r._me = ctx.license
        out[i] = row(r)
    end
    return { ok = true, rows = out, open = Reports.openCount() }
end }

local function find(id)
    id = math.tointeger(tonumber(id))
    if not id or id < 1 then
        return nil
    end
    return Store.single("SELECT * FROM `raven_admin_reports` WHERE `id` = ?", { id })
end

A.reportClaim = { perm = "reports", run = function(ctx, p)
    local r = find(p.id)
    if not r or r.closed_at then
        return fail("gone")
    end
    local take = p.take == true
    if r.claimed_by and r.claimed_by ~= ctx.license and not take then
        return fail("claimed")
    end
    local n = Store.update("UPDATE `raven_admin_reports` SET `claimed_by` = ?, `claimed_name` = ? WHERE `id` = ? AND `closed_at` IS NULL AND (`claimed_by` IS NULL OR `claimed_by` = ? OR `claimed_by` = ?)",
        { ctx.license, ctx.name, r.id, ctx.license, take and r.claimed_by or ctx.license })
    if not n or n < 1 then
        local now = find(r.id)
        return fail((not now or now.closed_at) and "gone" or "claimed")
    end
    local src = Core.online(r.license)
    if src then
        tell(src, "ReportClaimed", "info", r.id, ctx.name or "?")
    end
    changed(KIND.claim, r.id)
    return { ok = true }
end }

A.reportClose = { perm = "reports", run = function(ctx, p)
    local r = find(p.id)
    if not r or r.closed_at then
        return fail("gone")
    end
    local answer = type(p.answer) == "string" and AdminInput.text(p.answer, 0, 256) or ""
    local n = Store.update("UPDATE `raven_admin_reports` SET `closed_at` = ?, `closed_name` = ?, `answer` = ?, `claimed_by` = COALESCE(`claimed_by`, ?), `claimed_name` = COALESCE(`claimed_name`, ?) WHERE `id` = ? AND `closed_at` IS NULL",
        { os.time(), ctx.name, answer ~= "" and answer or nil, ctx.license, ctx.name, r.id })
    if not n or n < 1 then
        return fail("gone")
    end
    local src = Core.online(r.license)
    if src then
        if answer ~= "" then
            tell(src, "ReportAnswered", "info", r.id, answer)
        else
            tell(src, "ReportClosed", "info", r.id)
        end
    end
    changed(KIND.close, r.id)
    Core.log(ctx, "report_close", "Close report", answer ~= "" and answer or "-", src or r.license, {
        { name = "Report", value = "#" .. r.id, inline = true },
        { name = "Text", value = r.text },
    })
    return { ok = true }
end }
