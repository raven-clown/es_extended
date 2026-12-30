TravelWindow = {}

--@ The page. It gets the destinations and the texts from here, and one number for each destination from the server

local Window, Wire, Rules = TravelWindow, TravelWire, TravelRules
local L <const> = Config.Locale
local book <const> = TravelBook.new(Config)
local ANSWER_MS <const> = 15000
Window.book = book

local open, at = false, nil
--@ Requests the server has not answered yet: { [number] = cb }
local waiting, last = {}, 0

--@ main.lua fills this in
Window.read = function(...) end

function Window.send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end
local send <const> = Window.send

--@ The key that closed the window would open the pause menu
local function holdPause()
    CreateThread(function()
        local stop = GetGameTimer() + 350
        while GetGameTimer() < stop do
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            Wait(0)
        end
    end)
end

--@ Requests over Config.RateLimit are dropped by the server without an answer, so the ones that come too fast go out a little later
local rate <const> = type(Config.RateLimit) == "table" and Config.RateLimit or {}
local BURST <const> = math.max(1, (tonumber(rate.burst) or 5) - 1)
local REFILL <const> = math.max(1, tonumber(rate.refill) or 1000) * 1.1
local paid = 0

---@return integer ms until the next one may go
local function turn()
    local now = GetGameTimer()
    paid = math.max(paid, now) + REFILL
    return math.ceil(math.max(0, paid - now - BURST * REFILL))
end

--@ cb(true, first, second) or cb(false, text, kind)
---@param what string of TravelWire.DO
---@param value integer|nil
function Window.ask(cb, what, value)
    last = last + 1
    local request, wait = last, turn()
    waiting[request] = cb
    local function go()
        if waiting[request] then
            TriggerServerEvent("raven_travel:do", request, Wire.DOES[what], value)
        end
    end
    if wait > 0 then
        SetTimeout(wait, go)
    else
        go()
    end
    SetTimeout(ANSWER_MS + wait, function()
        if waiting[request] then
            waiting[request] = nil
            cb(false, L.no_answer, "error")
        end
    end)
end

function Window.answer(request, ok, ...)
    local cb = waiting[request]
    if not cb then
        return
    end
    waiting[request] = nil
    if ok then
        return cb(true, ...)
    end
    cb(false, Window.read(...))
end

--@ What a card says instead of the button. The page counts the seconds itself
local function said(place, why)
    if not why then
        return nil
    elseif why == "no_item" then
        return L.no_item:format(Config.FrameworkLabel(place.item.name))
    end
    return L[why]
end

---@param codes integer[] of the server
---@return table[] { { index, why, seconds, text }, ... } without the ones this player does not see
local function states(codes)
    local out = {}
    for i, place in ipairs(book.list) do
        local why, seconds, hidden = Rules.unpack(math.tointeger(codes[i]) or -1)
        if not hidden then
            out[#out + 1] = { index = i, why = why, seconds = seconds, text = said(place, why) }
        end
    end
    return out
end

local zones
local function list()
    if zones then
        return zones
    end
    zones = {}
    for z, zone in ipairs(book.zones) do
        local cards = {}
        for i, place in ipairs(zone.list) do
            cards[i] = { index = place.index, label = place.label, text = place.text, image = place.image, scene = place.scene, price = place.price }
        end
        zones[z] = { name = zone.name, label = zone.label, list = cards }
    end
    return zones
end

---@return boolean
function Window.isOpen()
    return open
end

--@ The point it was opened at, nil away from them
function Window.at()
    return open and at or nil
end

local function look()
    local own = type(Config.Look) == "table" and Config.Look or {}
    return { side = own.side, scale = tonumber(own.scale) or 1 }
end
Window.look = look

---@param point table|nil of the book
---@param codes integer[]
function Window.show(point, codes)
    if open then
        return send("states", { states = states(codes) })
    end
    open, at = true, point
    send("open", { locale = L.ui, currency = Config.Currency, look = look(), images = Config.Images, zones = list(), states = states(codes) })
    SetNuiFocus(true, true)
    RavenHooks.run("Opened")
end

---@return boolean closed
function Window.close()
    if not open then
        return false
    end
    open, at = false, nil
    send("close")
    SetNuiFocus(false, false)
    holdPause()
    local left = waiting
    waiting = {}
    for _, cb in pairs(left) do
        cb(false)
    end
    RavenHooks.run("Closed")
    return true
end

local function whole(value)
    value = tonumber(value)
    return value and math.tointeger(value) or nil
end

RegisterNUICallback("go", function(data, cb)
    local index = type(data) == "table" and whole(data.index)
    if not open or not index or not book.list[index] then
        return cb({ ok = false })
    end
    Window.ask(function(ok, text)
        cb({ ok = ok, text = not ok and text or nil })
        if ok then
            Window.close()
        end
    end, "go", index)
end)

RegisterNUICallback("look", function(_, cb)
    if not open then
        return cb({ ok = false })
    end
    Window.ask(function(ok, _, codes)
        cb({ ok = ok, states = ok and states(codes) or nil })
    end, "look")
end)

RegisterNUICallback("close", function(_, cb)
    cb({ ok = true })
    Window.close()
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and open then
        SetNuiFocus(false, false)
    end
end)

return Window
