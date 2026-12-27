SkinWindow = {}

--@ The panel. It gets numbers, names and texts from here and sends back what the player tries on and wants

local Window, Parts, Wire, Pieces, Stage, Locks, Who = SkinWindow, SkinParts, SkinWire, SkinPieces, SkinStage, SkinLocks, SkinWho
local L <const> = Config.Locale
local currency <const> = tostring(Config.Currency or "$")

--@ $%s in a text is an amount of money, with the sign of the config
local function priced(texts)
    for key, text in pairs(texts) do
        if type(text) == "string" then
            texts[key] = text:gsub("%$%%s", function()
                return currency:gsub("%%", "%%%%") .. "%s"
            end)
        end
    end
end
priced(L)
priced(L.ui)

local ANSWER_MS <const> = 40000
local ZONES <const> = { "full", "head", "body", "legs", "feet" }

--@ { shop, skin = what is on show, sex } while the panel is open
local open = nil
--@ Requests the server has not answered yet: { [number] = cb }
local waiting, last = {}, 0

--@ main.lua fills these in
Window.book = nil
Window.read = function(...) end
Window.closed = function() end

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end
Window.send = send

--@ The key that closed the panel would open the pause menu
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

---@return table|nil shop
function Window.at()
    return open and open.shop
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

--@ What the server sent, as the page wants it

--@ Every key has a value, so the page never has to know what nothing is
local function whole(skin)
    local out = {}
    for _, key in ipairs(Parts.keys) do
        out[key] = Parts.value(skin, key)
    end
    return out
end

local function unpackSkin(raw)
    return whole(Parts.read(raw) or {})
end

local function lockView(row, full)
    local out = { id = row.id, part = row.part, sex = row.sex, pieces = { row.piece }, colours = row.colour ~= Locks.WHOLE and { row.colour } or nil, why = Pieces.who(row.who) }
    if full then
        out.who, out.by, out.at = Who.pack(row.who), row.by, row.at
    end
    return out
end

local function configLock(lock)
    return { part = lock.part, sex = lock.sex, pieces = lock.pieces, colours = lock.colours, why = Pieces.who(lock.who) }
end

