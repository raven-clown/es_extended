local ESX = exports.raven_core:getSharedObject()
local L = Config.Locale
local Access = Config.Access
local Cap = Config.Capacity

local store = RavenStorage.new({
    table = "raven_trunk",
    key = "plate",
    keySize = 12,
    event = "raven_trunk:update",
    flushInterval = Config.FlushInterval,
    idle = Config.IdleUnload,
    dropEmpty = true,
})

local baseRules = RavenStorage.rules(Config.Rules)
local block = RavenStorage.block(baseRules)
local sessions = {}
local users = {}
local links = {}
local owners = {}

local function modelKey(model)
    if type(model) == "string" then
        model = joaat(model)
    end
    model = math.tointeger(model)
    return model and model & 0xFFFFFFFF or nil
end

local modelCaps = {}
for model, size in pairs(Cap.models or {}) do
    local key = modelKey(model)
    if key then
        modelCaps[key] = size
    end
end

local plateCaps = {}
for plate, size in pairs(Cap.plates or {}) do
    plateCaps[string.upper(ESX.Math.Trim(plate))] = size
end

local function normalize(plate)
    if type(plate) ~= "string" then
        return nil
    end
    plate = string.upper(ESX.Math.Trim(plate))
    if plate == "" or #plate > 12 then
        return nil
    end
    return plate
end

local function capacityOf(plate, model, vtype)
    local key = model and modelKey(model)
    return plateCaps[plate] or (key and modelCaps[key]) or (vtype and Cap.types[vtype]) or Cap.default
end

local function rulesWith(capacity)
    return setmetatable({ capacity = capacity, mode = Cap.mode, slots = Cap.slots }, { __index = baseRules })
end

local function ownerOf(plate)
    local now = GetGameTimer()
    local hit = owners[plate]
    if hit and now - hit.at < Config.OwnerCache then
        return hit.owner or nil
    end
    local ok, owner = pcall(Config.Hooks.GetOwner, plate)
    owner = ok and owner or nil
    owners[plate] = { owner = owner or false, at = now }
    return owner
end

local function notify(playerId, text)
    TriggerClientEvent("esx:showNotification", playerId, text, "error")
end

local function log(title, message)
    RavenStorage.log(Config.LogName, title, message)
end

local function locked(entity)
    return GetVehicleDoorLockStatus(entity) >= 2
end

local function accessVia(xPlayer, entity, plate)
    local owner = ownerOf(plate)
    if Access.owner and owner and owner == xPlayer.identifier then
        return "owner", owner
    end
    if Access.admin and xPlayer.isAdmin() then
        return "admin", owner
    end
    if not owner and not Access.unowned then
        return nil, owner
    end
    local rule = Access.jobs and Access.jobs[xPlayer.job.name]
    if rule == "locked" then
        return "job", owner
    end
    if not locked(entity) and (Access.unlocked or rule == "unlocked") then
        return "unlocked", owner
    end
    return nil, owner
end

local function stillAllowed(xPlayer, s)
    if s.via == "owner" or s.via == "remote" then
        return true
    end
    if s.via == "admin" then
        return xPlayer.isAdmin()
    end
    if s.via == "job" then
        return Access.jobs and Access.jobs[xPlayer.job.name] == "locked"
    end
    local rule = Access.jobs and Access.jobs[xPlayer.job.name]
    return not locked(s.entity) and (Access.unlocked or rule == "unlocked")
end

local function nearEnough(playerId, s)
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return false, "too_far"
    end
    if s.entity then
        if not DoesEntityExist(s.entity) then
            return false, "gone"
        end
        return #(GetEntityCoords(ped) - GetEntityCoords(s.entity)) <= Config.ServerDistance, "too_far"
    end
    if s.coords then
        return #(GetEntityCoords(ped) - s.coords) <= s.radius, "too_far"
    end
    return true
end

local function title(s)
    local cap = store:capacityText(s.plate, s.rules)
    local text = L.title:format(s.plate)
    return cap and (text .. "  " .. cap) or text
end

local function refresh(plate)
    for _, s in pairs(sessions) do
        if s.plate == plate then
            return store:broadcast(plate, title(s))
        end
    end
end

local function release(playerId, s)
    sessions[playerId] = nil
    if users[s.plate] == playerId then
        users[s.plate] = nil
    end
    store:unwatch(s.plate, playerId)
end

local function close(playerId, reason)
    local s = sessions[playerId]
    if not s then
        return
    end
    release(playerId, s)
    TriggerClientEvent("raven_trunk:closed", playerId, reason and L[reason] or nil)
