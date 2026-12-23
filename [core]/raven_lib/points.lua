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

--@ A resource can replace these seven. p is the point: the table that was passed to RavenPoints.add
RavenPoints.showText = function(text, p)
    Adapter.showText(text, p)
end

RavenPoints.hideText = function(p)
    Adapter.hideText()
end

--@ true when the player begins to hold the key of a point with hold, false when it is over or they let go
RavenPoints.holding = function(on, p)
    Adapter.holding(on)
end

RavenPoints.entered = function(p)
end

RavenPoints.exited = function(p)
end

--@ kind is "object" or "ped", entity is what was placed at the point
RavenPoints.spawned = function(kind, entity, p)
end

RavenPoints.removed = function(kind, entity, p)
end

--@ true lets a dead player see and use the points
RavenPoints.whileDead = false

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

local function placeObject(p, cfg)
    local hash = loadModel(cfg.model)
    if not hash or not p.alive then
        return nil
    end
    local c = p.coords
    local ent = CreateObjectNoOffset(hash, c.x, c.y, c.z + (cfg.offset or 0.0), false, false, false)
    SetEntityHeading(ent, cfg.heading or 0.0)
    if cfg.ground then
        PlaceObjectOnGroundProperly(ent)
    end
    FreezeEntityPosition(ent, true)
    SetEntityCollision(ent, cfg.collision ~= false, cfg.collision ~= false)
    SetModelAsNoLongerNeeded(hash)
    return ent
end

local function playAnim(ped, anim)
    if type(anim) ~= "table" then
        return
    end
    if anim.scenario then
        return TaskStartScenarioInPlace(ped, anim.scenario, 0, true)
    end
    if not anim.dict or not anim.clip or not DoesAnimDictExist(anim.dict) then
        return
    end
    RequestAnimDict(anim.dict)
    local deadline = GetGameTimer() + 5000
    while not HasAnimDictLoaded(anim.dict) do
        if GetGameTimer() > deadline then
            return
        end
        Wait(25)
    end
    if DoesEntityExist(ped) then
        TaskPlayAnim(ped, anim.dict, anim.clip, 8.0, -8.0, -1, anim.flag or 1, 0.0, false, false, false)
    end
    RemoveAnimDict(anim.dict)
end

--@ anim is { dict, clip, flag } or { scenario }, like animation of a ped
RavenPoints.animate = playAnim

local function placePed(p, cfg)
    local hash = loadModel(cfg.model)
    if not hash or not p.alive then
        return nil
    end
    local c = p.coords
    local ped = CreatePed(4, hash, c.x, c.y, c.z + (cfg.offset or -1.0), cfg.heading or 0.0, false, false)
    SetModelAsNoLongerNeeded(hash)
    if ped == 0 then
        return nil
    end
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityCollision(ped, cfg.collision ~= false, cfg.collision ~= false)
    return ped
end

local function spawnObject(p)
    p.spawning = true
    CreateThread(function()
        local object = p.object and placeObject(p, p.object) or nil
        local ped = p.ped and p.alive and placePed(p, p.ped) or nil
        p.object_entity, p.ped_entity = object, ped
        p.entity = object or ped
        --@ A model that does not exist is not tried again every scan
        p.failed = not p.entity and p.alive or nil
        p.spawning = false
        if object then
            RavenPoints.spawned("object", object, p)
        end
        if ped then
            playAnim(ped, p.ped.animation)
            RavenPoints.spawned("ped", ped, p)
        end
        --@ The points were rebuilt while the models were loading
        if not p.alive then
            RavenPoints.despawn(p)
        end
    end)
end

local function despawnObject(p)
    for kind, entity in pairs({ object = p.object_entity or false, ped = p.ped_entity or false }) do
        if entity then
            local ok, err = pcall(RavenPoints.removed, kind, entity, p)
            if not ok then
                print(("^1[%s] points: %s^7"):format(GetCurrentResourceName(), tostring(err)))
            end
            if DoesEntityExist(entity) then
                DeleteEntity(entity)
            end
        end
    end
    p.entity, p.object_entity, p.ped_entity = nil, nil, nil
end

RavenPoints.despawn = despawnObject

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

local function run(fn, p)
    if fn then
        CreateThread(function()
            fn(p)
        end)
    end
end

