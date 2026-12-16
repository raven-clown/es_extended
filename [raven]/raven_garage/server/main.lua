local ESX = exports.es_extended:getSharedObject()
local L = Config.Locale
local sessions = {}
local busy = Vehicles.busy
local buckets = {}

local garageLabels = {}
GarageLabels = garageLabels
local garagesByName = {}
for _, g in ipairs(Config.Garages) do
    garageLabels[g.name] = g.label
    garagesByName[g.name] = g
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

local function log(title, message, actor)
    pcall(ESX.DiscordLog, Config.LogName, title, "default", message, actor)
end

local refusedAt = {}

local function noteRefused(row, playerId, xPlayer, why, tried)
    local key = row.plate .. "|" .. why
    local t = GetGameTimer()
    if (refusedAt[key] or 0) > t then
        return
    end
    refusedAt[key] = t + 60000
    History.add(row, "refused", {
        by = playerId, other = xPlayer and xPlayer.identifier or nil, reason = why,
        prev = math.tointeger(tried) and tostring(math.tointeger(tried) & 0xFFFFFFFF) or nil,
    })
end

CreateThread(function()
    while true do
        Wait(300000)
        local t = GetGameTimer()
        for k, v in pairs(refusedAt) do
            if v <= t then
                refusedAt[k] = nil
            end
        end
    end
end)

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
    if Config.Hooks.ItemGuarded(xPlayer.source) then
        notify(xPlayer.source, L.guarded)
        return false
    end
    local acc = xPlayer.getAccount(Config.Account)
    if not acc or acc.money < amount then
        notify(xPlayer.source, L.no_money:format(ESX.Math.GroupDigits(amount)))
        return false
    end
    return xPlayer.removeAccountMoney(Config.Account, amount, reason) ~= false
end

local function refund(xPlayer, amount, reason)
    if not amount or amount <= 0 then
        return
    end
    local giveUp = GetGameTimer() + 30000
    while true do
        local current = ESX.GetPlayerFromIdentifier(xPlayer.identifier)
        if not current then
            break
        end
        if not current.dropping then
            return current.addAccountMoney(Config.Account, amount, reason)
        end
        if GetGameTimer() > giveUp then
            break
        end
        Wait(100)
    end
    local ok, err = pcall(MySQL.update.await,
        "UPDATE `users` SET `accounts` = JSON_SET(`accounts`, CONCAT('$.', ?), COALESCE(JSON_EXTRACT(`accounts`, CONCAT('$.', ?)), 0) + ?) WHERE `identifier` = ?",
        { Config.Account, Config.Account, amount, xPlayer.identifier })
    log("Offline refund", ("%s got $%d back after leaving: %s%s"):format(xPlayer.identifier, amount, reason, ok and "" or (" (failed: " .. tostring(err) .. ")")))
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

local TYRE_POS = { [0] = "fl", [1] = "fr", [2] = "ml", [3] = "mr", [4] = "rl", [5] = "rr" }
local TYRE_STATES = { ok = true, leak = true, flat = true, rim = true }

