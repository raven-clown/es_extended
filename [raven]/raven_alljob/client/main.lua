local ESX = exports.es_extended:getSharedObject()
local Logic, Points = AllJobLogic, AllJobPoints
local L = Config.Locale

local REACH <const> = tonumber(Config.Reach) or 2.0
local HEIGHT <const> = tonumber(Config.Height) or 25.0
local GATHER_KEY <const> = Config.GatherKey or 38
local CANCEL_KEY <const> = Config.CancelKey or 73
local TRUNK_RADIUS <const> = tonumber(Config.Trunk.radius) or 40.0
local CANDIDATES <const> = math.max(1, math.floor(tonumber(Config.Trunk.candidates) or 4))

local jobs = {}
for i = 1, #Config.Jobs do
    local job = Config.Jobs[i]
    job.track = Logic.trackOf(job)
    job.points = Points.build(job, Config.Spots, Config.PointMargin)
    jobs[job.id] = job
end

local RETRY <const> = 1500
local SLOW_RETRY <const> = 10000
local BOARD_RETRY <const> = 900
local VEHICLE_REFRESH <const> = 15000

local session
local inside
local retryAt = 0
local statusSpeed
local busy = false
local blips = {}
local tools = {}
local boardOpen = false

local function notify(text, kind)
    ESX.ShowNotification(text, kind or "error")
end

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

local function imagePath()
    local path = GetConvar("raven_item_images", "")
    if path:find("^nui://") or path:find("^https?://") then
        return path
    end
    return "nui://raven_inventory/html/img/items"
end

local function loadModel(model)
    local hash = type(model) == "number" and model or GetHashKey(model)
    if not IsModelInCdimage(hash) then
        return nil
    end
    RequestModel(hash)
    local deadline = GetGameTimer() + 5000
    while not HasModelLoaded(hash) and GetGameTimer() < deadline do
        Wait(20)
    end
    return HasModelLoaded(hash) and hash or nil
end

local function groundAt(x, y, z)
    RequestCollisionAtCoord(x, y, z)
    for _, h in ipairs({ 30.0, 60.0, 5.0 }) do
        local found, ground = GetGroundZFor_3dCoord(x, y, z + h, false)
        if found then
            return ground
        end
    end
    return z
end

local function spawnPoint(job, index)
    local p = session and session.points[index]
    if not p or p.object then
        return
    end
    local def = job.points[index]
    local model = loadModel(def.yield > 0 and job.richProp or job.prop)
    if not model or not session or session.points[index] ~= p then
        return
    end
    local z = groundAt(def.x, def.y, job.coords.z)
    local obj = CreateObject(model, def.x, def.y, z, false, false, false)
    PlaceObjectOnGroundProperly(obj)
    FreezeEntityPosition(obj, true)
    SetEntityInvincible(obj, true)
    SetModelAsNoLongerNeeded(model)
    p.object = obj
    p.pos = GetEntityCoords(obj)
end

local function despawnPoint(p)
    if p.object and DoesEntityExist(p.object) then
        DeleteObject(p.object)
    end
    p.object, p.pos = nil, nil
end

local function schedule(job, index, delay)
    local p = session and session.points[index]
    if not p then
        return
    end
    p.readyAt = GetGameTimer() + delay
    p.token = (p.token or 0) + 1
    local token = p.token
    SetTimeout(math.max(0, delay), function()
        if session and session.job == job and session.points[index] == p and p.token == token then
            spawnPoint(job, index)
        end
    end)
end

local function addPoints(job, list)
    for _, entry in ipairs(list or {}) do
        local index, wait = entry[1], entry[2]
        if not session.points[index] then
            session.points[index] = {}
            schedule(job, index, wait)
        end
    end
end

local function clearTools()
    for i = 1, #tools do
        if DoesEntityExist(tools[i]) then
            DeleteObject(tools[i])
        end
    end
    tools = {}
end

