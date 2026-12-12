local L = Config.Locale
local sessions = {}
local busy = {}
local buckets = {}

local garageLabels = {}
for _, g in ipairs(Config.Garages) do
    garageLabels[g.name] = g.label
end

local function limited(playerId, key, burst, refill)
    local now = GetGameTimer()
    local id = playerId .. ":" .. key
    local b = buckets[id]
    if not b then
        buckets[id] = { tokens = burst - 1, at = now }
        return false
    end
    b.tokens = math.min(burst, b.tokens + (now - b.at) / refill)
    b.at = now
    if b.tokens < 1 then
        return true
    end
    b.tokens = b.tokens - 1
    return false
end

local function notify(playerId, text, kind)
    TriggerClientEvent("esx:showNotification", playerId, text, kind or "error")
end

local function log(title, message)
    pcall(ESX.DiscordLog, Config.LogName, title, "default", message)
end

local function gradeOk(xPlayer, jobs)
    if not jobs then
        return true
    end
    local min = jobs[xPlayer.job.name]
    return min ~= nil and xPlayer.job.grade >= min
end

local function within(playerId, coords, radius)
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and #(GetEntityCoords(ped) - coords) <= radius + Config.DistanceSlack
end

local function defOf(kind, index)
    if math.type(index) ~= "integer" then
        return nil
    end
    if kind == "garage" then
        return Config.Garages[index]
    elseif kind == "pound" then
        return Config.Pounds[index]
    end
    return nil
end

local function optionPrice(xPlayer, kind, action, value, def)
    if value == true then
        return 0
    end
    if type(value) ~= "number" then
        return nil
    end
    return math.max(0, math.floor(Config.Hooks.Price(xPlayer, kind, action, value, def) or value))
end

local function charge(xPlayer, amount, reason)
    if not amount or amount <= 0 then
        return true
    end
    local acc = xPlayer.getAccount(Config.Account)
    if not acc or acc.money < amount then
        notify(xPlayer.source, L.no_money:format(ESX.Math.GroupDigits(amount)))
        return false
    end
    return xPlayer.removeAccountMoney(Config.Account, amount, reason) ~= false
end

local function refund(xPlayer, amount, reason)
    if amount and amount > 0 then
        xPlayer.addAccountMoney(Config.Account, amount, reason)
    end
end

local function stateOf(row, def)
    if row.pound then
        return "impounded"
    end
    if not row.stored then
        return "out"
    end
    if def and row.parking == def.name then
        return "here"
    end
    return "elsewhere"
end

local function entryOf(row, def)
    local p = row.props
    return {
        plate = row.plate,
        model = p.model,
        name = row.name,
        state = stateOf(row, def),
        parking = row.parking and (garageLabels[row.parking] or row.parking) or nil,
        free = row.pound ~= nil and Config.FreePounds[row.pound] == true,
        fuel = math.floor(tonumber(p.fuelLevel) or 100),
        engine = math.floor((tonumber(p.engineHealth) or 1000) / 10),
        body = math.floor((tonumber(p.bodyHealth) or 1000) / 10),
    }
end

