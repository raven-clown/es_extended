local ESX = exports.raven_core:getSharedObject()
local L = Config.Locale

local function reply(xPlayer, text)
    if xPlayer then
        Expire.notify(xPlayer.source, text, "info")
    else
        print(text)
    end
end

if Config.Commands.give and Config.Commands.give ~= "" then
    ESX.RegisterCommand(Config.Commands.give, "admin", function(xPlayer, args)
        local target, kind, name = args.playerId, args.kind, args.name
        local count, time = tonumber(args.count) or 1, args.time
        if not target or (kind ~= "item" and kind ~= "weapon") or type(name) ~= "string" or not ExpireTime.seconds(time) then
            return reply(xPlayer, L.usage_give)
        end
        local ok
        if kind == "item" then
            ok = Expire.giveItem(target.source, name, count, time, true)
        else
            ok = Expire.giveWeapon(target.source, name, 0, time)
        end
        reply(xPlayer, ok and L.gave:format(name, target.getName()) or L.give_failed)
        Expire.log("Admin give", ("%s gave %s %s x%d (%s) to %s [%d]: %s"):format(
            xPlayer and xPlayer.getName() or "console", kind, name, count, time, target.getName(), target.source, ok and "ok" or "failed"))
    end, true, {
        help = "Give an expiring item or weapon",
        validate = false,
        arguments = {
            { name = "playerId", help = "Player id", type = "player" },
            { name = "kind", help = "item or weapon", type = "string" },
            { name = "name", help = "Item or weapon name", type = "string" },
            { name = "count", help = "Amount (items)", type = "number" },
            { name = "time", help = "30m, 3h or 7d", type = "string" },
        },
    })
end

if Config.Commands.list and Config.Commands.list ~= "" then
    ESX.RegisterCommand(Config.Commands.list, "admin", function(xPlayer, args)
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
        reply(xPlayer, #lines > 0 and table.concat(lines, "\n") or L.none)
    end, true, {
        help = "List a player's expiring items and weapons",
        validate = false,
        arguments = {
            { name = "playerId", help = "Player id", type = "player" },
        },
    })
end