local function attachTools(job, ped)
    clearTools()
    for _, t in ipairs(job.tool or {}) do
        local model = loadModel(t.model)
        if model then
            local pos = GetEntityCoords(ped)
            local obj = CreateObject(model, pos.x, pos.y, pos.z, false, false, false)
            AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, t.bone), t.pos.x, t.pos.y, t.pos.z, t.rot.x, t.rot.y, t.rot.z, true, true, false, true, 1, true)
            SetModelAsNoLongerNeeded(model)
            tools[#tools + 1] = obj
        end
    end
end

local function hud()
    if not session then
        return send("hud", { show = false })
    end
    send("hud", {
        show = true,
        job = {
            id = session.job.id,
            icon = session.job.icon,
            label = session.data.label,
            track = session.data.trackLabel,
            item = session.data.item,
            itemLabel = session.data.itemLabel,
        },
        progress = session.data.progress,
        perks = session.data.perks,
        duration = session.data.duration,
        trunk = session.trunk,
        count = session.count,
        levels = session.data.levels ~= false,
        trunkOn = session.data.trunkOn ~= false,
    })
end

local function applyMovement(perks)
    SetRunSprintMultiplierForPlayer(PlayerId(), perks and perks.sprint or 1.0)
end

local function leave()
    if not session then
        return
    end
    local s = session
    session = nil
    busy = false
    for _, p in pairs(s.points) do
        p.token = (p.token or 0) + 1
        despawnPoint(p)
    end
    clearTools()
    applyMovement(nil)
    TriggerServerEvent("raven_alljob:leave")
    send("hint", { show = false })
    send("hud", { show = false })
end

local function vehicles()
    local ped = PlayerPedId()
    local pos = GetEntityCoords(ped)
    local last = GetVehiclePedIsIn(ped, true)
    local list = {}
    for _, veh in ipairs(GetGamePool("CVehicle")) do
        if NetworkGetEntityIsNetworked(veh) then
            local d = #(GetEntityCoords(veh) - pos)
            if d <= TRUNK_RADIUS then
                list[#list + 1] = { veh = veh, d = veh == last and -1 or d }
            end
        end
    end
    table.sort(list, function(a, b)
        return a.d < b.d
    end)
    local ids = {}
    for i = 1, math.min(#list, CANDIDATES) do
        ids[i] = NetworkGetNetworkIdFromEntity(list[i].veh)
    end
    return ids
end

local function enter(job)
    local p = promise.new()
    ESX.TriggerServerCallback("raven_alljob:enter", function(res)
        p:resolve(res)
    end, job.id)
    local res = Citizen.Await(p)
    if inside ~= job then
        if res and not res.locked and not res.retry then
            TriggerServerEvent("raven_alljob:leave")
        end
        return
    end
    if not res or res.retry then
        inside = nil
        retryAt = GetGameTimer() + (res and res.slow and SLOW_RETRY or RETRY)
        return
    end
    if res.locked then
        send("locked", { show = true, label = res.label, reasons = res.reasons })
        return
    end
    session = { job = job, data = res, points = {}, trunk = res.trunk, count = 0 }
    applyMovement(res.perks)
    addPoints(job, res.points)
    hud()
end

local function errorText(err)
    return L["err_" .. tostring(err)] or L.err_failed
end

local function gather(index)
    if busy or not session then
        return
    end
    local s = session
    local job = s.job
    local p = s.points[index]
    busy = true
    send("hint", { show = false })

    local wait = promise.new()
    ESX.TriggerServerCallback("raven_alljob:start", function(res)
        wait:resolve(res)
    end, job.id, index)
    local res = Citizen.Await(wait)
    if res and res.locked then
        leave()
        send("locked", { show = true, label = res.label, reasons = res.reasons })
        return
    end
    if not res or not res.ok then
        busy = false
        if res and res.err ~= "slow" then
            notify(errorText(res.err))
        end
        return
    end

    local ped = PlayerPedId()
    local anim = job.anim
    if anim and anim.dict then
        RequestAnimDict(anim.dict)
        local deadline = GetGameTimer() + 3000
        while not HasAnimDictLoaded(anim.dict) and GetGameTimer() < deadline do
            Wait(10)
        end
    end
    if p.pos then
        TaskTurnPedToFaceCoord(ped, p.pos.x, p.pos.y, p.pos.z, 400)
        Wait(250)
    end
    if anim and anim.dict then
        TaskPlayAnim(ped, anim.dict, anim.clip, 8.0, -8.0, res.duration, anim.flag or 1, 0, false, false, false)
    end
    attachTools(job, ped)
    send("progress", { duration = res.duration })

    local start = GetGameTimer()
    local origin = GetEntityCoords(ped)
    local cancelled = false
    while GetGameTimer() - start < res.duration do
        Wait(0)
        DisableControlAction(0, 24, true)
        DisableControlAction(0, 25, true)
        if IsControlJustPressed(0, CANCEL_KEY) or IsEntityDead(ped) or IsPedInAnyVehicle(ped, false)
            or #(GetEntityCoords(ped) - origin) > 1.5 or session ~= s then
            cancelled = true
            break
        end
    end

    clearTools()
    if anim and anim.dict then
        StopAnimTask(ped, anim.dict, anim.clip, 1.0)
    end
    if cancelled then
        TriggerServerEvent("raven_alljob:cancel", res.token)
        send("progress", { stop = true })
        busy = false
        return
    end

    local done = promise.new()
    ESX.TriggerServerCallback("raven_alljob:finish", function(out)
        done:resolve(out)
    end, res.token)
    local out = Citizen.Await(done)
    send("progress", { stop = true, done = out and out.ok })
    busy = false

    if out and out.locked then
        if session == s then
            leave()
            send("locked", { show = true, label = out.label, reasons = out.reasons })
        end
        return
    end
    if not out or not out.ok then
        if out and out.trunk and session == s then
            s.trunk = out.trunk
            hud()
        end
        notify(errorText(out and out.err))
        return
    end
    if session ~= s then
        return
    end

    despawnPoint(p)
    schedule(job, index, out.respawn)
    s.data.progress = out.progress
    s.data.perks = out.perks
    s.data.duration = out.duration
    s.trunk = out.trunk
    local main = out.given[job.item]
    s.count = s.count + (main and (main.trunk + main.player) or 0)
    applyMovement(out.perks)
    addPoints(job, out.unlocked)
    hud()

    local gains = {}
    for name, g in pairs(out.given) do
        gains[#gains + 1] = { item = name, label = out.labels[name] or name, trunk = g.trunk, player = g.player, lost = g.lost }
    end
    table.sort(gains, function(a, b)
        return a.item == job.item or (b.item ~= job.item and a.item < b.item)
    end)
    send("gain", { items = gains, xp = out.xp, broke = out.broke })
    if out.levelUp then
        send("levelup", { level = out.progress.level, label = s.data.trackLabel })
        PlaySoundFrontend(-1, "RANK_UP", "HUD_AWARDS", true)
    end
end

local function nearest(pos)
    local best, bestD
    for index, p in pairs(session.points) do
        if p.object and p.pos then
            local d = #(vector2(pos.x, pos.y) - vector2(p.pos.x, p.pos.y))
            if d <= REACH and math.abs(pos.z - p.pos.z) < 3.0 and (not bestD or d < bestD) then
                best, bestD = index, d
            end
        end
    end
    return best
end

local function closestDistance(pos)
    local best = math.huge
    for _, p in pairs(session.points) do
        if p.pos then
            local d = #(pos - p.pos)
            if d < best then
                best = d
            end
        end
    end
    return best
end

CreateThread(function()
    while true do
        local sleep = 500
        if session and not busy then
            local ped = PlayerPedId()
            local pos = GetEntityCoords(ped)
            if session.data.perks and session.data.perks.move > 1.0 then
                sleep = 0
                SetPedMoveRateOverride(ped, Logic.moveRate(session.data.perks.move, statusSpeed))
            end
            local far = closestDistance(pos)
            if far < 8.0 then
                sleep = 0
                local index = (not IsPedInAnyVehicle(ped, false) and nearest(pos)) or nil
                if index ~= session.hint then
                    session.hint = index
                    local def = index and session.job.points[index]
                    send("hint", { show = index ~= nil, rich = def and def.yield > 0, key = Config.GatherKeyLabel or "E" })
                end
                if index and IsControlJustPressed(0, GATHER_KEY) then
                    session.hint = nil
                    CreateThread(function()
                        gather(index)
                    end)
                end
            elseif session.hint then
                session.hint = nil
                send("hint", { show = false })
            end
        elseif session and busy and session.data.perks and session.data.perks.move > 1.0 then
            sleep = 0
        end
        Wait(sleep)
    end
end)

CreateThread(function()
    local ok, status = pcall(ESX.GetConfig, "Status")
    local list = ok and type(status) == "table" and status.Enabled ~= false and status.List
    if type(list) ~= "table" then
        return
    end
    while true do
        Wait(1000)
        if session and session.data.perks and session.data.perks.move > 1.0 then
            local read, values = pcall(function()
                return exports.es_extended:getStatuses()
            end)
            statusSpeed = read and Logic.statusSpeed(list, values) or nil
        else
            statusSpeed = nil
        end
    end
end)

CreateThread(function()
    while true do
        Wait(500)
        if ESX.IsPlayerLoaded() then
            local pos = GetEntityCoords(PlayerPedId())
            local found
            for i = 1, #Config.Jobs do
                local job = Config.Jobs[i]
                if Logic.within2d(pos, job.coords, job.radius) and math.abs(pos.z - job.coords.z) <= HEIGHT then
                    found = job
                    break
                end
            end
            if found ~= inside and not (inside == nil and GetGameTimer() < retryAt) then
                if inside then
                    leave()
                    send("locked", { show = false })
                end
                inside = found
                if found then
                    enter(found)
                end
            end
        end
    end
end)

CreateThread(function()
    local lastSent, lastAt, lastSession = nil, 0, nil
    while true do
        Wait(3000)
        if session ~= lastSession then
            lastSession, lastSent = session, nil
        end
        if session and session.data.nearby and not (session.trunk and session.trunk.final) then
            local ids = vehicles()
            local now = GetGameTimer()
            local key = Logic.vehicleSend(session.trunk, ids, lastSent, lastAt, now, VEHICLE_REFRESH)
            if key then
                lastSent, lastAt = key, now
                TriggerServerEvent("raven_alljob:vehicle", ids)
            end
        else
            lastSent = nil
        end
    end
end)

RegisterNetEvent("raven_alljob:trunk", function(status)
    if session and type(status) == "table" then
        session.trunk = status
        hud()
    end
end)

local function nameCars(cars)
    if type(cars) ~= "table" then
        return cars
    end
    for i = 1, #cars do
        local car = cars[i]
        local label
        if car.model then
            local display = GetDisplayNameFromVehicleModel(car.model)
            local text = display and GetLabelText(display)
            label = text and text ~= "NULL" and text or display
        end
        car.label = car.name or label or car.plate
    end
    return cars
end

RegisterNUICallback("pick", function(data, cb)
    if type(data) ~= "table" or type(data.id) ~= "string" then
        return cb({})
    end
    ESX.TriggerServerCallback("raven_alljob:pick", function(res)
        if type(res) == "table" then
            nameCars(res.cars)
        end
        cb(res or {})
    end, data.id, data.plate or false)
end)

local function closeBoard()
    if not boardOpen then
        return
    end
    boardOpen = false
    SetNuiFocus(false, false)
    send("board", { open = false })
end

local boardSeq = 0

local function loadBoard(seq)
    ESX.TriggerServerCallback("raven_alljob:board", function(data)
        if not boardOpen or seq ~= boardSeq then
            return
        end
        if type(data) == "table" and data.limited then
            SetTimeout(BOARD_RETRY, function()
                if boardOpen and seq == boardSeq then
                    loadBoard(seq)
                end
            end)
            return
        end
        if not data then
            return closeBoard()
        end
        for i = 1, #(data.jobs or {}) do
            nameCars(data.jobs[i].cars)
        end
        send("boardData", { data = data })
    end)
end

local function openBoard()
    if boardOpen or not ESX.IsPlayerLoaded() then
        return
    end
    boardOpen = true
    boardSeq = boardSeq + 1
    SetNuiFocus(true, true)
    send("board", { open = true })
    loadBoard(boardSeq)
end

RegisterCommand(Config.Board.command, openBoard, false)
RegisterKeyMapping(Config.Board.command, L.board_key, "keyboard", Config.Board.key or "")

RegisterNUICallback("close", function(_, cb)
    closeBoard()
    cb({ ok = true })
end)

RegisterNUICallback("waypoint", function(data, cb)
    local job = type(data) == "table" and jobs[data.id]
    if job and not job.secret then
        SetNewWaypoint(job.coords.x, job.coords.y)
        notify(L.waypoint:format(job.label), "success")
    end
    cb({ ok = true })
end)

RegisterNUICallback("ready", function(_, cb)
    cb({ ok = true, images = imagePath(), locale = Config.UiLocale, key = Config.GatherKeyLabel or "E" })
    if session then
        hud()
    end
end)

local function makeBlips()
    for i = 1, #Config.Jobs do
        local job = Config.Jobs[i]
        if job.blip and not job.secret then
            local blip = AddBlipForCoord(job.coords.x, job.coords.y, job.coords.z)
            SetBlipSprite(blip, job.blip.sprite or 1)
            SetBlipColour(blip, job.blip.colour or 0)
            SetBlipScale(blip, job.blip.scale or 1.0)
            SetBlipAsShortRange(blip, true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentSubstringPlayerName(job.label)
            EndTextCommandSetBlipName(blip)
            blips[#blips + 1] = blip
        end
    end
end

makeBlips()

if Config.Debug then
    CreateThread(function()
        while true do
            Wait(0)
            for i = 1, #Config.Jobs do
                local job = Config.Jobs[i]
                DrawMarker(1, job.coords.x, job.coords.y, job.coords.z - 1.0, 0, 0, 0, 0, 0, 0, job.radius * 2, job.radius * 2, 1.0, 10, 175, 251, 40, false, false, 2, false, nil, nil, false)
                for _, p in ipairs(job.points) do
                    DrawMarker(28, p.x, p.y, job.coords.z, 0, 0, 0, 0, 0, 0, 0.3, 0.3, 0.3, p.yield > 0 and 255 or 10, 175, 251, 160, false, false, 2, false, nil, nil, false)
                end
            end
        end
    end)
end

RegisterNetEvent("esx:onPlayerLogout", function()
    leave()
    inside = nil
    retryAt = 0
    send("locked", { show = false })
    closeBoard()
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    if session then
        for _, p in pairs(session.points) do
            despawnPoint(p)
        end
    end
    clearTools()
    applyMovement(nil)
    for i = 1, #blips do
        RemoveBlip(blips[i])
    end
    if boardOpen then
        SetNuiFocus(false, false)
    end
end)

exports("current", function()
    return session and session.job.id or nil
end)

exports("openBoard", openBoard)