local function tyresOf(props)
    if type(props.tyres) == "table" and #props.tyres > 0 then
        return props.tyres
    end
    local burst = type(props.tyreBurst) == "table" and props.tyreBurst or {}
    local out = {}
    for _, t in ipairs({ 0, 1, 4, 5 }) do
        local b = burst[tostring(t)] or burst[t]
        out[#out + 1] = { t = t, w = #out, s = b and "rim" or "ok", h = b and 0 or 1000 }
    end
    return out
end

local function tyreView(props)
    local list, out = tyresOf(props), {}
    for i, tyre in ipairs(list) do
        local pos = TYRE_POS[tyre.t] or tostring(tyre.t)
        if #list == 2 then
            pos = i == 1 and "f" or "r"
        end
        out[i] = { pos = pos, state = tyre.s, health = math.floor((tonumber(tyre.h) or 1000) / 10) }
    end
    return out
end

local function percent(value, base)
    return math.max(0, math.min(100, math.floor((tonumber(value) or base) / base * 100)))
end

local function entryOf(row, def, identifier)
    local p = row.props
    local shell = Expiry.isShell(row)
    local role = row.owner == identifier and "owner" or "renter"
    local renting = row.renter ~= nil and row.rentUntil ~= nil
    return {
        role = role,
        expires = row.expires,
        shell = shell or nil,
        rentUntil = renting and row.rentUntil or nil,
        other = renting and Rentals.nameOf(role == "owner" and row.renter or row.owner) or nil,
        noRent = (row.locks or 0) & Vehicles.LOCK_RENT ~= 0 or nil,
        plate = row.plate,
        model = p.model,
        type = row.type,
        name = row.name,
        state = stateOf(row, def),
        garage = row.parking,
        parking = row.parking and (garageLabels[row.parking] or row.parking) or nil,
        free = row.pound ~= nil and Config.FreePounds[row.pound] == true,
        fuel = percent(p.fuelLevel, 100),
        engine = percent(p.engineHealth, 1000),
        body = percent(p.bodyHealth, 1000),
        tyres = tyreView(p),
    }
end

local function listFor(xPlayer, s)
    local out, rows = {}, {}
    for _, row in pairs(Vehicles.list(xPlayer.identifier)) do
        if row.type == s.def.type then
            out[#out + 1] = entryOf(row, s.kind == "garage" and s.def or nil, xPlayer.identifier)
            rows[#rows + 1] = { plate = row.plate, model = row.props.model, type = row.props.vtype }
        end
    end
    if #rows > 0 and GetResourceState("raven_trunk") == "started" then
        local ok, usage = pcall(function()
            return exports.raven_trunk:usage(rows)
        end)
        if ok and type(usage) == "table" then
            for _, entry in ipairs(out) do
                local u = usage[entry.plate]
                if u and u.capacity > 0 then
                    entry.trunk = { used = u.used, capacity = u.capacity }
                end
            end
        end
    end
    return out
end

local function optionsFor(xPlayer, s)
    if s.kind == "pound" then
        local retrieve = optionPrice(xPlayer, "pound", "retrieve", s.def.price or 0, s.def)
        local repair = optionPrice(xPlayer, "pound", "repair", s.def.repair, s.def)
        local send
        if retrieve and s.def.send then
            local fee = optionPrice(xPlayer, "pound", "send", s.def.send.price or true, s.def)
            for _, name in ipairs(s.def.send.garages or {}) do
                local g = garagesByName[name]
                if g and g.type == s.def.type and fee and gradeOk(xPlayer, g.jobs) then
                    send = send or {}
                    send[#send + 1] = { name = name, label = g.label or name, fee = fee }
                end
            end
        end
        return { retrieve = retrieve, retrieve_repair = repair and retrieve and repair or nil, send = send }
    end
    local o, out = s.def.options or {}, {}
    for _, key in ipairs({ "spawn", "repair", "refuel", "trunk", "rename", "transfer" }) do
        out[key] = optionPrice(xPlayer, "garage", key, o[key], s.def)
    end
    if out.trunk and GetResourceState("raven_trunk") ~= "started" then
        out.trunk = nil
    end
    if Config.Rent.enabled then
        out.rent = 0
    end
    return out
end

local function meta()
    local r = Config.Rent
    return {
        now = os.time(),
        warn = Config.Warn,
        rent = { enabled = r.enabled, maxHours = r.maxHours, maxPrice = r.maxPrice, fee = r.fee, feePercent = r.feePercent },
    }
end

local function push(playerId)
    local s = sessions[playerId]
    local xPlayer = s and ESX.GetPlayerFromId(playerId)
    if xPlayer then
        TriggerClientEvent("raven_garage:update", playerId, listFor(xPlayer, s), optionsFor(xPlayer, s), meta())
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
        meta = meta(),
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
    local count = spawns and #spawns or 0
    if count == 0 then
        return nil
    end
    local all = GetAllVehicles()
    local total = #all
    local coords = {}
    for i = 1, total do
        coords[i] = GetEntityCoords(all[i])
    end
    for j = 1, count do
        local point, free = spawns[j].xyz, true
        for i = 1, total do
            if #(coords[i] - point) <= 3.0 then
                free = false
                break
            end
        end
        if free then
            return spawns[j]
        end
    end
    return nil
end

local function spawnFor(playerId, xPlayer, row, spawns, kind, price, reason, spot, place)
    spot = spot or freeSpot(spawns)
    if not spot then
        notify(playerId, L.blocked)
        return false
    end
    if not charge(xPlayer, price, reason) then
        return false
    end

    Vehicles.despawn(row.plate)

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

    Vehicles.issue(entity, row.plate)
    Entity(entity).state:set("owner", xPlayer.identifier, false)
    Entity(entity).state:set("plate", row.plate, false)
    row.props.vtype = GetVehicleType(entity)
    row.props.issued = true
    Vehicles.save(row, { "stored", "pound", "props" })
    local spawnedModel = GetEntityModel(entity)
    if not Vehicles.sameModel(spawnedModel, row.props.model) then
        noteRefused(row, playerId, xPlayer, "spawn_model", spawnedModel)
    end
    local renter = row.renter == xPlayer.identifier and row.renter or nil
    local where = History.place(place, row.props, spot.xyz)
    if wasPound then
        History.add(row, "release", { prev = wasPound, by = playerId, other = renter, price = price, reason = kind, detail = where })
    else
        History.add(row, "out", {
            by = playerId, other = renter, price = price, reason = kind, detail = where,
            prev = row.parking ~= place and row.parking or nil,
        })
    end

    if GetResourceState("raven_trunk") == "started" and exports.raven_trunk:getLink(playerId) == row.plate then
        exports.raven_trunk:unlink(playerId)
    end

    TaskWarpPedIntoVehicle(GetPlayerPed(playerId), entity, -1)
    TriggerClientEvent("raven_garage:spawned", playerId, netId, tonumber(row.props.fuelLevel) or 100.0, type(row.props.tyres) == "table" and row.props.tyres or nil)
    Config.Hooks.OnSpawned(playerId, row.plate, entity, kind)
    return true
end

local function repairProps(props)
    props.bodyHealth, props.engineHealth, props.tankHealth, props.dirtLevel = 1000.0, 1000.0, 1000.0, 0.0
    props.doorsBroken, props.windowsBroken, props.tyreBurst = {}, {}, {}
    local tyres = {}
    for i, tyre in ipairs(tyresOf(props)) do
        tyres[i] = { t = tyre.t, w = tyre.w, s = "ok", h = 1000 }
    end
    props.tyres = tyres
end

local function cleanName(value)
    if type(value) ~= "string" then
        return nil
    end
    value = value:gsub("[%c<>\"'`\\]", ""):gsub("^%s+", ""):gsub("%s+$", "")
    local length = utf8.len(value)
    if value == "" or not length then
        return nil
    end
    if length > 24 then
        value = value:sub(1, utf8.offset(value, 25) - 1)
    end
    return value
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
    local from = row.parking
    if spawnFor(playerId, xPlayer, row, s.def.spawns, "garage", price, "Garage " .. s.def.name, nil, s.def.name) then
        close(playerId, true)
        log("Garage spawn", ("%s [%d] took %s out of %s%s"):format(xPlayer.getName(), playerId, row.plate, s.def.name,
            from ~= s.def.name and (" (parked in " .. tostring(from) .. ")") or ""), playerId)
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
    local name = cleanName(value)
    if name == row.name then
        return
    end
    if not charge(xPlayer, opts.rename, "Garage rename") then
        return
    end
    local before = row.name
    row.name = name
    if not Vehicles.save(row, { "name" }) then
        row.name = before
        refund(xPlayer, opts.rename, "Refund: garage rename")
        return notify(playerId, L.spawn_failed)
    end
    History.add(row, "name", { prev = before, by = playerId, price = opts.rename })
    notify(playerId, L.renamed, "success")
end

function garageActions.trunk(playerId, xPlayer, s, row, opts)
    if not row.stored or row.parking ~= s.def.name then
        return notify(playerId, L.not_here)
    end
    if Config.Hooks.ItemGuarded(playerId) then
        return notify(playerId, L.guarded)
    end
    local shell = Expiry.isShell(row)
    local price = shell and 0 or opts.trunk
    if not charge(xPlayer, price, "Garage trunk") then
        return
    end
    close(playerId, true)
    local opened = exports.raven_trunk:openRemote(playerId, row.plate, {
        model = row.props.model,
        type = row.props.vtype,
        coords = s.coords,
        radius = s.radius + Config.DistanceSlack + 3.0,
        takeOnly = shell,
    })
    if not opened then
        refund(xPlayer, price, "Refund: garage trunk")
    end
end

function garageActions.rent(playerId, xPlayer, s, row, opts, value)
    Rentals.offer(playerId, xPlayer, s.def.name, row, value)
end

local RENTER_ACTIONS <const> = { spawn = true, repair = true, refuel = true, retrieve = true, retrieve_repair = true, send = true }

local function refusal(row, role, action)
    if Expiry.isShell(row) then
        return action ~= "trunk" and L.expired_cannot or nil
    end
    if role == "owner" and row.renter then
        return L.rented_out:format(ExpireDate(row.rentUntil or os.time()))
    end
    if role == "renter" and not RENTER_ACTIONS[action] then
        return L.renter_cannot
    end
    if role == "renter" and not (row.rentUntil and row.rentUntil > os.time()) then
        return L.renter_cannot
    end
    return nil
end

local function retrieve(playerId, xPlayer, s, row, opts, withRepair)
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

    local price = opts.retrieve or 0
    if row.pound and Config.FreePounds[row.pound] then
        price = 0
    end
    if withRepair then
        price = price + opts.retrieve_repair
    end

    local acc = xPlayer.getAccount(Config.Account)
    if price and price > 0 and (not acc or acc.money < price) then
        return notify(playerId, L.no_money:format(ESX.Math.GroupDigits(price)))
    end
    local spot = freeSpot(s.def.spawns)
    if not spot then
        return notify(playerId, L.blocked)
    end

    local before = withRepair and json.encode(row.props) or nil
    if withRepair then
        repairProps(row.props)
    end

    if spawnFor(playerId, xPlayer, row, s.def.spawns, "pound", price, "Pound " .. s.def.name, spot, s.def.name) then
        if withRepair then
            Vehicles.save(row, { "props" })
        end
        close(playerId, true)
        log("Pound", ("%s [%d] collected %s from %s for $%d%s"):format(xPlayer.getName(), playerId, row.plate, s.def.name, price, withRepair and " with repair" or ""), playerId)
    elseif before then
        row.props = json.decode(before)
    end
end

local function sendTo(playerId, xPlayer, s, row, opts, value)
    if row.stored and not row.pound then
        return notify(playerId, L.not_stored)
    end
    local target
    for _, g in ipairs(opts.send or {}) do
        if g.name == value then
            target = g
        end
    end
    if not target then
        return
    end

    local entity = Vehicles.entity(row.plate)
    if entity and Config.BlockPoundWhenDriven then
        local driver = GetPedInVehicleSeat(entity, -1)
        if driver ~= 0 and IsPedAPlayer(driver) then
            return notify(playerId, L.in_use)
        end
    end

    local price = ((row.pound and Config.FreePounds[row.pound]) and 0 or (opts.retrieve or 0)) + target.fee
    if not charge(xPlayer, price, "Pound send " .. s.def.name) then
        return
    end

    local was = { row.stored, row.parking, row.pound }
    row.stored, row.parking, row.pound = true, target.name, nil
    if not Vehicles.save(row, { "stored", "parking", "pound" }) then
        row.stored, row.parking, row.pound = was[1], was[2], was[3]
        refund(xPlayer, price, "Refund: pound send")
        return notify(playerId, L.spawn_failed)
    end
    Vehicles.despawn(row.plate)
    History.add(row, "pound_send", {
        by = playerId, other = row.renter == xPlayer.identifier and row.renter or nil, price = price,
        prev = was[3] or s.def.name, detail = History.place(target.name, row.props, nil),
    })

    notify(playerId, L.sent:format(target.label), "success")
    log("Pound send", ("%s [%d] sent %s from %s to %s for $%d"):format(xPlayer.getName(), playerId, row.plate, s.def.name, target.name, price), playerId)
end

local poundActions = {
    send = sendTo,
    retrieve = function(playerId, xPlayer, s, row, opts)
        return retrieve(playerId, xPlayer, s, row, opts, false)
    end,
    retrieve_repair = function(playerId, xPlayer, s, row, opts)
        return retrieve(playerId, xPlayer, s, row, opts, true)
    end,
}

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

    local row, role = Vehicles.mine(xPlayer.identifier, plate)
    if not row or row.type ~= s.def.type then
        return notify(playerId, L.not_owner)
    end
    if busy[plate] then
        return
    end
    local refused = refusal(row, role, action)
    if refused then
        return notify(playerId, refused)
    end

    local opts = optionsFor(xPlayer, s)
    local handler
    local shellTrunk = action == "trunk" and s.kind == "garage" and Expiry.isShell(row) and GetResourceState("raven_trunk") == "started"
    if opts[action] ~= nil or shellTrunk then
        handler = (s.kind == "pound" and poundActions or garageActions)[action]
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

local function cleanTyres(list)
    if type(list) ~= "table" then
        return nil
    end
    local out, seen = {}, {}
    for i = 1, math.min(#list, 8) do
        local t = list[i]
        if type(t) == "table" then
            local tyre, wheel = math.tointeger(t.t), math.tointeger(t.w)
            if tyre and TYRE_POS[tyre] and not seen[tyre] and wheel and wheel >= 0 and wheel <= 9 and TYRE_STATES[t.s] then
                seen[tyre] = true
                out[#out + 1] = { t = tyre, w = wheel, s = t.s, h = math.floor(num(t.h, 0, 1000) or 1000) }
            end
        end
    end
    return #out > 0 and out or nil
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
    local row, role
    if plate then
        row, role = Vehicles.mine(xPlayer.identifier, plate)
    end
    if row and role == "owner" and row.renter then
        return notify(playerId, L.rented_out:format(ExpireDate(row.rentUntil or os.time())))
    end
    if row and role == "renter" and not (row.rentUntil and row.rentUntil > os.time()) then
        Rentals.finish(row.plate, "time")
        return notify(playerId, L.not_owner)
    end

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
    if row.pound then
        return notify(playerId, L.in_pound)
    end
    if row.stored then
        log("Garage copy", ("%s [%d] tried to store %s while it is already parked"):format(xPlayer.getName(), playerId, plate), playerId)
        noteRefused(row, playerId, xPlayer, "parked", GetEntityModel(entity))
        return notify(playerId, L.not_owner)
    end
    if not Vehicles.isIssued(entity, plate) then
        if Vehicles.copyInWorld(plate, entity) then
            log("Garage copy", ("%s [%d] tried to store a second copy of %s"):format(xPlayer.getName(), playerId, plate), playerId)
            noteRefused(row, playerId, xPlayer, "copy", GetEntityModel(entity))
            return notify(playerId, L.not_owner)
        end
        if row.props.issued then
            log("Garage copy", ("%s [%d] tried to store %s with a vehicle the garage did not spawn"):format(xPlayer.getName(), playerId, plate), playerId)
            if not (Watch and Watch.preexisting(entity)) then
                noteRefused(row, playerId, xPlayer, "not_issued", GetEntityModel(entity))
            end
            return notify(playerId, L.use_pound)
        end
    end
    if not Vehicles.sameModel(GetEntityModel(entity), row.props.model) then
        log("Garage model mismatch", ("%s [%d] tried to store %s with a different model"):format(xPlayer.getName(), playerId, plate), playerId)
        noteRefused(row, playerId, xPlayer, "model", GetEntityModel(entity))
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
    p.tyres = cleanTyres(condition.tyres) or p.tyres
    p.tyreBurst = {}

    local model, vtype = GetEntityModel(entity), GetVehicleType(entity)
    p.vtype = vtype
    local wasParking = row.parking
    row.stored, row.parking, row.pound = true, def.garage, nil

    busy[plate] = true
    local saved = Vehicles.save(row, { "props", "stored", "parking", "pound" })
    busy[plate] = nil

    if not saved then
        row.stored, row.parking = false, wasParking
        return notify(playerId, L.spawn_failed)
    end

    History.add(row, "in", {
        by = playerId, other = role == "renter" and xPlayer.identifier or nil, reason = def.auto and "auto" or "store",
        detail = History.place(def.garage, p, GetEntityCoords(entity)),
        prev = wasParking ~= def.garage and wasParking or nil,
    })
    leave()
    Vehicles.despawn(plate)

    if def.link and GetResourceState("raven_trunk") == "started" then
        exports.raven_trunk:link(playerId, plate, model, vtype)
    end

    notify(playerId, L.stored, "success")
    Config.Hooks.OnStored(playerId, plate, def.garage)
    log("Garage store", ("%s [%d] stored %s in %s"):format(xPlayer.getName(), playerId, plate, def.garage), playerId)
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
    if row and busy[row.plate] then
        return
    end
    local copy = row and (row.stored or Expiry.isShell(row) or (row.props.issued and not Vehicles.isIssued(entity, plate)))
    if copy then
        log("Impound copy", ("%s [%d] impounded a copy of %s, the owner's car was left alone"):format(xPlayer.getName(), playerId, plate), playerId)
    elseif row then
        busy[row.plate] = true
        row.stored, row.pound = false, cfg.reason
        if Vehicles.save(row, { "stored", "pound" }) then
            History.add(row, "impound", { by = playerId, reason = cfg.reason })
        end
        busy[row.plate] = nil
    end

    DeleteEntity(entity)
    if plate then
        Spawned[plate] = nil
    end

    notify(playerId, L.impounded, "success")
    log("Impound", ("%s [%d] impounded %s"):format(xPlayer.getName(), playerId, plate or "?"), playerId)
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
