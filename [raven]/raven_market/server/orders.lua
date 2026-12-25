MarketOrders = {}

--@ Purchases with tickets. Each one is written down before a ticket is taken, see shared/domain/order.lua. What could not be finished
--@ is looked at again until the buyer has the thing or the gang has its tickets

local Orders, Order, Goods, Hands, Stock, Marks = MarketOrders, MarketOrder, MarketGoods, MarketHands, MarketStock, RavenMarks

local settle <const> = Order.settle(Config.Settle, function(text, ...)
    Console.warning("config", "Config.Settle: " .. text, ...)
end)
local EVERY <const>, PATIENCE <const>, KEEP <const> = settle.every, settle.giveUp, settle.days
local CLEAN_EVERY <const> = 43200

local locks <const> = RavenLocks.new()
local wallet <const> = RavenWallet.new({ player = Config.FrameworkPlayerOf, save = Config.FrameworkSave, saved = Config.DatabaseMarks })

--@ { [id] = order } of everything that is not over. since is when somebody last could change it, handed that it is proven
local open = {}
local last, ready = 0, false

local function keyOf(identifier)
    return "player:" .. identifier
end

local function whatOf(order)
    return {
        popup = "gangshop", shop = order.shop, price = order.price, gang = order.gang,
        goods = { { kind = Goods.KINDS[order.kind], name = order.name, count = order.count, price = order.price } },
        to = order.kind == Goods.VEHICLE and (order.forgang and "gang" or "buyer") or nil, plate = order.plate,
    }
end

local function finish(order, state)
    local ok, err = pcall(Config.DatabaseFinish, order.id, state)
    if not ok then
        Console.error("orders", "purchase %d could not be closed, it is tried again: %s", order.id, tostring(err))
        return false
    end
    open[order.id] = nil
    return true
end

local function close(order)
    order.handed = true
    if finish(order, Marks.DONE) and order.kind ~= Goods.VEHICLE then
        wallet.unmark(order.identifier, Marks.given(order.id))
    end
end

---@return boolean back false when it has to be tried again
local function giveBack(order, late)
    local back = Config.GangReturn(Order.ref(order.id))
    if back == nil then
        return false
    end
    local tell = back and late and not order.told
    order.told = order.told or back
    if tell then
        Config.FrameworkLog("Tickets given back", ("%d tickets of gang %d"):format(order.price, order.gang), order.identifier, {
            { name = "For", value = ("%d %s"):format(order.count, order.name) },
        }, { gang = order.gang, price = order.price, thing = order.name, count = order.count, order = order.id })
        local player = Config.FrameworkPlayerOf(order.identifier)
        if player then
            Config.FrameworkNotify(player.source, "tickets_back", "info", order.price)
        end
        TriggerEvent("raven_market:returned", order.gang, whatOf(order))
        RavenHooks.run("Returned", order.gang, whatOf(order))
    end
    finish(order, Marks.CANCELLED)
    return true
end

--@ Puts it where it belongs
---@return boolean|nil handed nil when nobody knows
---@return string|nil why
local function deliver(order, playerId, good)
    if order.kind == Goods.VEHICLE then
        local opts, done, why, plate = { type = good.type, garage = good.garage, plate = order.plate }, nil, nil, nil
        if order.forgang then
            done, why, plate = Config.GangVehicle(playerId, order.gang, order.name, opts)
            order.plate, order.forgang = plate or order.plate, not (done and why == "buyer")
        else
            done = Config.GarageNew(order.identifier, order.plate, order.name, opts)
            if done == false then
                --@ A no can be a lost answer, the plate knows. It has to be theirs, somebody else may have got the plate first
                order.owner = order.identifier
                done = Config.GarageHas(order.plate, order.owner)
            elseif done == nil then
                done = Config.GarageHas(order.plate) or nil
            end
            return done, "no_garage"
        end
        if done == nil then
            done = Config.GarageHas(order.plate)
            if not why then
                done = done or nil
            end
        end
        return done, why or "no_garage"
    end
    --@ From here on nothing waits, so the thing and its number are saved together
    local player = Config.FrameworkPlayerOf(order.identifier)
    if not player then
        return false, "offline"
    end
    local why = player.fits({ order })
    if why then
        return false, why
    end
    local marks = player.marks()
    player.mark(Marks.with(marks, Marks.given(order.id)))
    if not Hands.give(player, { order }, ("Gang shop %s"):format(order.shop)) then
        player.mark(marks)
        return false, "not_handed"
    end
    return true
