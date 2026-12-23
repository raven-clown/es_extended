--@ The front of the shop: what a player sees in it, their orders and what they did here before

local Shop, Store, Till, History, Rules = GameshopServer, GameshopStore, GameshopTill, GameshopHistory, GameshopRules
local book = Shop.book
local ORDERS_MOST <const> = 15

--@ Who looks at the shop: { machine, point, identifier }. It stays while they open a box from it
local visits = {}
--@ Whose order is in memory, also after they closed the shop
local known = {}

local function numbersOf(playerId, player)
    local now, topup = os.time(), book.topup
    local out = { customs = {}, promos = {}, packages = {}, channels = {}, sets = {} }
    for _, name in ipairs(Store.purse(book)) do
        local count = Config.CustomActions[name] and player.count("custom", name) or 0
        out.customs[name] = count > 0 and count or nil
    end
    --@ { number of the promotion, seconds or 0, ... }
    for _, promo in ipairs(topup.promotions) do
        local open, seconds = Rules.isOpen(promo.open, now)
        if open and not Till.off[promo] then
            out.promos[#out.promos + 1], out.promos[#out.promos + 2] = promo.index, seconds or 0
        end
    end
    --@ What is closed, off or gone: { number of the set, seconds until it opens or 0, ... }
    for _, set in ipairs(book.sets) do
        if not set.gone and Store.sells(book, set) then
            local open, seconds = Rules.isOpen(set.open, now)
            if not open or not Shop.works(set) or not Shop.mayUse(playerId, player, set) then
                out.sets[#out.sets + 1], out.sets[#out.sets + 2] = set.index, not open and seconds or 0
            end
        end
    end
    if not topup.enable then
        return out
    end
    --@ { number of the package, price, points, bonus, left or -1, seconds until it goes or starts over, or 0, ... }
    for _, pack in ipairs(topup.packages) do
        if Till.sells(playerId, pack) then
            local quote = Till.quote(pack, nil, nil, player.identifier)
            local left, again = Till.left(pack, player.identifier, player.job)
            local _, seconds = Rules.isOpen(pack.open, now)
            for _, value in ipairs({ pack.index, quote.amount, quote.points, quote.bonus, left or -1, left == 0 and (again or 0) or seconds or 0 }) do
                out.packages[#out.packages + 1] = value
            end
        end
    end
    for _, channel in ipairs(topup.channels) do
        if Rules.isOpen(channel.open, now) and (channel.kind ~= "voucher" or Config.VoucherPhone ~= "") then
            out.channels[#out.channels + 1] = channel.index
        end
    end
    out.bonus = topup.own and Till.quote(nil, 10000, nil, player.identifier).bonus * 100 // math.max(1, math.floor(topup.rate * 100)) or nil
    return out
end

--@ { id, number of the package, number of the channel, price, points and bonus, status, seconds left to pay } of the order that is not finished
local function orderOf(identifier)
    local order = book.topup.enable and Till.order(identifier)
    if not order then
        return nil
    end
    local pack, channel = order.package and book.topup.package[order.package], book.topup.channel[order.channel]
    return { order.id, pack and pack.index or 0, channel and channel.index or 0, order.amount, order.points + order.bonus, order.status,
        order.created + book.topup.minutes * 60 - os.time() }
end

---@return string|nil why
local function barred(playerId, player, visit)
    if not book.store.enable then
        return "unavailable"
    end
    if not visit.machine and not book.store.anywhere then
        return "store_there"
    end
    if visit.machine then
        local why, extra = Shop.barredAt(playerId, player, visit.machine, visit.point)
        if why then
            return why, extra
        end
    elseif not Config.UseWhileDead and RavenHooks.blocks("IsDead", playerId) then
        return "dead"
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return "guarded"
    end
    if not Shop.mayUse(playerId, player, book.store) then
        return "no_access"
    end
    return nil
end

--@ main.lua asks this for every box that is opened from the shop
Shop.visiting = function(playerId, player, set)
    local visit = visits[playerId]
    if not visit or not Store.sells(book, set) then
        return "unavailable"
    end
    return barred(playerId, player, visit)
end

local function show(playerId, visit)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return
    end
    local why, extra = barred(playerId, player, visit)
    if why then
        visits[playerId] = nil
        return Shop.refuse(playerId, why, extra)
    end
    if known[playerId] and known[playerId] ~= player.identifier then
        Till.forget(known[playerId])
    end
    visit.identifier, known[playerId] = player.identifier, player.identifier
    visits[playerId] = visit
    local order = orderOf(player.identifier)
    local numbers = numbersOf(playerId, player)
    if visits[playerId] == visit then
        numbers.order = order
        TriggerClientEvent("raven_gameshop:store", playerId, numbers)
    end
end

RegisterNetEvent("raven_gameshop:enter", function(machineIndex, pointIndex)
    local playerId = source
    if Shop.limited(playerId) then
        return Shop.refuse(playerId, "busy")
    end
    local machine = math.type(machineIndex) == "integer" and book.machines[machineIndex] or nil
    if machineIndex ~= nil and not (machine and machine.store and math.type(pointIndex) == "integer" and machine.points[pointIndex]) then
        return Shop.refuse(playerId)
    end
    show(playerId, { machine = machine, point = machine and pointIndex or nil })
end)

--@ A box from the shop
RegisterNetEvent("raven_gameshop:visit", function(setIndex)
    local playerId = source
    if Shop.limited(playerId) then
        return Shop.refuse(playerId, "busy")
    end
    local set = math.type(setIndex) == "integer" and book.sets[setIndex]
    if not set or not visits[playerId] then
        return Shop.refuse(playerId)
    end
    Shop.show(playerId, { set = set, store = true })
end)

RegisterNetEvent("raven_gameshop:exit", function()
    visits[source] = nil
end)

--@ Everything about an order: is somebody there who may do this
---@return table|nil player
local function customer(playerId)
    if Shop.limited(playerId) then
        Shop.refuse(playerId, "busy")
        return nil
    end
    local player, visit = Config.FrameworkPlayer(playerId), visits[playerId]
    local why, extra = "unavailable", nil
    if player and visit and visit.identifier == player.identifier then
        why, extra = barred(playerId, player, visit)
    end
    if why then
        Shop.refuse(playerId, why, extra)
        return nil
    end
    return player
end

---@param why string|nil nil when it worked
local function answer(playerId, identifier, why, ...)
    local good = why == "slip_review"
    if why then
        Config.FrameworkNotify(playerId, why, good and "info" or "error", ...)
    end
    TriggerClientEvent("raven_gameshop:order", playerId, orderOf(identifier), not why or good)
end

RegisterNetEvent("raven_gameshop:buy", function(packIndex, satang, channelIndex)
    local playerId = source
    local player = customer(playerId)
    if player and math.type(packIndex) == "integer" and math.type(channelIndex) == "integer" then
        answer(playerId, player.identifier, Till.create(player, packIndex, satang, channelIndex))
    elseif player then
        Shop.refuse(playerId)
    end
end)

RegisterNetEvent("raven_gameshop:cancel", function()
    local playerId = source
    local player = customer(playerId)
    if player then
        answer(playerId, player.identifier, Till.cancel(player.identifier))
    end
end)

RegisterNetEvent("raven_gameshop:proof", function(kind, text)
    local playerId = source
    local player = customer(playerId)
    if player then
        answer(playerId, player.identifier, Till.proof(player.identifier, kind, text))
    end
end)

--@ kind is 1 for the top ups and 2 for the openings
RegisterNetEvent("raven_gameshop:history", function(kind)
    local playerId = source
    local player = customer(playerId)
    if player then
        TriggerClientEvent("raven_gameshop:history", playerId, kind == 1 and 1 or 2,
            kind == 1 and Till.history(player.identifier, History.rows) or History.of(player.identifier))
    end
end)

local function visitors(identifier, run)
    for playerId, visit in pairs(visits) do
        local player = visit.identifier == identifier and Config.FrameworkPlayer(playerId)
        if player and player.identifier == identifier then
            run(playerId, player)
        end
    end
end

Shop.counted = function(identifier)
    visitors(identifier, function(playerId, player)
        TriggerClientEvent("raven_gameshop:stocked", playerId, numbersOf(playerId, player))
    end)
end

Till.counted = Shop.points

--@ The staff or a script decided, so the QR code of that order must go
Till.decided = function(identifier)
    visitors(identifier, function(playerId)
        TriggerClientEvent("raven_gameshop:order", playerId, orderOf(identifier), false)
    end)
end

--@ An order was paid or refused, wherever the player is
Till.changed = function(identifier, order)
    local player = Config.FrameworkPlayerOf(identifier)
    if not player then
        return
    end
    if order.status == Till.status.paid and order.given == 1 then
        Config.FrameworkNotify(player.source, "topped_up", "success", order.points + order.bonus)
        TriggerClientEvent("raven_gameshop:paid", player.source, order.id, order.points + order.bonus)
    elseif order.status == Till.status.refused then
        Config.FrameworkNotify(player.source, "order_refused", "error", order.id)
    end
end

local function left(playerId)
    local identifier = known[playerId]
    visits[playerId], known[playerId] = nil, nil
    if identifier then
        Till.forget(identifier)
    end
end

Shop.dropped = left

local function money(text)
    return text and GameshopTopup.money(text) or nil
end

--@ The same as on a slip, so the slip of this transfer does not count again
local function transfer(number)
    number = number ~= nil and tostring(number):gsub("%s", "") or ""
    return number ~= "" and ("slip:" .. number):sub(1, 100) or nil
end

if Config.OrdersCommand then
    RegisterCommand(Config.OrdersCommand, function(playerId, args)
        local say, id = Shop.answerTo(playerId), math.tointeger(tonumber(args[1]))
        if not id then
            local rows = Till.waiting(ORDERS_MOST)
            for _, order in ipairs(rows) do
                say(("%d: %s (%s), %s with %s, received %s, %s, %s, %s"):format(order.id, order.name, order.identifier, Till.baht(order.amount), order.channel, Till.baht(order.received),
                    order.package or "own amount", order.ref or order.proof or "no number", Till.soldOut(order) and "the package was sold as often as it can be, " .. (order.note or "") or order.note or ""))
            end
            return say(#rows == 0 and "no order waits" or ("/%s order ok, /%s order ok 99.50 number-of-the-transfer, /%s order no"):format(Config.OrdersCommand, Config.OrdersCommand, Config.OrdersCommand))
        end
        if args[2] ~= "ok" and args[2] ~= "no" or args[3] and not money(args[3]) then
            return say(("/%s order ok, /%s order ok 99.50 number-of-the-transfer, /%s order no"):format(Config.OrdersCommand, Config.OrdersCommand, Config.OrdersCommand))
        end
        local by = playerId == 0 and "the console" or GetPlayerName(playerId)
        local why = Till.decide(id, args[2] == "ok", by, money(args[3]), transfer(args[4]))
        say(why or ("order %d is %s"):format(id, args[2] == "ok" and "paid" or "refused"))
    end, true)
end

if Config.PackageCommand then
    RegisterCommand(Config.PackageCommand, function(playerId, args)
        local say = Shop.answerTo(playerId)
        if not args[1] or not args[2] then
            return say(("/%s id or identifier, package, number of the payment"):format(Config.PackageCommand))
        end
        local by = playerId == 0 and "the console" or GetPlayerName(playerId)
        local id, why = Till.grant(args[1], args[2], args[3], by)
        if not id then
            Console.warning("topup", "the package %s for %s was not given: %s", args[2], args[1], tostring(why))
        end
        say(id and ("%s got %s, order %d"):format(args[1], args[2], id) or tostring(why))
    end, true)
end

---@return boolean shown The window of the shop, from anywhere
exports("openStore", function(playerId)
    playerId = tonumber(playerId)
    if not playerId or not book.store.enable then
        return false
    end
    show(playerId, {})
    return visits[playerId] ~= nil
end)

--@ Gives a package that was paid somewhere else. ref is the number of the payment there, the same one never counts twice. who is a player
--@ id or an identifier. Waits for the database
---@return integer|false order, string|nil why
exports("grantPackage", function(who, packageName, ref)
    local id, why = Till.grant(who, packageName, ref, GetInvokingResource() or "raven_gameshop")
    return id or false, why
end)

--@ Says that the money of an order arrived, for a program of yours that reads the messages of your bank. amount is in your money, left out it
--@ is the price of the order. ref is the number of the transfer as a slip shows it. A slip over the same money from that time goes to the staff
---@return boolean done, string|nil why
exports("completeOrder", function(id, amount, ref)
    if amount ~= nil and not money(amount) then
        return false, "bad amount"
    end
    local by = GetInvokingResource() or "raven_gameshop"
    local why = Till.decide(math.tointeger(tonumber(id)), true, by, money(amount), transfer(ref))
    return why == nil, why
end)

--@ The top ups of a player: { { id, package, channel, amount, points, status, created }, ... }
exports("getOrders", function(who, rows)
    local identifier = GameshopPurse.identifier(who)
    local out = {}
    for i, row in ipairs(identifier and Till.history(identifier, math.min(100, math.tointeger(tonumber(rows)) or 40)) or {}) do
        out[i] = { id = row[1], package = row[2] ~= 0 and row[2] or nil, channel = row[3], amount = row[4] / 100, points = row[5], status = row[6], created = row[7] }
    end
    return out
end)
