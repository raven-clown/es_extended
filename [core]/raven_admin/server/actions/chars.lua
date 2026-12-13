local Core, A = AdminCore, AdminActions
local ESX = Core.ESX
local Char, Chars, Staff, Store = AdminChar, AdminChars, AdminStaff, AdminStore
local fail = Core.fail
local L = Config.Limits

local PAGE <const> = 500

local function permFor(plan)
    if plan.kind == "money" then
        return "money.edit"
    end
    local up = plan.after ~= nil and (plan.before == nil or plan.after > plan.before)
    if plan.kind == "item" then
        return up and "items.give" or "items.remove"
    end
    return up and "weapons.give" or "items.remove"
end

local function shown(v)
    return v == nil and "-" or tostring(v)
end

A.charEdit = { perm = "panel", run = function(ctx, p)
    if p.kind ~= "item" and p.kind ~= "weapon" then
        return fail("bad")
    end
    local target, err = Chars.resolve(ctx, p.license, p.identifier, true)
    if not target then
        return fail(err)
    end
    local catalog = Core.catalog().sets
    local limits = Chars.limits()
    local note = "admin: " .. tostring(ctx.name)
    local plan, perr = Chars.edit(target, function(have)
        local plan, e = Char.change({ op = p.op, kind = p.kind, name = p.name, amount = p.amount }, have, catalog, limits)
        if not plan then
            return nil, e
        end
        if not Staff.can(ctx.role, permFor(plan)) then
            return nil, "denied"
        end
        return plan
    end, note)
    if not plan then
        return fail(perr)
    end
    Core.log(ctx, "inventory_" .. p.op, "Inventory edit", ("%s: %s -> %s"):format(plan.name, shown(plan.before), shown(plan.after)), target.src or target.license, {
        { name = "Character", value = target.identifier, inline = true },
        { name = "Item", value = plan.name, inline = true },
        { name = "Before", value = shown(plan.before), inline = true },
        { name = "After", value = shown(plan.after), inline = true },
        { name = "In game", value = target.xPlayer and "yes" or "no", inline = true },
    })
    return { ok = true, char = Core.charData(target.identifier, target.src) }
end }

A.place = { perm = "teleport", run = function(ctx, p)
    local target, err = Chars.resolve(ctx, p.license, p.identifier, false)
    if not target then
        return fail(err)
    end
    if target.xPlayer then
        return fail("ingame")
    end
    local pos
    if p.to == "here" then
        local c = Core.coordsOf(ctx.src)
        pos = c and Char.place({ x = c.x, y = c.y, z = c.z, heading = c.w })
        if not pos then
            return fail("bad")
        end
    elseif p.to ~= "spawn" then
        return fail("bad")
    end
    local ok, werr = Chars.setPosition(target.identifier, pos)
    if not ok then
        return fail(werr)
    end
    Core.log(ctx, "place", "Move offline character", pos and ("%.1f, %.1f, %.1f"):format(pos.x, pos.y, pos.z) or "default spawn", target.license, {
        { name = "Character", value = target.identifier, inline = true },
    })
    return { ok = true }
end }

local function likeKey(name)
    return '%"' .. name:gsub("[\\%%_]", "\\%0") .. '"%'
end

local function liveTake(xPlayer, kind, name, dry, reason)
    if kind == "item" then
        local it = xPlayer.getInventoryItem(name)
        local n = it and it.count or 0
        if n > 0 and not dry then
            xPlayer.removeInventoryItem(name, n, reason)
        end
        return n
    end
    local got = 0
    if xPlayer.hasWeapon(name) then
        got = 1
        if not dry then
            xPlayer.removeWeapon(name)
        end
    end
    local retired = xPlayer.unknownLoadout
    if retired and retired[name] ~= nil then
        got = 1
        if not dry then
            retired[name] = nil
        end
    end
    return got
end