end

---@return boolean done, string|nil why
local function proceed(order, playerId, good)
    local written, begun = pcall(Config.DatabaseBegin, order)
    if not written or not begun then
        --@ It may be there after all, then it is cancelled later
        return false, "failed"
    end
    local paid, why = Config.GangPay(playerId, order.gang, order.price, { kind = good.kind, name = good.name, count = order.count, ammo = good.ammo, type = good.type, label = good.label }, Order.ref(order.id))
    if paid == nil then
        return false, "order_waits"
    elseif not paid then
        finish(order, Marks.CANCELLED)
        return false, why or "refused"
    end
    local handed
    handed, why = deliver(order, playerId, good)
    if handed == nil then
        return false, "order_waits"
    elseif not handed then
        if order.kind == Goods.VEHICLE then
            --@ The plate can be on a vehicle of somebody else by now, so from here on nobody asks for it again
            order.refused = true
            local ok, err = pcall(Config.DatabaseRefused, order.id)
            if not ok then
                Console.error("orders", "purchase %d could not be marked as refused: %s", order.id, tostring(err))
            end
        end
        return false, giveBack(order) and why or "order_waits"
    end
    --@ In the bag it counts once it is saved. If it is not, the player has it already and the next look closes it
    if good.kind == Goods.VEHICLE or wallet.saved(order.identifier, Marks.given(order.id)) then
        close(order)
    end
    return true
end

---@return string|nil why
local function refuses(gang, good, times)
    if not (gang.may or {}).shop then
        return "no_right"
    elseif (tonumber(gang.shop) or 0) < good.level then
        return "low_level"
    elseif (tonumber(gang.tickets) or 0) < good.price * times then
        return "few_tickets"
    end
end

---@param gang table of Config.GangsOf
---@param to integer|nil Goods.GANG or Goods.BUYER for a vehicle
---@param again fun(): table|nil, string|nil The gang as it is now, or why not
---@param asked integer When the player asked
local function buy(playerId, identifier, gang, place, good, times, to, again, asked)
    local count, price = good.count * times, good.price * times
    local order = {
        identifier = identifier, gang = gang.id, shop = place.shop.name, price = price, kind = good.kind, name = good.name, count = count, ammo = good.ammo,
        forgang = to == Goods.GANG,
    }
    local allowed, why = RavenHooks.allow("WillBuy", playerId, whatOf(order))
    if not allowed then
        return false, why or "refused"
    end
    --@ The hook or a purchase before this one took its time
    if GetGameTimer() ~= asked then
        gang, why = again()
        why = why or refuses(gang, good, times)
        if why then
            return false, why
        end
    end
    local player = Config.FrameworkPlayer(playerId)
    if not player or player.identifier ~= identifier then
        return false, "offline"
    elseif good.kind == Goods.VEHICLE then
        order.plate = Config.GaragePlate()
        if not order.plate then
            return false, "no_garage"
        end
    else
        why = player.fits({ order })
        if why then
            return false, why
        end
    end

    last = Marks.stamp(last, os.time())
    order.id, order.since, order.working = last, os.time(), true
    open[order.id] = order
    local ok, done
    ok, done, why = pcall(proceed, order, playerId, good)
    order.working, order.since = nil, os.time()
    if not ok then
        Console.error("orders", "purchase %d stopped, it is looked at again: %s", order.id, tostring(done))
        return false, "order_waits"
    elseif not done then
        return false, why
    end

    local what = whatOf(order)
    what.place = place.name
    Config.FrameworkLog("Bought with tickets", ("%s bought %d %s for %s"):format(player.name(), count, good.name, gang.name or gang.id), playerId, {
        { name = "Shop", value = place.shop.label },
        { name = "Tickets", value = tostring(price) },
        { name = "Gang", value = tostring(gang.name or gang.id) },
    }, { shop = place.shop.name, place = place.name, thing = good.name, kind = Goods.KINDS[good.kind], count = count, tickets = price, gang = gang.id, to = what.to, plate = order.plate, order = order.id })
    TriggerEvent("raven_market:bought", playerId, what)
    RavenHooks.run("Bought", playerId, what)
    return true
