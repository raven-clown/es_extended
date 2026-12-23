local Core, A = AdminCore, AdminActions
local Input, Cart, Staff, Players, Chars = AdminInput, AdminCart, AdminStaff, AdminPlayers, AdminChars
local fail = Core.fail
local L = Config.Limits
local BALANCE_MAX <const> = 9007199254740991

local function giveVehicles(identifier, cart, reason)
    local ok = true
    local now = os.time()
    for _, v in ipairs(cart.vehicles) do
        for _ = 1, v.count do
            local expires = v.days > 0 and (now + v.days * 86400) or nil
            local fine, added = pcall(function()
                local plate = Config.Garage.newPlate()
                return plate and Config.Garage.add(identifier, plate, v.name, v.vtype, Core.garageFor(v.vtype), expires, "admin: " .. reason)
            end)
            if not fine or not added then
                ok = false
            end
        end
    end
    return ok
end

local function toVault(identifier, cart)
    local ok, id = pcall(Config.Vault.personal, identifier)
    if not ok or type(id) ~= "string" then
        return false
    end
    local all = true
    local rest = { items = {}, weapons = {}, money = {}, vehicles = {} }
    local function put(kind, name, amount, extra, line, list)
        local fine, fits = pcall(Config.Vault.fits, id, kind, name, amount)
        if not fine or not fits then
            list[#list + 1] = line
            return
        end
        local done, res = pcall(Config.Vault.add, id, kind, name, amount, extra)
        if not done or not res then
            all = false
        end
    end
    for _, it in ipairs(cart.items) do
        put("items", it.name, it.count, nil, it, rest.items)
    end
    for _, w in ipairs(cart.weapons) do
        put("weapon", w.name, 1, { ammo = w.ammo }, w, rest.weapons)
    end
    for _, m in ipairs(cart.money) do
        put("accounts", m.name, m.amount, nil, m, rest.money)
    end
    return all, rest
end

local function hasStuff(cart)
    return #cart.items + #cart.weapons + #cart.money > 0
end

local function give(player, cart, note, reason)
    if player.leaving then
        return false
    end
    local ok = true
    if #cart.vehicles > 0 and not giveVehicles(player.identifier, cart, reason) then
        ok = false
    end
    for _, it in ipairs(cart.items) do
        if not player.addItem(it.name, it.count, note) then
            ok = false
        end
    end
    for _, w in ipairs(cart.weapons) do
        if player.hasWeapon(w.name) then
            if w.ammo > 0 then
                player.addAmmo(w.name, w.ammo)
            end
        else
            player.addWeapon(w.name, w.ammo)
        end
    end
    for _, m in ipairs(cart.money) do
        if not player.addMoney(m.name, m.amount, note) then
            ok = false
        end
    end
    player.flush()
    Config.FrameworkNotify(player.source, "Received", "success")
    return ok
end

A.grant = { perm = "panel", run = function(ctx, p)
    local cart, err = Cart.parse(p.lines, Core.catalog().sets, { items = L.Items, money = L.Money, ammo = L.Ammo, vehicles = L.Vehicles, days = L.VehicleDays })
    if not cart then
        return fail(err)
    end
    for _, perm in ipairs(Cart.perms(cart)) do
        if not Staff.can(ctx.role, perm) then
            return fail("denied")
        end
    end
    if #cart.vehicles > 0 and not Config.Garage.running() then
        return fail("garage")
    end
    local reason = Input.text(p.reason, 3, 200)
    if not reason then
        return fail("reason")
    end
    local targets, terr = Cart.targets(p, L.Players, L.Radius)
    if not targets then
        return fail(terr)
    end
    if targets.mode == "all" and not Staff.can(ctx.role, "everyone") then
        return fail("denied")
    end
    local dest = p.dest == "vault" and "vault" or "person"
    if dest == "vault" and hasStuff(cart) and not Config.Vault.running() then
        return fail("vault")
    end
    local note = "admin: " .. reason
    local recipients, taken = {}, {}
    local function add(r)
        if r and not taken[r.identifier] then
            taken[r.identifier] = true
            recipients[#recipients + 1] = r
        end
    end
    if targets.licenses ~= nil and not Staff.can(ctx.role, "players.offline") then
        return fail("denied")
    end
    if targets.mode == "one" then
        local r = Chars.forRecipient(targets.license, targets.identifier)
        if not r then
            return fail("missing")
        end
        add(r)
    else
        for _, src in ipairs(Core.targets(ctx, targets)) do
            local player = Config.FrameworkPlayer(src)
            if player then
                add({ src = src, identifier = player.identifier, player = player })
            end
        end
        for _, license in ipairs(targets.licenses or {}) do
            add(Chars.forRecipient(license))
        end
    end
    if #recipients == 0 then
        return fail(targets.mode == "near" and "nobody" or "offline")
    end
    for _, r in ipairs(recipients) do
        if not r.player and not Staff.can(ctx.role, "players.offline") then
            return fail("denied")
        end
    end

    local function toPerson(r, part, withVehicles)
        if r.player then
            return give(r.player, part, note, reason)
        end
        local ok = true
        if withVehicles and #part.vehicles > 0 and not giveVehicles(r.identifier, part, reason) then
            ok = false
        end
        if hasStuff(part) and not Chars.giveOffline(r.identifier, part, note) then
            ok = false
        end
        return ok
    end

    local given, failed, offline = 0, 0, 0
    for i, r in ipairs(recipients) do
        local ok
        local gone = false
        if r.player then
            --@ They may have left or changed character while the ones before them were served
            local fresh = Config.FrameworkPlayer(r.src)
            gone = not fresh or fresh.identifier ~= r.identifier or fresh.leaving == true
            r.player = fresh or r.player
        end
        if gone then
            ok = false
        elseif dest == "vault" then
            ok = true
            if #cart.vehicles > 0 and not giveVehicles(r.identifier, cart, reason) then
                ok = false
            end
            if hasStuff(cart) then
                local put, rest = toVault(r.identifier, cart)
                if not put then
                    ok = false
                end
                if rest and hasStuff(rest) and not toPerson(r, rest, false) then
                    ok = false
                end
            end
            if r.player then
                Config.FrameworkNotify(r.src, "Received", "success")
            end
        else
            ok = toPerson(r, cart, true)
        end
        if not r.player then
            offline = offline + 1
        end
        if ok then
            given = given + 1
        else
            failed = failed + 1
        end
        if i % 50 == 0 then
            Wait(0)
        end
    end

    local first = recipients[1]
    local label = targets.mode == "one" and (first.src or first.license) or nil
    local who = targets.mode == "one" and (first.src and (GetPlayerName(first.src) or first.src) or first.identifier)
        or targets.mode == "all" and ("Everyone online (%d)"):format(given + failed)
        or targets.mode == "near" and ("%d players within %dm"):format(given + failed, targets.radius)
        or ("%d players"):format(given + failed)
    Core.log(ctx, targets.mode == "all" and "give_all" or "give", targets.mode == "all" and "Give to everyone" or "Give", reason, label, {
        { name = "To", value = tostring(who), inline = true },
        { name = "Into", value = dest == "vault" and "Personal vault" or "Inventory", inline = true },
        { name = "Received", value = tostring(given), inline = true },
        { name = "Not in game", value = tostring(offline), inline = true },
        { name = "Partly failed", value = tostring(failed), inline = true },
        { name = "Cart", value = Cart.summary(cart):sub(1, 1000) },
    })
    return { ok = true, given = given, failed = failed, offline = offline }
end }

A.money = { perm = "money.edit", run = function(ctx, p)
    local target, err = Chars.resolve(ctx, p.license, p.identifier, true)
    if not target then
        return fail(err)
    end
    local reason = Input.text(p.reason, 3, 200)
    if not reason then
        return fail("reason")
    end
    local name = type(p.account) == "string" and Core.catalog().sets.accounts[p.account] and p.account or nil
    if not name then
        return fail("account")
    end
    local amount = Input.money(p.amount, L.Money)
    if not amount then
        return fail("count")
    end
    local plan, perr = Chars.edit(target, function(have)
        local before = tonumber(have.accounts[name]) or 0
        local after = Input.balance(p.mode, before, amount, BALANCE_MAX)
        if not after then
            return nil, "bad"
        end
        if after == before then
            return nil, "same"
        end
        return { kind = "money", name = name, before = before, after = after }
    end, "admin: " .. reason)
    if not plan then
        return fail(perr)
    end
    Core.log(ctx, "money", "Money", reason, target.src or { license = target.license, identifier = target.identifier }, {
        { name = "Character", value = target.identifier, inline = true },
        { name = "Account", value = name, inline = true },
        { name = "Before", value = tostring(plan.before), inline = true },
        { name = "After", value = tostring(plan.after), inline = true },
        { name = "In game", value = target.player and "yes" or "no", inline = true },
    })
    return { ok = true, money = plan.after, char = Core.charData(target.identifier, target.src) }
end }

A.setJob = { perm = "job.set", run = function(ctx, p)
    local target, err = Chars.resolve(ctx, p.license, p.identifier, true)
    if not target then
        return fail(err)
    end
    local job = type(p.job) == "string" and p.job:sub(1, 50) or nil
    local grade = Input.count((tonumber(p.grade) or -1) + 1, 1000)
    if not job or not grade or not Config.FrameworkJobExists(job, grade - 1) then
        return fail("bad")
    end
    grade = grade - 1
    local before
    if target.player then
        if target.player.leaving then
            return fail("held")
        end
        before = ("%s %s"):format(target.player.job.name, target.player.job.grade)
        target.player.setJob(job, grade)
    else
        local ok, jerr = Chars.setJob(target.identifier, job, grade)
        if not ok then
            return fail(jerr)
        end
        before = "saved"
    end
    Core.log(ctx, "set_job", "Job", ("%s -> %s %d"):format(before, job, grade), target.src or { license = target.license, identifier = target.identifier }, {
        { name = "Character", value = target.identifier, inline = true },
        { name = "In game", value = target.player and "yes" or "no", inline = true },
    }, nil, { "job:" .. job })
    return { ok = true, char = Core.charData(target.identifier, target.src) }
end }
