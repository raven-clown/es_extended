GangShops = {}

--@ Tickets of a gang and what they buy. Tickets are taken first, and come back when the thing can not be handed over

local Shops = GangShops
local State, Views, Kinds, Goods, Stores, Cars = GangState, GangViews, GangKinds, GangGoods, GangStores, GangCars
local book = State.book
local NAMES <const> = { "item", "account", "weapon", "vehicle" }

local function may(actor)
    return actor.may and actor.may() or nil
end

local function alive(gang)
    return book.gangs[gang.id] ~= gang and "no_gang" or nil
end

--@ The player left or changed the character while they waited
local function elsewhere(actor)
    return (State.person(actor.source) or {}).identifier ~= actor.identifier and "offline" or nil
end

function Shops.on(gang)
    return State.on("shop", gang) and State.on("tickets", gang)
end

local function levelOf(gang)
    return Kinds.tier(State.kind(gang), gang.tier).shop
end

--@ Where a vehicle can go now, nil without the garage
---@return string|nil to "gang", "buyer" or "both"
local function places(gang, good)
    local gangs = good.to ~= "buyer" and Cars.on(gang)
    local buyer = good.to ~= "gang" and State.runs(Config.Garage.resource)
    return gangs and buyer and "both" or gangs and "gang" or buyer and "buyer" or nil
end

--@ The lowest tier that can buy it
local function firstTier(kind, level)
    for i = #kind.tiers, 1, -1 do
        if kind.tiers[i].shop >= level then
            return kind.tiers[i].name
        end
    end
end

