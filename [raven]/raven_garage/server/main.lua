local Rules = GarageRules
local sessions = {}
local busy = Vehicles.busy
local buckets = {}

local garageLabels = {}
GarageLabels = garageLabels
local garagesByName = {}
local garageIndex = {}
for i, g in ipairs(Config.Garages) do
    garageLabels[g.name] = g.label
    garagesByName[g.name], garageIndex[g.name] = g, i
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

local function notify(playerId, key, kind, ...)
    Config.FrameworkNotify(playerId, key, kind or "error", ...)
end

local log = Config.FrameworkLog

local refusedAt = {}

local function noteRefused(row, playerId, player, why, tried)
    local key = row.plate .. "|" .. why
    local t = GetGameTimer()
    if (refusedAt[key] or 0) > t then
        return
    end
    refusedAt[key] = t + 60000
    History.add(row, "refused", {
        by = playerId, other = player and player.identifier or nil, reason = why,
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

local function gradeOk(player, jobs)
    return Rules.gradeOk(player.job, jobs)
end

--@ Whether the job and the groups of a player let them into a garage, pound or store point
local function entitled(player, def)
    return gradeOk(player, def.jobs) and Groups.opens(player.identifier, def)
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

local function optionPrice(player, kind, action, value, def)
    if value == true then
        return 0
    end
    if type(value) ~= "number" then
        return nil
    end
    return math.max(0, math.floor(RavenHooks.ask("Price", value, player, kind, action, value, def)))
end

--@ Asks a Will hook of config.functions.server.lua and tells the player why it said no
local function allowed(playerId, name, ...)
    local ok, why = RavenHooks.allow(name, playerId, ...)
    if not ok and why then
        notify(playerId, why)
    end
    return ok
end

--@ The same for a player with the window open. The hook may have waited: they must still be there with it open
local function stillAllowed(playerId, s, name, ...)
    return allowed(playerId, name, ...) and sessions[playerId] == s
        and within(playerId, s.coords, s.radius) and GetVehiclePedIsIn(GetPlayerPed(playerId), false) == 0
end

--@ True when a vehicle on the road can not be fetched because someone drives it
local function driven(plate)
    local entity = Config.BlockPoundWhenDriven and Vehicles.entity(plate)
    local driver = entity and GetPedInVehicleSeat(entity, -1) or 0
    return driver ~= 0 and IsPedAPlayer(driver)
end

local function charge(player, amount, reason, account)
    if not amount or amount <= 0 then
        return true
    end
    if RavenHooks.blocks("ItemGuarded", player.source) then
        notify(player.source, "guarded")
        return false
    end
    account = account or Config.Account
    local money = player.money(account)
    if not money or money < amount then
        notify(player.source, "no_money", "error", Config.FrameworkMoneyText(amount))
        return false
    end
    return player.removeMoney(account, amount, reason)
end

local function refund(player, amount, reason, account)
    account = account or Config.Account
    if not amount or amount <= 0 then
        return
    end
    local giveUp = GetGameTimer() + 30000
    while true do
        local current = Config.FrameworkPlayerByIdentifier(player.identifier)
        if not current then
            break
        end
        if not current.leaving() then
            return current.addMoney(account, amount, reason)
        end
        if GetGameTimer() > giveUp then
            break
        end
        Wait(100)
    end
    local paid, err = Config.DatabaseAddMoney(player.identifier, account, amount)
    log("Offline refund", ("%s got $%d back after leaving: %s%s"):format(player.identifier, amount, reason, paid and "" or (" (failed: " .. tostring(err) .. ")")), player.identifier)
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

---@param group table|nil The group it is shown for, false when nobody can say it right now
local function entryOf(row, def, identifier, group, kind)
    local p = row.props
    local shell = Expiry.isShell(row)
    local role = group ~= nil and "group" or row.owner == identifier and "owner" or "renter"
    local no
    if role == "group" then
        if not group or shell then
            no = "away"
        elseif kind == "pound" and Groups.heldByOther(row, identifier) then
            no = "held"
        elseif not Groups.may(identifier, row) then
            no = "right"
        end
    end
    local renting = row.renter ~= nil and row.rentUntil ~= nil
    return {
        role = role,
        group = group and (group.tag or group.name) or nil,
        with = group ~= nil and row.holderName or nil,
        lent = group ~= nil and not GroupRules.isGiven(row) and row.groupBy or nil,
        no = no,
        expires = row.expires,
        shell = shell or nil,
        rentUntil = renting and row.rentUntil or nil,
        other = renting and Rentals.nameOf(role == "owner" and row.renter or row.owner) or nil,
        noRent = (row.locks or 0) & Vehicles.LOCK_RENT ~= 0 or nil,
        plate = row.plate,
        model = p.model,
        name = row.name,
        state = stateOf(row, def),
        garage = row.parking,
        free = row.pound ~= nil and Config.FreePounds[row.pound] == true,
        fuel = Rules.percent(p.fuelLevel, 100),
        engine = Rules.percent(p.engineHealth, 1000),
        body = Rules.percent(p.bodyHealth, 1000),
        tyres = Rules.tyreView(p),
    }
end

local function listFor(player, s)
    local out, rows, shown = {}, {}, {}
    local function add(row, group)
        if row.type ~= s.def.type or shown[row.plate] then
            return
        end
        shown[row.plate] = true
        out[#out + 1] = entryOf(row, s.kind == "garage" and s.def or nil, player.identifier, group, s.kind)
        --@ What somebody else carries around in it is not shown
        if group == nil or not row.holder or row.holder == player.identifier then
            rows[#rows + 1] = { plate = row.plate, model = row.props.model, type = row.props.vtype }
        end
    end
    s.groups = {}
    for _, group in ipairs(Groups.list(player.identifier) or {}) do
        s.groups[group.id] = true
        for _, row in pairs(Groups.rows(group.id, player.identifier)) do
            add(row, group)
        end
    end
    for _, row in pairs(Vehicles.list(player.identifier)) do
        if row.group then
            add(row, false)
        else
            add(row)
        end
    end
    if #rows > 0 and GetResourceState("raven_trunk") == "started" then
        local ok, usage = pcall(function()
            return exports.raven_trunk:usage(rows)
        end)
        if ok and type(usage) == "table" then
            for _, entry in ipairs(out) do
                local u = usage[entry.plate]
                if u and u.capacity > 0 and not u.unlimited then
                    entry.trunk = { used = u.used, capacity = u.capacity }
                end
            end
        end
    end
    return GarageWire.vehicle.packAll(out)
end

local function optionsFor(player, s)
    if s.kind == "pound" then
        local retrieve = optionPrice(player, "pound", "retrieve", s.def.price or 0, s.def)
        local repair = optionPrice(player, "pound", "repair", s.def.repair, s.def)
        local send
        if retrieve and s.def.send then
            local fee = optionPrice(player, "pound", "send", s.def.send.price or true, s.def)
            for _, name in ipairs(s.def.send.garages or {}) do
                local g = garagesByName[name]
                if g and g.type == s.def.type and fee and entitled(player, g) then
                    send = send or {}
                    send[#send + 1] = { name = name, fee = fee }
                end
            end
        end
        return { retrieve = retrieve, retrieve_repair = repair and retrieve and repair or nil, send = send }
    end
    local o, out = s.def.options or {}, {}
    for _, key in ipairs({ "spawn", "repair", "refuel", "trunk", "rename", "transfer" }) do
        out[key] = optionPrice(player, "garage", key, o[key], s.def)
    end
    if out.trunk and GetResourceState("raven_trunk") ~= "started" then
        out.trunk = nil
    end
    if Config.Rent.enabled then
        out.rent = 0
    end
    return out
end

local function push(playerId)
    local s = sessions[playerId]
    local player = s and Config.FrameworkPlayer(playerId)
    if player then
        local list = listFor(player, s)
        if sessions[playerId] == s then
            TriggerClientEvent("raven_garage:update", playerId, list, optionsFor(player, s), os.time())
        end
    end
end

--@ Everybody who looks at the vehicles of a group asks for them again
Groups.watch(function(group)
    for playerId, s in pairs(sessions) do
        if s.groups and s.groups[group] then
            TriggerClientEvent("raven_garage:changed", playerId)
        end
    end
end)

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
    local player = Config.FrameworkPlayer(playerId)
    if not point or not player then
        return
    end

    if GetVehiclePedIsIn(GetPlayerPed(playerId), false) ~= 0 or not within(playerId, point.coords, point.radius or 2.0) then
        return notify(playerId, "too_far")
    end
    if not entitled(player, def) or not RavenHooks.allow("CanUse", playerId, kind, def) then
        return notify(playerId, "no_access")
    end
    --@ The hook may have waited
    if not within(playerId, point.coords, point.radius or 2.0) then
        return notify(playerId, "too_far")
    end

    local s = { kind = kind, index = index, def = def, coords = point.coords, radius = point.radius or 2.0 }
    sessions[playerId] = s

    local list = listFor(player, s)
    if sessions[playerId] == s then
        TriggerClientEvent("raven_garage:opened", playerId, kind, index, list, optionsFor(player, s), os.time())
    end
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
            if #(coords[i] - point) <= (Config.SpawnSafeRadius or 3.0) then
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

local function spawnFor(playerId, player, s, row, kind, price, reason)
    local def = s.def
    local place = def.name
    if not freeSpot(def.spawns) then
        notify(playerId, "blocked")
        return false
    end
    if not stillAllowed(playerId, s, "WillSpawn", kind, row.plate, def) then
        return false
    end
    --@ Looked up again, the hook may have waited
    local spot = freeSpot(def.spawns)
    if not spot or (kind == "pound" and driven(row.plate)) then
        notify(playerId, spot and "in_use" or "blocked")
        return false
    end
    if not charge(player, price, reason, def.account) then
        return false
    end

    Vehicles.despawn(row.plate)

    local wasStored, wasPound = row.stored, row.pound
    row.stored, row.pound = false, nil

    local ok, netId = pcall(Config.FrameworkSpawnVehicle, row.props.model, spot.xyz, spot.w, row.props, Config.SpawnTypes[row.type])
    local entity = ok and netId and NetworkGetEntityFromNetworkId(netId) or 0

    if entity == 0 or not DoesEntityExist(entity) then
        row.stored, row.pound = wasStored, wasPound
        refund(player, price, "Refund: " .. reason, def.account)
        notify(playerId, "spawn_failed")
        return false
    end

    Vehicles.issue(entity, row.plate)
    Entity(entity).state:set("owner", player.identifier, false)
    Entity(entity).state:set("plate", row.plate, false)
    row.props.vtype = GetVehicleType(entity)
    row.props.issued = true
    local fields = { "stored", "pound", "props" }
    if row.group then
        Groups.hold(row, player, fields)
    end
    Vehicles.save(row, fields)
    local spawnedModel = GetEntityModel(entity)
    if not Vehicles.sameModel(spawnedModel, row.props.model) then
        noteRefused(row, playerId, player, "spawn_model", spawnedModel)
    end
    local renter = (row.group or row.renter == player.identifier) and player.identifier or nil
    local where = History.place(place, row.props, spot.xyz)
    if row.group then
        Groups.held(row, "out", { identifier = player.identifier, by = row.holderName, from = kind, place = def.label or place, price = price })
    end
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
    RavenHooks.run("OnSpawned", playerId, row.plate, entity, kind, def)
    return true
end

local function repairProps(props)
    props.bodyHealth, props.engineHealth, props.tankHealth, props.dirtLevel = 1000.0, 1000.0, 1000.0, 0.0
    props.doorsBroken, props.windowsBroken, props.tyreBurst = {}, {}, {}
    local tyres = {}
    for i, tyre in ipairs(Rules.tyresOf(props)) do
        tyres[i] = { t = tyre.t, w = tyre.w, s = "ok", h = 1000 }
    end
    props.tyres = tyres
end

local garageActions = {}

function garageActions.spawn(playerId, player, s, row, opts)
    if row.pound or not row.stored then
        return notify(playerId, "not_stored")
    end
    local price = opts.spawn
    if row.parking ~= s.def.name then
        if opts.transfer == nil or (Config.NoTransferFrom or {})[row.parking] then
            return notify(playerId, "not_here")
        end
        price = (price or 0) + opts.transfer
    end
    local from = row.parking
    if spawnFor(playerId, player, s, row, "garage", price, "Garage " .. s.def.name) then
        close(playerId, true)
        log("Garage spawn", ("%s [%d] took %s out of %s%s"):format(player.name(), playerId, row.plate, s.def.name,
            from ~= s.def.name and (" (parked in " .. tostring(from) .. ")") or ""), playerId, row.plate)
    end
end

function garageActions.repair(playerId, player, s, row, opts)
    if not row.stored or row.parking ~= s.def.name then
        return notify(playerId, "not_here")
    end
    if not stillAllowed(playerId, s, "WillService", "repair", row.plate, s.def) or not charge(player, opts.repair, "Garage repair", s.def.account) then
        return
    end
    repairProps(row.props)
    Vehicles.save(row, { "props" })
    notify(playerId, "repaired", "success")
    RavenHooks.run("OnService", playerId, "repair", row.plate, s.def)
end

function garageActions.refuel(playerId, player, s, row, opts)
    if not row.stored or row.parking ~= s.def.name then
        return notify(playerId, "not_here")
    end
    if not stillAllowed(playerId, s, "WillService", "refuel", row.plate, s.def) or not charge(player, opts.refuel, "Garage refuel", s.def.account) then
        return
    end
    row.props.fuelLevel = 100.0
    Vehicles.save(row, { "props" })
    notify(playerId, "refueled", "success")
    RavenHooks.run("OnService", playerId, "refuel", row.plate, s.def)
end

function garageActions.rename(playerId, player, s, row, opts, value)
    local name = Rules.cleanName(value)
    if name == row.name then
        return
    end
    if not stillAllowed(playerId, s, "WillService", "rename", row.plate, s.def) or not charge(player, opts.rename, "Garage rename", s.def.account) then
        return
    end
    local before = row.name
    row.name = name
    if not Vehicles.save(row, { "name" }) then
        row.name = before
        refund(player, opts.rename, "Refund: garage rename", s.def.account)
        return notify(playerId, "spawn_failed")
    end
    History.add(row, "name", { prev = before, by = playerId, price = opts.rename })
    notify(playerId, "renamed", "success")
    RavenHooks.run("OnService", playerId, "rename", row.plate, s.def)
end

function garageActions.trunk(playerId, player, s, row, opts)
    if not row.stored or row.parking ~= s.def.name then
        return notify(playerId, "not_here")
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return notify(playerId, "guarded")
    end
    local shell = Expiry.isShell(row)
    local price = shell and 0 or opts.trunk
    if not stillAllowed(playerId, s, "WillOpenTrunk", row.plate, s.def) or not charge(player, price, "Garage trunk", s.def.account) then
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
        return refund(player, price, "Refund: garage trunk", s.def.account)
    end
    RavenHooks.run("OnTrunkOpened", playerId, row.plate, s.def)
end

function garageActions.rent(playerId, player, s, row, opts, value)
    Rentals.offer(playerId, player, s.def.name, row, value)
end

local RENTER_ACTIONS <const> = { spawn = true, repair = true, refuel = true, retrieve = true, retrieve_repair = true, send = true }

local function refusal(row, role, action)
    if role == "group" then
        if Expiry.isShell(row) then
            return "expired_cannot"
        end
        return not RENTER_ACTIONS[action] and "group_cannot" or nil
    end
    if Expiry.isShell(row) then
        return action ~= "trunk" and "expired_cannot" or nil
    end
    if role == "owner" and row.renter then
        return "rented_out", ExpireDate(row.rentUntil or os.time())
    end
    if role == "renter" and not RENTER_ACTIONS[action] then
        return "renter_cannot"
    end
    if role == "renter" and not (row.rentUntil and row.rentUntil > os.time()) then
        return "renter_cannot"
    end
    return nil
end

local function retrieve(playerId, player, s, row, opts, withRepair)
    if row.stored and not row.pound then
        return notify(playerId, "not_stored")
    end

    if Groups.heldByOther(row, player.identifier) then
        return notify(playerId, "group_held", "error", row.holderName or "?")
    end
    if driven(row.plate) then
        return notify(playerId, "in_use")
    end

    local price = opts.retrieve or 0
    if row.pound and Config.FreePounds[row.pound] then
        price = 0
    end
    if withRepair then
        price = price + opts.retrieve_repair
    end

    local money = player.money(s.def.account or Config.Account)
    if price and price > 0 and (not money or money < price) then
        return notify(playerId, "no_money", "error", Config.FrameworkMoneyText(price))
    end
    if not freeSpot(s.def.spawns) then
        return notify(playerId, "blocked")
    end

    local condition = s.def.condition
    local before = (withRepair or condition) and json.encode(row.props) or nil
    if withRepair then
        repairProps(row.props)
    end
    Rules.atLeast(row.props, condition)

    if spawnFor(playerId, player, s, row, "pound", price, "Pound " .. s.def.name) then
        if before then
            Vehicles.save(row, { "props" })
        end
        close(playerId, true)
        log("Pound", ("%s [%d] collected %s from %s for $%d%s"):format(player.name(), playerId, row.plate, s.def.name, price, withRepair and " with repair" or ""), playerId, row.plate)
    elseif before then
        row.props = json.decode(before)
    end
end

local function sendTo(playerId, player, s, row, opts, value)
    if row.stored and not row.pound then
        return notify(playerId, "not_stored")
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

    if Groups.heldByOther(row, player.identifier) then
        return notify(playerId, "group_held", "error", row.holderName or "?")
    end
    if driven(row.plate) then
        return notify(playerId, "in_use")
    end

    local price = ((row.pound and Config.FreePounds[row.pound]) and 0 or (opts.retrieve or 0)) + target.fee
    if not stillAllowed(playerId, s, "WillSend", row.plate, target.name, s.def) then
        return
    end
    if driven(row.plate) then
        return notify(playerId, "in_use")
    end
    if not charge(player, price, "Pound send " .. s.def.name, s.def.account) then
        return
    end

    local was = { row.stored, row.parking, row.pound }
    local before = s.def.condition and json.encode(row.props)
    row.stored, row.parking, row.pound = true, target.name, nil
    Rules.atLeast(row.props, s.def.condition)
    local fields, undo = { "stored", "parking", "pound", before and "props" or nil }, nil
    if row.group then
        fields, undo = Groups.hold(row, nil, fields)
    end
    if not Vehicles.save(row, fields) then
        row.stored, row.parking, row.pound = was[1], was[2], was[3]
        if undo then
            undo()
        end
        row.props = before and json.decode(before) or row.props
        refund(player, price, "Refund: pound send", s.def.account)
        return notify(playerId, "spawn_failed")
    end
    Vehicles.despawn(row.plate)
    History.add(row, "pound_send", {
        by = playerId, other = (row.group or row.renter == player.identifier) and player.identifier or nil, price = price,
        prev = was[3] or s.def.name, detail = History.place(target.name, row.props, nil),
    })
    if row.group then
        Groups.held(row, "in", { identifier = player.identifier, by = player.name(), from = "pound", place = garageLabels[target.name], price = price })
    end

    notify(playerId, "sent", "success", garageLabels[target.name] or target.name)
    TriggerClientEvent("raven_garage:parked", playerId, row.plate, garageIndex[target.name], true)
    RavenHooks.run("OnSent", playerId, row.plate, target.name, s.def)
    log("Pound send", ("%s [%d] sent %s from %s to %s for $%d"):format(player.name(), playerId, row.plate, s.def.name, target.name, price), playerId, row.plate)
end

local poundActions = {
    send = sendTo,
    retrieve = function(playerId, player, s, row, opts)
        return retrieve(playerId, player, s, row, opts, false)
    end,
    retrieve_repair = function(playerId, player, s, row, opts)
        return retrieve(playerId, player, s, row, opts, true)
    end,
}

RegisterNetEvent("raven_garage:action", function(action, plate, value)
    local playerId = source
    local s = sessions[playerId]
    if not s or limited(playerId, "action", 3, 600) then
        return
    end

    local player = Config.FrameworkPlayer(playerId)
    plate = Vehicles.plate(plate)
    if not player or not plate or type(action) ~= "string" then
        return
    end

    if not within(playerId, s.coords, s.radius) or GetVehiclePedIsIn(GetPlayerPed(playerId), false) ~= 0 then
        close(playerId, true)
        return notify(playerId, "too_far")
    end
    if not entitled(player, s.def) then
        close(playerId, true)
        return notify(playerId, "no_access")
    end

    --@ The Price hook may wait, so it is asked before the vehicle is checked and held
    local opts = optionsFor(player, s)
    if sessions[playerId] ~= s then
        return
    end

    local row, role, why = Groups.find(player.identifier, plate)
    if sessions[playerId] ~= s then
        return
    end
    if not row or row.type ~= s.def.type then
        return notify(playerId, not row and why or "not_owner")
    end
    if role == "group" then
        local group = row.group
        local may, text = Groups.may(player.identifier, row)
        if sessions[playerId] ~= s then
            return
        end
        if not may or row.group ~= group then
            return notify(playerId, not may and text or "group_no_right")
        end
    end
    if busy[plate] then
        return
    end
    local refused, detail = refusal(row, role, action)
    if refused then
        return notify(playerId, refused, "error", detail)
    end

    local handler
    local shellTrunk = action == "trunk" and s.kind == "garage" and Expiry.isShell(row) and GetResourceState("raven_trunk") == "started"
    if opts[action] ~= nil or shellTrunk then
        handler = (s.kind == "pound" and poundActions or garageActions)[action]
    end
    if not handler then
        return
    end

    busy[plate] = true
    local ok, err = pcall(handler, playerId, player, s, row, opts, value)
    busy[plate] = nil
    if not ok then
        Console.error("garages", "%s of %s by %s (id %s) failed: %s", action, plate, GetPlayerName(playerId), playerId, tostring(err))
    end

    if sessions[playerId] then
        push(playerId)
    end
end)

RegisterNetEvent("raven_garage:store", function(index, netId, condition)
    local playerId = source
    if limited(playerId, "store", 2, 1500) or math.type(index) ~= "integer" or math.type(netId) ~= "integer" then
        return
    end

    local def = Config.Stores[index]
    local player = Config.FrameworkPlayer(playerId)
    if not def or not player then
        return
    end
    if not entitled(player, def) or not RavenHooks.allow("CanUse", playerId, "store", def) then
        return notify(playerId, "no_access")
    end

    local entity = NetworkGetEntityFromNetworkId(netId)
    local ped = GetPlayerPed(playerId)
    if entity == 0 or not DoesEntityExist(entity) or GetPedInVehicleSeat(entity, -1) ~= ped then
        return
    end
    if #(GetEntityCoords(entity) - def.coords) > (def.radius or 4.0) + Config.DistanceSlack then
        return notify(playerId, "too_far")
    end

    local plate = Vehicles.plate(GetVehicleNumberPlateText(entity))
    local row, role, why
    if plate then
        row, role, why = Groups.find(player.identifier, plate)
        --@ Reading the vehicles of the group may have waited
        if not DoesEntityExist(entity) or GetPedInVehicleSeat(entity, -1) ~= ped then
            return
        end
    end
    if row and role == "owner" and row.renter then
        return notify(playerId, "rented_out", "error", ExpireDate(row.rentUntil or os.time()))
    end
    if row and role == "renter" and not (row.rentUntil and row.rentUntil > os.time()) then
        Rentals.finish(row.plate, "time")
        return notify(playerId, "not_owner")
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
        if def.deleteUnowned and (why == nil or why == "not_owner") then
            leave()
        else
            notify(playerId, why or "not_owner")
        end
        return
    end
    if row.type ~= def.type then
        return notify(playerId, "wrong_type")
    end
    if Groups.trunkBlocks(row) then
        return notify(playerId, "group_trunk")
    end
    if busy[plate] then
        return
    end
    if row.pound then
        return notify(playerId, "in_pound")
    end
    if row.stored then
        log("Garage copy", ("%s [%d] tried to store %s while it is already parked"):format(player.name(), playerId, plate), playerId, plate)
        noteRefused(row, playerId, player, "parked", GetEntityModel(entity))
        return notify(playerId, "not_owner")
    end
    if not Vehicles.isIssued(entity, plate) then
        if Vehicles.copyInWorld(plate, entity) then
            log("Garage copy", ("%s [%d] tried to store a second copy of %s"):format(player.name(), playerId, plate), playerId, plate)
            noteRefused(row, playerId, player, "copy", GetEntityModel(entity))
            return notify(playerId, "not_owner")
        end
        if row.props.issued then
            log("Garage copy", ("%s [%d] tried to store %s with a vehicle the garage did not spawn"):format(player.name(), playerId, plate), playerId, plate)
            if not (Watch and Watch.preexisting(entity)) then
                noteRefused(row, playerId, player, "not_issued", GetEntityModel(entity))
            end
            return notify(playerId, "use_pound")
        end
    end
    if not Vehicles.sameModel(GetEntityModel(entity), row.props.model) then
        log("Garage model mismatch", ("%s [%d] tried to store %s with a different model"):format(player.name(), playerId, plate), playerId, plate)
        noteRefused(row, playerId, player, "model", GetEntityModel(entity))
        return notify(playerId, "not_owner")
    end

    local price = math.max(0, math.floor(tonumber(def.price) or 0))
    busy[plate] = true
    local parkable = allowed(playerId, "WillStore", plate, entity, def, role == "owner")
        and ped ~= 0 and DoesEntityExist(entity) and GetPlayerPed(playerId) == ped and GetPedInVehicleSeat(entity, -1) == ped
        and #(GetEntityCoords(entity) - def.coords) <= (def.radius or 4.0) + Config.DistanceSlack
        and charge(player, price, "Garage store " .. def.garage, def.account)
    busy[plate] = nil
    if not parkable then
        return
    end

    condition = type(condition) == "table" and condition or {}
    local p = row.props
    p.bodyHealth = Rules.num(GetVehicleBodyHealth(entity), -4000, 1000) or p.bodyHealth
    p.engineHealth = Rules.num(GetVehicleEngineHealth(entity), -4000, 1000) or p.engineHealth
    p.tankHealth = Rules.num(GetVehiclePetrolTankHealth(entity), -1000, 1000) or p.tankHealth
    p.dirtLevel = Rules.num(GetVehicleDirtLevel(entity), 0, 15) or p.dirtLevel
    p.fuelLevel = Rules.num(condition.fuel, 0, 100) or p.fuelLevel
    p.doorsBroken = Rules.flags(condition.doors)
    p.windowsBroken = Rules.flags(condition.windows)
    p.tyres = Rules.cleanTyres(condition.tyres) or p.tyres
    p.tyreBurst = {}

    local model, vtype = GetEntityModel(entity), GetVehicleType(entity)
    p.vtype = vtype
    local wasParking = row.parking
    row.stored, row.parking, row.pound = true, def.garage, nil

    local fields, undo = { "props", "stored", "parking", "pound" }, nil
    if row.group then
        fields, undo = Groups.hold(row, nil, fields)
    end

    busy[plate] = true
    local saved = Vehicles.save(row, fields)
    busy[plate] = nil

    if not saved then
        row.stored, row.parking = false, wasParking
        if undo then
            undo()
        end
        refund(player, price, "Refund: garage store", def.account)
        return notify(playerId, "spawn_failed")
    end

    History.add(row, "in", {
        by = playerId, other = role ~= "owner" and player.identifier or nil, reason = def.auto and "auto" or "store",
        detail = History.place(def.garage, p, GetEntityCoords(entity)),
        prev = wasParking ~= def.garage and wasParking or nil,
    })
    leave()
    Vehicles.despawn(plate)
    if row.group then
        Groups.held(row, "in", { identifier = player.identifier, by = player.name(), from = "store", place = garageLabels[def.garage], price = price })
    end

    if def.link and not row.group and GetResourceState("raven_trunk") == "started" then
        exports.raven_trunk:link(playerId, plate, model, vtype)
    end

    notify(playerId, "stored", "success")
    TriggerClientEvent("raven_garage:parked", playerId, plate, garageIndex[def.garage])
    RavenHooks.run("OnStored", playerId, plate, def.garage, def, role == "owner")
    log("Garage store", ("%s [%d] stored %s in %s"):format(player.name(), playerId, plate, def.garage), playerId, plate)
end)

RegisterNetEvent("raven_garage:impound", function(netId)
    local playerId = source
    local cfg = Config.Impound
    if not cfg or limited(playerId, "impound", 2, 2000) or math.type(netId) ~= "integer" then
        return
    end

    local player = Config.FrameworkPlayer(playerId)
    if not player or not gradeOk(player, cfg.jobs) or not cfg.jobs then
        return notify(playerId, "no_access")
    elseif cfg.duty == true and player.job.onDuty == false then
        return notify(playerId, "off_duty")
    end

    local entity = NetworkGetEntityFromNetworkId(netId)
    if entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then
        return notify(playerId, "no_vehicle")
    end
    if not within(playerId, GetEntityCoords(entity), cfg.distance) then
        return notify(playerId, "too_far")
    end
    if GetPedInVehicleSeat(entity, -1) ~= 0 then
        return notify(playerId, "driver_inside")
    end

    local plate = Vehicles.plate(GetVehicleNumberPlateText(entity))
    if plate and busy[plate] then
        return
    end
    if not allowed(playerId, "WillImpound", plate, entity) then
        return
    end
    local row = plate and Vehicles.find(plate)
    if not DoesEntityExist(entity) or (row and busy[row.plate]) then
        return
    end
    --@ The hook may have waited, and someone may have got in or driven off
    if GetPedInVehicleSeat(entity, -1) ~= 0 then
        return notify(playerId, "driver_inside")
    end
    if not within(playerId, GetEntityCoords(entity), cfg.distance) then
        return notify(playerId, "too_far")
    end
    local copy = row and (row.stored or Expiry.isShell(row) or (row.props.issued and not Vehicles.isIssued(entity, plate)))
    if copy then
        log("Impound copy", ("%s [%d] impounded a copy of %s, the owner's car was left alone"):format(player.name(), playerId, plate), playerId, plate)
    elseif row then
        busy[row.plate] = true
        row.stored, row.pound = false, cfg.reason
        if Vehicles.save(row, { "stored", "pound" }) then
            History.add(row, "impound", { by = playerId, reason = cfg.reason })
            Groups.drop(row, "pound", { by = player.name(), reason = cfg.reason })
        end
        busy[row.plate] = nil
    end

    DeleteEntity(entity)
    if plate then
        Spawned[plate] = nil
    end

    notify(playerId, "impounded", "success")
    RavenHooks.run("OnImpounded", playerId, plate)
    log("Impound", ("%s [%d] impounded %s"):format(player.name(), playerId, plate or "?"), playerId, plate, row and not copy and row.owner or nil)
end)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    sessions[playerId] = nil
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

RegisterNetEvent(Config.EventRoute.playerDeath, function()
    if not Config.UseWhileDead then
        close(source, true)
    end
end)

AddEventHandler(Config.EventRoute.setJob, function(playerId)
    local s = sessions[playerId]
    local player = s and Config.FrameworkPlayer(playerId)
    if s and (not player or not entitled(player, s.def)) then
        close(playerId, true)
    end
end)