end

local function begin(playerId, xPlayer, s)
    if Config.OneUser and users[s.plate] and users[s.plate] ~= playerId then
        notify(playerId, L.busy)
        return false
    end
    if Config.Hooks.CanOpen(playerId, s.plate, s.owner, s.via) == false then
        notify(playerId, L.no_access)
        return false
    end
    if not store:load(s.plate) then
        notify(playerId, L.unavailable)
        return false
    end

    sessions[playerId] = s
    users[s.plate] = playerId
    store:watch(s.plate, playerId)

    TriggerClientEvent("raven_trunk:opened", playerId, s.plate, store:compact(s.plate), block, title(s), s.netId)
    log("Trunk open", ("%s [%d] opened trunk %s (%s)"):format(xPlayer.getName(), playerId, s.plate, s.via))
    return true
end

RegisterNetEvent("raven_trunk:open", function(netId)
    local playerId = source
    if RavenStorage.limited(playerId, "open", 3, 1000) or math.type(netId) ~= "integer" then
        return
    end

    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then
        return
    end

    close(playerId)

    local entity = NetworkGetEntityFromNetworkId(netId)
    if entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then
        return notify(playerId, L.no_vehicle)
    end

    local ped = GetPlayerPed(playerId)
    if GetVehiclePedIsIn(ped, false) ~= 0 or GetEntityRoutingBucket(entity) ~= GetPlayerRoutingBucket(playerId) then
        return notify(playerId, L.no_vehicle)
    end
    if #(GetEntityCoords(ped) - GetEntityCoords(entity)) > Config.ServerDistance then
        return notify(playerId, L.too_far)
    end

    local plate = normalize(GetVehicleNumberPlateText(entity))
    if not plate then
        return notify(playerId, L.no_trunk)
    end

    local capacity = capacityOf(plate, GetEntityModel(entity), GetVehicleType(entity))
    if not capacity or capacity <= 0 then
        return notify(playerId, L.no_trunk)
    end

    local via, owner = accessVia(xPlayer, entity, plate)
    if not via then
        return notify(playerId, L.no_access)
    end
    if via ~= "owner" and owner and Config.Hooks.IsReal(entity, plate) == false then
        log("Trunk copy", ("%s [%d] tried to open trunk %s through a vehicle the garage did not spawn"):format(xPlayer.getName(), playerId, plate))
        return notify(playerId, L.no_access)
    end

    begin(playerId, xPlayer, {
        plate = plate,
        entity = entity,
        netId = netId,
        via = via,
        owner = owner,
        rules = rulesWith(capacity),
    })
end)

RegisterNetEvent("raven_trunk:close", function()
    close(source)
end)

RegisterNetEvent("raven_trunk:action", function(act, kind, name, amount)
    local playerId = source
    local s = sessions[playerId]
    if not s or RavenStorage.limited(playerId, "action", 6, 150) then
        return
    end

    local xPlayer = ESX.GetPlayerFromId(playerId, RavenStorage.MOVE_FIELDS)
    if not xPlayer then
        return close(playerId)
    end

    local near, why = nearEnough(playerId, s)
    if not near then
        return close(playerId, why)
    end
    if not stillAllowed(xPlayer, s) then
        return close(playerId, "no_access")
    end

    local ok, err, moved = store:move(xPlayer, s.plate, act, kind, name, amount, s.rules, "Trunk " .. s.plate)
    if not ok then
        if err then
            notify(playerId, L[err] or err)
        end
        return
    end

    Config.Hooks.OnMove(playerId, s.plate, act, kind, name, moved)
    store:broadcast(s.plate, title(s))
    TriggerEvent("raven_trunk:moved", playerId, s.plate, act, kind, name, moved)

    log("Trunk " .. act, ("%s [%d] %s %s x%s %s trunk %s"):format(
        xPlayer.getName(), playerId, act == "put" and "put" or "took", name, tostring(moved),
        act == "put" and "into" or "from", s.plate))
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    local s = sessions[playerId]
    if s then
        release(playerId, s)
    end
    links[playerId] = nil
end)

RegisterNetEvent("esx:onPlayerDeath", function()
    close(source)
end)

AddEventHandler("esx:playerLogout", function(playerId)
    playerId = tonumber(playerId)
    if playerId then
        close(playerId)
        links[playerId] = nil
    end
end)

local CHECK_FIELDS <const> = { "job", "isAdmin" }