---@return table page { rows, trades }
function Shops.page(gang, member)
    local kind, level, out = State.kind(gang), levelOf(gang), { rows = {}, trades = {} }
    for n, good in ipairs(Shops.on(gang) and not GangMarket.away("shop") and kind.shop or {}) do
        local to = good.kind == Goods.VEHICLE and places(gang, good) or nil
        if not Stores.missing(good) and (good.kind ~= Goods.VEHICLE or to) then
            out.rows[#out.rows + 1] = {
                n = n, kind = good.kind, name = good.name, label = good.label, count = good.count, ammo = good.ammo, type = good.type, price = good.price, to = to,
                low = good.level > level or nil, tier = good.level > level and firstTier(kind, good.level) or nil,
            }
        end
    end
    if State.can(gang, member, "ticket_trade") and member.source and not GangMarket.away("trade") then
        local names = {}
        for i, trade in ipairs(Stores.trades) do
            names[i] = trade.name
        end
        local held = #names > 0 and Config.FrameworkCounts(member.source, names) or {}
        for n, trade in ipairs(Stores.trades) do
            if not Stores.missing(trade) then
                out.trades[#out.trades + 1] = { n = n, name = trade.name, label = trade.label, count = trade.count, tickets = trade.tickets, have = held[trade.name] or 0 }
            end
        end
    end
    return out
end

--@ A new vehicle for the buyer, who gives it to the gang at once
---@return table|nil done { plate, to }
function Shops.deliver(actor, gang, good, to, reason)
    local plate = Config.GarageNew(actor.identifier, good.name, { type = good.type, garage = good.garage, reason = reason, plate = good.plate })
    if not plate then
        return nil
    end
    if to == "gang" and not Config.GaragePut(plate, gang.id, actor.identifier, true, actor.name) then
        if Config.GarageDelete(plate) then
            return nil
        end
        to = "buyer"
        Console.warning("shop", "%s got %s for %s, but it stayed with them", actor.name, plate, gang.name)
    end
    return { plate = plate, to = to }
end

local function hand(actor, gang, good, count, to)
    if good.kind == Goods.VEHICLE then
        return Shops.deliver(actor, gang, good, to, "gang shop")
    end
    return Config.FrameworkHand(actor.source, good, count, "Gang shop") and {} or nil
end

---@param times integer How often it is bought in one go
---@param to string|nil "gang" or "buyer", only for a vehicle that can go to both
function Shops.buy(actor, gang, n, times, to)
    local good = math.type(n) == "integer" and State.kind(gang).shop[n]
    if not good or Stores.missing(good) then
        return nil, "no_goods"
    end
    if not Goods.times(times) or good.kind >= Goods.WEAPON and times ~= 1 then
        return nil, "bad_count"
    end
    local count, price = good.count * times, good.price * times
    local where
    return State.change(function()
        local no = alive(gang) or may(actor) or elsewhere(actor) or not Shops.on(gang) and "cannot"
            or good.level > levelOf(gang) and "shop_tier" or Stores.tickets(gang) < price and "few_tickets" or nil
        if no then
            return no
        end
        if good.kind ~= Goods.VEHICLE then
            return Config.FrameworkHolds(actor.source, good, count)
        end
        where = places(gang, good)
        if where == "both" then
            where = (to == "gang" or to == "buyer") and to or nil
        elseif to ~= nil and to ~= where then
            --@ Never somewhere else than they chose
            where = nil
        end
        if not where then
            return "no_garage"
        end
        local cars = where == "gang" and Config.GarageCount(gang.id)
        return where == "gang" and (not cars and "no_garage" or cars >= Cars.room(gang) and "cars_full") or nil
    end, function()
        return RavenHooks.allow("WillBuy", State.info(gang), { kind = NAMES[good.kind], name = good.name, count = count, price = price, to = where }, State.actor(actor))
    end, function()
        if not Stores.save(gang, { Stores.ticketLine(gang, -price) }) then
            return nil, "failed"
        end
        --@ They can leave while it is saved. A vehicle still finds its owner
        local left = good.kind ~= Goods.VEHICLE and elsewhere(actor)
        local ok, done = true, nil
        if not left then
            ok, done = pcall(hand, actor, gang, good, count, where)
        end
        if not ok then
            Console.error("shop", "%s could not be handed to %s: %s", good.name, actor.name, tostring(done))
        end
        if not ok or not done then
            Stores.back(gang, Stores.ticketLine(gang, price))
            return nil, left or "not_handed"
        end
        State.write("bought", gang, actor, {
            thing = Goods.pack(good.kind, good.name, done.plate or count), before = done.to, after = tostring(price), title = "Gang shop", log = "shop",
        })
        Views.touch(gang)
        local info = State.info(gang)
        local bought = { kind = NAMES[good.kind], name = good.name, count = count, price = price, to = done.to, plate = done.plate }
        State.tell("bought", info, bought, actor.identifier)
        RavenHooks.run("Bought", info, bought, State.actor(actor))
        return { plate = done.plate, to = done.to }
    end)
end

--@ Items of the player for tickets of the gang
function Shops.trade(actor, gang, n, times)
    local trade = math.type(n) == "integer" and Stores.trades[n]
    if not trade or Stores.missing(trade) then
        return nil, "no_goods"
    end
    if not Goods.times(times) then
        return nil, "bad_count"
    end
    local count, tickets = trade.count * times, trade.tickets * times
    return State.change(function()
        return alive(gang) or may(actor) or elsewhere(actor) or Stores.tickets(gang) + tickets > Config.Tickets.most and "tickets_full"
            or (Config.FrameworkCounts(actor.source, { trade.name })[trade.name] or 0) < count and "few_items" or nil
    end, nil, function()
        local taken = Config.FrameworkTake(actor.source, trade.name, count, "Gang tickets")
        if taken < count or not Stores.save(gang, { Stores.ticketLine(gang, tickets) }) then
            if taken > 0 and (elsewhere(actor) and 0 or Config.FrameworkGive(actor.source, trade.name, taken, "Gang tickets")) < taken then
                Console.error("shop", "%s did not get %d %s back", actor.name, taken, trade.name)
            end
            return nil, taken < count and "few_items" or "failed"
        end
        State.write("ticket_trade", gang, actor, { thing = Goods.pack(Goods.ITEM, trade.name, count), after = tostring(tickets), title = "Gang tickets", log = "tickets" })
        Views.touch(gang)
        State.tell("tickets", State.info(gang), Stores.tickets(gang), tickets)
        return tickets
    end)
end

--@ For other scripts. What is over the most a gang can have is left out
---@param change integer Below 0 takes them away
---@return integer|nil tickets The gang has now
function Shops.add(actor, gang, change, reason)
    if math.type(change) ~= "integer" or change == 0 or math.abs(change) > 1000000000 then
        return nil, "bad_count"
    end
    return State.change(function()
        local has = Stores.tickets(gang)
        return alive(gang) or not State.on("tickets", gang) and "cannot" or change < 0 and has + change < 0 and "few_tickets" or change > 0 and has >= Config.Tickets.most and "tickets_full" or nil
    end, nil, function()
        local has = Stores.tickets(gang)
        local by = change > 0 and math.min(change, Config.Tickets.most - has) or change
        if not Stores.save(gang, { Stores.ticketLine(gang, by) }) then
            return nil, "failed"
        end
        State.write(by > 0 and "ticket_in" or "ticket_out", gang, actor, {
            note = type(reason) == "string" and GangText.clean(reason, 1, 80) or nil, after = tostring(math.abs(by)), title = "Gang tickets", log = "tickets",
        })
        Views.touch(gang)
        State.tell("tickets", State.info(gang), has + by, by)
        return has + by
    end)
end

return Shops
