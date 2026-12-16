local ESX = exports.es_extended:getSharedObject()
local L = Config.Locale

local job = nil
local uiOpen = false

if Config.Hooks.ShowText then
    RavenPoints.showText = Config.Hooks.ShowText
end
if Config.Hooks.HideText then
    RavenPoints.hideText = Config.Hooks.HideText
end

local function canSee(def)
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
    return { fuel = Config.Hooks.GetFuel(vehicle), doors = doors, windows = windows, tyres = tyreStates(vehicle) }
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

RegisterNetEvent("esx:playerLoaded", function(xPlayer)
    job = xPlayer and xPlayer.job or ESX.GetPlayerData().job
    build()
end)

RegisterNetEvent("esx:setJob", function(newJob)
    job = newJob
    RavenPoints.refreshBlips()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and ESX.IsPlayerLoaded() then
        job = ESX.GetPlayerData().job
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
    if uiOpen or exports.raven_inventory:isOpen() or Config.Hooks.CanOpen(p.kind) == false then
        return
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

local function closeUi(tellServer)
    if not uiOpen then
        return
    end
    uiOpen = false
    SetNuiFocus(offerOpen ~= nil, offerOpen ~= nil)
    SendNUIMessage({ action = "close" })
    if tellServer then
        TriggerServerEvent("raven_garage:close")
    end
end

RegisterNetEvent("raven_garage:opened", function(data)
    data.vehicles = decorate(data.vehicles or {})
    uiOpen = true
    SendNUIMessage({
        action = "open",
        data = data,
        images = Config.Images,
        locale = L.UI,
        delay = Config.ActionDelay or 0,
        favorites = favoriteList(),
    })
    SetNuiFocus(true, true)
end)

RegisterNetEvent("raven_garage:update", function(vehicles, options, meta)
    if uiOpen then
        SendNUIMessage({ action = "update", vehicles = decorate(vehicles or {}), options = options, meta = meta })
    end
end)

RegisterNetEvent("raven_garage:rentOffered", function(offer)
    if type(offer) ~= "table" then
        return
    end
    decorate({ offer })
    offerOpen = offer.id
    SendNUIMessage({ action = "offer", offer = offer, images = Config.Images, locale = L.UI })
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
    Config.Hooks.OnSpawned(vehicle, fuel or 100.0)
    ghost(vehicle)
end)

AddEventHandler("esx:onPlayerDeath", function()
    closeUi(true)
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
        local vehicle, distance = ESX.Game.GetClosestVehicle(GetEntityCoords(ped))
        if vehicle == -1 or not vehicle or distance > impound.distance or not NetworkGetEntityIsNetworked(vehicle) then
            return ESX.ShowNotification(L.no_vehicle, "error")
        end
        TriggerServerEvent("raven_garage:impound", VehToNet(vehicle))
    end, false)
end
