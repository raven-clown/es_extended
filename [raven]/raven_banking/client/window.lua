BankWindow = {}

--@ The window. It gets the texts, kinds and places from here and sends back what the player wants

local Window, Wire, Move, Number, Rights, Office = BankWindow, BankWire, BankMove, BankNumber, BankRights, BankOffice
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

--@ The window of staff and a receipt belong to no place, so walking away from one does not close them
function Window.free()
    return open ~= nil and (open.staff or open.slips) == true
end

local function accountsOf(rows)
    local out, features = {}, open.rules.features
    for i, account in ipairs(Wire.accounts.unpackAll(rows)) do
        local kind = Window.book.kinds[account.kind]
        local rights, can = account.rights or Rights.ALL, {}
        for _, name in ipairs(Rights.names(rights)) do
            can[name] = true
        end
        --@ The account of a job is called like the job, the one of a gang like the gang
        local label = (kind.jobs or kind.gangs) and account.person or kind.label
        out[i] = {
            number = account.number, text = Number.show(account.number, Config.NumberFormat), color = account.color, balance = account.balance,
            name = account.name ~= "" and account.name or label, own = account.name, main = kind.name == "main", kind = kind.index, label = label,
            role = account.role or "owner", rights = rights, can = can, once = account.once, day = account.day, till = account.till, person = account.person,
            frozen = account.frozen, closing = account.closing, notice = account.notice, why = account.why and L[account.why] or nil,
            many = kind.share ~= nil or kind.jobs ~= nil or kind.gangs ~= nil, equal = kind.share ~= nil and kind.share.equal, job = kind.jobs ~= nil,
            invite = open.rules.members and features.share and kind.share ~= nil and can.people == true, both = kind.close.both == true, split = kind.close.split == true,
            start = kind.share and kind.share.rights or 0, lock = account.lock, goal = account.goal, ask = account.ask, envelope = account.envelope,
        }
    end
    return out
end

local function invitesOf(rows)
    local out = {}
    for i, row in ipairs(Wire.invites.unpackAll(rows or {})) do
        local kind = Window.book.kinds[row.kind]
        out[i] = {
            number = row.number, name = row.name ~= "" and row.name or kind.label, person = row.person, till = row.till,
            rights = not kind.share.equal and row.rights or nil,
        }
    end
    return out
end

local function shown(number)
    return number and Number.show(number, Config.NumberFormat) or nil
end

--@ What waits for a second person
local function approvalsOf(rows)
    local out = {}
    for i, row in ipairs(Wire.approvals.unpackAll(rows or {})) do
        out[i] = {
            id = row.id, kind = row.kind, label = L.asks[row.kind], number = row.number, amount = row.amount, who = row.who, me = row.me == true, other = shown(row.other),
            person = row.person, people = row.people, every = row.every, note = row.note, till = row.till,
        }
    end
    return out
end

