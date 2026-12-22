AdminChars = {}
local Chars = AdminChars
local Core, Char, Store, Players = AdminCore, AdminChar, AdminStore, AdminPlayers

local HOLD_MS <const> = 15000
local WRITE_MS <const> = 30000

local function decode(s)
    if type(s) ~= "string" or s == "" then
        return {}
    end
    local ok, v = pcall(json.decode, s)
    return ok and type(v) == "table" and v or {}
end

Chars.owns = Store.owns

function Chars.latest(license)
    local row = Store.single("SELECT `identifier` FROM `raven_admin_chars` WHERE `license` = ? ORDER BY `last_seen` DESC LIMIT 1", { license })
    return row and row.identifier or nil
end

local function liveOf(src, identifier)
    local player = src and Config.FrameworkPlayer(src)
    if player and player.identifier == identifier then
        return player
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
    local player = liveOf(src, identifier)
    if not player and not AdminStaff.can(ctx.role, "players.offline") then
        return nil, "denied"
    end
    return { license = l, identifier = identifier, src = src, player = player }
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
    return { license = license, identifier = identifier, src = src, player = liveOf(src, identifier) }
end

local HOLD_ERRORS <const> = { online = "held", loading = "held", busy = "held", bad = "bad" }

function Chars.offline(identifier, fn)
    local token = Config.FrameworkHold(identifier, HOLD_MS)
    if token == nil then
        return nil, "core"
    end
    if type(token) ~= "number" then
        return nil, HOLD_ERRORS[token] or "held"
    end
    local function renew()
        return Config.FrameworkRenew(identifier, token, WRITE_MS)
    end
    local done, a, b = pcall(fn, renew)
    Config.FrameworkRelease(identifier, token)
    if not done then
        Console.error("actions", "editing %s, who is offline, failed: %s", identifier, tostring(a))
        return nil, "failed"
    end
    return a, b
end

function Chars.read(identifier)
    local row = Store.run(Config.DatabaseCharacter, identifier)
    if not row then
        return nil
    end
    return row, { items = decode(row.inventory), accounts = decode(row.accounts), weapons = decode(row.loadout) }
end

function Chars.limits()
    local ok, maxAmmo = pcall(Config.FrameworkMaxAmmo)
    return {
        items = Config.Limits.Items,
        money = Config.Limits.Money,
        ammo = Config.Limits.Ammo,
        maxAmmo = ok and maxAmmo or 9999,
        maxCount = 2147483647,
    }
end

function Chars.write(identifier, row, have, renew)
    if not renew() then
        return false
    end
    local n = Store.run(Config.DatabaseSaveCharacter, identifier, json.encode(have.accounts), json.encode(have.items), json.encode(have.weapons), row)
    return (n or 0) > 0
end

function Chars.ledger(identifier, rows, reason)
    for _, r in ipairs(rows) do
        Config.FrameworkLedger({ holder = identifier, kind = r.kind, name = r.name, delta = r.delta, after = r.after, reason = reason })
    end
end

local function liveHave(player)
    local have = { items = {}, accounts = {}, weapons = {} }
    for _, item in ipairs(player.items()) do
        have.items[item.name] = item.count
    end
    for _, a in ipairs(player.accounts()) do
        have.accounts[a.name] = a.money
    end
    for _, w in ipairs(player.weapons()) do
        have.weapons[w.name] = { ammo = w.ammo or 0 }
    end
    return have
end

local function liveApply(player, plan, note)
    if plan.kind == "item" then
        local d = plan.after - plan.before
        if d > 0 then
            return player.addItem(plan.name, d, note)
        end
        return player.removeItem(plan.name, -d, note)
    elseif plan.kind == "money" then
        return player.setMoney(plan.name, plan.after, note)
    end
    if plan.after == nil then
        player.removeWeapon(plan.name)
    elseif plan.before == nil then
        player.addWeapon(plan.name, plan.after)
    elseif plan.after > plan.before then
        player.addAmmo(plan.name, plan.after - plan.before)
    else
        player.removeAmmo(plan.name, plan.before - plan.after)
    end
    return true
end

function Chars.edit(target, build, note)
    if target.player then
        if target.player.leaving then
            return nil, "held"
        end
        local plan, err = build(liveHave(target.player))
        if not plan then
            return nil, err
        end
        if not liveApply(target.player, plan, note) then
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
        local n = Store.run(Config.DatabaseSetJob, identifier, job, grade)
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
        local n = Store.run(Config.DatabaseSetPosition, identifier, pos and json.encode(pos) or nil)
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
