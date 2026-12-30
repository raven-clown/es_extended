TravelTrips = {}

--@ Who is on the way. Somebody waits for the countdown, pays and is moved in one step, and has the price back when they do not arrive

local Trips, Rules, Wire = TravelTrips, TravelRules, TravelWire
local book <const> = TravelBook.new(Config, function(what, text)
    Console.warning("config", "%s: %s", what, text)
end)
local features <const> = book.features
Trips.book = book

local TICK <const> = 250
--@ The screen of the player is dark by then
local DARK <const> = 400
local arrive <const> = type(Config.Arrive) == "table" and Config.Arrive or {}
local METERS <const> = math.max(5.0, tonumber(arrive.meters) or 60.0)
--@ The anti-cheat of the core looks away for ten seconds
local SECONDS <const> = math.max(2, math.min(9, tonumber(arrive.seconds) or 9))
local ACCOUNTS <const> = book.accounts
--@ Whoever did not arrive waits that long before they go anywhere. No destination has a name like it
local FAILED <const>, FAILED_SECONDS <const> = "*", 60
--@ Until then they are back where they were
local BACK_MS <const> = 4000
--@ What puts somebody in a place of its own
local PLACES <const> = { "jailed", "activity", "carried" }

--@ Everybody on the way, also those who only sit in the vehicle
local riding = {}
local trips, ticking = {}, false
local fights, again, turns, held, broken = {}, {}, {}, {}, {}

local function state(name, usual, ...)
    local ok, value = pcall(Config.State[name], ...)
    if ok then
        return value
    end
    if not broken[name] then
        broken[name] = true
        Console.error("state", "Config.State.%s failed, nobody passes it until it works: %s", name, tostring(value))
    end
    return usual
end

--@ Why somebody can not travel at all, whatever the destination
---@return string|nil why, integer|nil seconds
function Trips.blocked(playerId)
    if held[playerId] and next(held[playerId]) then
        return "refused"
    end
    for _, name in ipairs(TravelFeatures.BLOCKS) do
        if features[name] then
            if name ~= "fight" then
                if state(name, true, playerId) then
                    return name
                end
            elseif fights[playerId] then
                local left = features.fight.seconds - (GetGameTimer() - fights[playerId]) / 1000
                if left > 0 then
                    return name, math.ceil(left)
                end
                fights[playerId] = nil
            end
        end
    end
    return nil
end

--@ Seconds until a character can go somewhere again
local function waits(identifier, place)
    local mine = again[identifier]
    if place.free or not mine then
        return 0
    end
    local till = math.max(place.wait > 0 and mine[place.name] or 0, mine[FAILED] or 0)
    return math.max(0, till - os.time())
end

local function wait(identifier, name, seconds)
    again[identifier] = again[identifier] or {}
    again[identifier][name] = os.time() + seconds
end

local function who(playerId, player, seat)
    local job, grade, duty = player.job()
    local gangs
    return {
        job = job, grade = grade, duty = duty, item = player.item, money = player.money, car = seat ~= nil, driver = seat ~= nil and seat.driver, again = 0,
        level = function(name)
            return state("level", 0, playerId, name)
        end,
        gangs = function()
            gangs = gangs or state("gangs", {}, playerId) or {}
            return gangs
        end,
    }
end

--@ The number for every destination that is sent when the window opens
---@param at table|nil the point they stand at
---@return integer[]
function Trips.codes(playerId, player, at)
    local me, now, out = who(playerId, player, Config.FrameworkSeat(playerId)), os.time(), {}
    for i, place in ipairs(book.list) do
        if book.offers(at, place) then
            me.again = waits(player.identifier, place)
            out[i] = Rules.pack(place, Rules.refuses(place, me, ACCOUNTS, now))
        else
            out[i] = -1
        end
    end
    return out
end

