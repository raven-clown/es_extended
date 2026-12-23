BankWindow = {}

--@ The window. It gets the texts, kinds and places from here and sends back what the player wants

local Window, Wire, Move, Number, Things = BankWindow, BankWire, BankMove, BankNumber, RavenThings
local L <const> = Config.Locale
--@ $%s in a text is an amount of money, with the sign of the config
for key, text in pairs(L) do
    if type(text) == "string" then
        L[key] = text:gsub("%$%%s", function()
            return tostring(Config.Currency):gsub("%%", "%%%%") .. "%s"
        end)
    end
end
local ANSWER_MS <const> = 30000

--@ { place, channel, rules } while it is open
local open = nil
--@ Requests the server has not answered yet: { [number] = cb }
local waiting, last = {}, 0

--@ main.lua fills these in
Window.book = nil
Window.job = function() end
Window.read = function(...) end
Window.closed = function(place) end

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

function Window.shown()
    return open ~= nil
end

local function accountsOf(rows)
    local out = {}
    for i, account in ipairs(Wire.accounts.unpackAll(rows)) do
        local kind = Window.book.kinds[account.kind]
        out[i] = {
            number = account.number, text = Number.show(account.number, Config.NumberFormat), color = account.color, balance = account.balance,
            name = account.name ~= "" and account.name or kind.label, own = account.name, main = kind.name == "main", kind = kind.index, label = kind.label,
        }
    end
    return out
end

local function rule(raw)
    return raw and { most = raw.most, least = raw.least, day = raw.day, fee = raw.fee } or false
end

