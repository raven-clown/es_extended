HubWindow = {}

--@ The page. Words, pictures and buttons come from here, numbers from the server

local Window, Buttons, Wire = HubWindow, HubButtons, HubWire
local L <const> = Config.Locale
local book <const> = Buttons.book
local features <const> = book.features
local ANSWER_MS <const> = 15000

local open, face, coming, stale, shots = false, nil, nil, false, 0
--@ Requests the server has not answered yet: { [number] = cb }
local waiting, last = {}, 0
--@ When the next message to the staff can go
local reported = nil

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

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
local BURST <const> = math.max(1, (tonumber(rate.burst) or 4) - 1)
local REFILL <const> = math.max(1, tonumber(rate.refill) or 1000) * 1.1
local paid = 0

---@return integer ms until the next one may go
local function turn()
    local now = GetGameTimer()
    paid = math.max(paid, now) + REFILL
    return math.ceil(math.max(0, paid - now - BURST * REFILL))
end

--@ Asks the server for its numbers. cb gets nil when it does not answer
---@param cb fun(page: table|nil)
function Window.ask(cb)
    last = last + 1
    local request, wait = last, turn()
    waiting[request] = cb
    local function go()
        if waiting[request] then
            TriggerServerEvent("raven_hub:look", request)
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
            cb(nil)
        end
    end)
end

function Window.answer(request, raw)
    local cb = waiting[request]
    if cb then
        waiting[request] = nil
        cb(Wire.unpack(raw))
    end
end

--@ The picture of the character. The game keeps about thirty of them, so it is given back when the window closes
local function shoot()
    if not features.profile or not features.profile.picture then
        return
    end
    local own = RavenHooks.ask("Picture")
    if type(own) == "string" and own ~= "" then
        return send("face", { url = own })
    end
    CreateThread(function()
        local handle = RegisterPedheadshotTransparent(PlayerPedId())
        local limit = GetGameTimer() + 3000
        coming = handle
        while coming == handle and not IsPedheadshotReady(handle) and GetGameTimer() < limit do
            Wait(50)
        end
        --@ Closed in the meantime, it is given back already
        if coming ~= handle then
            return
        end
        coming = nil
        if not IsPedheadshotReady(handle) or not IsPedheadshotValid(handle) then
            return UnregisterPedheadshot(handle)
        end
        face, shots = handle, shots + 1
        local name = GetPedheadshotTxdString(handle)
        --@ The game uses the same names again, so the number keeps the browser from showing an old picture
        send("face", { url = ("https://nui-img/%s/%s?v=%d"):format(name, name, shots) })
    end)
end

local function dropFace()
    if face or coming then
        UnregisterPedheadshot(face or coming)
    end
    face, coming = nil, nil
end

--@ What is written on the key the player really uses
---@return string "" when it is no letter and no number
local function keyOf()
    local way = type(Config.Open) == "table" and Config.Open or {}
    if type(way.command) ~= "string" or way.command == "" then
        return ""
    end
    local text = GetControlInstructionalButton(0, joaat(way.command) | 0x80000000, true)
    if type(text) ~= "string" or text == "" then
        return type(way.key) == "string" and way.key or ""
    end
    return text:match("^t_(.+)$") or ""
end

local function thing(entry)
    return { minutes = entry.minutes, state = entry.state, kind = entry.kind, name = entry.name, count = entry.count, label = entry.name and Config.FrameworkLabel(entry.name) or nil }
end

---@param page table of Wire.unpack
local function numbers(page)
    for i, entry in ipairs(page.rewards and page.rewards.list or {}) do
        page.rewards.list[i] = thing(entry)
    end
    return page
end

local report <const> = type(Config.Report) == "table" and Config.Report or {}