--@ Everything that has to hold when they set off, and again when they leave
---@return string|nil why, any value for the text
local function refuses(trip)
    local player, place = trip.player, trip.place
    local why, seconds = Trips.blocked(trip.playerId)
    if why then
        return why, seconds
    end
    local seat = Config.FrameworkSeat(trip.playerId)
    local me = who(trip.playerId, player, seat)
    me.again = waits(player.identifier, place)
    why = Rules.refuses(place, me, ACCOUNTS, os.time())
    if why then
        --@ What somebody does not see is not explained to them either
        if Rules.pack(place, why) == -1 then
            return "gone"
        end
        return why, why == "no_item" and place.item.name or nil
    end
    trip.seat = seat and place.vehicle == "with" and seat or nil
    for _, id in ipairs(trip.seat and trip.seat.riders or {}) do
        local rider = Config.FrameworkPlayer(id)
        if not rider or riding[id] and riding[id] ~= trip or Trips.blocked(id) or Rules.admits(place, who(id, rider), true) then
            return "passenger"
        end
    end
    if (place.price > 0 or place.item and place.item.take) and Config.FrameworkLocked(trip.playerId) then
        return "refused"
    end
    return nil
end

local function what(trip)
    return { name = trip.place.name, zone = trip.place.zone, price = trip.place.price, vehicle = trip.seat ~= nil }
end