--@ What the page has to know about the switches
local function featuresOf(features)
    local pin, payall, schedule, confirm = features.pin, features.payAll, features.schedule, features.confirm
    local every, screen = {}, open.channel.screen
    for i, name in ipairs(schedule and Office.EVERY or {}) do
        if schedule[name] then
            every[#every + 1] = { index = i, name = name }
        end
    end
    return {
        number = features.number ~= false, playerId = features.playerId ~= false, notice = features.notice ~= false, slip = features.slip ~= false,
        pin = pin and { digits = pin.digits, must = pin.must } or false, payAll = payall and { most = payall.most } or false,
        schedule = schedule and #every > 0 and { every = every, least = schedule.least } or false,
        confirm = confirm and { from = confirm.from, with = confirm.with, seconds = confirm.seconds, own = confirm.own } or false,
        favorites = features.favorites ~= false, print = features.slipItem ~= false and features.slip ~= false and (screen == "atm" or screen == "branch"),
    }
end

local function rule(raw)
    return raw and { most = raw.most, least = raw.least, day = raw.day, fee = raw.fee } or false
end

--@ What the player can open here, and how many they can have of it
local function kindsOf()
    local out, job = {}, Window.job()
    for _, kind in ipairs(open.rules.open and Window.book.kinds or {}) do
        local most = (not open.place or Window.book.takes(open.place, kind.name)) and Window.book.opens(kind, open.rules.features, job and job.name, job and job.grade)
        if most then
            out[#out + 1] = {
                index = kind.index, label = kind.label, color = kind.color, most = most, price = kind.create and kind.create.price, job = kind.jobs ~= nil,
                people = kind.share and kind.share.most or nil, room = kind.share and not kind.jobs and kind.share.perPlayer > 0 and kind.share.perPlayer or nil,
            }
        end
    end
    return out
end

--@ What somebody can be allowed, and the sets to choose from
local function rightsOf()
    local list = {}
    for i, name in ipairs(Rights.LIST) do
        list[i] = { name = name, label = L.rights[name], bit = Rights.BIT[name] }
    end
    return { list = list, sets = Window.book.sets, out = Rights.OUT, people = Rights.BIT.people }
end

---@param place table|nil
---@param pointIndex integer
---@param payee table|nil { number, person } at a sign
---@param approvals table|nil What waits for a second person, in a branch
function Window.open(place, pointIndex, channel, accounts, cash, invites, payee, approvals)
    local again = open ~= nil
    open = { place = place, point = pointIndex, channel = channel, rules = place and place.rules or channel.rules }
    local rules = open.rules
    send("open", {
        screen = channel.screen, title = place and place.named and place.label or channel.label, accounts = accountsOf(accounts), invites = invitesOf(invites), approvals = approvalsOf(approvals), cash = cash,
        quick = channel.quick, colors = Config.Colors, kinds = kindsOf(), locale = L.ui, months = L.months, currency = Config.Currency,
        idle = tonumber(Config.IdleSeconds) or nil, format = Config.NumberFormat, nameMost = Config.NameMost, noteMost = Config.NoteMost, most = Config.AmountMost,
        rules = {
            deposit = rule(rules.deposit), withdraw = rule(rules.withdraw), transfer = rule(rules.transfer),
            history = rules.history, open = rules.open, close = rules.close, settings = rules.settings, members = rules.members,
        },
        features = featuresOf(rules.features),
        rights = rightsOf(),
        payee = payee and { number = payee[1], person = payee[2], text = Number.show(payee[1], Config.NumberFormat), amount = place and place.amount } or nil,
    })
    if not again then
        SetNuiFocus(true, true)
        RavenHooks.run("Opened", place and place.name, channel.screen)
    end
end

--@ The window of staff. It has no place, no channel and no accounts of the player
function Window.staff(features)
    local again = open ~= nil
    open = { staff = true, channel = { screen = "admin" } }
    send("open", {
        screen = "admin", title = L.ui.admin, colors = Config.Colors, locale = L.ui, months = L.months, currency = Config.Currency, format = Config.NumberFormat,
        rights = rightsOf(), rules = { history = true }, features = features,
    })
    if not again then
        SetNuiFocus(true, true)
        RavenHooks.run("Opened", nil, "admin")
    end
end

--@ Receipts a player holds in their hands. Like the window of staff it belongs to no place
---@param rows table[] rows of Wire.slips, packed
function Window.slips(rows)
    if open then
        return
    end
    open = { slips = true, channel = { screen = "slip" } }
    send("open", {
        screen = "slip", title = L.ui.receipt, slips = Window.slipsOf(rows), colors = Config.Colors, locale = L.ui, months = L.months, currency = Config.Currency,
        format = Config.NumberFormat, rules = {}, features = {},
    })
    SetNuiFocus(true, true)
    RavenHooks.run("Opened", nil, "slip")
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

function Window.accounts(rows, cash, invites, approvals)
    if open and not Window.free() then
        send("accounts", { accounts = accountsOf(rows), invites = invitesOf(invites), approvals = approvalsOf(approvals), cash = cash, kinds = kindsOf() })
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
            cb({ ok = false, text = Window.free() and L.staff_database or L.database })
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
    local line, _, code = Window.read(...)
    --@ asked: nothing left yet, but it is on its way to a second person. ask: what the player has to do first
    cb({ ok = false, text = line, asked = code == "approval_asked" or nil, ask = code == "confirm" and "hold" or code == "confirm_pin" and "pin" or nil })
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
            where = row.place ~= 0 and whereOf(row) or nil, who = row.who ~= 0 and row.who or nil,
            other = row.other and Number.show(row.other, Config.NumberFormat) or nil, person = row.person, note = row.note,
        }
    end
    return out
