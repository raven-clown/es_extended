local L = Config.Locale

local job = nil
--@ The groups of this player, the server sends them when a garage is for some groups only
local groups = {}
local uiOpen = false

RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
RavenPoints.entered = Config.Hooks.EnteredPoint
RavenPoints.exited = Config.Hooks.ExitedPoint

RavenPoints.whileDead = Config.UseWhileDead == true

RavenPoints.spawned = function(...)
    RavenHooks.run("PropSpawned", ...)
end

RavenPoints.removed = function(...)
    RavenHooks.run("PropRemoved", ...)
end

local notice = RavenNotice.new(L)

--@ Why a hook of config.functions.client.lua said no
local function refused(why)
    if why then
        Config.Hooks.Notify(L[why] or why, "error", L[why] and why or nil)
    end
end

RegisterNetEvent("raven_garage:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

local garageLabels = {}
for _, g in ipairs(Config.Garages) do
    garageLabels[g.name] = g.label
end

local function labelOf(name)
    return name and (garageLabels[name] or name) or nil
end

local function canSee(def)
    if def.groups ~= nil and not GroupRules.opens(def.groups, groups) then
        return false
    end
    if not def.jobs then
        return true
    end
    local min = job and def.jobs[job.name]
    return min ~= nil and job.grade >= min
end

local function objectFor(def, point)
    if not def.object or not def.object.model then
        return nil
    end
    return {
        model = def.object.model,
        heading = point.heading or def.object.heading,
        offset = def.object.offset,
        ground = def.object.ground,
        collision = def.object.collision,
    }
end

local function pedFor(def, point)
    if not def.ped or not def.ped.model then
        return nil
    end
    return {
        model = def.ped.model,
        heading = point.heading or def.ped.heading,
        offset = def.ped.offset,
        collision = def.ped.collision,
        animation = def.ped.animation,
    }
end

local TYRE_LAYOUT = {
    [2] = { 0, 4 },
    [4] = { 0, 1, 4, 5 },
    [6] = { 0, 1, 2, 3, 4, 5 },
}

local function tyreLayout(vehicle)
    local wheels = GetVehicleNumberOfWheels(vehicle)
    local layout = TYRE_LAYOUT[wheels]
    if layout then
        return layout
    end
    local order, out = { 0, 1, 4, 5, 2, 3 }, {}
    for i = 1, math.min(wheels, #order) do
        out[i] = order[i]
    end
    return out
end

local function tyreStates(vehicle)
    local out = {}
    for wheel, tyre in ipairs(tyreLayout(vehicle)) do
        local health = GetTyreHealth(vehicle, wheel - 1)
        local state = "ok"
        if IsVehicleTyreBurst(vehicle, tyre, true) then
            state = "rim"
        elseif IsVehicleTyreBurst(vehicle, tyre, false) then
            state = "flat"
        elseif health < 999.0 then
            state = "leak"
        end
        out[#out + 1] = { t = tyre, w = wheel - 1, s = state, h = math.floor(health) }
    end
    return out
end

local function condition(vehicle)
    local doors, windows = {}, {}
    for i = 0, 5 do
        if IsVehicleDoorDamaged(vehicle, i) then
            doors[tostring(i)] = true
        end
    end
    for i = 0, 7 do
        if not IsVehicleWindowIntact(vehicle, i) then
            windows[tostring(i)] = true
        end
    end
    return { fuel = RavenHooks.ask("GetFuel", GetVehicleFuelLevel(vehicle), vehicle), doors = doors, windows = windows, tyres = tyreStates(vehicle) }
end

local function applyTyres(vehicle, tyres)
    for _, tyre in ipairs(tyres or {}) do
        if tyre.s == "rim" then
            SetVehicleTyreBurst(vehicle, tyre.t, true, 1000.0)
        elseif tyre.s == "flat" then
            SetVehicleTyreBurst(vehicle, tyre.t, false, 1000.0)
        elseif tyre.s == "leak" then
            SetTyreHealth(vehicle, tyre.w, tyre.h + 0.0)
        end
    end
end

local function store(p)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle == 0 or GetPedInVehicleSeat(vehicle, -1) ~= ped or not NetworkGetEntityIsNetworked(vehicle) then
        return
    end
    local ok, why = RavenHooks.allow("WillStore", vehicle, (GetVehicleNumberPlateText(vehicle) or ""):match("^%s*(.-)%s*$"), Config.Stores[p.index])
    if not ok then
        return refused(why)
    end
    TriggerServerEvent("raven_garage:store", p.index, VehToNet(vehicle), condition(vehicle))
end

local function addPoints(list, kind, textKey)
    for index, def in ipairs(list) do
        for pointIndex, point in ipairs(def.points or {}) do
            RavenPoints.add({
                kind = kind,
                index = index,
                point = pointIndex,
                coords = point.coords,
                radius = point.radius or 2.0,
                marker = def.marker,
                blip = pointIndex == 1 and def.blip or nil,
                object = objectFor(def, point),
                ped = pedFor(def, point),
                title = def.title,
                vehicle = false,
                text = L[textKey]:format(def.label),
                canSee = function()
                    return canSee(def)
                end,
            })
        end
    end
end

local function build()
    RavenPoints.clear()
    addPoints(Config.Garages, "garage", "open_garage")
    addPoints(Config.Pounds, "pound", "open_pound")
    for index, def in ipairs(Config.Stores) do
        RavenPoints.add({
            kind = "store",
            index = index,
            coords = def.coords,
            radius = def.radius or 4.0,
            marker = def.marker,
            blip = def.blip,
            title = def.title,
            vehicle = true,
            text = not def.auto and L.store or nil,
            onEnter = def.auto and store or nil,
            canSee = function()
                return canSee(def)
            end,
        })
    end
    RavenPoints.refreshBlips()
end

RegisterNetEvent(Config.EventRoute.playerLoaded, function(character)
    job = Config.FrameworkJob(character and character.job)
    build()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(newJob)
    job = Config.FrameworkJob(newJob)
    RavenPoints.refreshBlips()
end)

RegisterNetEvent("raven_garage:groups", function(list)
    groups = type(list) == "table" and list or {}
    RavenPoints.refreshBlips()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        job = Config.FrameworkJob()
        build()
    end
end)

RavenPoints.input(Config.Interact.command, L.input, Config.Interact.key, function(p)
    if p.kind == "store" then
        if not Config.Stores[p.index].auto then
            store(p)
        end
        return
    end
    if uiOpen or RavenHooks.ask("Busy", false) then
        return
    end
    local ok, why = RavenHooks.allow("CanOpen", p.kind, (p.kind == "pound" and Config.Pounds or Config.Garages)[p.index])
    if not ok then
        return refused(why)
    end
    TriggerServerEvent("raven_garage:open", p.kind, p.index, p.point)
end)

local favorites = {}
do
    local ok, list = pcall(json.decode, GetResourceKvpString("favorites") or "[]")
    for _, plate in ipairs(ok and type(list) == "table" and list or {}) do
        if type(plate) == "string" then
            favorites[plate] = true
        end
    end
end

local function favoriteList()
    local out = {}
    for plate in pairs(favorites) do
        out[#out + 1] = plate
    end
    return out
end

RegisterNUICallback("favorite", function(data, cb)
    cb({ ok = true })
    if type(data) == "table" and type(data.plate) == "string" and #data.plate <= 12 then
        favorites[data.plate] = data.on == true or nil
        SetResourceKvp("favorites", json.encode(favoriteList()))
    end
end)

local SPECIAL_KINDS <const> = {
    jetski = { "seashark", "seashark2", "seashark3" },
    sub = { "submersible", "submersible2", "kosatka", "avisa" },
}

local kindByModel = {}
for kind, models in pairs(SPECIAL_KINDS) do
    for _, name in ipairs(models) do
        kindByModel[GetHashKey(name) & 0xFFFFFFFF] = kind
    end
end

local function decorate(list)
    for i = 1, #list do
        local v = list[i]
        local display = GetDisplayNameFromVehicleModel(v.model)
        local label = GetLabelText(display)
        v.display = display
        v.label = (label ~= "NULL" and label) or display
        local model = math.tointeger(tonumber(v.model))
        if model and IsModelInCdimage(model) then
            v.vclass = GetVehicleClassFromName(model)
            v.vkind = kindByModel[model & 0xFFFFFFFF]
        end
    end
    return list
end

local offerOpen = nil
local openKind, openDef = nil, nil

local function closeUi(tellServer)
    if not uiOpen then
        return
    end
    uiOpen = false
    SetNuiFocus(offerOpen ~= nil, offerOpen ~= nil)
    SendNUIMessage({ action = "close" })
    RavenHooks.run("Closed", openKind, openDef)
    if tellServer then
        TriggerServerEvent("raven_garage:close")
    end
end

local function vehiclesFrom(rows)
    local list = GarageWire.vehicle.unpackAll(rows)
    for i = 1, #list do
        list[i].type = openDef.type
        list[i].parking = labelOf(list[i].garage)
        list[i].fixed = (Config.NoTransferFrom or {})[list[i].garage] == true or nil
    end
    return decorate(list)
end

local function optionsFrom(options)
    for _, target in ipairs(options.send or {}) do
        target.label = labelOf(target.name)
    end
    return options
end

local function rentTerms()
    local r = Config.Rent
    return { enabled = r.enabled, maxHours = r.maxHours, maxPrice = r.maxPrice, fee = r.fee, feePercent = r.feePercent }
end

local function metaAt(now)
    return { now = now, warn = Config.Warn, rent = rentTerms() }
end

RegisterNetEvent("raven_garage:opened", function(kind, index, rows, options, now)
    openKind, openDef = kind, (kind == "pound" and Config.Pounds or Config.Garages)[index]
    if not openDef then
        return
    end
    uiOpen = true
    SendNUIMessage({
        action = "open",
        data = {
            kind = kind,
            title = openDef.label,
            vehicles = vehiclesFrom(rows),
            options = optionsFrom(options),
            meta = metaAt(now),
        },
        images = Config.Images,
        locale = L.UI,
        delay = Config.ActionDelay or 0,
        levels = Config.WarningLevel,
        look = Config.Look,
        favorites = favoriteList(),
    })
    SetNuiFocus(true, true)
    RavenHooks.run("Opened", kind, openDef)
end)

RegisterNetEvent("raven_garage:update", function(rows, options, now)
    if uiOpen then
        SendNUIMessage({ action = "update", vehicles = vehiclesFrom(rows), options = optionsFrom(options), meta = metaAt(now) })
    end
end)

local function keyImages()
    local path = Config.Images.path or "img/vehicles/"
    if not path:find("^nui://") and not path:find("^https?://") then
        path = ("nui://%s/html/%s"):format(GetCurrentResourceName(), path)
    end
    return { path = path, ext = Config.Images.ext or ".png" }
end

local function whyFrom(reason)
    return reason and (notice.read(table.unpack(reason, 1, 2))) or nil
end

--@ The key list goes on to the inventory of this player, with the labels and texts filled in
RegisterNetEvent("raven_garage:keyList", function(rows, now)
    local keys = GarageWire.key.unpackAll(rows)
    for i = 1, #keys do
        local key = keys[i]
        key.parking = labelOf(key.garage)
        key.giveWhy, key.rentWhy = whyFrom(key.giveWhy), whyFrom(key.rentWhy)
    end
    TriggerEvent("raven_inventory:keys", {
        keys = keys,
        now = now,
        images = keyImages(),
        rent = rentTerms(),
        transferFee = Config.Transfer.fee or 0,
    })
end)

RegisterNetEvent("raven_garage:keyInfo", function(info)
    info.rentGarage = labelOf(info.rentGarage)
    info.history = info.history and GarageWire.rental.unpackAll(info.history) or nil
    TriggerEvent("raven_inventory:keyInfo", info)
end)

RegisterNetEvent("raven_garage:rentOffered", function(offer)
    if type(offer) ~= "table" then
        return
    end
    offer.timeout = Config.Rent.timeout
    decorate({ offer })
    offerOpen = offer.id
    SendNUIMessage({ action = "offer", offer = offer, images = Config.Images, locale = L.UI, look = Config.Look })
    SetNuiFocus(true, true)
end)

RegisterNetEvent("raven_garage:rentClosed", function(id)
    if offerOpen ~= id then
        return
    end
    offerOpen = nil
    SendNUIMessage({ action = "offerClosed", id = id })
    if not uiOpen then
        SetNuiFocus(false, false)
    end
end)

RegisterNUICallback("rentAnswer", function(data, cb)
    cb({ ok = true })
    if type(data) ~= "table" or not offerOpen or data.id ~= offerOpen then
        return
    end
    offerOpen = nil
    TriggerServerEvent("raven_garage:rentAnswer", data.id, data.accept == true)
    if not uiOpen then
        SetNuiFocus(false, false)
    end
end)

RegisterNetEvent("raven_garage:changed", function()
    if uiOpen then
        TriggerServerEvent("raven_garage:refresh")
    end
end)

RegisterNetEvent("raven_garage:closed", function()
    closeUi(false)
end)

RegisterNUICallback("close", function(_, cb)
    cb({ ok = true })
    if uiOpen then
        uiOpen = false
        SetNuiFocus(offerOpen ~= nil, offerOpen ~= nil)
        TriggerServerEvent("raven_garage:close")
        RavenHooks.run("Closed", openKind, openDef)
    end
end)

RegisterNUICallback("action", function(data, cb)
    cb({ ok = true })
    if uiOpen and type(data) == "table" and type(data.action) == "string" and type(data.plate) == "string" then
        local value = data.value
        if type(value) == "table" then
            value = { target = tonumber(value.target), hours = tonumber(value.hours), price = tonumber(value.price) }
        elseif type(value) ~= "string" then
            value = nil
        end
        local ok, why = RavenHooks.allow("WillAction", openKind, data.action, data.plate, openDef)
        if not ok then
            refused(why)
            --@ The window waits for an answer after every action
            return TriggerServerEvent("raven_garage:refresh")
        end
        TriggerServerEvent("raven_garage:action", data.action, data.plate, value)
    end
end)

local function ghost(vehicle)
    if Config.GhostTime <= 0 then
        return
    end
    SetLocalPlayerAsGhost(true)
    SetEntityAlpha(vehicle, 180, false)
    SetTimeout(Config.GhostTime, function()
        SetLocalPlayerAsGhost(false)
        if DoesEntityExist(vehicle) then
            ResetEntityAlpha(vehicle)
        end
    end)
end

RegisterNetEvent("raven_garage:spawned", function(netId, fuel, tyres)
    closeUi(false)
    local deadline = GetGameTimer() + 5000
    while not NetworkDoesEntityExistWithNetworkId(netId) do
        if GetGameTimer() > deadline then
            return
        end
        Wait(50)
    end
    local vehicle = NetToVeh(netId)
    while NetworkGetEntityOwner(vehicle) ~= PlayerId() and GetGameTimer() < deadline do
        Wait(50)
    end
    applyTyres(vehicle, tyres)
    RavenHooks.run("OnSpawned", vehicle, fuel or 100.0, (GetVehicleNumberPlateText(vehicle) or ""):match("^%s*(.-)%s*$"))
    ghost(vehicle)
end)

--@ place is the number of the garage in Config.Garages
RegisterNetEvent("raven_garage:parked", function(plate, place, sent)
    local garage = Config.Garages[place] and Config.Garages[place].name
    RavenHooks.run(sent and "OnSent" or "OnStored", plate, garage)
end)

AddEventHandler(Config.EventRoute.playerDeath, function()
    if not Config.UseWhileDead then
        closeUi(true)
    end
end)

RegisterNetEvent(Config.EventRoute.playerLogout or "esx:onPlayerLogout", function()
    job, groups = nil, {}
    if offerOpen then
        SendNUIMessage({ action = "offerClosed", id = offerOpen })
        offerOpen = nil
        if not uiOpen then
            SetNuiFocus(false, false)
        end
    end
    closeUi(true)
    RavenPoints.clear()
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        SetLocalPlayerAsGhost(false)
        if uiOpen or offerOpen then
            SetNuiFocus(false, false)
        end
    end
end)

local impound = Config.Impound
if impound and impound.command and impound.command ~= "" then
    RegisterCommand(impound.command, function()
        if not canSee({ jobs = impound.jobs }) then
            return
        end
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
            return
        end
        local vehicle, distance = Config.FrameworkClosestVehicle(GetEntityCoords(ped))
        if not vehicle or distance > impound.distance or not NetworkGetEntityIsNetworked(vehicle) then
            return Config.Hooks.Notify(L.no_vehicle, "error", "no_vehicle")
        end
        TriggerServerEvent("raven_garage:impound", VehToNet(vehicle))
    end, false)
end
