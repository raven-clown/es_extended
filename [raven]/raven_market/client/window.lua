MarketWindow = {}

--@ The page. It gets words and labels from here and sends back what the player wants

local Window, Wire, Goods, Price = MarketWindow, MarketWire, MarketGoods, MarketPrice
local L <const> = Config.Locale
--@ $%s in a text is an amount of money, with the sign of the config
for key, text in pairs(L) do
    if type(text) == "string" then
        L[key] = text:gsub("%$%%s", function()
            return tostring(Config.Currency):gsub("%%", "%%%%") .. "%s"
        end)
    end
end
local ANSWER_MS <const> = 40000

--@ { place } while a popup is open
local open = nil
--@ Requests the server has not answered yet: { [number] = cb }
local waiting, last = {}, 0

--@ main.lua fills these in
Window.book = nil
Window.job = function() end
Window.read = function(...) end
Window.closed = function() end

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

--@ The key that closed the popup would open the pause menu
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

---@return table|nil place
function Window.at()
    return open and open.place
end

--@ 25000 as 25,000
function Window.money(value)
    local digits = tostring(value)
    if math.type(value) ~= "integer" then
        return digits
    end
    local sign, rest = digits:match("^(%-?)(%d+)$")
    return sign .. rest:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

--@ Names and pictures the game knows

local labels = {}

local function carOf(name)
    local model = joaat(name)
    local code = GetDisplayNameFromVehicleModel(model)
    local label = GetLabelText(code)
    return label ~= "NULL" and label or code, IsModelInCdimage(model) and GetVehicleClassFromName(model) or nil
end

--@ What the page shows for a thing: { kind, name, label, count, ammo, class }
---@param kind integer
local function shown(kind, name, count, label, ammo)
    local out = { kind = Goods.KINDS[kind] or "item", name = name, count = count, ammo = (ammo or 0) > 0 and ammo or nil }
    if kind == Goods.VEHICLE then
        local found, class = carOf(tostring(name))
        out.label, out.class = label or found, class
    else
        labels[name] = labels[name] or Config.FrameworkItemLabel(name)
        out.label = label or labels[name]
    end
    return out
end

