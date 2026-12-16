local ESX = exports.es_extended:getSharedObject()

RavenPoints = {}

local points = {}
local drawn = {}
local active = nil
local blips = {}
local textShown = false
local STREAM_IN <const> = 60.0
local STREAM_OUT <const> = 70.0

RavenPoints.showText = function(text)
    ESX.TextUI(text)
end

RavenPoints.hideText = function()
    ESX.HideUI()
end

local function loadModel(model)
    local hash = type(model) == "number" and model or joaat(model)
    if not IsModelInCdimage(hash) then
        return nil
    end
    RequestModel(hash)
    local deadline = GetGameTimer() + 5000
    while not HasModelLoaded(hash) do
        if GetGameTimer() > deadline then
            return nil
        end
        Wait(25)
    end
    return hash
end

local function spawnObject(p)
    local cfg = p.object
    p.spawning = true
    CreateThread(function()
        local hash = loadModel(cfg.model)
        if hash and p.alive then
            local c = p.coords
            local ent = CreateObjectNoOffset(hash, c.x, c.y, c.z + (cfg.offset or 0.0), false, false, false)
            SetEntityHeading(ent, cfg.heading or 0.0)
            if cfg.ground then
                PlaceObjectOnGroundProperly(ent)
            end
            FreezeEntityPosition(ent, true)
            SetEntityCollision(ent, cfg.collision ~= false, cfg.collision ~= false)
            SetModelAsNoLongerNeeded(hash)
            p.entity = ent
        end
        p.spawning = false
    end)
end

local function despawnObject(p)
    if p.entity and DoesEntityExist(p.entity) then
        DeleteEntity(p.entity)
    end
    p.entity = nil
end

local function visible(p)
    return p.canSee == nil or p.canSee(p) == true
end

function RavenPoints.add(p)
    p.alive = true
    p.radius = p.radius or 1.5
    p.drawDistance = p.marker and p.marker.distance or 15.0
    points[#points + 1] = p
    return p
end

function RavenPoints.clear()
    for i = 1, #points do
        points[i].alive = false
        despawnObject(points[i])
    end
    for i = 1, #blips do
        RemoveBlip(blips[i])
    end
    points, drawn, blips, active = {}, {}, {}, nil
    if textShown then
        RavenPoints.hideText()
        textShown = false
    end
end

function RavenPoints.refreshBlips()
    for i = 1, #blips do
        RemoveBlip(blips[i])
    end
    blips = {}
    for i = 1, #points do
        local p = points[i]
        local b = p.blip
        if b and b.enable and visible(p) then
            local blip = AddBlipForCoord(p.coords.x, p.coords.y, p.coords.z)
            SetBlipSprite(blip, b.sprite or 357)
            SetBlipColour(blip, b.color or 0)
            SetBlipScale(blip, b.scale or 0.8)
            SetBlipDisplay(blip, 4)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentSubstringPlayerName(b.name or p.label or "")
            EndTextCommandSetBlipName(blip)
            blips[#blips + 1] = blip
        end
    end
end

function RavenPoints.active()
    return active
end

local function setActive(p)
    if p == active then
        return
    end
    active = p
    if p and p.onEnter then
        CreateThread(function()
            p.onEnter(p)
        end)
    end
    if p and p.text then
        RavenPoints.showText(p.text)
        textShown = true
    elseif textShown then
        RavenPoints.hideText()
        textShown = false
    end
end

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local inVehicle = IsPedInAnyVehicle(ped, false)
        local dead = IsEntityDead(ped)
        local best, bestDist = nil, nil
        local near, n = {}, 0

        for i = 1, #points do
            local p = points[i]
            local d = #(pos - p.coords)

            if p.object then
                if d <= STREAM_IN and not p.entity and not p.spawning then
                    spawnObject(p)
                elseif d > STREAM_OUT and p.entity then
                    despawnObject(p)
                end
            end

            if d <= p.drawDistance and not dead and (p.vehicle == nil or p.vehicle == inVehicle) and visible(p) then
                if p.marker and p.marker.enable ~= false then
                    n = n + 1
                    near[n] = p
                end
                if d <= p.radius and (not bestDist or d < bestDist) then
                    best, bestDist = p, d
                end
            end
        end

        drawn = near
        setActive(best)
        Wait((n > 0 or best) and 250 or 750)
    end
end)

CreateThread(function()
    while true do
        if #drawn == 0 then
            Wait(500)
        else
            for i = 1, #drawn do
                local p = drawn[i]
                local m = p.marker
                local col = p == active and (m.active or { 62, 199, 88, 150 }) or (m.idle or { 103, 177, 186, 150 })
                local size = m.size or p.radius * 2.0
                DrawMarker(m.sprite or 27, p.coords.x, p.coords.y, p.coords.z + (m.offset or -0.95), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                    size, size, m.height or 1.0, col[1], col[2], col[3], col[4], false, false, 2, m.rotate == true, nil, nil, false)
            end
            Wait(0)
        end
    end
end)

function RavenPoints.input(name, label, key, onPress)
    ESX.RegisterInput(name, label, "keyboard", key, function()
        local p = active
        if p and p.alive and not IsPauseMenuActive() then
            onPress(p)
        end
    end)
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        RavenPoints.clear()
    end
end)