local function recheck(playerId)
    local s = sessions[playerId]
    if not s then
        return
    end
    local xPlayer = ESX.GetPlayerFromId(playerId, CHECK_FIELDS)
    if not xPlayer then
        return close(playerId)
    end
    local near, why = nearEnough(playerId, s)
    if not near then
        return close(playerId, why)
    end
    if not stillAllowed(xPlayer, s) then
        return close(playerId, "no_access")
    end
    local ok, allowed = pcall(Config.Hooks.CanOpen, playerId, s.plate, s.owner, s.via)
    if not ok or allowed == false then
        close(playerId, "no_access")
    end
end

AddEventHandler("esx:setJob", recheck)
AddEventHandler("esx:setGroup", recheck)

CreateThread(function()
    while true do
        Wait(1000)
        local ids = {}
        for playerId in pairs(sessions) do
            ids[#ids + 1] = playerId
        end
        for i = 1, #ids do
            recheck(ids[i])
        end
        local now = GetGameTimer()
        for plate, hit in pairs(owners) do
            if now - hit.at > Config.OwnerCache then
                owners[plate] = nil
            end
        end
    end
end)

local function fitOnPlayer(xPlayer, name, count)
    local item = RavenStorage.item(name)
    if not item then
        return 0
    end
    local fit = count
    if item.weight and item.weight > 0 then
        fit = math.min(fit, math.floor((xPlayer.getMaxWeight() - xPlayer.getWeight()) / item.weight))
    end
    if item.limit and item.limit >= 0 then
        local owned = xPlayer.getInventoryItem(name)
        fit = math.min(fit, item.limit - (owned and owned.count or 0))
    end
    return math.max(0, fit)
end

local function storeLinked(playerId, name, count)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    count = RavenStorage.toAmount(count)
    if not xPlayer or not count or not RavenStorage.validName(name) or not RavenStorage.item(name) then
        return 0, 0
    end

    local toTrunk = 0
    local link = links[playerId]
    if link and (link.identifier ~= xPlayer.identifier or ownerOf(link.plate) ~= xPlayer.identifier) then
        links[playerId], link = nil, nil
    end
    if link and RavenStorage.allowed(baseRules, "items", name) and Config.Hooks.CanStore(xPlayer, link.plate, name, count) ~= false then
        local data = store:load(link.plate)
        if data then
            local free = link.rules.capacity - store:used(data, Cap.mode)
            local per = 1
            if Cap.mode == "weight" then
                per = RavenStorage.item(name).weight or 0
            end
            toTrunk = per > 0 and math.min(count, math.max(0, math.floor(free / per + 1e-9))) or count
            if toTrunk > 0 and not store:fits(link.plate, name, toTrunk, link.rules) then
                toTrunk = toTrunk - 1
                if toTrunk > 0 and not store:fits(link.plate, name, toTrunk, link.rules) then
                    toTrunk = 0
                end
            end
            if toTrunk > 0 then
                store:add(link.plate, "items", name, toTrunk)
                store:broadcast(link.plate, title(link))
            end
        end
    end

    local given = fitOnPlayer(xPlayer, name, count - toTrunk)
    if given > 0 and not xPlayer.addInventoryItem(name, given) then
        given = 0
    end

    if count - toTrunk - given > 0 then
        TriggerEvent("raven_trunk:overflow", playerId, name, count - toTrunk - given)
    end

    return toTrunk, given
end

local function link(playerId, plate, model, vtype)
    playerId, plate = tonumber(playerId), normalize(plate)
    if not playerId or not plate then
        return false
    end
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local capacity = capacityOf(plate, model, vtype)
    if not xPlayer or not capacity or capacity <= 0 then
        return false
    end
    links[playerId] = { plate = plate, identifier = xPlayer.identifier, rules = rulesWith(capacity) }
    return true
end

exports("link", link)

exports("unlink", function(playerId)
    links[tonumber(playerId)] = nil
end)

exports("getLink", function(playerId)
    local l = links[tonumber(playerId)]
    return l and l.plate or nil
end)

exports("store", function(playerId, name, count)
    return storeLinked(tonumber(playerId), name, count)
end)

exports("openRemote", function(playerId, plate, opts)
    playerId, plate, opts = tonumber(playerId), normalize(plate), opts or {}
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId)
    if not xPlayer or not plate then
        return false
    end
    close(playerId)
    local capacity = capacityOf(plate, opts.model, opts.type)
    if not capacity or capacity <= 0 then
        notify(playerId, L.no_trunk)
        return false
    end
    local rules = rulesWith(capacity)
    if opts.takeOnly then
        rules = setmetatable({ canPut = false }, { __index = rules })
    end
    return begin(playerId, xPlayer, {
        plate = plate,
        via = "remote",
        coords = opts.coords,
        radius = opts.radius or 5.0,
        rules = rules,
        takeOnly = opts.takeOnly == true,
    })
end)

