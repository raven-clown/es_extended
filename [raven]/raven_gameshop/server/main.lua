local Rules, Counters, Waiting, Prizes, Nearby, Spots = GameshopRules, RavenCounters, GameshopWaiting, GameshopPrizes, RavenNearby, RavenSpots
local Places, Purse, Shelf, History, Till = RavenPlaces, GameshopPurse, GameshopShelf, GameshopHistory, GameshopTill
local book = GameshopBook.new(Config)
--@ Boxes a player can own came with the sets
Purse.keep()

--@ What store.lua needs from here, and the other way round
GameshopServer = { book = book, counted = function(identifier) end, visiting = function(playerId, player, set) return "unavailable" end, dropped = function(playerId) end }

local SERVER <const> = "#server"
local SLACK <const> = tonumber(Config.DistanceSlack) or 1.5
local FAR <const> = tonumber(Config.CheatDistance) or 15.0
local BURST <const> = Config.RateLimit and tonumber(Config.RateLimit.burst) or 5
local REFILL <const> = Config.RateLimit and tonumber(Config.RateLimit.refill) or 400
local REVEAL <const> = math.max(3, tonumber(Config.RevealMost) or 25) * 1000
local ANNOUNCE_MOST <const> = 3
--@ Prizes that are written out in a log, all of them are in its data
local LOG_MOST <const> = 15
--@ What players close by see
local START <const>, WON <const>, RARE <const> = 0, 1, 2

--@ What a player looks at: { set, machine, point, identifier, free }
local sessions = {}
--@ Drawn and paid, on the way to the player: { identifier, things, opening, name, shout }
local pending = {}
--@ An opening of this player waits for the database right now
local working = {}
local buckets = {}
--@ Sets that name something the server does not know, and sets another script turned off
local off, disabled = {}, {}
--@ Every set another script added, in order. Players who join later need them too
local added = {}
local big = 1
for i, rarity in ipairs(Config.Rarities) do
    if rarity.name == Config.BigFrom then
        big = i
    end
end

local function limited(playerId)
    local slow
    buckets[playerId], slow = RavenStorageRules.spend(buckets[playerId], GetGameTimer(), BURST, REFILL)
    return slow
end

local function refuse(playerId, why, ...)
    TriggerClientEvent("raven_gameshop:refused", playerId)
    if why then
        Config.FrameworkNotify(playerId, why, "error", ...)
    end
end

local function openingOf(session, count)
    return { set = session.set.name, machine = session.machine and session.machine.name, point = session.point, count = count, free = session.free ~= nil }
end

local function gapTo(playerId, machine, index)
    local ped, point = GetPlayerPed(playerId), machine.points[index]
    return ped ~= 0 and #(GetEntityCoords(ped) - vector3(point.coords.x, point.coords.y, point.coords.z)) or nil, point.radius
end

local function closed(slots)
    if not slots then
        return nil
    end
    local open, seconds = Rules.isOpen(slots, os.time())
    if open then
        return nil
    end
    return seconds and "closed" or "closed_over", seconds and math.ceil(seconds / 60)
end

--@ The point a player is at, nil for an item
local function pointOf(session)
    return session.machine and session.machine.points[session.point] or nil
end

local function mayUse(playerId, player, entry)
    return Rules.jobOk(entry.jobs, player.job, player.grade) and (not entry.require or Config.FrameworkAllowed(playerId, entry.require))
end

--@ Why the player can not use this point right now
---@return string|nil why, any
local function barredAt(playerId, player, machine, point)
    if off[machine] then
        return "unavailable"
    end
    if not Config.UseWhileDead and not machine.whileDead and RavenHooks.blocks("IsDead", playerId) then
        return "dead"
    end
    local gap, radius = gapTo(playerId, machine, point)
    if not gap or gap > radius + SLACK then
        if gap and gap > radius + FAR then
            local text = ("used the machine %s from %.0f metres away"):format(machine.name, gap)
            if not Config.FrameworkFlag or not Config.FrameworkFlag(playerId, text) then
                Console.cheat("open", "%s [%d] %s", player.name(), playerId, text)
            end
        end
        return "too_far"
    end
    if machine.bucket and GetPlayerRoutingBucket(playerId) ~= machine.bucket or not mayUse(playerId, player, machine) then
        return "no_access"
    end
    local why, minutes = closed(machine.open)
    if why then
        return why, minutes
    end
    if not Spots.at(machine, machine.points[point]) then
        return "moved"
    end
    return nil
end

--@ Why the player can not open this right now
---@return string|nil why, any
local function barred(playerId, player, session)
    local set, machine = session.set, session.machine
    if set.gone or off[set] or disabled[set.name] then
        return "unavailable"
    end
    if machine then
        local why, minutes = barredAt(playerId, player, machine, session.point)
        if why then
            return why, minutes
        end
    elseif not Config.UseWhileDead and not session.store and RavenHooks.blocks("IsDead", playerId) then
        return "dead"
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return "guarded"
    end
    if session.store then
        local why, extra = GameshopServer.visiting(playerId, player, set)
        if why then
            return why, extra
        end
    end
    if session.free then
        return nil
    end
    if set.atMachine and not machine then
        return "at_machine", set.found and set.found.label or set.label
    end
    if not mayUse(playerId, player, set) then
        return "no_access"
    end
    if not book.pays(set, machine) then
        return "unavailable"
    end
    return closed(set.open)
end