--@ Both bodies in one list, a lock of the config that is for both stands in it once
local function locksView(raw)
    local out, seen = {}, {}
    for sex = 0, 1 do
        local set = type(raw) == "table" and raw[sex + 1] or {}
        for _, at in ipairs(set[1] or {}) do
            for _, lock in ipairs(Window.book.locks) do
                if lock.at == at and not seen[at] then
                    seen[at] = true
                    out[#out + 1] = configLock(lock)
                end
            end
        end
        for _, packed in ipairs(set[2] or {}) do
            out[#out + 1] = lockView(Wire.unpackLock(packed))
        end
    end
    return out
end

--@ Outfits with a piece that is not for the player: { { id, part }, ... }
local function marksView(shut)
    local out = {}
    for _, pair in ipairs(shut or {}) do
        out[#out + 1] = Parts.list[pair[2]] and { id = pair[1], part = Parts.list[pair[2]].name }
    end
    return out
end

local function closetView(raw, shut)
    if type(raw) ~= "table" then
        return nil
    end
    local missing, list = {}, {}
    for _, mark in ipairs(marksView(shut)) do
        missing[mark.id] = mark.part
    end
    for i, packed in ipairs(raw[1]) do
        local row = Wire.outfit.unpack(packed)
        list[i] = { id = row.id, name = row.name, sex = row.sex, clothes = Parts.read(row.data) or {}, shut = missing[row.id] }
    end
    return { list = list, slots = raw[2] }
end

local function choices(rows, third)
    local out = {}
    for i, row in ipairs(rows or {}) do
        out[i] = { name = row[1], label = row[2] or tostring(row[1]) }
        if third then
            out[i][third] = row[3]
        end
    end
    return out
end

local function staffView(raw)
    if type(raw) ~= "table" then
        return nil
    end
    local rights, locks, jobs = {}, {}, {}
    for i, right in ipairs(Wire.RIGHTS) do
        rights[right] = raw[1][i] == true
    end
    for i, packed in ipairs(raw[2] or {}) do
        locks[i] = lockView(Wire.unpackLock(packed), true)
    end
    for i, job in ipairs(raw[3] or {}) do
        jobs[i] = { name = job[1], label = job[2], grades = choices(job[3]) }
    end
    local fixed = {}
    for i, lock in ipairs(Window.book.locks) do
        fixed[i] = configLock(lock)
        fixed[i].id = "c" .. lock.at
    end
    return { rights = rights, locks = locks, fixed = fixed, jobs = jobs, gangs = choices(raw[4]), ranks = choices(raw[5], "most"), target = raw[6] }
end

local function partsOf(shop)
    local names = shop.parts
    if shop.staff then
        names = { "sex" }
        for _, part in ipairs(Parts.list) do
            if part.piece then
                names[#names + 1] = part.name
            end
        end
    end
    local out = {}
    for i, name in ipairs(names) do
        local part, rows = Parts.byName[name], {}
        for n, row in ipairs(part.rows) do
            rows[n] = { key = row.key, how = row.how, palette = row.palette, min = row.min }
        end
        out[i] = {
            name = name, index = part.index, group = part.group, focus = part.focus, piece = part.piece, colour = part.colour, rows = rows, price = shop.prices[name] or shop.prices.every or 0,
        }
    end
    return out, names
end

--@ Opening and closing

---@param raw table what the server sent: { skin, money, locks, closet, staff, again }
function Window.show(shop, raw)
    local features, look = Window.book.features, Config.Look or {}
    local view = features.view or {}
    if open then
        Window.drop()
    end
    local skin = unpackSkin(raw[1])
    local parts, names = partsOf(shop)
    local side = look.side == "left" and "left" or "right"
    local light = view.light and math.max(0, math.min(10, tonumber(Config.View.light) or 0)) or 0
    open = { shop = shop, names = names, side = side, skin = skin, light = light, again = raw[6] == true }
    if Config.FrameworkMakeRoom then
        Config.FrameworkMakeRoom()
    end
    Stage.start({ focus = parts[1] and parts[1].focus, light = light, people = view.people and Config.View.hide ~= false })
    --@ The numbers of pieces belong to the ped the server knows
    Config.FrameworkPreview(skin)
    local rules = Window.book.wardrobe
    send("open", {
        name = shop.name, mode = shop.staff and "staff" or shop.name == "creation" and "creation" or shop.wears and "closet" or "shop", title = shop.label or L.ui[shop.name] or L.ui.shop, icon = shop.icon or "shirt",
        locale = L.ui, currency = currency, idle = shop.name ~= "creation" and tonumber(Config.IdleSeconds) or nil, look = { side = side, scale = tonumber(look.scale) or 1 },
        pictures = type(Config.Pictures) == "table" and Config.Pictures or nil, search = features.search ~= false, first = shop.first or shop.staff and "torso" or nil, parts = parts, once = shop.prices.once, pay = shop.pay,
        cash = raw[2][1], bank = raw[2][2], skin = skin, limits = Pieces.limits(names, skin), palettes = Pieces.palettes(), pieces = Pieces.names(Parts.sex(skin)),
        locks = locksView(raw[3]), showLocked = features.locks and features.locks.show ~= false, canLock = features.locks ~= false,
        view = { turn = view.turn, zoom = view.zoom, light = view.light, people = view.people, bright = light, hide = Config.View.hide ~= false },
        closet = closetView(raw[4], raw[3] and raw[3][3]), rules = features.wardrobe and { save = features.wardrobe.save, buy = features.wardrobe.buy, send = features.wardrobe.send, most = rules.most, price = rules.price } or nil,
        staff = staffView(raw[5]),
    })
    SetNuiFocus(true, true)
    RavenHooks.run("Opened", shop.name)
end

--@ Everybody who waits hears that nothing comes any more
function Window.drop()
    local left = waiting
    waiting = {}
    for _, cb in pairs(left) do
        cb({ ok = false })
    end
end

---@param told boolean|nil The server closed it, it does not have to hear about it
---@return boolean closed
function Window.close(told)
    if not open then
        return false
    end
    local shop = open.shop
    open = nil
    send("close")
    SetNuiFocus(false, false)
    Stage.stop()
    holdPause()
    Window.drop()
    if not told then
        Window.closed()
    end
    RavenHooks.run("Closed", shop.name)
    return true
end

--@ What the server says while it is open

function Window.balances(cash, bank)
    if open then
        send("money", { cash = cash, bank = bank })
    end
end

--@ The character owns something else now
function Window.owned(raw)
    if open then
        local before = open.skin.sex
        open.skin = unpackSkin(raw)
        Config.FrameworkPreview(open.skin)
        send("skin", { skin = open.skin, limits = Pieces.limits(open.names, open.skin), pieces = open.skin.sex ~= before and Pieces.names(open.skin.sex) or nil })
    end
end

function Window.closet(raw, shut)
    if open then
        send("closet", { closet = closetView(raw, shut) })
    end
end

function Window.locks(raw)
    if open then
        send("locks", { locks = locksView(raw) })
        send("marks", { marks = marksView(raw[3]) })
    end
end

function Window.marks(raw)
    if open then
        send("marks", { marks = marksView(raw) })
    end
end

--@ One lock is new or has another rule, or is gone
---@param row table|integer
function Window.lock(row)
    if open then
        send("lock", type(row) == "table" and { lock = lockView(Wire.unpackLock(row), open.shop.staff) } or { gone = row })
    end
end

---@param left integer How many outfits staff can still take back
function Window.undo(left)
    if open then
        send("undo", { left = left })
    end
end

function Window.answer(request, ok, ...)
    local cb = waiting[request]
    if not cb then
        return
    end
    waiting[request] = nil
    if ok then
        return cb({ ok = true, value = (...) })
    end
    cb({ ok = false, text = Window.read(...) or L.refused })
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

local function ask(cb, what, ...)
    last = last + 1
    local request, args, wait = last, table.pack(...), turn()
    waiting[request] = cb
    local function go()
        if waiting[request] then
            TriggerServerEvent("raven_skin:do", request, Wire.DOES[what], table.unpack(args, 1, args.n))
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
            cb({ ok = false, text = L.database })
        end
    end)
end

--@ Clicks

local function int(value)
    value = tonumber(value)
    return value and math.tointeger(value) or nil
end

---@param run fun(data: table, cb: fun(answer: table))
local function on(name, run)
    RegisterNUICallback(name, function(data, cb)
        if not open or type(data) ~= "table" then
            return cb({ ok = false })
        end
        run(data, cb)
    end)
end

---@return table<string, integer>
local function readChanges(raw)
    local out = {}
    for key, value in pairs(type(raw) == "table" and raw or {}) do
        local entry, number = Parts.byKey[key], int(value)
        if entry and number then
            out[key] = math.max(entry.row.min, math.min(entry.row.max, number))
        end
    end
    return out
end

--@ Trying on. The answer has the new ends: another piece has other colours, another body has other pieces
on("try", function(data, cb)
    local changes = readChanges(data.changes)
    local sex, touched, seen = open.skin.sex, {}, {}
    for key, value in pairs(changes) do
        open.skin[key] = value
        local name = Parts.byKey[key].part.name
        if not seen[name] then
            seen[name] = true
            touched[#touched + 1] = name
        end
    end
    local now = open
    --@ Another body has to load first
    Config.FrameworkPreview(changes)
    if open ~= now then
        return cb({ ok = false })
    end
    local other = open.skin.sex ~= sex
    cb({ ok = true, limits = Pieces.limits(other and open.names or touched, open.skin), pieces = other and Pieces.names(open.skin.sex) or nil })
end)

local function done(cb)
    cb({ ok = true })
end

on("focus", function(data, cb)
    Stage.focus(data.name)
    done(cb)
end)

on("turn", function(data, cb)
    if (Window.book.features.view or {}).turn and tonumber(data.by) then
        Stage.turn(data.by * (tonumber(Config.View.turn) or 360))
    end
    done(cb)
end)

on("zoom", function(data, cb)
    if (Window.book.features.view or {}).zoom and tonumber(data.by) then
        Stage.zoom(data.by + 0.0)
    end
    done(cb)
end)

on("light", function(data, cb)
    if (Window.book.features.view or {}).light then
        Stage.light(tonumber(data.level) or 0)
    end
    done(cb)
end)

on("people", function(data, cb)
    if (Window.book.features.view or {}).people then
        Stage.people(data.on == true)
    end
    done(cb)
end)

on("hands", function(data, cb)
    Stage.hands(data.on == true)
    done(cb)
end)

--@ The page knows how wide it is, so the character can stand in the middle of the rest
on("frame", function(data, cb)
    local share = tonumber(data.share) or 0
    Stage.share(open.side == "left" and -share or share)
    done(cb)
end)

on("buy", function(data, cb)
    local shop, again, changes = open.shop, open.again, readChanges(data.changes)
    local before = {}
    for key, value in pairs(open.skin) do
        before[key] = value
    end
    ask(function(result)
        if result.ok then
            if shop.name == "creation" then
                RavenHooks.run("Created", again)
            else
                local names = {}
                for _, part in ipairs(Parts.list) do
                    for _, row in ipairs(part.rows) do
                        if changes[row.key] ~= nil then
                            names[#names + 1] = part.name
                            break
                        end
                    end
                end
                RavenHooks.run("Bought", shop.name, names)
            end
        end
        cb(result)
    end, "buy", Parts.pack(changes), data.way == "bank" and Wire.BANK or Wire.CASH)
end)

on("wear", function(data, cb)
    ask(cb, "wear", int(data.id))
end)

on("save", function(data, cb)
    ask(cb, "save", data.name)
end)

on("rename", function(data, cb)
    ask(cb, "rename", int(data.id), data.name)
end)

on("delete", function(data, cb)
    ask(cb, "delete", int(data.id))
end)

on("slot", function(data, cb)
    ask(cb, "slot", data.way == "bank" and Wire.BANK or Wire.CASH)
end)

local function people(cb)
    return function(result)
        if result.ok then
            local out = {}
            for i, packed in ipairs(result.value or {}) do
                out[i] = Wire.person.unpack(packed)
            end
            result.value = out
        end
        cb(result)
    end
end

on("near", function(_, cb)
    local at, found = GetEntityCoords(PlayerPedId()), {}
    for _, player in ipairs(GetActivePlayers()) do
        if player ~= PlayerId() then
            found[#found + 1] = { id = GetPlayerServerId(player), gap = #(GetEntityCoords(GetPlayerPed(player)) - at) }
        end
    end
    table.sort(found, function(a, b)
        return a.gap < b.gap
    end)
    local ids = {}
    for i = 1, math.min(#found, Wire.NEAR) do
        ids[i] = found[i].id
    end
    ask(people(cb), "near", ids)
end)

on("send", function(data, cb)
    ask(cb, "send", int(data.id), int(data.to))
end)

--@ Staff

on("lock", function(data, cb)
    local who, labels = {}, {}
    for i, row in ipairs(type(data.who) == "table" and data.who or {}) do
        row = type(row) == "table" and row or {}
        who[i] = { int(row[1]), math.type(row[2]) and int(row[2]) or row[2], int(row[3]) or 0 }
        labels[i] = type(row[4]) == "string" and row[4] or false
    end
    local part = Parts.byName[data.part]
    ask(cb, "lock", int(data.sex), part and part.index, int(data.piece), int(data.colour) or Locks.WHOLE, who, labels)
end)

on("unlock", function(data, cb)
    ask(cb, "unlock", int(data.id))
end)

on("players", function(data, cb)
    ask(people(cb), "players", tostring(data.text or ""))
end)

on("copy", function(data, cb)
    ask(function(result)
        if result.ok and type(result.value) == "table" then
            local value = result.value
            result.value = { id = value[1], name = value[2], sex = value[3], clothes = Parts.read(value[4]) or {} }
        end
        cb(result)
    end, "copy", int(data.id))
end)

for _, name in ipairs({ "put", "undo", "text" }) do
    on(name, function(_, cb)
        ask(cb, name)
    end)
end

on("give", function(data, cb)
    ask(cb, "give", int(data.id))
end)

on("store", function(data, cb)
    ask(cb, "store", data.name)
end)

--@ An answer for something the player does not look at any more
on("tell", function(data, cb)
    if type(data.text) == "string" then
        Config.Hooks.Notify(data.text, data.ok and "success" or "error")
    end
    done(cb)
end)

RegisterNUICallback("close", function(data, cb)
    cb({ ok = true })
    if open and open.shop.name == "creation" then
        return
    end
    if Window.close() and type(data) == "table" and data.idle then
        Config.Hooks.Notify(L.idle_closed, "info", "idle_closed")
    end
end)

Stage.lost = function()
    Window.close()
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and open then
        open = nil
        SetNuiFocus(false, false)
        Stage.stop(true)
    end
end)

return Window