--@ An error in a replaced text function is printed, the points keep working
local function text(fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok then
        print(("^1[%s] text UI: %s^7"):format(GetCurrentResourceName(), tostring(err)))
    end
end

local function setActive(p)
    if p == active then
        return
    end
    local left = active
    active = p
    --@ The text goes away before exited runs, so exited can put up a text of its own
    if textShown and not (p and p.text) then
        textShown = false
        text(RavenPoints.hideText, left)
    end
    if left then
        run(left.onExit, left)
        run(RavenPoints.exited, left)
    end
    if p then
        if p.text then
            textShown = true
            text(RavenPoints.showText, p.text, p)
        end
        run(p.onEnter, p)
        run(RavenPoints.entered, p)
    end
end

--@ Changes the text of a point, nil takes it away. The player who stands there sees it at once
function RavenPoints.retext(p, value)
    p.text = value
    if p ~= active then
        return
    end
    if value then
        textShown = true
        text(RavenPoints.showText, value, p)
    elseif textShown then
        textShown = false
        text(RavenPoints.hideText, p)
    end
end

local function without(list, p)
    for i = #list, 1, -1 do
        if list[i] == p then
            table.remove(list, i)
        end
    end
end

--@ Takes one point away with its prop and ped. Its blip goes with the next refreshBlips
function RavenPoints.remove(p)
    without(points, p)
    without(drawn, p)
    p.alive = false
    if p == active then
        setActive(nil)
    end
    despawnObject(p)
end

function RavenPoints.clear()
    setActive(nil)
    for i = 1, #points do
        points[i].alive = false
        despawnObject(points[i])
    end
    for i = 1, #blips do
        RemoveBlip(blips[i])
    end
    points, drawn, blips = {}, {}, {}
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

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local near, best = Rules.scan(points, function(p)
            return #(pos - p.coords)
        end, not RavenPoints.whileDead and IsEntityDead(ped), IsPedInAnyVehicle(ped, false), stream)

        drawn = near
        setActive(best)
        Wait(Rules.nextWait(#near, best))
    end
end)

local function drawTitle(p, col)
    local t = p.title
    SetDrawOrigin(p.coords.x, p.coords.y, p.coords.z + (t.offset or 0.85), 0)
    SetTextScale(0.0, t.scale or 0.35)
    SetTextFont(t.font or 4)
    SetTextCentre(true)
    SetTextColour(col[1], col[2], col[3], 255)
    if t.outline ~= false then
        SetTextOutline()
    end
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(t.text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

CreateThread(function()
    while true do
        if #drawn == 0 then
            Wait(500)
        else
            for i = 1, #drawn do
                local p = drawn[i]
                local m = p.marker
                if m and m.enable ~= false then
                    local col = Rules.markerColor(p, active)
                    local size = Rules.markerSize(p)
                    DrawMarker(m.sprite or 27, p.coords.x, p.coords.y, p.coords.z + (m.offset or -0.95), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                        size, size, m.height or 1.0, col[1], col[2], col[3], col[4], false, false, 2, m.rotate == true, nil, nil, false)
                end
                if p.title then
                    drawTitle(p, Rules.titleColor(p, active))
                end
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

--@ Like input, for points whose key can be held: p.hold is the time in ms, onPress runs once it is over and the player still
--@ stands there. Without hold it runs at once. onRelease runs when the key comes up after onPress ran
function RavenPoints.holdInput(name, label, key, onPress, onRelease)
    local press = nil
    Adapter.registerHold(name, label, key, function()
        local p = active
        if press or not p or not p.alive or IsPauseMenuActive() then
            return
        end
        local mine, length = { p = p }, p.hold
        press = mine
        if not length or length <= 0 then
            mine.done = true
            return onPress(p)
        end
        text(RavenPoints.holding, true, p)
        CreateThread(function()
            local from = GetGameTimer()
            while press == mine and active == p and GetGameTimer() - from < length do
                Wait(0)
            end
            if press ~= mine then
                return
            end
            text(RavenPoints.holding, false, p)
            --@ Away from the point the key has to come up before it counts again
            mine.over = active ~= p
            if not mine.over then
                mine.done = true
                onPress(p)
            end
        end)
    end, function()
        local mine = press
        press = nil
        if mine and mine.done then
            if onRelease then
                onRelease(mine.p)
            end
        elseif mine and not mine.over then
            text(RavenPoints.holding, false, mine.p)
        end
    end)
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        RavenPoints.clear()
    end
end)