end

---@param again fun(): table|nil, string|nil The gang as it is now, or why not
---@return boolean done, string|nil why
function Orders.buy(playerId, player, gang, place, good, times, chosen, again)
    local asked = GetGameTimer()
    if not ready then
        return false, "gangs_off"
    elseif not Stock.has(good) then
        return false, "no_goods"
    end
    times = Goods.times(good, times)
    if not times then
        return false, "bad_amount"
    end
    local why = refuses(gang, good, times)
    if why then
        return false, why
    end
    local to
    if good.kind == Goods.VEHICLE then
        if not Config.GarageOn() then
            return false, "no_garage"
        end
        to = Goods.to(good, { gang = true, buyer = true }, chosen)
        if not to then
            return false, "choose_to"
        end
    elseif Config.FrameworkLocked(playerId) then
        return false, "locked"
    end
    return locks.run({ keyOf(player.identifier) }, buy, playerId, player.identifier, gang, place, good, times, to, again, asked)
end

--@ Whether the buyer or the garage has it. nil when nobody can say now
local function look(order)
    if order.handed then
        return true, true
    elseif order.refused then
        return false, true
    elseif order.kind == Goods.VEHICLE then
        return Config.GarageHas(order.plate, order.owner), true
    end
    local mark, player = Marks.given(order.id), Config.FrameworkPlayerOf(order.identifier)
    if player then
        if not Marks.has(player.marks(), mark) then
            return false, true
        end
        return wallet.saved(order.identifier, mark) or nil, true
    elseif Config.FrameworkLeaving(order.identifier) then
        return nil, false
    end
    local ok, marks = pcall(Config.DatabaseMarks, order.identifier)
    if not ok then
        return nil, false
    end
    return marks ~= nil and Marks.has(marks, mark), false
end

local function check(order)
    if order.working or open[order.id] ~= order then
        return
    end
    local handed, here = look(order)
    local step = Order.next(handed, here, os.time() - order.since, PATIENCE)
    if step == "close" then
        close(order)
    elseif step == "back" then
        giveBack(order, true)
    end
end

--@ Looks at everything that is not over. Whoever buys something right now is left for the next time, so nobody waits for them
function Orders.run()
    local list = {}
    for _, order in pairs(open) do
        list[#list + 1] = order
    end
    table.sort(list, function(a, b)
        return a.id < b.id
    end)
    for _, order in ipairs(list) do
        local key = keyOf(order.identifier)
        if not locks.busy(key) then
            local ok, err = pcall(locks.run, { key }, check, order)
            if not ok then
                Console.error("orders", "purchase %d: %s", order.id, tostring(err))
            end
        end
    end
end

--@ Somebody left: their row is only the last word after a while
function Orders.left(identifier)
    for _, order in pairs(open) do
        if order.identifier == identifier then
            order.since = os.time()
        end
    end
end

--@ Numbers of purchases that are over are of no use any more
function Orders.join(player)
    if not ready then
        return
    end
    local marks, kept = player.marks(), {}
    for _, mark in ipairs(marks) do
        if open[-mark] then
            kept[#kept + 1] = mark
        end
    end
    if #kept < #marks then
        player.mark(kept)
    end
end

---@return integer
function Orders.count()
    local count = 0
    for _ in pairs(open) do
        count = count + 1
    end
    return count
end

--@ Starts once the database is there
function Orders.start()
    while not ready do
        local ok, err = pcall(function()
            Config.DatabaseCreate()
            last = math.max(last, Config.DatabaseLast())
            for _, order in ipairs(Config.DatabaseOpen()) do
                order.since = os.time()
                open[order.id] = order
            end
        end)
        ready = ok
        if not ok then
            Console.error("orders", "the purchases could not be read, it is tried again: %s", tostring(err))
            Wait(EVERY * 1000)
        end
    end
    CreateThread(function()
        local cleaned = nil
        while true do
            if not cleaned or os.time() - cleaned >= CLEAN_EVERY then
                cleaned = os.time()
                pcall(Config.DatabaseClean, Marks.from(os.time() - KEEP * 86400))
            end
            Wait(EVERY * 1000)
            if next(open) then
                Orders.run()
            end
        end
    end)
end

return Orders
