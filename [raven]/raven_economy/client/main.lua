local L = Config.Locale
local catalog = EconomyCatalog.build(Config.Shops, { max = Config.MaxTimes, tickets = EconomyTickets.on(Config.GangTickets) })

local job = nil
local open = nil
--@ The visit the server still has to answer
local pending = nil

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

RegisterNetEvent("raven_economy:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

local function reasonText(reason)
    if type(reason) ~= "number" then
        return reason or L.failed
    end
    return L[notice.key(reason)] or L.failed
end

--@ The server answers with numbers, this fills in the texts and labels
local function readAnswer(shop, res)
    if type(res) ~= "table" then
        return { ok = false, message = L.failed }
    end
    local label = Config.FrameworkItemLabel
    if not res.ok then
        res.message = reasonText(res.reason)
        res.code = type(res.reason) == "number" and notice.key(res.reason) or nil
        if res.name then
            local acc = Config.Accounts[res.name]
            res.message = ("%s: %s"):format(res.message, acc and acc.label or label(res.name))
        end
    end
    res.view = res.view and EconomyView.read(shop, res.view, label, Config.Accounts, reasonText, L.ui.tickets) or nil
    return res
end

local function notify(text, kind, code)
    if text and text ~= "" then
        Config.Hooks.Notify(text, kind, code)
    end
end

--@ The text of a reason from config.functions.client.lua: a key of config.locale.lua or a text
local function why(reason)
    return reason and (L[reason] or reason), reason and L[reason] and reason or nil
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
        look = Config.Look,
    }
end

local function close(silent)
    if not open then
        return
    end
    local shopId = open.shop and open.shop.id
    open = nil
    SetNuiFocus(false, false)
    if not silent then
        SendNUIMessage({ action = "close" })
    end
    RavenHooks.run("Closed", shopId)
end

local function openShop(p)
    if open or pending or IsPauseMenuActive() then
        return
    end
    local ok, reason = RavenHooks.allow("CanOpen", p.shop)
    if not ok then
        local text, code = why(reason)
        return notify(text, "error", code)
    end
    local shop = catalog.byId[p.shop]
    if not shop then
        return
    end
    local session = { shop = shop, point = p.point, mode = "shop" }
    open, pending = session, session
    SendNUIMessage(setup())
    SendNUIMessage({ action = "open", shop = { id = shop.id, label = shop.label, description = shop.description, icon = shop.icon, tickets = shop.tickets } })
    SetNuiFocus(true, true)
    RavenHooks.run("Opened", shop.id)
    SetTimeout(10000, function()
        if session.answered then
            return
        end
        session.answered = true
        pending = nil
        if open == session then
            close()
            notify(L.failed, "error", "failed")
        end
    end)
    Config.FrameworkAsk("raven_economy:open", function(res)
        if session.answered then
            return
        end
        session.answered = true
        pending = nil
        if open ~= session then
            return
        end
        res = readAnswer(shop, res)
        if not res.ok then
            close()
            return notify(res.message, "error", res.code)
        end
        --@ Offers with tickets can be hidden today, so the next time this shop opens the right page is there from the start
        shop.tickets = res.view.shop.tickets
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
                ped = shop.ped and shop.ped.model and {
                    model = shop.ped.model,
                    heading = point.heading or shop.ped.heading,
                    offset = shop.ped.offset,
                    collision = shop.ped.collision,
                    animation = shop.ped.animation or shop.ped.scenario and { scenario = shop.ped.scenario } or nil,
                } or nil,
                title = shop.title,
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

local CLOSE <const> = math.min(tonumber(Config.CloseDistance) or 2.0, tonumber(Config.Slack) or 2.0)

CreateThread(function()
    while true do
        if open and open.mode == "shop" then
            local point = open.shop.points[open.point]
            local d = #(GetEntityCoords(PlayerPedId()) - point.coords)
            if d > (point.radius or 2.0) + CLOSE or (IsEntityDead(PlayerPedId()) and not Config.UseWhileDead) then
                close()
            end
            Wait(250)
        else
            Wait(1000)
        end
    end
end)

local function start()
    job = Config.FrameworkJob()
    SendNUIMessage(setup())
    addPoints()
end

RegisterNetEvent(Config.EventRoute.playerLoaded, start)

RegisterNetEvent(Config.EventRoute.playerLogout or "esx:onPlayerLogout", function()
    job = nil
    if pending then
        pending.answered = true
        pending = nil
    end
    close()
    RavenPoints.clear()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(newJob)
    job = Config.FrameworkJob(newJob)
    RavenPoints.refreshBlips()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        start()
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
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

local function guideData()
    local shops = {}
    for _, shop in ipairs(catalog.list) do
        if not shop.hidden and canSee(shop) then
            local offers, exchanges = EconomyCatalog.guide(shop.offers)
            for _, row in ipairs(offers) do
                row.label = row.label or Config.FrameworkItemLabel(row.item)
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
        RavenHooks.run("Opened", nil)
    end
    if Config.Guide.key and Config.Guide.key ~= "" then
        Config.FrameworkKey(Config.Guide.command, L.guide_input, Config.Guide.key, openGuide)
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
    local offer, times = tostring(data.offer), math.tointeger(tonumber(data.times)) or 0
    local ok, reason = RavenHooks.allow("WillTrade", shop.id, offer, times)
    if not ok then
        local text, code = why(reason)
        notify(text, "error", code)
        return cb({ ok = false, message = text or L.failed })
    end
    Config.FrameworkAsk("raven_economy:trade", function(res)
        res = readAnswer(shop, res)
        if not res.ok then
            notify(res.message or L.failed, "error", res.code)
        else
            RavenHooks.run("OnTrade", shop.id, offer, times)
        end
        cb(res)
    end, shop.id, point, offer, times)
end)

RegisterNUICallback("refresh", function(_, cb)
    local session = open
    if not session or session.mode ~= "shop" or pending or (session.refreshing and GetGameTimer() - session.refreshing < 10000) then
        return cb({ ok = false })
    end
    local started = GetGameTimer()
    session.refreshing = started
    Config.FrameworkAsk("raven_economy:refresh", function(res)
        if session.refreshing == started then
            session.refreshing = nil
        end
        if open == session and res and res.ok and res.view then
            return cb({ ok = true, view = readAnswer(session.shop, res).view })
        end
        cb({ ok = false })
    end, session.shop.id, session.point)
end)

RegisterNUICallback("waypoint", function(data, cb)
    cb({ ok = true })
    local x, y = tonumber(data and data.x), tonumber(data and data.y)
    if x and y then
        SetNewWaypoint(x + 0.0, y + 0.0)
        notify(L.waypoint, "success", "waypoint")
    end
end)

exports("isOpen", function()
    return open ~= nil
end)