--@ Every counter an opening needs, loaded. Waits for the database the first time
---@return table|nil counts { mine, server, [number of the limit] = entry }
local function countsOf(set, player)
    local counts = { mine = Counters.of(player.identifier), limits = {} }
    if not counts.mine then
        return nil
    end
    counts.server = set.common and Counters.of(SERVER) or nil
    if set.common and not counts.server then
        return nil
    end
    for i, limit in ipairs(set.limits) do
        counts.limits[i] = Counters.of(RavenLimits.owner(limit, player.identifier, player.job))
        if not counts.limits[i] then
            return nil
        end
    end
    return counts
end

local function leftOf(prize, counts)
    return math.max(0, prize.stock - (Counters.get(counts.server, prize.stockName)))
end

local function ownerOf(cap, counts)
    return cap.per == "server" and counts.server or counts.mine
end

--@ What Rules needs to know about the player and the server right now
local function stateOf(set, player, counts)
    local now = os.time()
    local state = Shelf.now(set, player.identifier, now)
    state.left, state.owned, state.had, state.uses = {}, {}, {}, {}
    for _, prize in ipairs(set.capped) do
        state.uses[prize.id] = Shelf.left(set, prize, function(cap)
            return Counters.get(ownerOf(cap, counts), cap.name)
        end, now)
    end
    for _, prize in ipairs(set.stocked) do
        state.left[prize.id] = leftOf(prize, counts)
    end
    local function look(prizes)
        for _, prize in ipairs(prizes) do
            if prize.kind == "weapon" then
                state.owned[prize.name] = player.count("weapon", prize.name) > 0 or nil
            elseif prize.list then
                look(prize.list.prizes)
            end
        end
    end
    look(set.prizes)
    look(set.always)
    for _, prize in ipairs(set.onced) do
        local once = prize.once
        local held = prize.kind ~= "vehicle" and player.count(prize.kind, prize.name) > 0
        state.had[once.name] = held or not once.held and (Counters.get(counts.mine, once.name)) > 0 or nil
    end
    local guarantee = set.guarantee
    if guarantee then
        state.points = Counters.get(counts.mine, guarantee.name)
        local wanted = Counters.get(counts.mine, guarantee.lock)
        for _, prize in ipairs(guarantee.targets) do
            if guarantee.choose and GameshopBook.hash(prize.key) == wanted then
                state.lock = prize.id
            end
        end
    end
    return state
end

--@ The client can not count what another script keeps, and not the points
---@return table|nil customs { [name] = count }
local function customsOf(session, player)
    local out
    for _, thing in ipairs(book.purse(session.set, session.machine)) do
        if thing.kind == "custom" then
            out = out or {}
            out[thing.name] = player.count("custom", thing.name)
        end
    end
    return out
end