local function listFor(xPlayer, s)
    local out = {}
    for _, row in pairs(Vehicles.list(xPlayer.identifier)) do
        if row.type == s.def.type then
            out[#out + 1] = entryOf(row, s.kind == "garage" and s.def or nil)
        end
    end
    return out
end

local function optionsFor(xPlayer, s)
    if s.kind == "pound" then
        return { retrieve = optionPrice(xPlayer, "pound", "retrieve", s.def.price or 0, s.def) }
    end
    local o, out = s.def.options or {}, {}
    for _, key in ipairs({ "spawn", "repair", "refuel", "trunk", "rename", "transfer" }) do
        out[key] = optionPrice(xPlayer, "garage", key, o[key], s.def)
    end
    if out.trunk and GetResourceState("raven_trunk") ~= "started" then
        out.trunk = nil
    end
    return out
end

local function push(playerId)
    local s = sessions[playerId]
    local xPlayer = s and ESX.GetPlayerFromId(playerId)
    if xPlayer then
        TriggerClientEvent("raven_garage:update", playerId, listFor(xPlayer, s), optionsFor(xPlayer, s))
    end
end

local function close(playerId, notifyClient)
    if sessions[playerId] then
        sessions[playerId] = nil
        if notifyClient then
            TriggerClientEvent("raven_garage:closed", playerId)
        end
    end
end

RegisterNetEvent("raven_garage:open", function(kind, index, pointIndex)
    local playerId = source
    if limited(playerId, "open", 3, 1000) then
        return
    end

    local def = defOf(kind, index)
    local point = def and math.type(pointIndex) == "integer" and def.points and def.points[pointIndex]
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not point or not xPlayer then
        return
    end

    if GetVehiclePedIsIn(GetPlayerPed(playerId), false) ~= 0 or not within(playerId, point.coords, point.radius or 2.0) then
        return notify(playerId, L.too_far)
    end
    if not gradeOk(xPlayer, def.jobs) or Config.Hooks.CanUse(playerId, kind, def) == false then
        return notify(playerId, L.no_access)
    end

    local s = { kind = kind, index = index, def = def, coords = point.coords, radius = point.radius or 2.0 }
    sessions[playerId] = s

    TriggerClientEvent("raven_garage:opened", playerId, {
        kind = kind,
        title = def.label,
        vehicles = listFor(xPlayer, s),
        options = optionsFor(xPlayer, s),
    })
end)

RegisterNetEvent("raven_garage:close", function()
    close(source)
end)

RegisterNetEvent("raven_garage:refresh", function()
    local playerId = source
    if sessions[playerId] and not limited(playerId, "refresh", 2, 2000) then
        push(playerId)
    end
end)

local function freeSpot(spawns)
    for i = 1, #(spawns or {}) do
        local sp = spawns[i]
        if #ESX.OneSync.GetVehiclesInArea(sp.xyz, 3.0) == 0 then
            return sp
        end
    end
    return nil
end

local function spawnFor(playerId, xPlayer, row, spawns, kind, price, reason)
    local spot = freeSpot(spawns)
    if not spot then
        notify(playerId, L.blocked)
        return false
    end
    if not charge(xPlayer, price, reason) then
        return false
    end

    local wasStored, wasPound = row.stored, row.pound
    row.stored, row.pound = false, nil

    local ok, netId = pcall(ESX.OneSync.SpawnVehicle, row.props.model, spot.xyz, spot.w, row.props, nil, Config.SpawnTypes[row.type])
    local entity = ok and netId and NetworkGetEntityFromNetworkId(netId) or 0

    if entity == 0 or not DoesEntityExist(entity) then
        row.stored, row.pound = wasStored, wasPound
        refund(xPlayer, price, "Refund: " .. reason)
        notify(playerId, L.spawn_failed)
        return false
    end

    Spawned[row.plate] = entity
    Entity(entity).state:set("owner", xPlayer.identifier, false)
    Entity(entity).state:set("plate", row.plate, false)
    Vehicles.save(row, { "stored", "pound" })

    if GetResourceState("raven_trunk") == "started" then
        exports.raven_trunk:unlink(playerId)
    end

    TaskWarpPedIntoVehicle(GetPlayerPed(playerId), entity, -1)
    TriggerClientEvent("raven_garage:spawned", playerId, netId, tonumber(row.props.fuelLevel) or 100.0)
    Config.Hooks.OnSpawned(playerId, row.plate, entity, kind)
    return true
end

local function repairProps(props)
    props.bodyHealth, props.engineHealth, props.tankHealth, props.dirtLevel = 1000.0, 1000.0, 1000.0, 0.0
    props.doorsBroken, props.windowsBroken, props.tyreBurst = {}, {}, {}
end

local function cleanName(value)
    if type(value) ~= "string" then
        return nil
    end
    value = value:gsub("[%c<>\"'`\\]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if value == "" then
        return nil
    end
    return value:sub(1, 24)
end

local garageActions = {}

function garageActions.spawn(playerId, xPlayer, s, row, opts)
    if row.pound or not row.stored then
        return notify(playerId, L.not_stored)
    end
    local price = opts.spawn
    if row.parking ~= s.def.name then
        if opts.transfer == nil then
            return notify(playerId, L.not_here)
        end
        price = (price or 0) + opts.transfer
    end
    if spawnFor(playerId, xPlayer, row, s.def.spawns, "garage", price, "Garage " .. s.def.name) then
        close(playerId, true)
        log("Garage spawn", ("%s [%d] took %s out of %s"):format(xPlayer.getName(), playerId, row.plate, s.def.name))
    end
end

function garageActions.repair(playerId, xPlayer, s, row, opts)
    if not row.stored or row.parking ~= s.def.name then
        return notify(playerId, L.not_here)
    end
    if not charge(xPlayer, opts.repair, "Garage repair") then
        return
    end
    repairProps(row.props)
    Vehicles.save(row, { "props" })
    notify(playerId, L.repaired, "success")
end

function garageActions.refuel(playerId, xPlayer, s, row, opts)
    if not row.stored or row.parking ~= s.def.name then
        return notify(playerId, L.not_here)
    end
    if not charge(xPlayer, opts.refuel, "Garage refuel") then
        return
    end
    row.props.fuelLevel = 100.0
    Vehicles.save(row, { "props" })
    notify(playerId, L.refueled, "success")
end

function garageActions.rename(playerId, xPlayer, s, row, opts, value)
    if not charge(xPlayer, opts.rename, "Garage rename") then
        return
    end
    row.name = cleanName(value)
    Vehicles.save(row, { "name" })
    notify(playerId, L.renamed, "success")
end

function garageActions.trunk(playerId, xPlayer, s, row)
    if not row.stored or row.parking ~= s.def.name then
        return notify(playerId, L.not_here)
    end
    close(playerId, true)
    exports.raven_trunk:openRemote(playerId, row.plate, {
        model = row.props.model,
        coords = s.coords,
        radius = s.radius + Config.DistanceSlack + 3.0,
    })
end

local function retrieve(playerId, xPlayer, s, row, opts)
    if row.stored and not row.pound then
        return notify(playerId, L.not_stored)
    end

    local entity = Vehicles.entity(row.plate)
    if entity then
        local driver = GetPedInVehicleSeat(entity, -1)
        if Config.BlockPoundWhenDriven and driver ~= 0 and IsPedAPlayer(driver) then
            return notify(playerId, L.in_use)
        end
    end

    local price = opts.retrieve
    if row.pound and Config.FreePounds[row.pound] then
        price = 0
    end

    local acc = xPlayer.getAccount(Config.Account)
    if price and price > 0 and (not acc or acc.money < price) then
        return notify(playerId, L.no_money:format(ESX.Math.GroupDigits(price)))
    end
    if not freeSpot(s.def.spawns) then
        return notify(playerId, L.blocked)
    end

    if entity and DoesEntityExist(entity) then
        DeleteEntity(entity)
        Spawned[row.plate] = nil
    end

    repairProps(row.props)
    Vehicles.save(row, { "props" })

    if spawnFor(playerId, xPlayer, row, s.def.spawns, "pound", price, "Pound " .. s.def.name) then
        close(playerId, true)
        log("Pound", ("%s [%d] collected %s from %s for $%d"):format(xPlayer.getName(), playerId, row.plate, s.def.name, price or 0))
    end
end

RegisterNetEvent("raven_garage:action", function(action, plate, value)
    local playerId = source
    local s = sessions[playerId]
    if not s or limited(playerId, "action", 3, 600) then
        return
    end

    local xPlayer = ESX.GetPlayerFromId(playerId)
    plate = Vehicles.plate(plate)
    if not xPlayer or not plate or type(action) ~= "string" then
        return
    end

    if not within(playerId, s.coords, s.radius) or GetVehiclePedIsIn(GetPlayerPed(playerId), false) ~= 0 then
        close(playerId, true)
        return notify(playerId, L.too_far)
    end
    if not gradeOk(xPlayer, s.def.jobs) then
        close(playerId, true)
        return notify(playerId, L.no_access)
    end

    local row = Vehicles.mine(xPlayer.identifier, plate)
    if not row or row.type ~= s.def.type then
        return notify(playerId, L.not_owner)
    end
    if busy[plate] then
        return
    end

    local opts = optionsFor(xPlayer, s)
    local handler
    if s.kind == "pound" then
        handler = action == "retrieve" and retrieve or nil
    elseif opts[action] ~= nil then
        handler = garageActions[action]
    end
    if not handler then
        return
    end

    busy[plate] = true
    local ok, err = pcall(handler, playerId, xPlayer, s, row, opts, value)
    busy[plate] = nil
    if not ok then
        print(("^1[raven_garage] %s failed for %s: %s^7"):format(action, plate, tostring(err)))
    end

    if sessions[playerId] then
        push(playerId)
    end
end)

local function num(v, lo, hi)
    v = tonumber(v)
    if not v or v ~= v then
        return nil
    end
    return math.max(lo, math.min(hi, v))
end

local function flags(t)
    local out = {}
    if type(t) ~= "table" then
        return out
    end
    for k, v in pairs(t) do
        local i = tonumber(k)
        if v == true and i and i >= 0 and i <= 63 and i == math.floor(i) then
            out[tostring(math.floor(i))] = true
        end
    end
    return out
end

RegisterNetEvent("raven_garage:store", function(index, netId, condition)
    local playerId = source
    if limited(playerId, "store", 2, 1500) or math.type(index) ~= "integer" or math.type(netId) ~= "integer" then
        return
    end

    local def = Config.Stores[index]
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not def or not xPlayer then
        return
    end
    if not gradeOk(xPlayer, def.jobs) or Config.Hooks.CanUse(playerId, "store", def) == false then
        return notify(playerId, L.no_access)
    end

    local entity = NetworkGetEntityFromNetworkId(netId)
    local ped = GetPlayerPed(playerId)
    if entity == 0 or not DoesEntityExist(entity) or GetPedInVehicleSeat(entity, -1) ~= ped then
        return
    end
    if #(GetEntityCoords(entity) - def.coords) > (def.radius or 4.0) + Config.DistanceSlack then
        return notify(playerId, L.too_far)
    end

    local plate = Vehicles.plate(GetVehicleNumberPlateText(entity))
    local row = plate and Vehicles.mine(xPlayer.identifier, plate)

    local function leave()
        DeleteEntity(entity)
        if plate then
            Spawned[plate] = nil
        end
        if def.exit then
            SetEntityCoords(ped, def.exit.x, def.exit.y, def.exit.z, false, false, false, false)
        end
    end

    if not row then
        if def.deleteUnowned then
            leave()
        else
            notify(playerId, L.not_owner)
        end
        return
    end
    if row.type ~= def.type then
        return notify(playerId, L.wrong_type)
    end
    if busy[plate] then
        return
    end
    if not Vehicles.sameModel(GetEntityModel(entity), row.props.model) then
        log("Garage model mismatch", ("%s [%d] tried to store %s with a different model"):format(xPlayer.getName(), playerId, plate))
        return notify(playerId, L.not_owner)
    end

    condition = type(condition) == "table" and condition or {}
    local p = row.props
    p.bodyHealth = num(GetVehicleBodyHealth(entity), -4000, 1000) or p.bodyHealth
    p.engineHealth = num(GetVehicleEngineHealth(entity), -4000, 1000) or p.engineHealth
    p.tankHealth = num(GetVehiclePetrolTankHealth(entity), -1000, 1000) or p.tankHealth
    p.dirtLevel = num(GetVehicleDirtLevel(entity), 0, 15) or p.dirtLevel
    p.fuelLevel = num(condition.fuel, 0, 100) or p.fuelLevel
    p.doorsBroken = flags(condition.doors)
    p.windowsBroken = flags(condition.windows)
    p.tyreBurst = flags(condition.tyres)

    local model, vtype = GetEntityModel(entity), GetVehicleType(entity)
    row.stored, row.parking, row.pound = true, def.garage, nil

    busy[plate] = true
    local saved = Vehicles.save(row, { "props", "stored", "parking", "pound" })
    busy[plate] = nil

    if not saved then
        row.stored = false
        return notify(playerId, L.spawn_failed)
    end

    leave()

    if def.link and GetResourceState("raven_trunk") == "started" then
        exports.raven_trunk:link(playerId, plate, model, vtype)
    end

    notify(playerId, L.stored, "success")
    Config.Hooks.OnStored(playerId, plate, def.garage)
    log("Garage store", ("%s [%d] stored %s in %s"):format(xPlayer.getName(), playerId, plate, def.garage))
end)

RegisterNetEvent("raven_garage:impound", function(netId)
    local playerId = source
    local cfg = Config.Impound
    if not cfg or limited(playerId, "impound", 2, 2000) or math.type(netId) ~= "integer" then
        return
    end

    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer or not gradeOk(xPlayer, cfg.jobs) or not cfg.jobs then
        return notify(playerId, L.no_access)
    end

    local entity = NetworkGetEntityFromNetworkId(netId)
    if entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then
        return notify(playerId, L.no_vehicle)
    end
    if not within(playerId, GetEntityCoords(entity), cfg.distance) then
        return notify(playerId, L.too_far)
    end
    if GetPedInVehicleSeat(entity, -1) ~= 0 then
        return notify(playerId, L.driver_inside)
    end

    local plate = Vehicles.plate(GetVehicleNumberPlateText(entity))
    local row = plate and Vehicles.find(plate)
    if row then
        row.stored, row.pound = false, cfg.reason
        Vehicles.save(row, { "stored", "pound" })
    end

    DeleteEntity(entity)
    if plate then
        Spawned[plate] = nil
    end

    notify(playerId, L.impounded, "success")
    log("Impound", ("%s [%d] impounded %s"):format(xPlayer.getName(), playerId, plate or "?"))
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    sessions[playerId] = nil
    local prefix = playerId .. ":"
    for id in pairs(buckets) do
        if id:sub(1, #prefix) == prefix then
            buckets[id] = nil
        end
    end
end)

RegisterNetEvent("esx:onPlayerDeath", function()
    close(source, true)
end)

AddEventHandler("esx:setJob", function(playerId)
    local s = sessions[playerId]
    local xPlayer = s and ESX.GetPlayerFromId(playerId)
    if s and (not xPlayer or not gradeOk(xPlayer, s.def.jobs)) then
        close(playerId, true)
    end
end)
