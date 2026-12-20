assert(RavenPointsRules, "load @raven_lib/shared/domain/points.lua before @raven_lib/points.lua")
assert(RavenPointsAdapter, "load @raven_lib/adapters/points.lua (or define RavenPointsAdapter) before @raven_lib/points.lua")

local Rules = RavenPointsRules
local Adapter = RavenPointsAdapter

RavenPoints = {}

local points = {}
local drawn = {}
local active = nil
local blips = {}
local textShown = false

RavenPoints.showText = function(text)
    Adapter.showText(text)
end

RavenPoints.hideText = function()
    Adapter.hideText()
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

local function stream(p, what)
    if what == "spawn" then
        spawnObject(p)
    else
        despawnObject(p)
    end
end

function RavenPoints.add(p)
    points[#points + 1] = Rules.prepare(p)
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
        if b and b.enable and Rules.visible(p) then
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
        local near, best = Rules.scan(points, function(p)
            return #(pos - p.coords)
        end, IsEntityDead(ped), IsPedInAnyVehicle(ped, false), stream)

        drawn = near
        setActive(best)
        Wait(Rules.nextWait(#near, best))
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
                local col = Rules.markerColor(p, active)
                local size = Rules.markerSize(p)
                DrawMarker(m.sprite or 27, p.coords.x, p.coords.y, p.coords.z + (m.offset or -0.95), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                    size, size, m.height or 1.0, col[1], col[2], col[3], col[4], false, false, 2, m.rotate == true, nil, nil, false)
            end
            Wait(0)
        end
    end
end)

function RavenPoints.input(name, label, key, onPress)
    Adapter.registerInput(name, label, key, function()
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
