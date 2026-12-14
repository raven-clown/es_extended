local ESX = exports.es_extended:getSharedObject()
local L = Config.Locale
local catalog = EconomyCatalog.build(Config.Shops, { max = Config.MaxTimes })

local job = nil
local open = nil
local pending = false
local peds = {}

if Config.Hooks.ShowText then
    RavenPoints.showText = Config.Hooks.ShowText
end
if Config.Hooks.HideText then
    RavenPoints.hideText = Config.Hooks.HideText
end

local function notify(text, kind)
    if text and text ~= "" then
        Config.Hooks.Notify(text, kind)
    end
end

local function canSee(shop)
    local jobs = shop.require and shop.require.jobs
    if not jobs or not job then
        return true
    end
    local need = jobs[job.name]
    if need == nil or need == false then
        return false
    end
    return type(need) ~= "number" or job.grade >= need
end

local function accountsForUi()
    local out = {}
    for name, acc in pairs(Config.Accounts or {}) do
        out[name] = { label = acc.label or name, icon = acc.icon }
    end
    return out
end

local function setup()
    return {
        action = "setup",
        locale = L.ui,
        accounts = accountsForUi(),
        images = Config.ImagePath,
    }
end

local function close(silent)
    if not open then
        return
    end
    open = nil
    SetNuiFocus(false, false)
    if not silent then
        SendNUIMessage({ action = "close" })
    end
end

local function openShop(p)
    if open or pending or IsPauseMenuActive() or Config.Hooks.CanOpen(p.shop) == false then
        return
    end
    local shop = catalog.byId[p.shop]
    if not shop then
        return
    end
    pending = true
    local session = { shop = shop, point = p.point, mode = "shop" }
    open = session
    SendNUIMessage(setup())
    SendNUIMessage({ action = "open", shop = { id = shop.id, label = shop.label, description = shop.description, icon = shop.icon } })
    SetNuiFocus(true, true)
    SetTimeout(10000, function()
        if session.answered then
            return
        end
        session.answered = true
        pending = false
        if open == session then
            close()
            notify(L.failed, "error")
        end
    end)
    ESX.TriggerServerCallback("raven_economy:open", function(res)
        if session.answered then
            return
        end
        session.answered = true
        pending = false
        if open ~= session then
            return
        end
        if not res or not res.ok then
            close()
            return notify(res and res.message or L.failed, "error")
        end
        SendNUIMessage({ action = "view", view = res.view })
    end, shop.id, p.point)
end

local function addPoints()
    RavenPoints.clear()
    for _, shop in ipairs(catalog.list) do
        for i, point in ipairs(shop.points) do
            RavenPoints.add({
                kind = "economy",
                shop = shop.id,
                point = i,
                coords = point.coords,
                radius = point.radius or 2.0,
                marker = shop.marker,
                blip = i == 1 and shop.blip or nil,
                object = shop.object and shop.object.model and {
                    model = shop.object.model,
                    heading = point.heading or shop.object.heading,
                    offset = shop.object.offset,
                    ground = shop.object.ground,
                    collision = shop.object.collision,
                } or nil,
                vehicle = false,
                text = L.open:format(shop.label),
                canSee = function()
                    return canSee(shop)
                end,
            })
        end
    end
    RavenPoints.refreshBlips()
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

local function spawnPed(entry)
    entry.spawning = true
    CreateThread(function()
        local hash = loadModel(entry.def.model)
        if hash and entry.alive then
            local c = entry.coords
            local ped = CreatePed(4, hash, c.x, c.y, c.z - 1.0, entry.heading, false, false)
            SetEntityHeading(ped, entry.heading)
            FreezeEntityPosition(ped, true)
            SetEntityInvincible(ped, true)
            SetBlockingOfNonTemporaryEvents(ped, true)
            SetPedCanRagdoll(ped, false)
            if entry.def.scenario then
                TaskStartScenarioInPlace(ped, entry.def.scenario, 0, true)
            end
            SetModelAsNoLongerNeeded(hash)
            entry.ped = ped
        end
        entry.spawning = false
    end)
end

local function despawnPed(entry)
    if entry.ped and DoesEntityExist(entry.ped) then
        DeleteEntity(entry.ped)
    end
    entry.ped = nil
end