local function purgePlayers(kind, name, dry, reason)
    local out = { online = 0, offline = 0, total = 0, skipped = 0 }
    local done, retry = {}, {}
    local n = 0
    for _, xPlayer in pairs(ESX.GetExtendedPlayers()) do
        done[xPlayer.identifier] = true
        if xPlayer.dropping then
            retry[#retry + 1] = xPlayer.identifier
        else
            local got = liveTake(xPlayer, kind, name, dry, reason)
            if got > 0 then
                out.online, out.total = out.online + 1, out.total + got
            end
        end
        n = n + 1
        if n % 50 == 0 then
            Wait(0)
        end
    end

    local column = kind == "weapon" and "loadout" or "inventory"
    local sql = ("SELECT `identifier`, `%s` AS `data` FROM `users` WHERE `identifier` > ? AND `%s` LIKE ? ORDER BY `identifier` LIMIT %d"):format(column, column, PAGE)
    local last, pattern = "", likeKey(name)
    local function offline(identifier, data, again)
        local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
        if xPlayer then
            if xPlayer.dropping then
                if not again and not done[identifier] then
                    done[identifier] = true
                    retry[#retry + 1] = identifier
                end
                return again and true or nil
            end
            if not done[identifier] or again then
                done[identifier] = true
                local got = liveTake(xPlayer, kind, name, dry, reason)
                if got > 0 then
                    out.online, out.total = out.online + 1, out.total + got
                end
            end
            return
        end
        if done[identifier] and not again then
            return
        end
        local had = true
        if data ~= nil then
            had = Chars.decode(data)[name]
        end
        if had == nil then
            return
        end
        if dry then
            local count = kind == "weapon" and 1 or math.tointeger(tonumber(had) or 0) or 0
            if count > 0 then
                out.offline, out.total = out.offline + 1, out.total + count
            end
            return
        end
        local got = Chars.purgeOne(identifier, kind, name, reason)
        if got == nil then
            if not again then
                retry[#retry + 1] = identifier
            end
            return true
        elseif got > 0 then
            out.offline, out.total = out.offline + 1, out.total + got
        end
    end

    while true do
        local rows = Store.query(sql, { last, pattern })
        if not rows then
            error("users scan failed")
        end
        for i, r in ipairs(rows) do
            last = r.identifier
            offline(r.identifier, r.data)
            if i % 100 == 0 then
                Wait(0)
            end
        end
        if #rows < PAGE then
            break
        end
        Wait(0)
    end

    if dry then
        out.skipped = #retry
    elseif #retry > 0 then
        Wait(3000)
        for _, identifier in ipairs(retry) do
            if offline(identifier, nil, true) then
                out.skipped = out.skipped + 1
            end
        end
    end
    return out
end

local function purgeStore(resource, kind, name, dry)
    if GetResourceState(resource) ~= "started" then
        return nil
    end
    local ok, res = pcall(function()
        return exports[resource]:purge(kind == "weapon" and "weapon" or "items", name, dry)
    end)
    if not ok or type(res) ~= "table" then
        return { failed = true }
    end
    return { stores = tonumber(res.stores) or 0, total = tonumber(res.total) or 0 }
end

local purging = false

A.purge = { perm = "purge", run = function(ctx, p)
    local kind = (p.kind == "item" or p.kind == "weapon") and p.kind or nil
    local name = type(p.name) == "string" and #p.name <= 64 and p.name:match("^[%w_%-%.]+$") and p.name or nil
    if not kind or not name then
        return fail("bad")
    end
    if kind == "weapon" then
        name = name:upper()
    end
    local places = type(p.places) == "table" and p.places or {}
    local want = { players = places.players == true, vaults = places.vaults == true, trunks = places.trunks == true }
    if not want.players and not want.vaults and not want.trunks then
        return fail("bad")
    end
    local dry = p.dry == true
    if not dry and p.confirm ~= true then
        return fail("bad")
    end
    if purging then
        return fail("purging")
    end
    purging = true
    local reason = "admin purge: " .. tostring(ctx.name)
    local ok, res = pcall(function()
        return {
            players = want.players and purgePlayers(kind, name, dry, reason) or nil,
            vaults = want.vaults and purgeStore("raven_vault", kind, name, dry) or nil,
            trunks = want.trunks and purgeStore("raven_trunk", kind, name, dry) or nil,
        }
    end)
    purging = false
    if not ok then
        print(("^1[raven_admin] purge of %s failed: %s^7"):format(name, tostring(res)))
        return fail("failed")
    end
    if not dry then
        local pl, va, tr = res.players, res.vaults, res.trunks
        Core.log(ctx, "purge", "Remove item from everyone", name, nil, {
            { name = "Item", value = name, inline = true },
            { name = "Players", value = pl and ("%d online, %d offline, %d in all, %d skipped"):format(pl.online, pl.offline, pl.total, pl.skipped) or "-", inline = false },
            { name = "Vaults", value = va and ("%s vaults, %s in all"):format(shown(va.stores), shown(va.total)) or "-", inline = true },
            { name = "Trunks", value = tr and ("%s trunks, %s in all"):format(shown(tr.stores), shown(tr.total)) or "-", inline = true },
        })
    end
    return { ok = true, result = res }
end }
