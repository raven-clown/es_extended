local Core, A = AdminCore, AdminActions
local Input, Box, Store = AdminInput, AdminBox, AdminStore
local fail = Core.fail
local L = Config.Limits

local owns = Store.owns

local function plateOf(identifier, plate)
    if type(plate) ~= "string" or #plate > 12 then
        return nil
    end
    local list = Store.run(Config.DatabaseVehiclesOf, identifier, { plate })
    return list and list[1] and list[1].plate or nil
end

local function vaultIds(identifier)
    if not Config.Vault.running() then
        return {}
    end
    local ok, ids = pcall(Config.Vault.list, identifier)
    return ok and type(ids) == "table" and ids or {}
end

local function rows(data)
    local c = Core.catalog()
    return Box.rows(data, c.labels.items, c.labels.accounts, Core.weaponLabel)
end

local function read(box, id)
    local ok, data = pcall(box.read, id)
    return ok and data or nil
end

local function vaults(identifier)
    local out = {}
    for _, id in ipairs(vaultIds(identifier)) do
        local r = rows(read(Config.Vault, id))
        r.id = id
        r.key = id:match("^([^:]+):") or id
        out[#out + 1] = r
    end
    return out
end

local function viewable(ctx, p)
    local license = Input.license(p.license)
    if not license then
        return nil, "bad"
    end
    if not Core.online(license) and not AdminStaff.can(ctx.role, "players.offline") then
        return nil, "denied"
    end
    if not owns(license, p.identifier) then
        return nil, "bad"
    end
    return license
end

A.storage = { perm = "storage", run = function(ctx, p)
    local license, err = viewable(ctx, p)
    if not license then
        return fail(err)
    end
    return { ok = true, vaults = vaults(p.identifier), trunk = Config.Trunk.running() }
end }

A.trunk = { perm = "storage", run = function(ctx, p)
    local license, err = viewable(ctx, p)
    if not license then
        return fail(err)
    end
    if not Config.Trunk.running() then
        return fail("missing")
    end
    local plate = plateOf(p.identifier, p.plate)
    if not plate then
        return fail("bad")
    end
    local r = rows(read(Config.Trunk, plate))
    r.plate = plate
    return { ok = true, trunk = r }
end }

A.storageEdit = { perm = "storage.edit", run = function(ctx, p)
    local license, _, err = Core.reach(ctx, p.license, true)
    if not license then
        return fail(err)
    end
    if not owns(license, p.identifier) then
        return fail("bad")
    end
    local box, key, where
    if p.box == "vault" then
        for _, v in ipairs(vaultIds(p.identifier)) do
            if v == p.id then
                key = v
            end
        end
        box, where = Config.Vault, key
    elseif p.box == "trunk" and Config.Trunk.running() then
        key = plateOf(p.identifier, p.id)
        box, where = Config.Trunk, key and ("trunk " .. key)
    end
    if not key then
        return fail("bad")
    end
    local catalog, limits = Core.catalog().sets, { items = L.Items, money = L.Money }
    local probe, perr = Box.line({ kind = p.kind, name = p.name, amount = 1 }, catalog, limits)
    if not probe then
        return fail(perr)
    end
    local current = Box.amount(read(box, key), probe.kind, probe.name)
    local line, lerr = Box.change({ op = p.op, kind = p.kind, name = p.name, amount = p.amount }, catalog, limits, current)
    if not line then
        return fail(lerr)
    end
    local add = line.op == "add"
    local extra = line.kind == "weapon" and { ammo = 0 } or nil
    local called, result = pcall(function()
        if add then
            return box.add(key, line.kind, line.name, line.amount, extra)
        end
        return box.remove(key, line.kind, line.name, line.amount)
    end)
    local ok = called and result
    if not ok then
        return fail(add and "failed" or "count")
    end
    Core.log(ctx, "storage_" .. line.op, add and "Add to storage" or "Remove from storage", ("%s x%d %s %s"):format(line.name, line.amount, add and "into" or "from", where), Core.online(license) or license, {
        { name = "Storage", value = where, inline = true },
        { name = "Item", value = line.name, inline = true },
        { name = "Amount", value = tostring(line.amount), inline = true },
        { name = "Before", value = tostring(current), inline = true },
        { name = "After", value = tostring(add and current + line.amount or current - line.amount), inline = true },
        { name = "Asked", value = ("%s %s"):format(tostring(p.op), tostring(p.amount)), inline = true },
    }, nil, { (p.box == "vault" and "raven_vault:" or "raven_trunk:") .. key })
    if p.box == "vault" then
        return { ok = true, vaults = vaults(p.identifier) }
    end
    local r = rows(read(Config.Trunk, key))
    r.plate = key
    return { ok = true, trunk = r }
end }

function Core.garageFor(vtype, parking)
    if type(parking) == "string" and parking ~= "" then
        return parking
    end
    local g = Config.GiveGarage
    if type(g) == "table" then
        return g[vtype] or g.car or "main"
    end
    return g or "main"
end

local function trim(plate)
    return (tostring(plate):gsub("^%s+", ""):gsub("%s+$", "")):upper()
end

local function worldPlates()
    local set = {}
    for _, veh in ipairs(GetAllVehicles()) do
        local text = GetVehicleNumberPlateText(veh)
        if text then
            set[trim(text)] = true
        end
    end
    return set
end

local VEHICLE <const> = {
    store = function(row)
        return Config.Garage.store(row.plate, Core.garageFor(row.type, row.parking))
    end,
    remove = function(row)
        return Config.Garage.remove(row.plate)
    end,
    impound = function(row)
        return Config.Garage.impound(row.plate)
    end,
}

local function apply(op, row)
    local ok, done = pcall(VEHICLE[op], row)
    return ok and done == true
end

local MAX_PLATES <const> = 200

A.vehicles = { perm = "panel", run = function(ctx, p)
    local perm = p.op == "store" and "vehicle.store" or p.op == "remove" and "vehicle.remove" or p.op == "impound" and "vehicle.impound" or nil
    if not perm then
        return fail("bad")
    end
    if not AdminStaff.can(ctx.role, perm) then
        return fail("denied")
    end
    local license, _, err = Core.reach(ctx, p.license, true)
    if not license then
        return fail(err)
    end
    if not owns(license, p.identifier) then
        return fail("bad")
    end
    if not Config.Garage.running() then
        return fail("garage")
    end
    local list
    if p.all == true and p.op == "store" then
        local inWorld = worldPlates()
        list = {}
        for _, row in ipairs(Store.run(Config.DatabaseVehiclesOut, p.identifier) or {}) do
            if not inWorld[trim(row.plate)] then
                list[#list + 1] = row
            end
        end
        if #list == 0 then
            return fail("nothing_lost")
        end
    else
        if type(p.plates) ~= "table" or #p.plates == 0 or #p.plates > MAX_PLATES then
            return fail("bad")
        end
        local plates = {}
        for _, plate in ipairs(p.plates) do
            if type(plate) ~= "string" or #plate > 12 then
                return fail("bad")
            end
            plates[#plates + 1] = plate
        end
        list = Store.run(Config.DatabaseVehiclesOf, p.identifier, plates) or {}
        if #list == 0 then
            return fail("bad")
        end
    end
    local done, failed = 0, 0
    for _, row in ipairs(list) do
        if apply(p.op, row) then
            done = done + 1
        else
            failed = failed + 1
        end
    end
    local plates = {}
    for i, row in ipairs(list) do
        if i > 30 then
            plates[#plates + 1] = ("and %d more"):format(#list - 30)
            break
        end
        plates[#plates + 1] = row.plate
    end
    local titles = { store = "Return vehicles to garage", remove = "Remove vehicles", impound = "Impound vehicles" }
    Core.log(ctx, "vehicle_" .. p.op, titles[p.op],
        ("%d done, %d failed"):format(done, failed), Core.online(license) or license, {
            { name = "Owner", value = p.identifier, inline = true },
            { name = "Plates", value = table.concat(plates, ", "):sub(1, 1000) },
        }, nil, Core.plateRefs(plates))
    return { ok = true, done = done, failed = failed }
end }

A.lostVehicles = { perm = "vehicle.store", run = function(ctx, p)
    if not AdminStaff.can(ctx.role, "everyone") then
        return fail("denied")
    end
    if p.confirm ~= true then
        return fail("bad")
    end
    if not Config.Garage.running() then
        return fail("garage")
    end
    local inWorld = worldPlates()
    local rows = Store.run(Config.DatabaseVehiclesLost) or {}
    local done, failed, scanned = 0, 0, 0
    for _, row in ipairs(rows) do
        if not inWorld[trim(row.plate)] then
            scanned = scanned + 1
            if apply("store", row) then
                done = done + 1
            else
                failed = failed + 1
            end
            if scanned % 50 == 0 then
                Wait(0)
            end
        end
    end
    Core.log(ctx, "vehicle_lost", "Return lost vehicles", ("%d returned, %d failed"):format(done, failed), nil, {
        { name = "Returned", value = tostring(done), inline = true },
        { name = "Failed", value = tostring(failed), inline = true },
    })
    return { ok = true, done = done, failed = failed }
end }