--@ Everybody in the vehicle belongs to the trip, and whoever got out does not any more
local function gather(trip)
    local people = { trip.playerId }
    for _, id in ipairs(trip.seat and trip.seat.riders or {}) do
        people[#people + 1] = id
    end
    local now = {}
    for _, id in ipairs(people) do
        now[id] = true
    end
    for _, id in ipairs(trip.people) do
        if not now[id] and riding[id] == trip then
            riding[id] = nil
            TriggerClientEvent("raven_travel:over", id)
        end
    end
    for _, id in ipairs(people) do
        riding[id] = trip
        if not trip.health[id] then
            local place = Config.FrameworkPlace(id)
            trip.health[id] = place and place.health or 0
        end
    end
    trip.people = people
end

local function close(trip)
    trip.over = true
    trips[trip] = nil
    for _, id in ipairs(trip.people) do
        if riding[id] == trip then
            riding[id] = nil
        end
    end
end

--@ why is a key of config.locale.lua or a text of a hook, nil says nothing
local function stop(trip, why, value)
    if trip.over then
        return
    end
    close(trip)
    for _, id in ipairs(trip.people) do
        if why and id == trip.playerId then
            TriggerClientEvent("raven_travel:over", id, Config.FrameworkMessage(why, "error", value))
        else
            TriggerClientEvent("raven_travel:over", id)
        end
    end
    TriggerEvent("raven_travel:stopped", trip.playerId, trip.place.name, why)
end

--@ What can not be given now stays marked, and is tried again when they join
---@return table[] what they have back
local function hand(player, paid)
    local back, left = {}, {}
    for _, thing in ipairs(paid) do
        local list = player.give(thing.kind, thing.name, thing.count, "Travel, did not arrive") and back or left
        list[#list + 1] = thing
    end
    player.mark(#left > 0 and left or nil)
    return back
end

---@return table[] what they have back
local function giveBack(trip)
    local paid = trip.paid or {}
    trip.paid = nil
    return hand(trip.player, paid)
end

local function rest(trip)
    if trip.place.wait > 0 then
        wait(trip.player.identifier, trip.place.name, trip.place.wait)
    end
end

---@return boolean paid
local function pay(trip)
    local place, player, paid = trip.place, trip.player, {}
    local account = Rules.payer(place, ACCOUNTS, player.money)
    if account == nil then
        return false
    end
    if account then
        paid[1] = { kind = "account", name = account, count = place.price }
    end
    if place.item and place.item.take then
        paid[#paid + 1] = { kind = "item", name = place.item.name, count = place.item.count }
    end
    trip.paid = {}
    for _, thing in ipairs(paid) do
        if not player.take(thing.kind, thing.name, thing.count, ("Travel, %s"):format(place.name)) then
            giveBack(trip)
            return false
        end
        trip.paid[#trip.paid + 1] = thing
    end
    player.mark(trip.paid)
    return true
end

local function landing(place, car)
    local list = car and place.cars or place.to
    local key = (car and "car:" or "foot:") .. place.name
    turns[key] = (turns[key] or 0) % #list + 1
    return list[turns[key]], turns[key]
end

local function reached(trip)
    local at = Config.FrameworkPlace(trip.playerId)
    return at ~= nil and Rules.arrived(trip.left, at, trip.to, METERS)
end

local function finish(trip)
    trip.player.mark(nil)
    rest(trip)
    close(trip)
    for _, id in ipairs(trip.people) do
        local at = Config.FrameworkPlace(id)
        --@ A passenger can be seen in the old place a little longer than the driver
        if at and Rules.apart(at, trip.to) <= METERS then
            Config.FrameworkArrived(id)
        end
        TriggerClientEvent("raven_travel:there", id, trip.place.index)
    end
    local price = 0
    for _, thing in ipairs(trip.paid) do
        price = price + (thing.kind == "account" and thing.count or 0)
    end
    TriggerEvent("raven_travel:arrived", trip.playerId, trip.place.name, price)
    RavenHooks.run("Travelled", trip.playerId, what(trip))
    Config.FrameworkLog("Travelled", ("%s went to %s"):format(trip.player.name(), trip.place.label), trip.playerId, { { name = "Price", value = tostring(price) } }, { to = trip.place.name, price = price })
end

local function returned(player, paid)
    local things = {}
    for i, thing in ipairs(paid) do
        things[i] = ("%s x%d"):format(thing.name, thing.count)
    end
    Config.FrameworkLog("Price returned", ("%s did not arrive"):format(player.name()), player.source, { { name = "Returned", value = table.concat(things, ", ") } })
end

--@ What ends the journey before they are gone
---@param dark boolean|nil the screen is dark already, how far they walked does not matter any more
local function broke(trip, dark)
    for _, id in ipairs(trip.people) do
        local at = Config.FrameworkPlace(id)
        if not at then
            return "stopped"
        end
        if features.countdown and features.countdown.hit and (trip.hit or at.health < trip.health[id]) then
            return "hit"
        end
        trip.health[id] = at.health
        if not dark and id == trip.playerId and features.countdown and features.countdown.meters > 0 and Rules.apart(at, trip.from) > features.countdown.meters then
            return "walked"
        end
    end
    return nil
end

--@ Somebody else has them now, for example the jail. The switches do not matter here
local function placed(id)
    if held[id] and next(held[id]) then
        return true
    end
    for _, name in ipairs(PLACES) do
        if state(name, true, id) then
            return true
        end
    end
    return false
end

--@ They were moved and are not there. The client can still do what it was told, so it is told to go back as well
---@return integer[] free who was told to go back
local function bring(trip)
    local free, inside = {}, {}
    for _, id in ipairs(trip.people) do
        local at = Config.FrameworkPlace(id)
        if at and not placed(id) then
            free[#free + 1] = id
            if Rules.apart(at, trip.left) > METERS and Rules.apart(at, trip.to) > METERS then
                Config.FrameworkFlag(id, ("was somewhere else on the way to %s"):format(trip.place.name))
            end
        elseif at and Config.FrameworkDimension(id).bucket == trip.inside then
            inside[#inside + 1] = id
        elseif at then
            Config.FrameworkArrived(id)
        end
    end
    if #free > 0 then
        Config.FrameworkBack(free, trip.before, trip.left, trip.seat)
    end
    if #inside > 0 then
        Config.FrameworkBack(inside, trip.before, nil, #free == 0 and trip.seat or nil)
    end
    return free
end

--@ Whoever was told to go back and is there anyway
---@param people integer[]
local function check(trip, people)
    local names = {}
    for _, id in ipairs(people) do
        local player = Config.FrameworkPlayer(id)
        names[id] = player and player.identifier
    end
    CreateThread(function()
        Wait(BACK_MS)
        for _, id in ipairs(people) do
            local player, at = Config.FrameworkPlayer(id), Config.FrameworkPlace(id)
            if player and at and player.identifier == names[id] and not riding[id] and Rules.arrived(trip.left, at, trip.to, METERS) then
                Config.FrameworkFlag(id, ("stayed at %s with the price back"):format(trip.place.name))
            end
        end
    end)
end

local function depart(trip)
    local why, value = refuses(trip)
    if not why then
        gather(trip)
        local allowed, reason = RavenHooks.allow("WillTravel", trip.playerId, what(trip))
        why = not allowed and (reason or "refused") or nil
    end
    if trip.over then
        return
    elseif why then
        return stop(trip, why, value)
    end
    local to, number = landing(trip.place, trip.seat ~= nil)
    trip.to = to
    for _, id in ipairs(trip.people) do
        TriggerClientEvent("raven_travel:leave", id, trip.place.index, number, trip.seat == nil and Wire.FOOT or id == trip.playerId and Wire.DRIVER or Wire.RIDER)
    end
    Wait(DARK)
    if trip.over then
        return
    end
    local first = trip.seat
    why, value = refuses(trip)
    if not why and (first and first.vehicle) ~= (trip.seat and trip.seat.vehicle) then
        why = "refused"
    end
    if why then
        return stop(trip, why, value)
    end
    gather(trip)
    why = broke(trip, true)
    if why then
        return stop(trip, why)
    end
    trip.left, trip.before = Config.FrameworkPlace(trip.playerId), Config.FrameworkDimension(trip.playerId)
    --@ From here to the move nothing waits, so nobody has paid without having been moved
    if not pay(trip) then
        return stop(trip, "failed")
    end
    local ok, moved, reason = pcall(Config.FrameworkMove, trip.playerId, to, trip.place, trip.seat)
    if not ok or not moved then
        if not ok then
            Console.error("travel", "%s could not be moved to %s: %s", trip.playerId, trip.place.name, tostring(moved))
        end
        giveBack(trip)
        Config.FrameworkBack(trip.people, trip.before, nil, trip.seat)
        return stop(trip, ok and reason or "failed")
    end
    trip.inside = Config.FrameworkDimension(trip.playerId).bucket
    local limit = GetGameTimer() + SECONDS * 1000
    repeat
        Wait(TICK)
        if trip.over then
            return
        elseif reached(trip) then
            return finish(trip)
        end
    until GetGameTimer() >= limit
    local back = giveBack(trip)
    local people = bring(trip)
    if not trip.place.free then
        wait(trip.player.identifier, FAILED, FAILED_SECONDS)
    end
    if #back > 0 then
        returned(trip.player, back)
    end
    stop(trip, #back > 0 and "returned" or "stopped")
    check(trip, people)
end

local function look()
    local list, now = {}, GetGameTimer()
    for trip in pairs(trips) do
        list[#list + 1] = trip
    end
    for _, trip in ipairs(list) do
        if not trip.over and not trip.leaving then
            local why = broke(trip)
            if why then
                stop(trip, why)
            elseif now >= trip.due then
                trip.leaving = true
                CreateThread(function()
                    depart(trip)
                end)
            end
        end
    end
end

--@ One thread for everybody on the way, and none while nobody is
local function tick()
    if ticking then
        return
    end
    ticking = true
    CreateThread(function()
        while next(trips) do
            look()
            Wait(TICK)
        end
        ticking = false
    end)
end

---@param playerId integer
---@param place table of the book
---@param free boolean|nil without the price and the time between two journeys
---@return boolean ok, string|nil why, any value
function Trips.start(playerId, place, free)
    if riding[playerId] then
        return false, "busy"
    end
    local player, at = Config.FrameworkPlayer(playerId), Config.FrameworkPlace(playerId)
    if not player or not at then
        return false, "refused"
    end
    if free then
        place = setmetatable({ price = 0, wait = 0, free = true, item = not (place.item and place.item.take) and place.item }, { __index = place })
    end
    local trip = { playerId = playerId, player = player, place = place, from = at, people = { playerId }, health = { [playerId] = at.health } }
    riding[playerId] = trip
    local why, value = refuses(trip)
    if not why then
        gather(trip)
        local allowed, reason = RavenHooks.allow("WillTravel", playerId, what(trip))
        why = not allowed and (reason or "refused") or nil
    end
    --@ They can have left while a hook was thinking
    if why or trip.over then
        close(trip)
        return false, why or "refused", value
    end
    --@ It counts from here, the hook can have taken its time
    trips[trip], trip.due = true, GetGameTimer() + place.countdown * 1000
    for _, id in ipairs(trip.people) do
        if id == playerId then
            TriggerClientEvent("raven_travel:trip", id, place.index, place.countdown)
        else
            TriggerClientEvent("raven_travel:trip", id, place.index, place.countdown, true)
        end
    end
    TriggerEvent("raven_travel:left", playerId, place.name)
    tick()
    return true
end

--@ Only during the countdown
---@return boolean stopped
function Trips.stop(playerId, why)
    local trip = riding[playerId]
    if not trip or trip.leaving or trip.playerId ~= playerId or not trips[trip] then
        return false
    end
    stop(trip, why)
    return true
end

---@return string|nil the name of the destination
function Trips.of(playerId)
    return riding[playerId] and riding[playerId].place.name or nil
end

--@ Puts right what somebody has paid who leaves in the middle of it. Nothing here waits, they are saved right after it
---@return boolean moved false when they were moved and are not there
local function settle(trip)
    if not trip.paid then
        return true
    elseif reached(trip) then
        trip.player.mark(nil)
        rest(trip)
        return true
    end
    local back = giveBack(trip)
    if #back > 0 then
        returned(trip.player, back)
    end
    return false
end

function Trips.leave(playerId)
    local trip = riding[playerId]
    if trip and trip.playerId == playerId then
        settle(trip)
        stop(trip)
    elseif trip then
        riding[playerId] = nil
        for i, id in ipairs(trip.people) do
            if id == playerId then
                table.remove(trip.people, i)
                break
            end
        end
    end
    fights[playerId], held[playerId] = nil, nil
end

--@ Somebody who paid and was gone before they arrived, for example because the server crashed
function Trips.join(playerId)
    local player = Config.FrameworkPlayer(playerId)
    local paid = player and not riding[playerId] and player.marked()
    if not paid then
        return
    end
    local back = hand(player, paid)
    if #back > 0 then
        returned(player, back)
        Config.FrameworkNotify(playerId, "returned", "info")
    end
end

--@ The resource stops
function Trips.finish()
    for trip in pairs(trips) do
        if not settle(trip) then
            bring(trip)
        end
    end
end

---@param resource string who holds them back
---@param value boolean
function Trips.hold(playerId, resource, value)
    held[playerId] = held[playerId] or {}
    held[playerId][resource] = value or nil
    if next(held[playerId]) == nil then
        held[playerId] = nil
    elseif value then
        Trips.stop(playerId, "refused")
    end
end

function Trips.release(resource)
    for playerId, list in pairs(held) do
        list[resource] = nil
        if next(list) == nil then
            held[playerId] = nil
        end
    end
end

function Trips.hurt(attacker, victim)
    local now = GetGameTimer()
    for _, id in ipairs({ attacker, victim }) do
        if features.fight then
            fights[id] = now
        end
        if id == victim and riding[id] then
            riding[id].hit = true
        end
    end
end

--@ Forgets who may go again anyway
function Trips.sweep()
    local now = os.time()
    for identifier, list in pairs(again) do
        for name, at in pairs(list) do
            if at <= now then
                list[name] = nil
            end
        end
        if next(list) == nil then
            again[identifier] = nil
        end
    end
end

return Trips
