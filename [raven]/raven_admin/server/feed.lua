local Core, A = AdminCore, AdminActions
local Feed, Players, Reports, Duty, Input = AdminFeed, AdminPlayers, AdminReports, AdminDuty, AdminInput
local Row = AdminWire.flag
local fail = Core.fail
local cfg = Config.Feed or {}
local feed = Feed.new(cfg.Keep or 200, cfg.Window or 60)

local function view(row)
    local out = {}
    for k, v in pairs(row) do
        out[k] = v
    end
    out.online = row.license and Core.online(row.license) or nil
    return out
end

AddEventHandler(Config.EventRoute.playerFlagged, function(playerId, reason, detail)
    if type(source) == "number" and source > 0 then
        return
    end
    local src = tonumber(playerId)
    if not src or type(reason) ~= "string" then
        return
    end
    local license = Players.license(src)
    local name = GetPlayerName(src)
    if not license and not name then
        return
    end
    local row = Feed.push(feed, {
        license = license,
        src = src,
        name = Input.text(name, 1, 64) or "?",
        reason = Input.text(reason, 1, 32) or "?",
        detail = detail and Input.text(tostring(detail), 1, 200) or nil,
    }, os.time())
    local out = view(row)
    out.online = name and src or out.online
    local notify = cfg.Notify == nil and "duty" or cfg.Notify
    local packed = Row.pack(out)
    for _, staff in ipairs(Reports.staff("anticheat")) do
        TriggerClientEvent("raven_admin:flag", staff, packed)
        if row.count == 1 and (notify == "all" or (notify == "duty" and Duty.since(Players.license(staff)))) then
            Config.FrameworkNotify(staff, "FlagNew", "info", row.name, src, row.reason)
        end
    end
end)

A.flags = { perm = "anticheat", run = function()
    local out = {}
    for i, row in ipairs(Feed.list(feed)) do
        out[i] = view(row)
    end
    return { ok = true, rows = out, now = os.time() }
end }

A.flagHandled = { perm = "anticheat", run = function(ctx, p)
    local id = math.tointeger(tonumber(p.id))
    if not id or not Feed.handle(feed, id, ctx.name or "?") then
        return fail("gone")
    end
    local packed = Row.pack({ id = id, handled = ctx.name })
    for _, staff in ipairs(Reports.staff("anticheat")) do
        TriggerClientEvent("raven_admin:flag", staff, packed)
    end
    return { ok = true }
end }
