GangMarket = {}

--@ For a resource with a shop of its own, raven_market or raven_economy: tickets, the welfare and the rewards without the window of the
--@ gangs, and which parts this window leaves to them. Every export looks at the player, the membership and the right again

local Market = GangMarket
local State, Views, Goods, Kinds, Stores, Shops = GangState, GangViews, GangGoods, GangKinds, GangStores, GangShops
local Welfares, Rewards, Cars = GangWelfares, GangRewards, GangCars
local book = State.book
local PARTS <const> = { shop = true, trade = true, welfare = true, rewards = true }
local LONGEST_REF <const> = 80

--@ { [part] = { [resource] = true } }
local taken = {}

---@return boolean away Another resource does this part now
function Market.away(part)
    return taken[part] ~= nil
end

---@return table<string, true>|nil parts Every part this window leaves out
function Market.parts()
    local out
    for part in pairs(taken) do
        out = out or {}
        out[part] = true
    end
    return out
end

local function lift(part, resource)
    if not taken[part] or not taken[part][resource] then
        return false
    end
    taken[part][resource] = nil
    if not next(taken[part]) then
        taken[part] = nil
    end
    return true
end

--@ From now on the window of the gangs hides this part and refuses it, until the resource that asks stops
---@param part string "shop", "trade", "welfare" or "rewards"
exports("takeOver", function(part)
    if not PARTS[part] then
        return false
    end
    taken[part] = taken[part] or {}
    taken[part][GetInvokingResource() or GetCurrentResourceName()] = true
    Views.away()
    return true
end)

exports("giveBack", function(part)
    if not PARTS[part] then
        return false
    end
    if lift(part, GetInvokingResource() or GetCurrentResourceName()) then
        Views.away()
    end
    return true
end)

AddEventHandler("onResourceStop", function(name)
    local any = false
    for part in pairs(PARTS) do
        any = lift(part, name) or any
    end
    if any then
        Views.away()
    end
end)

local function answer(value, why)
    return value or false, why
end

local function elsewhere(actor)
    return (State.person(actor.source) or {}).identifier ~= actor.identifier and "offline" or nil
end

---@return table|nil actor, table|string gang Why not without an actor, table|nil member
local function member(playerId, gangId, right, feature)
    local person = State.ready and State.person(tonumber(playerId) or 0)
    if not person then
        return nil, "offline"
    end
    local gang = book.gangs[tonumber(gangId) or 0]
    local me = gang and book:memberIn(person.identifier, gang.id)
    if not me then
        return nil, "no_gang"
    end
    local actor = { source = person.source, identifier = person.identifier, name = person.name }
    function actor.may()
        if book.members[me.id] ~= me or book.gangs[gang.id] ~= gang then
            return "no_member"
        end
        return (not State.on(feature, gang) or right and not State.can(gang, me, right)) and "no_right" or nil
    end
    return actor, gang, me
end

---@param playerId integer
---@return table[] gangs Every gang of this player, with what is on for it and what they may do
exports("marketGangs", function(playerId)
    local person = State.ready and State.person(tonumber(playerId) or 0)
    local out = {}
    for i, me in ipairs(person and book:of(person.identifier) or {}) do
        local gang = book.gangs[me.gang]
        local logo = Views.logo(gang)
        out[i] = {
            id = gang.id, type = gang.type, name = gang.name, tag = gang.tag, color = gang.color, shape = gang.shape, tier = gang.tier,
            logo = GangLogo.name(logo) and GangLogos.address(logo) or not GangLogo.name(logo) and logo or nil,
            shop = Kinds.tier(State.kind(gang), gang.tier).shop, tickets = State.on("tickets", gang) and Stores.tickets(gang) or nil,
            on = { shop = Shops.on(gang), welfare = Welfares.on(gang), rewards = State.on("prizes", gang) },
            may = { shop = State.can(gang, me, "shop_buy"), welfare = State.can(gang, me, "welfare_take"), rewards = State.can(gang, me, "reward_take") },
        }
    end
    return out
end)

---@return boolean ok false when the database does not answer
---@return table|nil was What was paid under this text
local function paid(ref)
    local ok, was = pcall(Config.DatabasePaid, ref)
    if not ok then
        Console.error("database", "what was paid could not be read: %s", tostring(was))
    end
    return ok, ok and was or nil
end

--@ Takes the tickets for something another resource hands over
---@param thing table { kind, name, count } For the history
---@param ref string A text of your own. The same one again takes nothing and answers true
exports("payTickets", function(playerId, gangId, price, thing, ref)
    price = math.tointeger(tonumber(price))
    if type(ref) ~= "string" or ref == "" or #ref > LONGEST_REF then
        return false, "bad_ref"
    end
    local kind = type(thing) == "table" and Goods.whole(thing.kind, Goods.ITEM, Goods.VEHICLE)
    if not Goods.whole(price, 1) or not kind or type(thing.name) ~= "string" or #thing.name > 60 or not Goods.whole(thing.count or 1, 1) then
        return false, "bad_count"
    end
    local actor, gang = member(playerId, gangId, "shop_buy", "shop")
    if not actor then
        return false, gang
    end
    return answer(State.change(function()
        return actor.may() or elsewhere(actor) or not Shops.on(gang) and "cannot" or nil
    end, nil, function()
        local ok, was = paid(ref)
        if not ok then
            return nil, "failed"
        elseif was then
            if was.gang ~= gang.id then
                return nil, "bad_ref"
            elseif was.back then
                return nil, "returned"
            end
            return true, "counted"
        elseif Stores.tickets(gang) < price then
            return nil, "few_tickets"
        end
        if not Stores.save(gang, { Stores.ticketLine(gang, -price) }, nil, { ref = ref, tickets = price, at = os.time() }) then
            return nil, "failed"
        end
        State.write("bought", gang, actor, { thing = Goods.pack(kind, thing.name, thing.count or 1), after = tostring(price), title = "Gang shop", log = "shop" })
        Views.touch(gang)
        return true
    end))
end)

