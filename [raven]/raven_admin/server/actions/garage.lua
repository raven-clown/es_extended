local Core, A = AdminCore, AdminActions
local Store, Sweep = AdminStore, AdminSweep
local fail = Core.fail
local L = Config.Limits

local MAX_PLATES <const> = 50

local function plates(list)
    if type(list) ~= "table" or #list == 0 or #list > MAX_PLATES then
        return nil
    end
    local out = {}
    for _, plate in ipairs(list) do
        if type(plate) ~= "string" or #plate > 12 then
            return nil
        end
        out[#out + 1] = plate
    end
    return out
end

local function recipient(to)
    local id = tonumber(to)
    if id then
        local player = Config.FrameworkPlayer(math.floor(id))
        if not player then
            return nil
        end
        return { identifier = player.identifier, name = player.name(), id = player.source }
    end
    if type(to) ~= "string" or #to > 80 or not to:match("^[%w:_%-]+$") then
        return nil
    end
    local row = Store.run(Config.DatabaseCharacterName, to)
    if not row then
        return nil
    end
    return { identifier = row.identifier, name = ("%s %s"):format(row.firstname or "", row.lastname or ""):gsub("^%s+", ""):gsub("%s+$", "") }
end

local function list30(rows)
    local out = {}
    for i, plate in ipairs(rows) do
        if i > 30 then
            out[#out + 1] = ("and %d more"):format(#rows - 30)
            break
        end
        out[#out + 1] = plate
    end
    return table.concat(out, ", "):sub(1, 1000)
end

A.vehicleMove = { perm = "vehicle.owner", run = function(ctx, p)
    local license, _, err = Core.reach(ctx, p.license, true)
    if not license then
        return fail(err)
    end
    if not Store.owns(license, p.identifier) then
        return fail("bad")
    end
    if not Config.Garage.running() then
        return fail("garage")
    end
    local wanted = plates(p.plates)
    if not wanted then
        return fail("bad")
    end
    local to = recipient(p.to)
    if not to then
        return fail("no_recipient")
    end
    if to.identifier == p.identifier then
        return fail("same_owner")
    end
    local rows = Store.run(Config.DatabaseVehiclesOf, p.identifier, wanted) or {}
    if #rows == 0 then
        return fail("bad")
    end
    if p.confirm ~= true then
        return { ok = true, to = { name = to.name, id = to.id, identifier = to.identifier }, count = #rows }
    end
    local moved, failed = {}, 0
    for _, row in ipairs(rows) do
        local ok, done = pcall(Config.Garage.move, row.plate, to.identifier, p.identifier)
        if ok and done == true then
            moved[#moved + 1] = row.plate
        else
            failed = failed + 1
        end
    end
    Core.log(ctx, "vehicle_owner", "Change vehicle owner", ("%d moved, %d failed"):format(#moved, failed), Core.online(license) or license, {
        { name = "From", value = p.identifier, inline = true },
        { name = "To", value = ("%s (%s)"):format(to.name, to.identifier), inline = true },
        { name = "Plates", value = list30(moved) },
    }, nil, Core.plateRefs(moved))
    return { ok = true, done = #moved, failed = failed }
end }

local function occupied()
    local set = {}
    for _, id in ipairs(GetPlayers()) do
        local ped = GetPlayerPed(id)
        if ped and ped ~= 0 then
            local veh = GetVehiclePedIsIn(ped, false)
            if veh and veh ~= 0 then
                set[veh] = true
            end
        end
    end
    return set
end

local function worldVehicles(bucket)
    local busy, out = occupied(), {}
    for _, veh in ipairs(GetAllVehicles()) do
        if GetEntityRoutingBucket(veh) == bucket then
            local c = GetEntityCoords(veh)
            local state = Entity(veh).state
            out[#out + 1] = {
                id = veh, x = c.x, y = c.y, z = c.z,
                plate = state and state.plate or GetVehicleNumberPlateText(veh),
                occupied = busy[veh] == true,
                attached = (GetEntityAttachedTo(veh) or 0) ~= 0,
            }
        end
    end
    return Sweep.guard(out, 12)
end

local function ownedPlates(list)
    local set, params = {}, {}
    for _, v in ipairs(list) do
        local plate = Sweep.plate(v.plate)
        if plate and not set[plate] then
            set[plate] = false
            params[#params + 1] = plate
        end
    end
    if #params == 0 then
        return set
    end
    for _, row in ipairs(Store.run(Config.DatabaseVehiclesByPlate, params) or {}) do
        local plate = Sweep.plate(row.plate)
        if plate then
            set[plate] = row
        end
    end
    return set
end

A.sweep = { perm = "vehicle.sweep", run = function(ctx, p)
    local radius = Sweep.radius(p.radius, L.SweepRadius or 300)
    if not radius then
        return fail("bad")
    end
    local ped = GetPlayerPed(ctx.src)
    if not ped or ped == 0 then
        return fail("bad")
    end
    local c = GetEntityCoords(ped)
    local center = { x = c.x, y = c.y, z = c.z }
    local near = Sweep.near(worldVehicles(Core.bucketOf(ctx.src)), center, radius)
    local owned = ownedPlates(near)
    local plan = Sweep.plan(near, center, radius, function(plate) return type(owned[plate]) == "table" end)
    if p.run ~= true then
        return { ok = true, store = #plan.store, delete = #plan.delete, busy = plan.busy }
    end
    local garage = Config.Garage.running()
    local stored, deleted, failed = 0, 0, 0
    for i, v in ipairs(plan.store) do
        local ok, done = false, false
        local row = owned[v.plate]
        if garage then
            ok, done = pcall(Config.Garage.store, row.plate, Core.garageFor(row.type, row.parking))
        end
        if ok and done == true then
            stored = stored + 1
        else
            failed = failed + 1
        end
        if i % 25 == 0 then
            Wait(0)
        end
    end
    for i, veh in ipairs(plan.delete) do
        if DoesEntityExist(veh) then
            DeleteEntity(veh)
            deleted = deleted + 1
        end
        if i % 25 == 0 then
            Wait(0)
        end
    end
    Core.log(ctx, "vehicle_sweep", "Clear abandoned vehicles", ("%d returned, %d deleted, %d failed"):format(stored, deleted, failed), nil, {
        { name = "Radius", value = ("%dm"):format(math.floor(radius)), inline = true },
        { name = "Where", value = ("%.0f, %.0f, %.0f"):format(c.x, c.y, c.z), inline = true },
        { name = "Skipped", value = ("%d occupied or hitched"):format(plan.busy), inline = true },
    })
    return { ok = true, store = stored, delete = deleted, failed = failed, busy = plan.busy }
end }