end

function Window.slipsOf(rows)
    local out = {}
    for i, row in ipairs(Wire.slips.unpackAll(rows)) do
        out[i] = {
            row = {
                id = row.id, at = Move.at(row.id), label = L.history[Move.KINDS[row.kind]] or "", kind = Move.KINDS[row.kind], amount = row.amount, fee = row.fee,
                where = row.place ~= 0 and whereOf(row) or nil, other = row.other and Number.show(row.other, Config.NumberFormat),
                person = row.to, note = row.note,
            },
            account = { name = row.person, text = Number.show(row.number, Config.NumberFormat) },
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

---@param staff boolean|nil For the window of staff
local function on(name, run, staff)
    RegisterNUICallback(name, function(data, cb)
        if not open or open.slips or type(data) ~= "table" or (open.staff == true) ~= (staff == true) then
            return cb({ ok = false })
        end
        run(data, cb)
    end)
end

on("history", function(data, cb)
    ask("raven_banking:read", cb, function(rows, more, days, count, today)
        return { ok = true, rows = rowsOf(rows), more = more == true, days = days, count = count, today = today }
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

on("player", function(data, cb)
    ask("raven_banking:read", cb, function(number, name, id)
        return { ok = true, number = number, text = Number.show(number, Config.NumberFormat), name = name, id = id }
    end, Wire.READS.player, whole(data.id))
end)

on("members", function(data, cb)
    ask("raven_banking:read", cb, function(rows, grades, give)
        return { ok = true, rows = Wire.members.unpackAll(rows), grades = Wire.grades.unpackAll(grades), give = give }
    end, Wire.READS.members, whole(data.number))
end)

--@ Events whose text is an amount
local SUMS <const> = { waits = true, approved = true, denied = true, payall = true, schedule = true, unschedule = true }

local function logOf(rows)
    local out = {}
    for i, row in ipairs(Wire.log.unpackAll(rows)) do
        local name = Move.DEEDS[row.kind]
        --@ 0 is the player who reads, nobody at all is a script or the console
        out[i] = {
            id = row.id, at = Move.at(row.id), kind = name, label = L.log[name] or "", who = row.who ~= 0 and row.who or row.who == 0 and L.ui.you or nil,
            person = row.person == 0 and L.ui.you or row.person, rights = row.rights ~= 0 and row.rights or nil,
            text = SUMS[name] and tonumber(row.text) and Config.Currency .. Window.money(math.tointeger(tonumber(row.text))) or row.text,
        }
    end
    return out
end

on("log", function(data, cb)
    ask("raven_banking:read", cb, function(rows)
        return { ok = true, rows = logOf(rows) }
    end, Wire.READS.log, whole(data.number))
end)

on("people", function(_, cb)
    ask("raven_banking:read", cb, function(near, recent, pinned)
        local function list(rows)
            local out = {}
            for i, row in ipairs(Wire.people.unpackAll(rows)) do
                out[i] = { number = row.number, text = Number.show(row.number, Config.NumberFormat), name = row.person, nick = row.name }
            end
            return out
        end
        return { ok = true, nearby = list(near), recent = list(recent), pinned = list(pinned) }
    end, Wire.READS.people)
end)

on("schedules", function(data, cb)
    ask("raven_banking:read", cb, function(rows)
        local out = {}
        for i, row in ipairs(Wire.schedules.unpackAll(rows)) do
            row.other = shown(row.other)
            row.mine = row.mine == true
            out[i] = row
        end
        return { ok = true, rows = out }
    end, Wire.READS.schedules, whole(data.number))
end)

on("staff", function(data, cb)
    ask("raven_banking:read", cb, function(counts)
        local out = {}
        for i, count in ipairs(counts) do
            out[i] = { who = i, label = L.ui["who_" .. Office.WHO[i]], count = count }
        end
        return { ok = true, rows = out }
    end, Wire.READS.staff, whole(data.number))
end)

--@ What went well comes back with a text for the window
local DONE <const> = {
    deposit = "deposited", withdraw = "withdrawn", transfer = "transferred", open = "opened", close = "closed_account", settings = "settings_saved", invite = "added",
    answer = "declined", member = "member_saved", remove = "removed", leave = "left", owner = "owner_given", grade = "member_saved", keep = "kept",
    unlock = "pin_right", code = "pin_saved", judge = "approval_done", payall = "payall_started", schedule = "schedule_added", unschedule = "schedule_ended",
    favorite = "favorite_saved", print = "slip_printed",
}
--@ The same when the server says so with its second value. For money that is still on its way it is checking
local ELSE <const> = { close = "close_sent", invite = "invited", answer = "joined" }

local function act(name, cb, ...)
    ask("raven_banking:move", cb, function(id, pending, amount, fee)
        local done = L[pending and (ELSE[name] or "checking") or DONE[name]]
        return { ok = true, id = id, pending = pending == true, amount = amount, fee = fee, text = done:find("%s", 1, true) and done:format(Window.money(amount)) or done }
    end, Wire.DOES[name], ...)
end

on("deposit", function(data, cb)
    act("deposit", cb, whole(data.number), whole(data.amount))
end)

on("withdraw", function(data, cb)
    act("withdraw", cb, whole(data.number), whole(data.amount))
end)

--@ true after the button was held, false when it just went down, or the PIN
local function sure(value)
    if type(value) == "boolean" then
        return value
    end
    return text(value)
end

on("transfer", function(data, cb)
    act("transfer", cb, whole(data.number), whole(data.amount), tostring(whole(data.to) or ""), text(data.note), sure(data.confirm))
end)

--@ name is what the player calls them, false takes them off the list
on("favorite", function(data, cb)
    act("favorite", cb, whole(data.to), data.name ~= false and (text(data.name) or ""))
end)

on("print", function(data, cb)
    act("print", cb, whole(data.number), whole(data.id))
end)

on("unlock", function(data, cb)
    act("unlock", cb, whole(data.number), text(data.code))
end)

--@ An empty text takes the PIN away
on("code", function(data, cb)
    act("code", cb, whole(data.number), text(data.code) or "")
end)

on("judge", function(data, cb)
    act("judge", cb, whole(data.id), data.yes == true)
end)

on("payall", function(data, cb)
    act("payall", cb, whole(data.number), whole(data.amount), whole(data.who), text(data.note))
end)

on("schedule", function(data, cb)
    act("schedule", cb, whole(data.number), whole(data.amount), tostring(whole(data.to) or ""), text(data.note), whole(data.every), whole(data.times),
        sure(data.confirm))
end)

on("unschedule", function(data, cb)
    act("unschedule", cb, whole(data.id))
end)

on("create", function(data, cb)
    act("open", cb, whole(data.kind), whole(data.color), text(data.name))
end)

on("closeAccount", function(data, cb)
    act("close", cb, whole(data.number))
end)

local WHO <const> = {}
for i, name in ipairs(Wire.WHO) do
    WHO[name] = i
end

on("settings", function(data, cb)
    act("settings", cb, whole(data.number), whole(data.color), text(data.name), whole(data.notice), whole(data.goal), WHO[data.ask], WHO[data.envelope])
end)

on("invite", function(data, cb)
    act("invite", cb, whole(data.number), tostring(whole(data.to) or ""), whole(data.rights), whole(data.once), whole(data.day), whole(data.days))
end)

on("answer", function(data, cb)
    act("answer", cb, whole(data.number), data.yes == true)
end)

on("member", function(data, cb)
    act("member", cb, whole(data.number), whole(data.uid), whole(data.rights), whole(data.once), whole(data.day), whole(data.days))
end)

on("grade", function(data, cb)
    act("grade", cb, whole(data.number), whole(data.grade), whole(data.rights), whole(data.once), whole(data.day))
end)

for _, name in ipairs({ "remove", "owner" }) do
    on(name, function(data, cb)
        act(name, cb, whole(data.number), whole(data.uid))
    end)
end

for _, name in ipairs({ "leave", "keep" }) do
    on(name, function(data, cb)
        act(name, cb, whole(data.number))
    end)
end

--@ What client/admin.lua builds on
Window.ask, Window.on, Window.whole, Window.text, Window.rowsOf, Window.logOf = ask, on, whole, text, rowsOf, logOf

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