exports("usage", function(list)
    local out, plates, caps = {}, {}, {}
    if type(list) ~= "table" then
        return out
    end
    for _, v in ipairs(list) do
        local plate = type(v) == "table" and normalize(v.plate)
        if plate then
            local capacity = capacityOf(plate, v.model, v.type) or 0
            caps[plate] = capacity
            if capacity > 0 then
                plates[#plates + 1] = plate
            end
        end
    end
    local loaded = store:loadMany(plates)
    for plate, capacity in pairs(caps) do
        local data = loaded[plate]
        out[plate] = {
            capacity = capacity,
            used = data and store:used(data, Cap.mode) or 0,
            mode = Cap.mode,
        }
    end
    return out
end)

exports("close", function(playerId)
    close(tonumber(playerId))
end)

exports("getTrunk", function(plate)
    plate = normalize(plate)
    local data = plate and store:load(plate)
    if not data then
        return nil
    end
    return json.decode(json.encode({ items = data.items, accounts = data.accounts, weapons = data.weapons }))
end)

exports("addItem", function(plate, kind, name, amount, extra)
    plate, amount = normalize(plate), RavenStorage.toAmount(amount)
    if not plate or not amount or not RavenStorage.validName(name) or not store:add(plate, kind, name, amount, extra) then
        return false
    end
    refresh(plate)
    return true
end)

exports("removeItem", function(plate, kind, name, amount)
    plate, amount = normalize(plate), RavenStorage.toAmount(amount)
    if not plate or not amount or not RavenStorage.validName(name) or not store:remove(plate, kind, name, amount) then
        return false
    end
    refresh(plate)
    return true
end)

exports("purge", function(kind, name, dry)
    local res = store:purge(kind, name, dry == true, refresh)
    if res and not dry and res.stores > 0 then
        log("Trunk purge", ("%s x%d taken out of %d trunks by %s"):format(tostring(name), res.total, res.stores, GetInvokingResource() or "?"))
    end
    return res
end)

exports("isEmpty", function(plate)
    plate = normalize(plate)
    local data = plate and store:load(plate)
    if not data then
        return nil
    end
    return next(data.items) == nil and next(data.accounts) == nil and next(data.weapons) == nil
end)

local function detach(plate)
    for playerId, s in pairs(sessions) do
        if s.plate == plate then
            close(playerId)
        end
    end
    for playerId, l in pairs(links) do
        if l.plate == plate then
            links[playerId] = nil
        end
    end
end

exports("takeAll", function(plate)
    plate = normalize(plate)
    local data = plate and store:load(plate)
    if not data then
        return nil
    end
    detach(plate)
    local out = json.decode(json.encode({ items = data.items, accounts = data.accounts, weapons = data.weapons }))
    if store:wipe(plate) == false then
        return nil
    end
    return out
end)

exports("wipe", function(plate)
    plate = normalize(plate)
    if not plate then
        return false
    end
    detach(plate)
    return store:wipe(plate) ~= false
end)

exports("movePlate", function(oldPlate, newPlate)
    oldPlate, newPlate = normalize(oldPlate), normalize(newPlate)
    if not oldPlate or not newPlate then
        return false
    end
    owners[oldPlate], owners[newPlate] = nil, nil
    for playerId, s in pairs(sessions) do
        if s.plate == oldPlate or s.plate == newPlate then
            close(playerId)
        end
    end
    for _, l in pairs(links) do
        if l.plate == oldPlate then
            l.plate = newPlate
        end
    end
    return store:rename(oldPlate, newPlate)
end)

exports("forgetOwner", function(plate)
    plate = normalize(plate)
    if not plate then
        return
    end
    owners[plate] = nil
    for playerId, s in pairs(sessions) do
        if s.plate == plate and s.via ~= "admin" then
            close(playerId, "no_access")
        end
    end
    for playerId, l in pairs(links) do
        if l.plate == plate then
            links[playerId] = nil
        end
    end
end)

local function flush()
    return store:flush()
end

exports("flush", flush)
exports("TrunkFlushAllNow", flush)
