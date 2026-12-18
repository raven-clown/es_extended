AdminChars = {}
local Chars = AdminChars
local Core, Char, Store, Players = AdminCore, AdminChar, AdminStore, AdminPlayers
local ESX = Core.ESX

local HOLD_MS <const> = 15000
local WRITE_MS <const> = 30000
local READ <const> = "SELECT `accounts`, `inventory`, `loadout` FROM `users` WHERE `identifier` = ?"
local WRITE <const> = "UPDATE `users` SET `accounts` = ?, `inventory` = ?, `loadout` = ? WHERE `identifier` = ? AND `accounts` <=> ? AND `inventory` <=> ? AND `loadout` <=> ?"

local function decode(s)
    if type(s) ~= "string" or s == "" then
        return {}
    end
    local ok, v = pcall(json.decode, s)
    return ok and type(v) == "table" and v or {}
end

function Chars.owns(license, identifier)
    if type(identifier) ~= "string" or #identifier > 80 then
        return false
    end
    return Store.single("SELECT 1 AS `ok` FROM `raven_admin_chars` WHERE `license` = ? AND `identifier` = ? LIMIT 1", { license, identifier }) ~= nil
end

function Chars.latest(license)
    local row = Store.single("SELECT `identifier` FROM `raven_admin_chars` WHERE `license` = ? ORDER BY `last_seen` DESC LIMIT 1", { license })
    return row and row.identifier or nil
end

local function liveOf(src, identifier)
    local xPlayer = src and ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.identifier == identifier then
        return xPlayer
    end
    return nil
end

function Chars.resolve(ctx, license, identifier, selfOk)
    local l, src, err = Core.reach(ctx, license, selfOk)
    if not l then
        return nil, err
    end
    local current = src and Players.identifier(src)
    if identifier == nil or identifier == "" then
        identifier = current or Chars.latest(l)
        if not identifier then
            return nil, "missing"
        end
    elseif identifier ~= current and not Chars.owns(l, identifier) then
        return nil, "bad"
    end
    local xPlayer = liveOf(src, identifier)
    if not xPlayer and not AdminStaff.can(ctx.role, "players.offline") then
        return nil, "denied"
    end
    return { license = l, identifier = identifier, src = src, xPlayer = xPlayer }
end

function Chars.forRecipient(license, identifier)
    license = AdminInput.license(license)
    if not license then
        return nil
    end
    local src = Core.online(license)
    local current = src and Players.identifier(src)
    if type(identifier) ~= "string" or identifier == "" then
        identifier = current or Chars.latest(license)
    elseif identifier ~= current and not Chars.owns(license, identifier) then
        return nil
    end
    if not identifier then
        return nil
    end
    return { license = license, identifier = identifier, src = src, xPlayer = liveOf(src, identifier) }
end

local HOLD_ERRORS <const> = { online = "held", loading = "held", busy = "held", bad = "bad" }

function Chars.offline(identifier, fn)
    local ok, token = pcall(function()
        return exports.raven_core:holdCharacter(identifier, HOLD_MS)
    end)
    if not ok or token == nil or token == true then
        return nil, "core"
    end
    if type(token) ~= "number" then
        return nil, HOLD_ERRORS[token] or "held"
    end
    local function renew()
        local fine, still = pcall(function()
            return exports.raven_core:renewCharacter(identifier, token, WRITE_MS)
        end)
        return fine and still == true
    end
    local done, a, b = pcall(fn, renew)
    pcall(function()
        exports.raven_core:releaseCharacter(identifier, token)
    end)
    if not done then
        print(("^1[raven_admin] offline edit of %s failed: %s^7"):format(identifier, tostring(a)))
        return nil, "failed"
    end
    return a, b
end

function Chars.read(identifier)
    local row = Store.single(READ, { identifier })
    if not row then
        return nil
    end
    return row, { items = decode(row.inventory), accounts = decode(row.accounts), weapons = decode(row.loadout) }
end

function Chars.limits()
    local ok, maxAmmo = pcall(ESX.GetConfig, "MaxAmmo")
    return {
        items = Config.Limits.Items,
        money = Config.Limits.Money,
        ammo = Config.Limits.Ammo,
        maxAmmo = ok and tonumber(maxAmmo) or 9999,
        maxCount = 2147483647,
    }
end

function Chars.write(identifier, row, have, renew)
    if not renew() then
        return false
    end
    local n = Store.update(WRITE, {
        json.encode(have.accounts), json.encode(have.items), json.encode(have.weapons),
        identifier, row.accounts, row.inventory, row.loadout,
    })
    return (n or 0) > 0