--@ What does not change while the window is open
local function words()
    local look, refresh = type(Config.Look) == "table" and Config.Look or {}, type(Config.Refresh) == "table" and Config.Refresh or {}
    local services = {}
    for i, service in ipairs(book.services) do
        services[i] = { name = service.name, label = service.label, icon = service.icon }
    end
    return {
        locale = L.ui, city = Config.City, look = { side = look.side, scale = tonumber(look.scale) or 1 }, images = Config.Images, items = Config.ItemImages, services = services,
        key = keyOf(), id = GetPlayerServerId(PlayerId()), profile = features.profile, seconds = features.banners and features.banners.seconds or 0,
        every = math.max(10, tonumber(refresh.every) or 30), has = { categories = features.categories ~= false, events = features.events ~= false, rewards = features.rewards ~= false },
        report = { least = tonumber(report.least) or 5, most = tonumber(report.most) or 300 },
    }
end

local function parts()
    local out = Buttons.parts()
    out.again = reported and math.max(0, math.ceil((reported - GetGameTimer()) / 1000)) or 0
    return out
end

function Window.isOpen()
    return open
end

---@param page table what the server said
---@param at string|nil the page to begin with
function Window.show(page, at)
    if open then
        return
    end
    --@ Built before anything is open, so a mistake in a function of the owner leaves it closed
    local message = { words = words(), parts = parts(), page = numbers(page), at = at }
    open = true
    send("open", message)
    SetNuiFocus(true, true)
    shoot()
    RavenHooks.run("Opened")
end

---@param at string
function Window.turn(at)
    if open then
        send("turn", { at = at })
    end
end

--@ A script came or went, or the player has another job. Several at once are one message
function Window.refresh()
    if not open or stale then
        return
    end
    stale = true
    SetTimeout(200, function()
        stale = false
        if open then
            send("parts", { parts = parts() })
        end
    end)
end

---@return boolean closed
function Window.close()
    if not open then
        return false
    end
    open = false
    send("close")
    SetNuiFocus(false, false)
    holdPause()
    dropFace()
    local left = waiting
    waiting = {}
    for _, cb in pairs(left) do
        cb(nil)
    end
    RavenHooks.run("Closed")
    return true
end

RegisterNUICallback("look", function(_, cb)
    if not open then
        return cb({ ok = false })
    end
    Window.ask(function(page)
        cb({ ok = page ~= nil, page = page and numbers(page) or nil })
    end)
end)

RegisterNUICallback("press", function(data, cb)
    local id = type(data) == "table" and data.id
    if not open or type(id) ~= "string" then
        return cb({ ok = false })
    end
    local action, why = Buttons.press(id)
    if not action then
        return cb({ ok = false, text = L[why] or why or L.refused })
    elseif action.kind == "page" then
        return cb({ ok = true, at = action.name })
    end
    cb({ ok = true })
    Window.close()
    if not Buttons.run(action) then
        Config.Hooks.Notify(L.refused, "error", "refused")
    end
end)

RegisterNUICallback("set", function(data, cb)
    local name, index = type(data) == "table" and data.name, type(data) == "table" and math.tointeger(tonumber(data.value))
    if not open or type(name) ~= "string" or not index then
        return cb({ ok = false })
    end
    cb({ ok = Buttons.set(name, index) })
end)

--@ One line, as the command wants it
---@param text any
---@return string|nil
local function lineOf(text)
    text = type(text) == "string" and text:gsub("[%c;]+", " "):gsub("%s+", " "):match("^%s*(.-)%s*$") or ""
    local letters = utf8.len(text)
    return letters and letters >= (tonumber(report.least) or 5) and letters <= (tonumber(report.most) or 300) and text or nil
end

RegisterNUICallback("report", function(data, cb)
    local text = type(data) == "table" and lineOf(data.text)
    if not open or not features.report or not text or not Buttons.reports() or reported and GetGameTimer() < reported then
        return cb({ ok = false, text = L.refused })
    end
    reported = GetGameTimer() + math.max(0, tonumber(report.wait) or 60) * 1000
    cb({ ok = true })
    Window.close()
    Config.ServiceReport(text)
end)

RegisterNUICallback("close", function(_, cb)
    cb({ ok = true })
    Window.close()
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        dropFace()
        if open then
            SetNuiFocus(false, false)
        end
    end
end)

return Window