local function goodsOf(shop, gone)
    local missing, out, job = {}, {}, Window.job()
    for _, n in ipairs(gone or {}) do
        missing[n] = true
    end
    for _, good in ipairs(shop.goods) do
        if not missing[good.n] then
            local entry = shown(good.kind, good.name, good.count, good.label, good.ammo)
            entry.n, entry.price, entry.max, entry.category, entry.level, entry.to = good.n, good.price, good.max, good.category, good.level, good.to
            entry.shut = good.jobs and not RavenThings.jobOk(good.jobs, job and job.name, job and job.grade) or nil
            out[#out + 1] = entry
        end
    end
    return out
end

local function thingsOf(list)
    local out = {}
    for i, thing in ipairs(list or {}) do
        out[i] = shown(thing[1], thing[2], thing[3], thing[4])
    end
    return out
end

local pages = {}

function pages.welfare(page)
    local levels, store = {}, {}
    for i, level in ipairs(page.levels or {}) do
        levels[i] = { signs = level[1], open = level[2], low = level[3], tier = level[4] or nil, goods = thingsOf(level[5]) }
    end
    for i, row in ipairs(Wire.store.unpackAll(page.store)) do
        store[i] = shown(row.kind, row.name, row.count)
        store[i].id = row.kind
    end
    local why = page.why
    return {
        levels = levels, store = store, names = Wire.names.unpackAll(page.names), signs = page.signs, mine = page.mine, till = page.till, days = page.days,
        why = why and why ~= "signed_already" and (type(L[why]) == "string" and L[why] or why) or nil,
    }
end

function pages.rewards(rows)
    local out = {}
    for i, row in ipairs(Wire.rewards.unpackAll(rows)) do
        out[i] = { id = row.id, thing = shown(row.kind, row.name, row.count, row.label, row.ammo), month = row.month, board = row.board, place = row.place, why = row.why, at = row.at, till = row.till }
    end
    return out
end

local function pageOf(popup, page)
    return pages[popup] and pages[popup](page) or nil
end

--@ Everybody who waits hears that nothing comes any more
local function drop()
    local left = waiting
    waiting = {}
    for _, cb in pairs(left) do
        cb({ ok = false })
    end
end

---@param place table of the book
---@param data table What the server sent
function Window.show(place, data)
    local look, features, popup = Config.Look or {}, Window.book.features, place.popup
    local message = {
        screen = popup, title = place.label or L.ui[popup], locale = L.ui, months = L.months, currency = Config.Currency, idle = tonumber(Config.IdleSeconds) or nil,
        look = { scale = tonumber(look.scale) or 1, side = look[popup] or "center" }, rules = features[popup],
        images = Config.ImagePath, cars = Config.VehicleImages, logos = Config.GangLogos,
    }
    if popup == "shop" then
        message.cash, message.bank = data[1], data[2]
        message.pay, message.tax = place.pay, place.tax
        message.goods, message.categories = goodsOf(place.shop, data[3]), place.shop.categories
    else
        message.gangs, message.gang, message.page = Wire.gangs.unpackAll(data[1]), data[2], pageOf(popup, data[3])
        message.goods = place.shop and goodsOf(place.shop, data[4]) or nil
    end
    local again = open ~= nil
    if again then
        drop()
    end
    open = { place = place }
    send("open", message)
    if not again then
        SetNuiFocus(true, true)
    end
    RavenHooks.run("Opened", place.name, popup)
end

---@return boolean closed
function Window.close()
    if not open then
        return false
    end
    local place = open.place
    open = nil
    send("close")
    SetNuiFocus(false, false)
    holdPause()
    drop()
    Window.closed()
    RavenHooks.run("Closed", place.name, place.popup)
    return true
end

function Window.balances(cash, bank)
    if open and open.place.popup == "shop" then
        send("money", { cash = cash, bank = bank })
    end
end

function Window.gangs(rows, gang, page)
    if open and open.place.popup ~= "shop" then
        send("gangs", { gangs = Wire.gangs.unpackAll(rows), gang = gang, page = pageOf(open.place.popup, page) })
    end
end

function Window.answer(request, ok, ...)
    local cb = waiting[request]
    if not cb then
        return
    end
    waiting[request] = nil
    if ok then
        return cb({ ok = true })
    end
    local line, kind = Window.read(...)
    cb({ ok = false, text = line, waits = kind == "info" or nil })
end

local function ask(cb, what, ...)
    last = last + 1
    local request = last
    waiting[request] = cb
    TriggerServerEvent("raven_market:do", request, Wire.DOES[what], ...)
    SetTimeout(ANSWER_MS, function()
        if waiting[request] then
            waiting[request] = nil
            cb({ ok = false, text = L.database })
        end
    end)
end

local function whole(value)
    value = tonumber(value)
    return value and math.tointeger(value) or nil
end

---@param popup string|nil nil for every popup of a gang
local function on(name, popup, run)
    RegisterNUICallback(name, function(data, cb)
        if not open or type(data) ~= "table" or popup and open.place.popup ~= popup or not popup and open.place.popup == "shop" then
            return cb({ ok = false })
        end
        run(data, cb, open.place)
    end)
end

local function bought(cb, place, good, times)
    return function(result)
        if result.ok and good then
            RavenHooks.run("Bought", { popup = place.popup, place = place.name, kind = Goods.KINDS[good.kind], name = good.name, count = good.count * (times or 1) })
        end
        cb(result)
    end
end

on("buy", "shop", function(data, cb, place)
    local n, times = whole(data.n), whole(data.times)
    ask(bought(cb, place, place.shop.byN[n], times), "buy", n, times, data.way == "bank" and Price.BANK or Price.CASH)
end)

on("gangbuy", "gangshop", function(data, cb, place)
    local n, times = whole(data.n), whole(data.times)
    ask(bought(cb, place, place.shop.byN[n], times), "gangbuy", n, times, data.to == "gang" and Goods.GANG or data.to == "buyer" and Goods.BUYER or nil)
end)

on("sign", "welfare", function(_, cb)
    ask(cb, "sign")
end)

on("take", "welfare", function(data, cb)
    ask(cb, "take", whole(data.kind), data.name, whole(data.count))
end)

on("reward", "rewards", function(data, cb)
    ask(cb, "reward", whole(data.id))
end)

on("gang", nil, function(data, cb)
    ask(cb, "gang", whole(data.id))
end)

RegisterNUICallback("close", function(data, cb)
    cb({ ok = true })
    if Window.close() and type(data) == "table" and data.idle then
        Config.Hooks.Notify(L.idle_closed, "info", "idle_closed")
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and open then
        SetNuiFocus(false, false)
    end
end)

return Window