--@ It could not be handed over. They come back once, asking again answers true and "counted"
---@return boolean back, string|nil why "no_ref": nothing was ever paid, "no_gang": it is gone for good, "failed": ask again later
exports("returnTickets", function(ref)
    if type(ref) ~= "string" or ref == "" or #ref > LONGEST_REF then
        return false, "bad_ref"
    elseif not State.ready or not Stores.loaded() then
        return false, "failed"
    end
    return answer(State.inTurn(function()
        local ok, was = paid(ref)
        if not ok then
            return nil, "failed"
        elseif not was then
            return nil, "no_ref"
        elseif was.back then
            return true, "counted"
        end
        local gang = book.gangs[was.gang] or State.gone[was.gang]
        if not gang then
            return nil, "no_gang"
        end
        if not Stores.save(gang, { Stores.ticketLine(gang, was.tickets) }, nil, { ref = ref, back = os.time() }) then
            return nil, "failed"
        end
        State.write("ticket_back", gang, { script = GetCurrentResourceName() }, { after = tostring(was.tickets), title = "Gang tickets", log = "tickets" })
        if book.gangs[gang.id] then
            Views.touch(gang)
        end
        return true
    end))
end)

---@param opts table|nil { type, garage, plate }, plate is a free one the caller wrote down before
---@return string|false plate
exports("giveGangVehicle", function(playerId, gangId, model, opts)
    opts = type(opts) == "table" and opts or {}
    local good = Goods.prizes({ { vehicle = model, type = opts.type, garage = opts.garage } }, function() end, "vehicle", Config.Shop.garage)[1]
    if not good or good.name:find("[^%w_%-]") then
        return false, "no_goods"
    end
    if opts.plate ~= nil and (type(opts.plate) ~= "string" or #opts.plate > 8 or not opts.plate:match("^[%u%d][%u%d ]*$") or opts.plate:sub(-1) == " ") then
        return false, "bad_plate"
    end
    good.plate = opts.plate
    local actor, gang = member(playerId, gangId, "shop_buy", "shop")
    if not actor then
        return false, gang
    end
    return answer(State.change(function()
        local why = actor.may()
        if why then
            return why
        end
        local cars = Cars.on(gang) and Config.GarageCount(gang.id)
        return not cars and "no_garage" or good.plate and Config.GarageHas(good.plate) and "plate_taken" or cars >= Cars.room(gang) and "cars_full" or nil
    end, nil, function()
        local done = Shops.deliver(actor, gang, good, "gang", "gang shop")
        if not done then
            return nil, "not_handed"
        end
        return done.plate, done.to ~= "gang" and done.to or nil
    end))
end)

--@ { levels = { { signs, open, low, tier, goods } }, signs, till, days, how, why, mine, names, store }
exports("getWelfare", function(playerId, gangId)
    local actor, gang, me = member(playerId, gangId, nil, "welfare")
    local why = not actor and gang or actor.may()
    if why then
        return false, why
    end
    return Welfares.page(gang, me)
end)

exports("signWelfare", function(playerId, gangId)
    local actor, gang, me = member(playerId, gangId, nil, "welfare")
    if not actor then
        return false, gang
    end
    return answer(Welfares.sign(actor, gang, me))
end)

exports("takeWelfare", function(playerId, gangId, kind, name, count)
    local actor, gang, me = member(playerId, gangId, "welfare_take", "welfare")
    if not actor then
        return false, gang
    end
    return answer(Welfares.take(actor, gang, me, kind, name, count))
end)

---@return table|nil actor, string|table|nil gang Why not without an actor, nil for a citizen
local function taker(playerId, gangId)
    if gangId then
        local actor, gang = member(playerId, gangId, "reward_take", "prizes")
        return actor, gang
    end
    local person = State.ready and State.person(tonumber(playerId) or 0)
    if not person then
        return nil, "offline"
    end
    return { source = person.source, identifier = person.identifier, name = person.name }
end

--@ What waits for a gang, or without one what the player won on the board of the citizens
---@return table|false page { rows = { { id, thing, month, board, place, why, at, till } } }
exports("getRewards", function(playerId, gangId)
    local actor, gang = taker(playerId, gangId)
    if not actor then
        return false, gang
    end
    return { rows = Rewards.waiting(Rewards.holder(actor.identifier, gang)) }
end)

--@ Hands it over itself. What does not fit stays
---@return table|false done { plate }
exports("takeReward", function(playerId, gangId, id)
    local actor, gang = taker(playerId, gangId)
    if not actor then
        return false, gang
    end
    return answer(Rewards.take(actor, gang, id or 0))
end)

return Market