--@ What the player can open here, and how many they can have of it
local function kindsOf()
    local out, job = {}, Window.job()
    for _, kind in ipairs(open.rules.open and Window.book.kinds or {}) do
        local create = kind.create
        if create and (not open.place or Window.book.takes(open.place, kind.name)) and Things.jobOk(create.jobs, job and job.name, job and job.grade) then
            out[#out + 1] = { index = kind.index, label = kind.label, color = kind.color, most = create.most, price = create.price }
        end
    end
    return out
end

---@param place table|nil
---@param pointIndex integer
function Window.open(place, pointIndex, channel, accounts, cash)
    local again = open ~= nil
    open = { place = place, point = pointIndex, channel = channel, rules = place and place.rules or channel.rules }
    local rules = open.rules
    send("open", {
        screen = channel.screen, title = place and place.named and place.label or channel.label, accounts = accountsOf(accounts), cash = cash,
        quick = channel.quick, colors = Config.Colors, kinds = kindsOf(), locale = L.ui, months = L.months, currency = Config.Currency,
        idle = tonumber(Config.IdleSeconds) or nil, format = Config.NumberFormat, nameMost = Config.NameMost, noteMost = Config.NoteMost, most = Config.AmountMost,
        rules = {
            deposit = rule(rules.deposit), withdraw = rule(rules.withdraw), transfer = rule(rules.transfer),
            history = rules.history, open = rules.open, close = rules.close, settings = rules.settings,
        },
    })
    if not again then
        SetNuiFocus(true, true)
        RavenHooks.run("Opened", place and place.name, channel.screen)
    end
end

--@ Everybody who waits hears that nothing comes any more
local function drop()
    local left = waiting
    waiting = {}
    for _, cb in pairs(left) do
        cb({ ok = false })
    end
end

---@return boolean closed
function Window.close()
    if not open then
        return false
    end
    local was = open
    open = nil
    send("close")
    SetNuiFocus(false, false)
    holdPause()
    drop()
    Window.closed(was.place)
    RavenHooks.run("Closed", was.place and was.place.name, was.channel.screen)
    return true
end

function Window.accounts(rows, cash)
    if open then
        send("accounts", { accounts = accountsOf(rows), cash = cash })
    end
end

--@ Asks the server and answers the page when it did
---@param shape fun(...): table What the page gets from the values of the server
local function ask(event, cb, shape, ...)
    last = last + 1
    local request = last
    waiting[request] = function(data, ...)
        cb(data or shape(...))
    end
    TriggerServerEvent(event, request, ...)
    SetTimeout(ANSWER_MS, function()
        if waiting[request] then
            waiting[request] = nil
            cb({ ok = false, text = L.database })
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
        return cb(nil, ...)
    end
    cb({ ok = false, text = (Window.read(...)) })
end

--@ Where something happened: the name of the place, or its channel and the street
local function whereOf(row)
    local place = Window.book.places[row.place]
    if not place then
        return nil
    end
    if place.named then
        return place.label
    end
    local street = RavenHooks.ask("PlaceName", nil, row.x, row.y)
    return street and street ~= "" and ("%s, %s"):format(place.label, street) or place.label
end

local function rowsOf(rows)
    local out = {}
    for i, row in ipairs(Wire.history.unpackAll(rows)) do
        out[i] = {
            id = row.id, at = Move.at(row.id), label = L.history[Move.KINDS[row.kind]] or "", kind = Move.KINDS[row.kind], amount = row.amount, after = row.after,
            where = row.place ~= 0 and whereOf(row) or nil, who = row.who == 0 and L.ui.you or row.who or nil, mine = row.who == 0,
            other = row.other and Number.show(row.other, Config.NumberFormat) or nil, person = row.person, note = row.note,
        }
    end
    return out
end

local function whole(value)
    value = tonumber(value)
    return value and math.tointeger(value) or nil
end

local function text(value)
    return type(value) == "string" and value or nil
end

local function on(name, run)
    RegisterNUICallback(name, function(data, cb)
        if not open or type(data) ~= "table" then
            return cb({ ok = false })
        end
        run(data, cb)
    end)
end

on("history", function(data, cb)
    ask("raven_banking:read", cb, function(rows, more, into, out)
        return { ok = true, rows = rowsOf(rows), more = more == true, into = into, out = out }
    end, Wire.READS.history, whole(data.number), whole(data.before))
end)

on("number", function(data, cb)
    local number = Number.read(text(data.number))
    if not number then
        return cb({ ok = false, text = L.bad_number })
    end
    ask("raven_banking:read", cb, function(found, name, kind)
        local own = kind and Window.book.kinds[kind]
        return { ok = true, number = found, text = Number.show(found, Config.NumberFormat), name = name ~= "" and name or own and own.label or "", own = kind ~= nil }
    end, Wire.READS.number, tostring(number))
end)

on("people", function(_, cb)
    ask("raven_banking:read", cb, function(near, recent)
        local function list(rows)
            local out = {}
            for i, row in ipairs(Wire.people.unpackAll(rows)) do
                out[i] = { number = row.number, text = Number.show(row.number, Config.NumberFormat), name = row.person }
            end
            return out
        end
        return { ok = true, nearby = list(near), recent = list(recent) }
    end, Wire.READS.people)
end)

--@ What went well comes back with a text for the window
local DONE <const> = { deposit = "deposited", withdraw = "withdrawn", transfer = "transferred", open = "opened", close = "closed_account", settings = "settings_saved" }

local function act(name, cb, ...)
    ask("raven_banking:move", cb, function(id, pending, amount, fee)
        local done = L[pending and "checking" or DONE[name]]
        return { ok = true, id = id, pending = pending == true, amount = amount, fee = fee, text = done:find("%s", 1, true) and done:format(Window.money(amount)) or done }
    end, Wire.DOES[name], ...)
end

on("deposit", function(data, cb)
    act("deposit", cb, whole(data.number), whole(data.amount))
end)

on("withdraw", function(data, cb)
    act("withdraw", cb, whole(data.number), whole(data.amount))
end)

on("transfer", function(data, cb)
    act("transfer", cb, whole(data.number), whole(data.amount), tostring(whole(data.to) or ""), text(data.note))
end)

on("create", function(data, cb)
    act("open", cb, whole(data.kind), whole(data.color), text(data.name))
end)

on("closeAccount", function(data, cb)
    act("close", cb, whole(data.number))
end)

on("settings", function(data, cb)
    act("settings", cb, whole(data.number), whole(data.color), text(data.name))
end)

RegisterNUICallback("close", function(data, cb)
    cb({ ok = true })
    if Window.close() and type(data) == "table" and data.idle then
        Config.Hooks.Notify(L.idle_closed, "info", "idle_closed")
    end
end)

--@ 25000 as 25,000
function Window.money(value)
    local digits = tostring(value)
    if math.type(value) ~= "integer" then
        return digits
    end
    local sign, rest = digits:match("^(%-?)(%d+)$")
    return sign .. rest:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and open then
        SetNuiFocus(false, false)
    end
end)

return Window