end

function Chars.ledger(identifier, rows, reason)
    for _, r in ipairs(rows) do
        pcall(function()
            exports.raven_core:ledgerHolder({ holder = identifier, kind = r.kind, name = r.name, delta = r.delta, after = r.after, reason = reason })
        end)
    end
end

local function liveHave(xPlayer)
    local have = { items = xPlayer.getInventory(true), accounts = {}, weapons = {} }
    for _, a in ipairs(xPlayer.getAccounts()) do
        have.accounts[a.name] = a.money
    end
    for _, w in ipairs(xPlayer.getLoadout()) do
        have.weapons[w.name] = { ammo = w.ammo or 0 }
    end
    return have
end

local function liveApply(xPlayer, plan, note)
    if plan.kind == "item" then
        local d = plan.after - plan.before
        if d > 0 then
            return xPlayer.addInventoryItem(plan.name, d, note, true) ~= false
        end
        return xPlayer.removeInventoryItem(plan.name, -d, note) ~= false
    elseif plan.kind == "money" then
        return xPlayer.setAccountMoney(plan.name, plan.after, note) ~= false
    end
    if plan.after == nil then
        xPlayer.removeWeapon(plan.name)
    elseif plan.before == nil then
        xPlayer.addWeapon(plan.name, plan.after)
    elseif plan.after > plan.before then
        xPlayer.addWeaponAmmo(plan.name, plan.after - plan.before)
    else
        xPlayer.removeWeaponAmmo(plan.name, plan.before - plan.after)
    end
    return true
end

function Chars.edit(target, build, note)
    if target.xPlayer then
        if target.xPlayer.dropping then
            return nil, "held"
        end
        local plan, err = build(liveHave(target.xPlayer))
        if not plan then
            return nil, err
        end
        if not liveApply(target.xPlayer, plan, note) then
            return nil, "failed"
        end
        return plan
    end
    return Chars.offline(target.identifier, function(renew)
        local row, have = Chars.read(target.identifier)
        if not row then
            return nil, "missing"
        end
        local plan, err = build(have)
        if not plan then
            return nil, err
        end
        local rows = Char.apply(have, plan)
        if not Chars.write(target.identifier, row, have, renew) then
            return nil, "held"
        end
        Chars.ledger(target.identifier, rows, note)
        return plan
    end)
end

function Chars.giveOffline(identifier, cart, note)
    return Chars.offline(identifier, function(renew)
        local row, have = Chars.read(identifier)
        if not row then
            return nil, "missing"
        end
        local rows = Char.cart(have, cart, Chars.limits())
        if not Chars.write(identifier, row, have, renew) then
            return nil, "held"
        end
        Chars.ledger(identifier, rows, note)
        return true
    end)
end

function Chars.setJob(identifier, job, grade)
    return Chars.offline(identifier, function(renew)
        if not renew() then
            return nil, "held"
        end
        local n = Store.update("UPDATE `users` SET `job` = ?, `job_grade` = ? WHERE `identifier` = ?", { job, grade, identifier })
        if (n or 0) < 1 then
            return nil, "missing"
        end
        return true
    end)
end

function Chars.setPosition(identifier, pos)
    return Chars.offline(identifier, function(renew)
        if not renew() then
            return nil, "held"
        end
        local n
        if pos then
            n = Store.update("UPDATE `users` SET `position` = ? WHERE `identifier` = ?", { json.encode(pos), identifier })
        else
            n = Store.update("UPDATE `users` SET `position` = NULL WHERE `identifier` = ?", { identifier })
        end
        if (n or 0) < 1 then
            return nil, "missing"
        end
        return true
    end)
end

function Chars.purgeOne(identifier, kind, name, reason)
    return Chars.offline(identifier, function(renew)
        local row, have = Chars.read(identifier)
        if not row then
            return 0
        end
        local bag = kind == "weapon" and have.weapons or have.items
        local had = bag[name]
        if had == nil then
            return 0
        end
        local n = kind == "weapon" and 1 or (math.tointeger(tonumber(had) or 0) or 0)
        bag[name] = nil
        if not Chars.write(identifier, row, have, renew) then
            return nil, "held"
        end
        Chars.ledger(identifier, { { kind = kind, name = name, delta = -n, after = 0 } }, reason)
        return n
    end)
end

function Chars.decode(s)
    return decode(s)
end
