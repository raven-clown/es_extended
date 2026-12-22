local Core, A = AdminCore, AdminActions
local Input, Staff, Bans, Store = AdminInput, AdminStaff, AdminBans, AdminStore
local fail = Core.fail

A.kick = { perm = "kick", run = function(ctx, p)
    local license, src, err = Core.reach(ctx, p.license)
    if not license then
        return fail(err)
    end
    if not src then
        return fail("offline")
    end
    local reason = Input.text(p.reason, 3, 200)
    if not reason then
        return fail("reason")
    end
    Core.log(ctx, "kick", "Kick", reason, src)
    DropPlayer(tostring(src), reason)
    return { ok = true }
end }

local function note(kind)
    return function(ctx, p)
        local license, src, err = Core.reach(ctx, p.license)
        if not license then
            return fail(err)
        end
        local text = Input.text(p.text, 3, 500)
        if not text then
            return fail("reason")
        end
        local id = Store.insert("INSERT INTO `raven_admin_notes` (`license`, `kind`, `text`, `by_license`, `by_name`, `created_at`) VALUES (?, ?, ?, ?, ?, ?)",
            { license, kind, text, ctx.license, ctx.name, os.time() })
        if not id then
            return fail("failed")
        end
        if kind == "warn" and src then
            Config.FrameworkNotify(src, "Warned", "error", text)
        end
        Core.log(ctx, kind, kind == "warn" and "Warning" or "Note", text, src or license)
        return { ok = true, id = id }
    end
end

A.warn = { perm = "warn", run = note("warn") }
A.note = { perm = "note", run = note("note") }

A.ban = { perm = "ban", run = function(ctx, p)
    local license, src, err = Core.reach(ctx, p.license)
    if not license then
        return fail(err)
    end
    local reason = Input.text(p.reason, 3, 250)
    if not reason then
        return fail("reason")
    end
    local seconds, why = Input.duration(p.hours, Config.Bans.MaxDays, Staff.can(ctx.role, "ban.permanent"))
    if why then
        return fail(why)
    end
    local go, no = RavenHooks.allow("WillBan", ctx.src, license, reason, seconds)
    if not go then
        return fail(type(no) == "string" and no or "denied")
    end
    --@ The hook may have waited: the role, the rank of the player or where they are can be different by now
    ctx.role = Staff.roleOf(ctx.src)
    if not ctx.role or not Staff.can(ctx.role, "ban") or (not seconds and not Staff.can(ctx.role, "ban.permanent")) then
        return fail("denied")
    end
    license, src, err = Core.reach(ctx, p.license)
    if not license then
        return fail(err)
    end
    local target = src or license
    local id, count, hwid = Bans.create(license, reason, seconds, ctx)
    if not id then
        return fail("failed")
    end
    Core.log(ctx, "ban", "Ban", reason, target, {
        { name = "Ban", value = "#" .. id, inline = true },
        { name = "Length", value = seconds and (("%d hours"):format(seconds // 3600)) or "permanent", inline = true },
        { name = "Identifiers", value = tostring(count - hwid), inline = true },
        { name = "Hardware IDs", value = tostring(hwid), inline = true },
    })
    return { ok = true, id = id, hwid = hwid }
end }

A.unban = { perm = "unban", run = function(ctx, p)
    local id = Input.count(p.id, 2147483647)
    local reason = Input.text(p.reason, 3, 250)
    if not id then
        return fail("bad")
    end
    if not reason then
        return fail("reason")
    end
    local ban = Bans.get(id)
    if not ban or ban.revoked_at then
        return fail("missing")
    end
    local license, _, err = Core.reach(ctx, ban.license)
    if not license then
        return fail(err)
    end
    if not ban.expires_at and not AdminStaff.can(ctx.role, "ban.permanent") then
        return fail("denied")
    end
    local bannerRank = tonumber(ban.by_rank) or AdminStaff.rank(AdminStaff.roleOfLicense(ban.by_license))
    if ban.by_license and ban.by_license ~= ctx.license and AdminStaff.rank(ctx.role) <= bannerRank then
        return fail("rank")
    end
    if (Bans.revoke(id, ctx, reason) or 0) < 1 then
        return fail("missing")
    end
    Core.log(ctx, "unban", "Unban", reason, license, { { name = "Ban", value = "#" .. id, inline = true }, { name = "Was", value = tostring(ban.reason):sub(1, 1000) } })
    RavenHooks.run("OnUnban", ban, ctx.name, reason)
    return { ok = true }
end }
