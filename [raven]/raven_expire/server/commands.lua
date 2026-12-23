local L = Config.Locale

--@ key is a text of config.locale.lua, or a list that is sent as it is
local function reply(admin, key, ...)
    if admin then
        Expire.notify(admin.source, key, "info", ...)
    else
        Console.reply(L[key] or key, ...)
    end
end

if Config.Commands.give and Config.Commands.give ~= "" then
    Config.FrameworkAdminCommand(Config.Commands.give, "Give an expiring item or weapon", {
        { name = "playerId", help = "Player id", type = "player" },
        { name = "kind", help = "item or weapon", type = "string" },
        { name = "name", help = "Item or weapon name", type = "string" },
        { name = "count", help = "Amount (items)", type = "number" },
        { name = "time", help = "30m, 3h or 7d", type = "string" },
    }, function(admin, args)
        local target, kind, name = args.playerId, args.kind, args.name
        local count, time = tonumber(args.count) or 1, args.time
        if not target or (kind ~= "item" and kind ~= "weapon") or type(name) ~= "string" or not ExpireTime.seconds(time) then
            return reply(admin, "usage_give")
        end
        local ok
        if kind == "item" then
            ok = Expire.giveItem(target.source, name, count, time, true)
        else
            ok = Expire.giveWeapon(target.source, name, 0, time)
        end
        if ok then
            reply(admin, "gave", name, target.name())
        else
            reply(admin, "give_failed")
        end
        Expire.log("Admin give", ("%s gave %s %s x%d (%s) to %s [%d]: %s"):format(
            admin and admin.name() or "console", kind, name, count, time, target.name(), target.source, ok and "ok" or "failed"),
            admin and admin.source or nil, { target = target.source })
    end)
end

if Config.Commands.list and Config.Commands.list ~= "" then
    Config.FrameworkAdminCommand(Config.Commands.list, "List a player's expiring items and weapons", {
        { name = "playerId", help = "Player id", type = "player" },
    }, function(admin, args)
        local target = args.playerId
        if not target then
            return
        end
        local data, now, lines = Expire.list(target.identifier), os.time(), {}
        for kind, set in pairs(data) do
            for name, list in pairs(set) do
                for _, b in ipairs(list) do
                    lines[#lines + 1] = ("%s %s x%d %s (%s %s)"):format(kind, name, b.count, ExpireTime.date(b.expires), ExpireTime.left(b.expires, now), L.left)
                end
            end
        end
        table.sort(lines)
        reply(admin, #lines > 0 and table.concat(lines, "\n") or "none")
    end)
end