--@ The same as numbers: { left = { in the order of set.stocked }, had = { places in set.onced }, closed = { prize ids },
--@ uses = { in the order of set.capped }, off = { prize id, percent, ... }, ends = { prize id, seconds, ... }, term, over, points,
--@ lock, limits = { { used, seconds left }, ... }, waiting, free }
local function numbersOf(session, player, counts, waiting)
    local set = session.set
    local state, out = stateOf(set, player, counts), { left = {}, limits = {}, free = session.free }
    for i, prize in ipairs(set.stocked) do
        out.left[i] = state.left[prize.id]
    end
    for i, prize in ipairs(set.onced) do
        if state.had[prize.once.name] then
            out.had = out.had or {}
            out.had[#out.had + 1] = i
        end
    end
    for id in pairs(state.closed) do
        out.closed = out.closed or {}
        out.closed[#out.closed + 1] = id
    end
    for i, prize in ipairs(set.capped) do
        out.uses = out.uses or {}
        out.uses[i] = state.uses[prize.id]
    end
    for _, key in ipairs({ "off", "ends" }) do
        for id, value in pairs(state[key]) do
            if value > 0 then
                out[key] = out[key] or {}
                out[key][#out[key] + 1], out[key][#out[key] + 2] = id, value
            end
        end
    end
    out.term, out.over = state.term, state.over
    if not session.free then
        for i, limit in ipairs(set.limits) do
            local points, since = Counters.get(counts.limits[i], limit.name)
            local used, _, left = RavenLimits.used(limit, points, since, os.time())
            out.limits[i] = { used, left }
        end
    end
    out.points, out.lock = state.points, state.lock
    out.customs = customsOf(session, player)
    local count = waiting and Prizes.blocking(waiting) or 0
    out.waiting = count > 0 and count or nil
    return out
end

---@return boolean shown
local function show(playerId, session)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false
    end
    session.identifier = player.identifier
    local why, extra = barred(playerId, player, session)
    local allowed, reason = true, nil
    if not why then
        allowed, reason = RavenHooks.allow("WillOpen", playerId, openingOf(session, 1))
    end
    if why or not allowed then
        refuse(playerId, why or reason or "refused", extra)
        return false
    end
    local point = pointOf(session)
    if point and book.window(session.set, session.machine).enable ~= false then
        local free, place = Places.enter(playerId, session.machine, point, true)
        if not free then
            sessions[playerId] = nil
            refuse(playerId)
            Config.FrameworkNotify(playerId, place and "in_line" or "in_use", "info", place)
            return false
        end
    else
        Places.leave(playerId)
    end
    sessions[playerId] = session
    local counts, waiting = countsOf(session.set, player), Waiting.of(player.identifier)
    --@ The player may be gone or look at something else by now
    player = sessions[playerId] == session and Config.FrameworkPlayer(playerId) or nil
    if not player or player.identifier ~= session.identifier then
        return false
    end
    if not counts or not waiting then
        sessions[playerId] = nil
        Places.leave(playerId)
        refuse(playerId, "try_later")
        return false
    end
    local numbers = numbersOf(session, player, counts, waiting)
    numbers.store = session.store
    TriggerClientEvent("raven_gameshop:show", playerId, session.set.index, session.machine and session.machine.index or 0, session.point or 0, numbers)
    return true
end

local function log(session, title, player, text, fields, data)
    if session.set.log then
        Config.FrameworkLog(title, ("%s [%d] %s"):format(player.name(), player.source, text), player.source, fields, data)
    end
end

--@ Everything about an opening that somebody asks for later: where, what it cost and what was left after it, every single prize, and
--@ how far the guarantee and the limits are
local function report(session, player, results, paid, count, state, picks)
    local set, machine = session.set, session.machine
    local fields, got, cost = {}, {}, {}
    local function field(name, value)
        fields[#fields + 1] = { name = name, value = value }
    end
    local data = { set = set.name, kind = set.kind, style = set.style, count = count, machine = machine and machine.name, point = session.point, paid = {}, got = {}, free = session.free ~= nil or nil, by = session.by }
    field("Set", ("%s (%s), %s, look %s"):format(set.label, set.name, set.kind, set.style))
    field("Where", machine and ("%s (%s), point %d"):format(machine.label, machine.name, session.point) or session.store and "from the shop" or session.by and "given by " .. session.by or "from the bag")
    for i, thing in ipairs(paid) do
        local left = player.count(thing.kind, thing.name)
        cost[i] = ("%s x%d, %d left"):format(thing.name, thing.count, left)
        data.paid[i] = { kind = thing.kind, name = thing.name, count = thing.count, left = left }
    end
    field("Paid", #cost > 0 and table.concat(cost, "\n") or "nothing")
    for i, row in ipairs(results) do
        local prize, rarity = row.prize, Config.Rarities[row.prize.rarity]
        local notes = { rarity and rarity.label }
        notes[#notes + 1] = row.guaranteed and "guaranteed" or nil
        notes[#notes + 1] = row.last and "for the last one" or nil
        notes[#notes + 1] = prize.stock and ("%d of %d left on the server"):format(math.max(0, state.left[prize.id] or 0), prize.stock) or nil
        notes[#notes + 1] = row.points and ("had it already, %s x%d instead"):format(prize.once.custom, row.count) or nil
        data.got[i] = { kind = prize.kind, name = prize.name, count = not row.points and row.count or nil, points = row.points and row.count or nil, rarity = rarity and rarity.name, guaranteed = row.guaranteed }
        if i <= LOG_MOST then
            got[i] = ("%s %s%s (%s)"):format(prize.kind, prize.name, not row.points and row.count > 1 and " x" .. row.count or "", table.concat(notes, ", "))
        end
    end
    if #results > LOG_MOST then
        got[#got + 1] = ("and %d more"):format(#results - LOG_MOST)
    end
    field("Got", #got > 0 and table.concat(got, "\n") or "nothing")
    for _, place in ipairs(picks or {}) do
        local off = state.off[set.prizes[place].id]
        if off and off > 0 then
            field("Offer", ("%s was %d%% off"):format(set.prizes[place].name, off))
            data.off = off
        end
    end
    if set.guarantee then
        field("Guarantee", ("%d of %d"):format(state.points or 0, set.guarantee.after))
        data.guarantee = state.points
    end
    return fields, data
end

local function near(playerId, session, moment)
    local machine = session.machine
    if not machine or not machine.nearby then
        return
    end
    local effects = machine.effects
    local effect = moment == START and (Rules.seen(effects.start) or Rules.seen(effects.work)) or moment ~= START and (Rules.seen(effects.won) or Rules.seen(effects.rare))
    if effect then
        Nearby.send("raven_gameshop:nearby", playerId, machine.name .. ":" .. session.point, machine.points[session.point].coords, machine.index, session.point, moment)
    end
end

---@param last boolean|nil The resource stops
local function handOver(playerId, way, last)
    local player = Config.FrameworkPlayer(playerId)
    if player and player.identifier ~= way.identifier then
        player = nil
    end
    local rest = Prizes.deliver(player, way.identifier, way.things, "Set " .. way.opening.set, last, book.full(way.set, way.session.machine) == "over")
    if #rest > 0 and way.set.log then
        Config.FrameworkLog("Waiting", ("%s [%d] did not get all of %s, it waits for them: %s"):format(way.name, playerId, way.set.name, Prizes.describe(rest)),
            player and playerId or way.identifier, nil, { set = way.set.name, things = rest })
    end
    if last then
        return
    end
    if way.session.machine then
        Places.touch(playerId, way.session.machine, pointOf(way.session))
    end
    if player then
        TriggerClientEvent("raven_gameshop:given", playerId, #rest, customsOf(way.session, player))
        GameshopServer.counted(way.identifier)
    end
    for _, row in ipairs(way.shout) do
        TriggerClientEvent("raven_gameshop:announce", -1, Config.Announce.names ~= false and way.name or nil, way.set.index, row.prize.id, row.count)
    end
    near(playerId, way.session, way.best >= big and RARE or WON)
    RavenHooks.run("Given", playerId, way.opening, way.things, rest)
end

--@ The picture is over, or nobody waits for it any more
local function settle(playerId, last)
    local way = pending[playerId]
    if way then
        pending[playerId] = nil
        handOver(playerId, way, last)
    end
end

--@ Prizes everybody hears about
local function shoutOf(set, results)
    local out = {}
    if not Config.Announce or not Config.Announce.enable then
        return out
    end
    for _, row in ipairs(results) do
        local prize = row.prize
        if #out < ANNOUNCE_MOST and prize.kind ~= "nothing" and not row.points and (prize.announce or row.top.announce or set.announce and math.max(prize.rarity, row.top.rarity) >= set.announce) then
            out[#out + 1] = row
        end
    end
    return out
end

--@ The results are fixed from here on
---@param quiet boolean|nil The player only hears about the items
local function send(playerId, session, player, results, things, paid, count, state, numbers, picks, quiet)
    local best = 1
    for _, row in ipairs(results) do
        best = math.max(best, row.points and 1 or math.max(row.prize.rarity, row.top.rarity))
    end
    local opening = openingOf(session, count)
    local way = { identifier = player.identifier, name = player.name(), session = session, set = session.set, things = things, opening = opening, best = best, shout = shoutOf(session.set, results) }
    --@ Another script can give a set while the player opens one
    local before = pending[playerId]
    pending[playerId] = way
    if before then
        CreateThread(function()
            handOver(playerId, before)
        end)
    end
    if not quiet then
        TriggerClientEvent("raven_gameshop:drawn", playerId, session.set.index, Rules.pack(results), numbers)
    end
    near(playerId, session, START)
    History.add(player.identifier, session.set.name, count, paid, things)
    local bought = session.set.kind == "pick" and session.set.priced
    log(session, best >= big and not bought and "Big prize" or bought and "Bought" or "Opened", player, ("%s %s x%d%s: got %s%s"):format(bought and "bought from" or "opened",
        session.set.name, count, session.machine and " at " .. session.machine.name or "", Prizes.describe(things), #paid > 0 and ", paid " .. Prizes.describe(paid) or ""),
        report(session, player, results, paid, count, state, picks))
    RavenHooks.run("Opened", playerId, opening, things, paid)
    CreateThread(function()
        Wait(REVEAL)
        if pending[playerId] == way then
            settle(playerId)
        end
    end)
end

--@ Counts an opening before anything can wait, so two players never share the last one. What others count until undo stays counted
---@return function undo
local function commit(set, state, counts, count, free)
    local undo = {}
    ---@param base integer|nil What counted before, a limit whose time is over counts from 0
    local function write(entry, name, points, since, base)
        undo[#undo + 1] = { entry, name, points - (base or Counters.get(entry, name)) }
        Counters.set(entry, name, points, since)
    end
    for _, prize in ipairs(set.stocked) do
        if state.refilled or state.left[prize.id] ~= leftOf(prize, counts) then
            write(counts.server, prize.stockName, prize.stock - state.left[prize.id], os.time())
        end
    end
    if set.guarantee then
        write(counts.mine, set.guarantee.name, state.points, os.time())
    end
    for _, name in ipairs(state.won or {}) do
        write(counts.mine, name, 1, os.time())
    end
    for _, prize in ipairs(set.capped) do
        local more = state.spent and state.spent[prize.id]
        for _, cap in ipairs(more and prize.caps or {}) do
            local entry = ownerOf(cap, counts)
            local used, from = Shelf.used(set, cap, os.time(), Counters.get(entry, cap.name))
            write(entry, cap.name, used + more, from, used)
        end
    end
    for i, limit in ipairs(free and {} or set.limits) do
        local points, since = Counters.get(counts.limits[i], limit.name)
        local used, from = RavenLimits.used(limit, points, since, os.time())
        write(counts.limits[i], limit.name, used + count, from, used)
    end
    return function()
        for i = #undo, 1, -1 do
            local entry, name, more = table.unpack(undo[i])
            local points, since = Counters.get(entry, name)
            Counters.set(entry, name, points - more, since)
        end
    end
end

--@ What the server or a player can have only a few of is not lost in a crash
local function keep(set, state)
    if set.common or state.won or state.spent then
        CreateThread(function()
            Counters.flush()
        end)
    end
end

---@return string|nil why, any
local function overLimit(set, counts, count)
    for i, limit in ipairs(set.limits) do
        local points, since = Counters.get(counts.limits[i], limit.name)
        local used, _, left = RavenLimits.used(limit, points, since, os.time())
        if used + count > limit.count then
            if used < limit.count then
                return "limit_left", limit.count - used
            end
            local code = limit.per == "player" and "limit" or "limit_all"
            if left < 0 then
                return code .. "_over"
            end
            return code, math.ceil(left / 60)
        end
    end
    return nil
end

local function missing(player, price)
    for _, thing in ipairs(price) do
        local short = thing.count - player.count(thing.kind, thing.name)
        if short > 0 then
            return thing.kind == "account" and "missing_money" or "missing_item", short, thing.name
        end
    end
    return nil
end

---@return string|nil why, any, any
local function open(playerId, session, count, picks, term, way)
    local set = session.set
    local player = Config.FrameworkPlayer(playerId)
    if not player or player.identifier ~= session.identifier then
        return "unavailable"
    end
    count = math.type(count) == "integer" and count or nil
    picks = Rules.picks(set, picks)
    if not count or count < 1 or count > math.min(set.most, session.free or set.most) or not picks or way ~= nil and math.type(way) ~= "integer" then
        return "refused"
    end
    local allowed, reason = RavenHooks.allow("WillOpen", playerId, openingOf(session, count))
    if not allowed then
        return reason or "refused"
    end
    settle(playerId)
    local counts, waiting = countsOf(set, player), Waiting.of(session.identifier)
    if not counts or not waiting then
        return "try_later"
    end
    --@ From here on nothing waits until everything is counted and paid
    player = sessions[playerId] == session and Config.FrameworkPlayer(playerId) or nil
    if not player or player.identifier ~= session.identifier then
        return "unavailable"
    end
    local why, extra = barred(playerId, player, session)
    if why then
        return why, extra
    end
    if Prizes.blocking(waiting) > 0 then
        return "waiting_first"
    end
    if not session.free then
        why, extra = overLimit(set, counts, count)
        if why then
            return why, extra
        end
    end
    if session.machine and not Places.enter(playerId, session.machine, pointOf(session), false) then
        return "in_use"
    end
    local state = stateOf(set, player, counts)
    --@ The offer changed while the player looked at the old one, the price they saw is gone
    if state.term ~= term then
        return "offer_over"
    end
    local cost = session.free and {} or book.cost(set, session.machine, way, picks, state.off)
    if not cost then
        return "refused"
    end
    local more
    why, extra, more = missing(player, Rules.price(cost, count))
    if why then
        return why, extra, more
    end
    local full = book.full(set, session.machine)
    if full == "check" then
        local own = {}
        for _, thing in ipairs(Rules.price(cost, count)) do
            own[#own + 1] = thing.kind == "item" and thing or nil
        end
        for _, list in ipairs(Rules.worst(set, state, count, picks)) do
            why, extra = Prizes.full(player, list, own)
            if why then
                return why, extra
            end
        end
    end
    local results
    results, count = Rules.open(set, state, count, math.random, picks)
    if count < 1 then
        return set.kind == "pick" and (set.rotate or #set.timed > 0) and "offer_over" or "sold_out"
    end
    local price, things = Rules.price(cost, count), Rules.merge(results)
    local undo = commit(set, state, counts, count, session.free ~= nil)
    if not Prizes.pay(player, price, "Set " .. set.name) then
        undo()
        return "try_later"
    end
    keep(set, state)
    if session.free then
        session.free = session.free - count
    end
    send(playerId, session, player, results, things, price, count, state, numbersOf(session, player, counts, waiting), picks)
    return nil
end

Places.busy = function(playerId, machine, point)
    local session = sessions[playerId]
    return session ~= nil and session.machine == machine and pointOf(session) == point and (pending[playerId] ~= nil or working[playerId] == true)
end

Places.near = function(playerId, spot)
    if not Spots.at(spot.entry, spot.point) then
        return false, "moved"
    end
    local gap = GetPlayerName(playerId) and gapTo(playerId, spot.entry, spot.point.index)
    return gap and gap <= spot.point.radius + SLACK and (spot.entry.whileDead or Config.UseWhileDead or not RavenHooks.blocks("IsDead", playerId))
end

Places.tell = function(playerId, _, place)
    Config.FrameworkNotify(playerId, "in_line", "info", place)
end

Places.turn = function(playerId, spot)
    TriggerClientEvent("raven_gameshop:turn", playerId, spot.entry.index, spot.point.index)
end

Places.gone = function(playerId, _, why)
    Config.FrameworkNotify(playerId, why, "error")
end

Places.late = function(playerId, _, over)
    TriggerClientEvent("raven_gameshop:late", playerId, over or nil)
end

local function use(playerId, set)
    if limited(playerId) then
        return
    end
    show(playerId, { set = set })
end

RegisterNetEvent("raven_gameshop:look", function(machineIndex, pointIndex, setIndex)
    local playerId = source
    if limited(playerId) then
        return refuse(playerId, "busy")
    end
    local machine = math.type(machineIndex) == "integer" and book.machines[machineIndex]
    local set = machine and machine.sets[math.type(setIndex) == "integer" and setIndex or 1]
    if not set or math.type(pointIndex) ~= "integer" or not machine.points[pointIndex] then
        return refuse(playerId)
    end
    show(playerId, { set = set, machine = machine, point = pointIndex })
end)

--@ term is the beginning of the offer the player looks at, only for sets with rotate. way is which of the ways to pay
RegisterNetEvent("raven_gameshop:open", function(count, picks, term, way)
    local playerId = source
    local session = sessions[playerId]
    if not session or working[playerId] or limited(playerId) then
        return refuse(playerId, "busy")
    end
    working[playerId] = true
    local ok, why, a, b = pcall(open, playerId, session, count, picks, term, way)
    working[playerId] = nil
    if not ok then
        Console.error("open", "%s could not be opened: %s", session.set.name, tostring(why))
        why = "try_later"
    end
    --@ The new offer comes first, it would take the text away
    if why == "offer_over" and sessions[playerId] == session and not show(playerId, session) then
        return
    end
    if why then
        refuse(playerId, why, a, b)
    end
end)

--@ The time of an offer is over while the player looks at it
RegisterNetEvent("raven_gameshop:again", function()
    local playerId = source
    local session = sessions[playerId]
    if session and (session.set.rotate or #session.set.timed > 0) and not working[playerId] and not pending[playerId] and not limited(playerId) then
        show(playerId, session)
    end
end)

RegisterNetEvent("raven_gameshop:seen", function()
    settle(source)
end)

--@ The prize the player wants from the guarantee
RegisterNetEvent("raven_gameshop:lock", function(prizeId)
    local playerId = source
    local session = sessions[playerId]
    local guarantee = session and session.set.guarantee
    if not guarantee or not guarantee.choose or not guarantee.of[prizeId] or limited(playerId) then
        return
    end
    local entry = Counters.of(session.identifier)
    if entry and sessions[playerId] == session then
        Counters.set(entry, guarantee.lock, GameshopBook.hash(book.prizes[prizeId].key), os.time())
    end
end)

--@ The window of a player hears about points it did not count itself
local function counted(identifier)
    for playerId, session in pairs(sessions) do
        local player = session.identifier == identifier and Config.FrameworkPlayer(playerId)
        if player and player.identifier == identifier then
            TriggerClientEvent("raven_gameshop:counted", playerId, customsOf(session, player))
        end
    end
end

GameshopServer.points = function(identifier)
    counted(identifier)
    GameshopServer.counted(identifier)
end

--@ What waited because there was no room
RegisterNetEvent("raven_gameshop:take", function()
    local playerId = source
    local player = Config.FrameworkPlayer(playerId)
    if not player or working[playerId] or limited(playerId) then
        return refuse(playerId, "busy")
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return refuse(playerId, "guarded")
    end
    working[playerId] = true
    local identifier = player.identifier
    local list = Waiting.of(identifier)
    local things = list and Waiting.take(identifier)
    local rest = {}
    if things then
        player = Config.FrameworkPlayer(playerId)
        local ok, answer = pcall(Prizes.deliver, player and player.identifier == identifier and player or nil, identifier, things, "Waiting prize")
        rest = ok and answer or {}
        if not ok then
            Console.error("waiting", "%s did not get %s: %s", identifier, Prizes.describe(things), tostring(answer))
        end
    end
    working[playerId] = nil
    --@ Nothing could be taken out, so all of it still waits
    local left = Prizes.blocking(things and rest or list and Waiting.of(identifier) or {})
    TriggerClientEvent("raven_gameshop:taken", playerId, left)
    GameshopServer.points(identifier)
    if things and #rest < #things then
        Config.FrameworkLog("Taken", ("%s took what waited: %s. Still waits: %s"):format(identifier, Prizes.describe(things), Prizes.describe(rest)), playerId, nil, { things = things, rest = rest })
        Config.FrameworkNotify(playerId, "waiting_taken", "success")
    elseif left > 0 then
        local why, name
        if player and rest[1] then
            why, name = Prizes.full(player, { rest[1] })
        end
        Config.FrameworkNotify(playerId, why or "try_later", "error", name)
    end
end)

RegisterNetEvent("raven_gameshop:leave", function()
    local playerId = source
    sessions[playerId] = nil
    --@ The next one in line does not wait for a vehicle of this one
    Places.leave(playerId)
    settle(playerId)
end)

RegisterNetEvent("raven_gameshop:ready", function()
    if #added > 0 and not limited(source) then
        TriggerClientEvent("raven_gameshop:sets", source, added)
    end
end)

local function left(playerId, identifier)
    sessions[playerId] = nil
    Places.leave(playerId)
    settle(playerId)
    GameshopServer.dropped(playerId)
    if identifier then
        Waiting.forget(identifier)
    end
end

--@ The core saves the player after this, so what is given here is kept
AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    local player = Config.FrameworkPlayer(playerId, true)
    left(playerId, player and player.identifier)
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    buckets[playerId], working[playerId] = nil, nil
    left(playerId)
end)

local function offer(item)
    Config.FrameworkUsable(item, function(playerId)
        local set = book.usable[item]
        if set then
            use(playerId, set)
        end
    end)
end

--@ A set or a price that names something the server does not have stays shut, half a set is worse than none
---@param entry table A set, or a machine with a price of its own
local function check(what, entry, items)
    local unknown = {}
    local function look(list)
        for _, thing in ipairs(list) do
            if thing.list then
                look(thing.list.prizes)
            elseif thing.kind == "item" and not items[thing.name] then
                unknown[thing.name] = true
            elseif (thing.kind == "weapon" or thing.kind == "account" or thing.kind == "custom") and not Config.FrameworkKnows(thing.kind, thing.name) then
                unknown[thing.name] = true
            end
            if thing.instead then
                look({ thing.instead })
            end
            for _, cost in ipairs(thing.ways or {}) do
                look(cost)
            end
        end
    end
    look(entry.prizes or {})
    look(entry.always or {})
    for _, cost in ipairs(entry.ways or {}) do
        look(cost)
    end
    look(entry.extra or {})
    look(entry.gives or {})
    if entry.pool and entry.pool.last then
        look({ entry.pool.last })
    end
    if entry.item and not items[entry.item] then
        unknown[entry.item] = true
    end
    local names = {}
    for name in pairs(unknown) do
        names[#names + 1] = name
    end
    table.sort(names)
    off[entry] = #names > 0 or nil
    if #names > 0 then
        Console.warning("config", "%s %s is off, the server does not know %s", what, entry.name, table.concat(names, ", "))
    end
end

local looked = false

local function lookUp()
    if not Config.FrameworkReady() then
        return
    end
    Prizes.items = Config.FrameworkItems()
    for _, set in ipairs(book.sets) do
        if not set.gone then
            check("set", set, Prizes.items)
        end
    end
    for _, machine in ipairs(book.machines) do
        check("machine", machine, Prizes.items)
    end
    for _, pack in ipairs(book.topup.packages) do
        check("package", pack, Prizes.items)
    end
    for _, promo in ipairs(book.topup.promotions) do
        check("promotion", promo, Prizes.items)
    end
    if not looked then
        looked = true
        for item in pairs(book.usable) do
            offer(item)
        end
    end
end

for _, event in ipairs(Config.EventRoute.itemsChanged) do
    AddEventHandler(event, lookUp)
end

for _, problem in ipairs(book.problems) do
    Console.warning("config", "%s", problem)
end
Counters.start()
Waiting.start()
Spots.start(book.machines)
History.start()
Till.off = off
Till.start(book)
Console.loaded(#book.sets, "sets")
Console.loaded(#book.machines, "machines")
Console.loaded(book.topup.enable and #book.topup.packages or 0, "packages")
CreateThread(lookUp)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        for playerId in pairs(pending) do
            settle(playerId, true)
        end
        Prizes.stop()
        Waiting.stop()
        History.flush(true)
        Counters.flush(true)
        return
    end
    disabled[name] = nil
    for i, row in ipairs(added) do
        if row.owner == name and not row.gone then
            row.gone = true
            book.remove(book.set(row.raw.name))
            TriggerClientEvent("raven_gameshop:gone", -1, row.raw.name)
        end
    end
end)

--@ Opens the window of a set for a player. free = 3 lets them open three without paying, limits do not count then.
--@ Without it the player pays what the set costs
---@return boolean shown
exports("open", function(playerId, setName, options)
    local set = book.set(setName)
    playerId = tonumber(playerId)
    if not set or not playerId then
        return false
    end
    local free = type(options) == "table" and math.tointeger(tonumber(options.free == true and 1 or options.free)) or nil
    return show(playerId, { set = set, free = free and free > 0 and free or nil, by = GetInvokingResource() })
end)

--@ Draws a set and gives it without a price and without the window. show = true plays it for the player.
--@ Waits for the database, so call it in a thread
---@return table|nil prizes { { kind, name, count }, ... }, nil when it did not work
exports("give", function(playerId, setName, count, options)
    local set = book.set(setName)
    playerId = tonumber(playerId)
    count = math.tointeger(tonumber(count or 1))
    local player = playerId and Config.FrameworkPlayer(playerId)
    if not set or not player or not count or count < 1 or count > 100 or set.kind == "pick" or off[set] or disabled[set.name] then
        return nil
    end
    settle(playerId)
    local counts, waiting = countsOf(set, player), Waiting.of(player.identifier)
    player = counts and waiting and Config.FrameworkPlayer(playerId) or nil
    if not player then
        return nil
    end
    local state = stateOf(set, player, counts)
    local results, opened = Rules.open(set, state, count, math.random)
    if opened < 1 then
        return nil
    end
    commit(set, state, counts, opened, true)
    keep(set, state)
    local session = { set = set, identifier = player.identifier, free = 0, by = GetInvokingResource() }
    local quiet = type(options) ~= "table" or not options.show
    --@ Who looks at the same set keeps what they can do there
    local looks = sessions[playerId] and sessions[playerId].set == set and sessions[playerId] or session
    send(playerId, session, player, results, Rules.merge(results), {}, opened, state, numbersOf(looks, player, counts, waiting), nil, quiet)
    local things = pending[playerId].things
    if quiet then
        settle(playerId)
    end
    return things
end)

--@ A set written by another script, the same table as in config/sets. It goes away when that script stops
---@return boolean added
exports("addSet", function(raw)
    if type(raw) ~= "table" or book.set(raw.name) then
        return false
    end
    local owner, before = GetInvokingResource(), #book.problems
    local set = book.add(raw, owner)
    Purse.keep()
    added[#added + 1] = { raw = raw, owner = owner, gone = not set }
    for i = before + 1, #book.problems do
        Console.warning("config", "%s: %s", tostring(owner), book.problems[i])
    end
    TriggerClientEvent("raven_gameshop:add", -1, #added, raw)
    if set and looked then
        check("set", set, Prizes.items)
        if set.item then
            offer(set.item)
        end
    end
    return set ~= nil
end)

exports("removeSet", function(setName)
    for i, row in ipairs(added) do
        if not row.gone and row.raw.name == setName then
            row.gone = true
            book.remove(book.set(setName))
            TriggerClientEvent("raven_gameshop:gone", -1, row.raw.name)
            return true
        end
    end
    return false
end)

--@ Turns a set off and on again, until the next restart
exports("setEnabled", function(setName, on)
    if not book.set(setName) then
        return false
    end
    disabled[setName] = on == false or nil
    return true
end)

--@ Who uses a machine with people right now and who waits: { users = { id, ... }, line = { id, ... } }. point is its number in the
--@ config, the first one when left out
exports("getQueue", function(machineName, point)
    local machine = book.machine(machineName)
    local spot = machine and machine.points[math.tointeger(tonumber(point or 1))]
    return spot and machine.people and Places.list(machine, spot) or nil
end)

--@ { { name, label, kind, style }, ... }
exports("getSets", function()
    local out = {}
    for _, set in ipairs(book.sets) do
        if not set.gone then
            out[#out + 1] = { name = set.name, label = set.label, kind = set.kind, style = set.style, enabled = not off[set] and not disabled[set.name] }
        end
    end
    return out
end)

--@ What the server still has of the prizes with a stock: { { name, key, stock, left }, ... }. Waits for the database
local function stockOf(set)
    local entry = #set.stocked > 0 and Counters.of(SERVER)
    if not entry then
        return {}
    end
    local out = {}
    for i, prize in ipairs(set.stocked) do
        out[i] = { name = prize.name, key = prize.key, stock = prize.stock, left = leftOf(prize, { server = entry }) }
    end
    return out
end

exports("getStock", function(setName)
    local set = book.set(setName)
    return set and stockOf(set) or nil
end)

--@ The chances of a player right now: { { name, kind, percent }, ... }. Waits for the database
exports("getChances", function(playerId, setName)
    local set, player = book.set(setName), Config.FrameworkPlayer(tonumber(playerId))
    local counts = set and player and countsOf(set, player)
    if not counts then
        return nil
    end
    local chances, out = Rules.chances(set, stateOf(set, player, counts)), {}
    for i, prize in ipairs(set.prizes) do
        out[i] = { name = prize.name, kind = prize.kind, percent = chances[prize.id] or 0 }
    end
    return out
end)

--@ Things that wait for the player: { { kind, name, count }, ... }. Waits for the database
exports("getWaiting", function(playerId)
    local player = Config.FrameworkPlayer(tonumber(playerId), true)
    local list = player and Waiting.of(player.identifier)
    if not list then
        return nil
    end
    local out = {}
    for i = 1, #list do
        out[i] = { kind = list[i].kind, name = list[i].name, count = list[i].count }
    end
    return out
end)

--@ name is one of Config.Customs with saved = true, "points" when it is left out, "donate" for what players bought.
--@ who is a player id, or an identifier for somebody who is not here. All three wait for the database
---@return integer|nil count
exports("getPoints", function(who, name)
    return Purse.get(who, name or "points")
end)

---@param sign integer 1 gives, -1 takes
local function change(who, count, name, sign, by)
    count, name, by = math.tointeger(tonumber(count)), name or "points", by or GetInvokingResource() or "raven_gameshop"
    local now = count and count > 0 and Purse.add(who, name, count * sign)
    if not now then
        return false
    end
    local identifier, before = Purse.identifier(who), now - count * sign
    GameshopServer.points(identifier)
    Config.FrameworkLog("Points", ("%s %s %s x%d from %s, %d before and %d now"):format(identifier, sign > 0 and "got" or "lost", name, count, by, before, now),
        type(who) == "number" and who or identifier, nil, { name = name, count = count * sign, before = before, now = now, by = by, identifier = identifier })
    return true
end

---@return boolean added
exports("addPoints", function(who, count, name)
    return change(who, count, name, 1)
end)

--@ Takes all of it or nothing
---@return boolean taken
exports("takePoints", function(who, count, name)
    return change(who, count, name, -1)
end)

--@ who = nil starts the stock, guarantee and limits over for everybody. A player id or an identifier only what counts for that
--@ player. Waits for the database
---@param once boolean|nil What a player wins once as well. That counts in every set with the same prize
---@return integer|nil count How many counters started over
local function reset(set, who, once)
    local owner = who
    if type(who) == "number" then
        local player = Config.FrameworkPlayer(who, true)
        owner = player and player.identifier
        if not owner then
            return nil
        end
    end
    local names = {}
    if set.guarantee then
        names[#names + 1] = set.guarantee.name
    end
    for _, limit in ipairs(set.limits) do
        names[#names + 1] = (not owner or limit.per == "player") and limit.name or nil
    end
    for _, prize in ipairs(once and set.onced or {}) do
        names[#names + 1] = prize.once.name
    end
    for _, prize in ipairs(set.capped) do
        for _, cap in ipairs(prize.caps) do
            names[#names + 1] = (not owner or cap.per == "player") and cap.name or nil
        end
    end
    for _, prize in ipairs(owner and {} or set.stocked) do
        names[#names + 1] = prize.stockName
    end
    local count = 0
    for _, name in ipairs(names) do
        count = count + (Counters.forget(name, owner) and 1 or 0)
    end
    Config.FrameworkLog("Reset", ("%d counters of %s for %s"):format(count, set.name, owner or "everybody"))
    return count
end

exports("reset", function(setName, who, once)
    local set = book.set(setName)
    return set and reset(set, who, once == true) or nil
end)

local function answerTo(playerId)
    return function(text)
        if playerId == 0 then
            print(text)
        else
            TriggerClientEvent("chat:addMessage", playerId, { args = { "raven_gameshop", text } })
        end
    end
end

GameshopServer.limited, GameshopServer.refuse, GameshopServer.show, GameshopServer.mayUse = limited, refuse, show, mayUse
GameshopServer.barredAt, GameshopServer.answerTo = barredAt, answerTo
GameshopServer.works = function(set)
    return not set.gone and not off[set] and not disabled[set.name] and book.pays(set)
end

if Config.PointsCommand then
    RegisterCommand(Config.PointsCommand, function(playerId, args)
        local answer, who, name, count = answerTo(playerId), args[1], args[2] or "points", args[3] and math.tointeger(tonumber(args[3]))
        if not who or args[3] and (not count or count == 0) then
            return answer(("/%s id or identifier, points or donate, count"):format(Config.PointsCommand))
        end
        local by = playerId == 0 and "the console" or GetPlayerName(playerId)
        if count and not change(who, math.abs(count), name, count > 0 and 1 or -1, by) then
            return answer(("nothing changed, %s is not here, has too few or there is no %s"):format(who, name))
        end
        local points = Purse.get(who, name)
        answer(points and ("%s has %d %s"):format(who, points, name) or ("%s is not here or there is no %s"):format(who, name))
    end, true)
end

if Config.ResetCommand then
    RegisterCommand(Config.ResetCommand, function(playerId, args)
        local answer = answerTo(playerId)
        local set = book.set(args[1])
        if not set then
            return answer(("/%s set, /%s set all, /%s set id or identifier, and once at the end for what is won once"):format(Config.ResetCommand, Config.ResetCommand, Config.ResetCommand))
        end
        if not args[2] then
            local stock = stockOf(set)
            for _, row in ipairs(stock) do
                answer(("%s: %d of %d left"):format(row.key, row.left, row.stock))
            end
            return #stock == 0 and answer(set.name .. " has nothing with a stock")
        end
        local who = args[2] ~= "all" and (math.tointeger(tonumber(args[2])) or args[2]) or nil
        local count = reset(set, who, args[3] == "once")
        answer(count and ("%d counters of %s started over"):format(count, set.name) or "there is no such player")
    end, true)
end
