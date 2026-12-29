RewardWindow = {}

--@ The page. It gets words and labels from here, and numbers from the server

local Window, Wire, Book = RewardWindow, RewardWire, RewardBook
local L <const> = Config.Locale
local book <const> = RewardBook.new(Config)
local ANSWER_MS <const> = 40000

local open = false
--@ Requests the server has not answered yet: { [number] = cb }
local waiting, last = {}, 0
local names, face = nil, nil

--@ main.lua fills this in
Window.read = function(...) end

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
local BURST <const> = math.max(1, (tonumber(rate.burst) or 5) - 1)
local REFILL <const> = math.max(1, tonumber(rate.refill) or 1000) * 1.1
local paid = 0

---@return integer ms until the next one may go
local function turn()
    local now = GetGameTimer()
    paid = math.max(paid, now) + REFILL
    return math.ceil(math.max(0, paid - now - BURST * REFILL))
end

--@ cb(ok, page, text, kind). page is nil when the server could not read it
local function ask(cb, what, ...)
    last = last + 1
    local request, args, wait = last, table.pack(...), turn()
    waiting[request] = cb
    local function go()
        if waiting[request] then
            TriggerServerEvent("raven_rewards:do", request, Wire.DOES[what], table.unpack(args, 1, args.n))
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
            cb(false, nil, L.database, "error")
        end
    end)
end

function Window.answer(request, ok, packed, ...)
    local cb = waiting[request]
    if not cb then
        return
    end
    waiting[request] = nil
    local page = packed and Wire.page.unpack(packed) or nil
    if ok then
        return cb(true, page)
    end
    cb(false, page, Window.read(...))
end

--@ What the page shows for a thing. Names and classes of vehicles come from the game
local function shown(thing)
    local out = { kind = thing.kind, name = thing.name, label = thing.label, count = thing.count, ammo = thing.ammo, days = thing.days, image = thing.image }
    if thing.kind == "vehicle" then
        local model = joaat(thing.name)
        local code = GetDisplayNameFromVehicleModel(model)
        local label = GetLabelText(code)
        out.label = out.label or label ~= "NULL" and label or code
        out.class, out.type = IsModelInCdimage(model) and GetVehicleClassFromName(model) or nil, thing.type
    elseif thing.kind == "custom" then
        local custom = type(Config.Customs) == "table" and Config.Customs[thing.name] or {}
        out.label, out.image = out.label or custom.label, custom.image
    else
        out.label = out.label or Config.FrameworkLabel(thing.name)
    end
    return out
end

local function listOf(list)
    local out = {}
    for i, entry in ipairs(list) do
        local things = {}
        for n, thing in ipairs(entry.things) do
            things[n] = shown(thing)
        end
        out[i] = { slot = entry.slot, days = entry.days, hours = entry.hours, premium = entry.premium, label = entry.label, image = entry.image, things = things }
    end
    return out
end

--@ Labels do not change while the player is here, so they are looked up once
local function words()
    names = names or {
        today = listOf(book.today.list), normal = listOf(book.calendar[Book.NORMAL].list), premium = listOf(book.calendar[Book.PREMIUM].list), steps = listOf(book.streak.list),
        length = book.streak.length,
    }
    return names
end

--@ The picture of the character. The game keeps about thirty of them, so it is given back when the window closes
local function shoot()
    if type(Config.Look) ~= "table" or Config.Look.face == false then
        return
    end
    CreateThread(function()
        local handle = RegisterPedheadshotTransparent(PlayerPedId())
        local limit = GetGameTimer() + 3000
        while open and not IsPedheadshotReady(handle) and GetGameTimer() < limit do
            Wait(50)
        end
        if not open or face or not IsPedheadshotReady(handle) or not IsPedheadshotValid(handle) then
            return UnregisterPedheadshot(handle)
        end
        face = handle
        local name = GetPedheadshotTxdString(handle)
        send("face", { url = ("https://nui-img/%s/%s"):format(name, name) })
    end)
end

local function dropFace()
    if face then
        UnregisterPedheadshot(face)
        face = nil
    end
end

function Window.isOpen()
    return open
end

---@param page table what the server sent
function Window.show(page)
    if open then
        return send("page", { page = page })
    end
    open = true
    local look, list, features = type(Config.Look) == "table" and Config.Look or {}, words(), book.features
    send("open", {
        locale = L.ui, months = L.months, currency = Config.Currency, look = { side = look.side, scale = tonumber(look.scale) or 1 }, images = Config.ImagePath, cars = Config.VehicleImages,
        rewards = list, has = { today = features.today ~= false, calendar = features.calendar ~= false, streak = features.streak ~= false, idle = features.idle ~= false }, page = page,
    })
    SetNuiFocus(true, true)
    shoot()
    RavenHooks.run("Opened")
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
        cb(false)
    end
    RavenHooks.run("Closed")
    return true
end

--@ Asks the server for the page
---@param done fun(ok: boolean, page: table|nil, text: string|nil, kind: string|nil)
function Window.look(done)
    ask(done, "look")
end

local KINDS <const> = { today = Book.TODAY, calendar = Book.CALENDAR, streak = Book.STREAK }

local function whole(value)
    value = tonumber(value)
    return value and math.tointeger(value) or nil
end

RegisterNUICallback("claim", function(data, cb)
    local kind = type(data) == "table" and KINDS[data.kind]
    local slot = kind and whole(data.slot)
    if not open or not slot then
        return cb({ ok = false })
    end
    ask(function(ok, page, text, tone)
        if ok then
            RavenHooks.run("Took", data.kind)
        end
        cb({ ok = ok, page = page, text = text, waits = tone == "info" or nil })
    end, "claim", kind, slot, data.premium and Book.PREMIUM or Book.NORMAL)
end)

RegisterNUICallback("look", function(_, cb)
    if not open then
        return cb({ ok = false })
    end
    ask(function(ok, page)
        cb({ ok = ok, page = page })
    end, "look")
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