local function buildPeds()
    for _, entry in ipairs(peds) do
        entry.alive = false
        despawnPed(entry)
    end
    peds = {}
    for _, shop in ipairs(catalog.list) do
        if shop.ped and shop.ped.model then
            for _, point in ipairs(shop.points) do
                peds[#peds + 1] = { def = shop.ped, coords = point.coords, heading = (point.heading or 0.0) + 0.0, alive = true }
            end
        end
    end
end

CreateThread(function()
    while true do
        local sleep = 2000
        if #peds > 0 then
            local pos = GetEntityCoords(PlayerPedId())
            for _, entry in ipairs(peds) do
                local d = #(pos - entry.coords)
                if d <= 60.0 and not entry.ped and not entry.spawning then
                    spawnPed(entry)
                elseif d > 70.0 and entry.ped then
                    despawnPed(entry)
                end
                if d < 120.0 then
                    sleep = 1000
                end
            end
        end
        Wait(sleep)
    end
end)

local CLOSE <const> = math.min(tonumber(Config.CloseDistance) or 2.0, tonumber(Config.Slack) or 2.0)

CreateThread(function()
    while true do
        if open and open.mode == "shop" then
            local point = open.shop.points[open.point]
            local d = #(GetEntityCoords(PlayerPedId()) - point.coords)
            if d > (point.radius or 2.0) + CLOSE or IsEntityDead(PlayerPedId()) then
                close()
            end
            Wait(250)
        else
            Wait(1000)
        end
    end
end)

local function start()
    job = ESX.GetPlayerData().job
    SendNUIMessage(setup())
    addPoints()
    buildPeds()
end

RegisterNetEvent("esx:playerLoaded", function(xPlayer)
    job = xPlayer and xPlayer.job or ESX.GetPlayerData().job
    start()
end)

RegisterNetEvent("esx:setJob", function(newJob)
    job = newJob
    RavenPoints.refreshBlips()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and ESX.IsPlayerLoaded() then
        start()
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    for _, entry in ipairs(peds) do
        entry.alive = false
        despawnPed(entry)
    end
    if open then
        SetNuiFocus(false, false)
    end
end)

RavenPoints.input(Config.Interact.command, L.input, Config.Interact.key, function(p)
    if p.kind == "economy" then
        openShop(p)
    end
end)

local function itemLabel(name)
    local ok, label = pcall(exports.es_extended.GetItemInfo, exports.es_extended, name)
    return ok and label or name
end

local function guideData()
    local shops = {}
    for _, shop in ipairs(catalog.list) do
        if not shop.hidden and canSee(shop) then
            local offers, exchanges = EconomyCatalog.guide(shop.offers)
            for _, row in ipairs(offers) do
                row.label = row.label or itemLabel(row.item)
            end
            local c = shop.points[1].coords
            shops[#shops + 1] = {
                id = shop.id,
                label = shop.label,
                description = shop.description,
                icon = shop.icon,
                coords = { x = c.x, y = c.y },
                offers = offers,
                exchanges = exchanges,
            }
        end
    end
    local sources = {}
    for name, c in pairs(Config.Guide.sources or {}) do
        sources[name] = { x = c.x, y = c.y }
    end
    return { shops = shops, sources = sources }
end

if Config.Guide and Config.Guide.enabled then
    local function openGuide()
        if open or pending or IsPauseMenuActive() then
            return
        end
        open = { mode = "guide" }
        SendNUIMessage(setup())
        SendNUIMessage({ action = "guide", guide = guideData() })
        SetNuiFocus(true, true)
    end
    if Config.Guide.key and Config.Guide.key ~= "" then
        ESX.RegisterInput(Config.Guide.command, L.guide_input, "keyboard", Config.Guide.key, openGuide)
    else
        RegisterCommand(Config.Guide.command, openGuide, false)
    end
end

RegisterNUICallback("close", function(_, cb)
    cb({ ok = true })
    close(true)
end)

RegisterNUICallback("trade", function(data, cb)
    if not open or open.mode ~= "shop" or type(data) ~= "table" then
        return cb({ ok = false, message = L.failed })
    end
    local shop, point = open.shop, open.point
    ESX.TriggerServerCallback("raven_economy:trade", function(res)
        res = res or { ok = false, message = L.failed }
        if not res.ok then
            notify(res.message or L.failed, "error")
        end
        cb(res)
    end, shop.id, point, tostring(data.offer), math.tointeger(tonumber(data.times)) or 0)
end)

RegisterNUICallback("refresh", function(_, cb)
    local session = open
    if not session or session.mode ~= "shop" or pending or (session.refreshing and GetGameTimer() - session.refreshing < 10000) then
        return cb({ ok = false })
    end
    local started = GetGameTimer()
    session.refreshing = started
    ESX.TriggerServerCallback("raven_economy:refresh", function(res)
        if session.refreshing == started then
            session.refreshing = nil
        end
        if open == session and res and res.ok and res.view then
            return cb({ ok = true, view = res.view })
        end
        cb({ ok = false })
    end, session.shop.id, session.point)
end)

RegisterNUICallback("waypoint", function(data, cb)
    cb({ ok = true })
    local x, y = tonumber(data and data.x), tonumber(data and data.y)
    if x and y then
        SetNewWaypoint(x + 0.0, y + 0.0)
        notify(L.waypoint, "success")
    end
end)

exports("isOpen", function()
    return open ~= nil
end)
