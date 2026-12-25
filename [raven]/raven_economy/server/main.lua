local Catalog, Period, Usage, Trade, View, Tickets = EconomyCatalog, EconomyPeriod, EconomyUsage, EconomyTrade, EconomyView, EconomyTickets
local L = Config.Locale

local SLACK <const> = tonumber(Config.Slack) or 2.0
local BURST <const> = Config.RateLimit and tonumber(Config.RateLimit.burst) or 4
local REFILL <const> = Config.RateLimit and tonumber(Config.RateLimit.refill) or 600
local REFRESH_GAP <const> = 1000

local ticketsOn, ticketProblem = Tickets.on(Config.GangTickets)
local catalog, problems = Catalog.build(Config.Shops, { max = Config.MaxTimes, resetAt = Catalog.parseAt(Config.Reset and Config.Reset.at) or 0, tickets = ticketsOn })
if ticketProblem and catalog.tickets > 0 then
    problems[#problems + 1] = ticketProblem
end
local offset = (Config.Reset and tonumber(Config.Reset.utcOffset)) and math.floor(Config.Reset.utcOffset * 3600) or nil

local global = {}
local players = {}
local loading = {}
local busy = {}
local buckets = {}
local refreshed = {}
local owners = {}
local writing = {}
local ready = false
local items = {}

local function utcOffset()
    return offset or Period.localOffset()
end

local function limited(src)
    local now = GetGameTimer()
    local b = buckets[src]
    if not b then
        buckets[src] = { tokens = BURST - 1, at = now }
        return false
    end
    b.tokens = math.min(BURST, b.tokens + (now - b.at) / REFILL)
    b.at = now
    if b.tokens < 1 then
        return true
    end
    b.tokens = b.tokens - 1
    return false
end

for _, shop in ipairs(catalog.list) do
    shop.all = shop.offers
    for place, offer in ipairs(shop.all) do
        offer.place = place
    end
end

local toldMissing = {}

--@ One line for each shop, and again only when the missing items change
local function tellMissing(shop, missing, skipped)
    table.sort(missing)
    local names = table.concat(missing, ", ")
    if names ~= "" and toldMissing[shop.id] ~= names then
        Console.warning("config", "shop %s: %d of %d offers are left out, these items do not exist: %s", shop.id, skipped, #shop.all, names)
    end
    toldMissing[shop.id] = names
end

local function checkItems()
    local tickets = false
    for _, shop in ipairs(catalog.list) do
        local keep, byId = {}, {}
        local missing, seen = {}, {}
        for _, offer in ipairs(shop.all) do
            local unknown
            for _, side in ipairs({ offer.give, offer.get }) do
                for _, e in ipairs(side) do
                    if e.t == "item" and not items[e.name] then
                        unknown = true
                        if not seen[e.name] then
                            seen[e.name] = true
                            missing[#missing + 1] = e.name
                        end
                    end
                end
            end
            if not unknown then
                keep[#keep + 1] = offer
                byId[offer.id] = offer
            end
        end
        shop.offers, shop.byId = keep, byId
        tickets = tickets or Tickets.any(keep)
        tellMissing(shop, missing, #shop.all - #keep)
    end
    RavenHooks.run("TicketTrade", tickets)
end

local function loadItems(timeout)
    local deadline = timeout and GetGameTimer() + timeout
    while true do
        local ok, list = pcall(Config.FrameworkItems)
        if ok and type(list) == "table" and next(list) then
            items = list
            return true
        end
        if deadline and GetGameTimer() >= deadline then
            return false
        end
        Wait(500)
    end
end

local function loadPlayer(identifier)
    if players[identifier] then
        return players[identifier]
    end
    if loading[identifier] then
        local deadline = GetGameTimer() + 10000
        while loading[identifier] and GetGameTimer() < deadline do
            Wait(50)
        end
        return players[identifier]
    end
    loading[identifier] = true
    local ok, list = pcall(Config.DatabaseUsage, identifier)
    loading[identifier] = nil
    if not ok then
        return nil
    end
    players[identifier] = Usage.fromRows(list)
    return players[identifier]
end

local RETRY <const> = 3000

local function release(identifier)
    if writing[identifier] then
        return
    end
    for _, id in pairs(owners) do
        if id == identifier then
            return
        end
    end
    players[identifier] = nil
end

--@ The counts of somebody who leaves stay until their last trade and every write is done
local function keep(owner)
    writing[owner] = (writing[owner] or 0) + 1
end

local function letGo(owner)
    writing[owner] = writing[owner] - 1
    if writing[owner] <= 0 then
        writing[owner] = nil
        release(owner)
    end
end

local function save(rows, scope, owner, period)
    local used = Usage.current(rows, scope, period)
    if not used then
        return
    end
    keep(owner)
    CreateThread(function()
        local ok, err = pcall(Config.DatabaseSaveUsage, scope, owner, period, used)
        if not ok then
            Console.warning("limits", "could not save that %s used %s %d times, it is tried again: %s", owner, scope, used, tostring(err))
            Wait(RETRY)
            used = Usage.current(rows, scope, period)
            if used then
                ok, err = pcall(Config.DatabaseSaveUsage, scope, owner, period, used)
            else
                ok = true
            end
        end
        if not ok then
            Console.each("error", "limits", "it is lost that %s used %s %d times: %s", owner, scope, used, tostring(err))
            Config.FrameworkLog("default", "Economy usage not saved", "red", ("%s %s used %d"):format(scope, owner, used))
        end
        letGo(owner)
    end)
end

local function nearShop(src, shop, pointIndex)
    local ped = GetPlayerPed(src)
    if ped == 0 then
        return false
    end
    local pos = GetEntityCoords(ped)
    local points = shop.points
    local first, last = 1, #points
    if pointIndex and points[pointIndex] then
        first, last = pointIndex, pointIndex
    end
    for i = first, last do
        local p = points[i]
        if #(pos - p.coords) <= (p.radius or 2.0) + SLACK then
            return true
        end
    end
    return false
end

local function requirement(src, req)
    if not req then
        return true
    end
    local ok, allowed, why = pcall(Config.FrameworkAllowed, src, req)
    if not ok then
        return false, "failed"
    end
    return allowed == true, why
end

local function locked(src, offer)
    local ok, why = requirement(src, offer.require)
    if not ok then
        return why or "failed"
    end
    if offer.level and (tonumber(RavenHooks.ask("GetLevel", 0, src)) or 0) < offer.level then
        return "level"
    end
    return nil
end

--@ Only asked for offers that give tickets
local function ticketGang(src, offers)
    if not Tickets.any(offers) then
        return nil
    end
    return RavenHooks.ask("TicketGang", nil, src)
end

local function itemLabel(name)
    local def = items[name]
    return def and def.label or name
end

local reasons = RavenNotice.new(L)

--@ A key of config.locale.lua as its number. Text a hook returned is sent as it is
local function reasonCode(reason)
    return reasons.id(reason) or reason
end

local function buildView(src, player, shop, rows)
    local now = os.time()
    local tz = utcOffset()
    local active, rotates = Period.active(shop, now, tz)
    local names, accounts = Catalog.names(active)
    local have, money, offers = {}, {}, {}
    for name in pairs(names) do
        local count = player.count(name)
        have[name] = count > 0 and count or nil
    end
    for name in pairs(accounts) do
        money[name] = player.money(name) or 0
    end
    local gang, forGang = ticketGang(src, active), false
    for _, offer in ipairs(active) do
        local why = locked(src, offer) or Tickets.why(offer, gang)
        if Tickets.shown(offer, gang) and not (why and offer.hideLocked) then
            local s = Usage.status(offer, Usage.scope(shop.id, offer.id), rows, global, now, tz)
            forGang = forGang or offer.tickets ~= nil
            offers[#offers + 1] = {
                place = offer.place,
                left = s.left,
                stock = s.stock,
                reset = s.reset,
                locked = why and (reasons.id(why) or reasons.id("closed")) or nil,
            }
        end
    end
    return View.pack(now, rotates, offers, have, money, forGang and gang or nil)
end

---@param actor integer|string The id of the player, or the identifier of somebody who left
local function log(actor, player, shop, offer, times, give, get, gang)
    local function line(list)
        local parts = {}
        for i = 1, #list do
            parts[i] = ("%s x%d"):format(list[i].name, list[i].count)
        end
        return table.concat(parts, ", ")
    end
    local message = ("%s / %s x%d\ngave: %s\ngot: %s"):format(shop.id, offer.id, times, line(give), line(get))
    if gang then
        message = ("%s\ngang: %s (%s)"):format(message, gang.name, gang.id)
    end
    local category = Config.LogCategory
    if type(category) == "string" and category ~= "" and GetResourceState("raven_logs") == "started" then
        pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "economy:" .. offer.trade,
                title = ("%s: %s"):format(shop.label, View.label(offer, itemLabel, Config.Accounts)),
                message = message,
                actor = actor,
                data = { shop = shop.id, offer = offer.id, times = times, give = give, get = get, gang = gang and gang.id or nil },
            })
        end)
    elseif Config.DiscordLog then
        Config.FrameworkLog(Config.DiscordLog, "Economy trade", "default", ("%s (%s)\n%s"):format(player.name(), player.identifier, message), actor)
    end
end

local function stillHere(src, player)
    local now = Config.FrameworkPlayer(src)
    return now ~= nil and now.identifier == player.identifier
end

local function claim(src, player)
    local identifier = player.identifier
    if not stillHere(src, player) then
        release(identifier)
        return false
    end
    local before = owners[src]
    owners[src] = identifier
    if before and before ~= identifier then
        release(before)
    end
    return true
end

local function refuse(cb, reason, view)
    cb({ ok = false, reason = reasonCode(reason), view = view })
end

local function playerShop(src, shopId, pointIndex)
    if not ready then
        return nil, nil, "failed"
    end
    local shop = type(shopId) == "string" and catalog.byId[shopId]
    pointIndex = math.tointeger(tonumber(pointIndex))
    if not shop or (pointIndex and not shop.points[pointIndex]) then
        return nil, nil, "failed"
    end
    local player = Config.FrameworkPlayer(src)
    if not player then
        return nil, nil, "failed"
    end
    if not nearShop(src, shop, pointIndex) then
        return nil, nil, "far"
    end
    local ok, why = requirement(src, shop.require)
    if not ok then
        return nil, nil, why == "job" and "closed" or (why or "closed")
    end
    ok, why = RavenHooks.allow("CanUse", src, shop)
    if not ok then
        return nil, nil, why or "closed"
    end
    return shop, player
end

local function openView(src, cb, shopId, pointIndex)
    local shop, player, why = playerShop(src, shopId, pointIndex)
    if not shop then
        return refuse(cb, why)
    end
    local rows = loadPlayer(player.identifier)
    if not rows or not claim(src, player) then
        return refuse(cb, "failed")
    end
    local ok, view = pcall(buildView, src, player, shop, rows)
    if not ok then
        Console.error("shops", "shop %s could not be opened for id %s: %s", shop.id, src, tostring(view))
        return refuse(cb, "failed")
    end
    cb({ ok = true, view = view })
end

Config.FrameworkAnswer("raven_economy:open", function(src, cb, shopId, pointIndex)
    if limited(src) then
        return refuse(cb, "slow")
    end
    openView(src, cb, shopId, pointIndex)
end)

Config.FrameworkAnswer("raven_economy:refresh", function(src, cb, shopId, pointIndex)
    local now = GetGameTimer()
    if refreshed[src] and now - refreshed[src] < REFRESH_GAP then
        return refuse(cb, "slow")
    end
    refreshed[src] = now
    openView(src, cb, shopId, pointIndex)
end)

--@ Trades that wait for the gang system
local pending = {}

--@ Lets Trade.run reach the tickets of a gang. The answer takes a moment, so the item history is told again where the next moves
--@ come from. Somebody who left meanwhile stays gone for this trade, also when they are back before it ends
local function giveTo(gang, src, player, shop, ledger, what)
    local open = { src = src, left = false, text = ("%s (%s) at %s, %s, gang %s"):format(player.name(), player.identifier, shop.id, what, gang.id) }
    pending[open] = true
    local function ask(name)
        return function(count)
            local moved, why = Config.Hooks[name](gang.id, count, player.name(), shop.label)
            Config.FrameworkLedger(ledger)
            return moved, why
        end
    end
    player.addTickets, player.removeTickets = ask("GiveTickets"), ask("TakeTickets")
    player.gone = function()
        return open.left or not stillHere(src, player)
    end
    return open
end

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    for open in pairs(pending) do
        Console.warning("trade", "stopped in the middle of a trade, look whether the gang got its tickets: %s", open.text)
        Config.FrameworkLog("default", "Economy trade not finished", "red", open.text)
    end
end)

local function trade(src, cb, shopId, pointIndex, offerId, times)
    local shop, player, why = playerShop(src, shopId, pointIndex)
    if not shop then
        return refuse(cb, why)
    end
    local rows = loadPlayer(player.identifier)
    if not rows or not claim(src, player) then
        return refuse(cb, "failed")
    end

    local function deny(reason)
        local viewOk, view = pcall(buildView, src, player, shop, rows)
        return refuse(cb, reason, viewOk and view or nil)
    end

    times = Catalog.toCount(times)
    local offer = type(offerId) == "string" and shop.byId[offerId]
    if not offer or not times or times > offer.max then
        return deny("failed")
    end

    local now, tz = os.time(), utcOffset()
    local active = Period.active(shop, now, tz)
    local on = false
    for i = 1, #active do
        if active[i] == offer then
            on = true
            break
        end
    end
    if not on then
        return deny("unavailable")
    end

    local lockedWhy = locked(src, offer)
    if lockedWhy then
        return deny(lockedWhy)
    end

    local hookOk, hookWhy = RavenHooks.allow("CanTrade", src, shop, offer, times)
    if hookOk == false then
        return deny(hookWhy or "failed")
    end
    if not stillHere(src, player) then
        return refuse(cb, "failed")
    end
    local gang = ticketGang(src, { offer })
    local gangWhy = Tickets.why(offer, gang)
    if gangWhy then
        return deny(gangWhy)
    end

    local scope = Usage.scope(shop.id, offer.id)
    local status = Usage.status(offer, scope, rows, global, now, tz)
    local allowed, limitWhy = Usage.allowed(status, times)
    if not allowed then
        return deny(limitWhy)
    end
    if Trade.inventoryLocked(src) then
        return deny("inventory_locked")
    end

    local give, get = Trade.totals(offer.give, times), Trade.totals(offer.get, times)
    if not give or not get then
        return deny("failed")
    end

    local ledger = { place = "economy:" .. shop.id, reason = offer.id }
    local open = gang and giveTo(gang, src, player, shop, ledger, ("%s: %s for %s"):format(offer.id, json.encode(give), json.encode(get)))

    local counts = {}
    if offer.limit then
        counts[1] = { rows = rows, owner = player.identifier }
    end
    if offer.stock then
        counts[#counts + 1] = { rows = global, owner = "*" }
    end
    keep(player.identifier)
    for _, count in ipairs(counts) do
        Usage.hold(count.rows, scope, status.period, times)
    end
    Config.FrameworkLedger(ledger)
    local ran, ok, reason, name, broken = pcall(Trade.run, player, give, get, items, ("Economy %s/%s"):format(shop.id, offer.id))
    Config.FrameworkLedger({})
    for _, count in ipairs(counts) do
        Usage.letGo(count.rows, scope, status.period, times, ran and ok)
        if ran and ok then
            save(count.rows, scope, count.owner, status.period)
        end
    end
    letGo(player.identifier)
    local gone = open and player.gone()
    if open then
        pending[open] = nil
    end
    if not ran then
        error(ok, 0)
    end

    if reason == "unclear" then
        Console.error("gangs", "Config.Hooks.GiveTickets has to answer how many tickets were added, a whole number up to the count it was given")
    end
    if broken and #broken > 0 then
        if ok then
            Console.error("trade", "%s (%s) left before getting everything at %s, offer %s: %s", player.name(), player.identifier, shop.id, offer.id, json.encode(broken))
        else
            Console.error("trade", "%s (%s) did not get everything back at %s, offer %s: %s", player.name(), player.identifier, shop.id, offer.id, json.encode(broken))
        end
        Config.FrameworkLog("default", ok and "Economy reward missing" or "Economy refund incomplete", "red", ("%s %s/%s %s"):format(player.identifier, shop.id, offer.id, json.encode(broken)), player.identifier)
    end
    if gone then
        if ok then
            pcall(log, player.identifier, player, shop, offer, times, give, get, gang)
        end
        return refuse(cb, "failed")
    end
    if not ok then
        local res = { ok = false, reason = reasonCode(L[reason] and reason or "failed"), name = reason == "missing" and name or nil }
        res.view = buildView(src, player, shop, rows)
        return cb(res)
    end

    pcall(log, src, player, shop, offer, times, give, get, gang)
    RavenHooks.run("OnTrade", src, shop, offer, times)
    local viewOk, view = pcall(buildView, src, player, shop, rows)
    cb({ ok = true, view = viewOk and view or nil })
end

Config.FrameworkAnswer("raven_economy:trade", function(src, cb, shopId, pointIndex, offerId, times)
    if limited(src) then
        return refuse(cb, "slow")
    end
    if busy[src] then
        return refuse(cb, "busy")
    end
    busy[src] = true
    local answered = false
    local function once(res)
        if not answered then
            answered = true
            cb(res)
        end
    end
    local ok, err = pcall(trade, src, once, shopId, pointIndex, offerId, times)
    busy[src] = nil
    if not ok then
        Console.error("trade", "a trade of %s (id %s) at %s, offer %s failed: %s", GetPlayerName(src), src, tostring(shopId), tostring(offerId), tostring(err))
        refuse(once, "failed")
    end
end)

local function forget(src)
    local identifier = owners[src]
    owners[src] = nil
    for open in pairs(pending) do
        open.left = open.left or open.src == src
    end
    if identifier then
        release(identifier)
    end
end

AddEventHandler("playerDropped", function()
    local src = source
    buckets[src] = nil
    refreshed[src] = nil
    busy[src] = nil
    forget(src)
end)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    forget(tonumber(playerId))
end)

Config.DatabaseReady(function()
    Config.DatabaseCreate()
    global = Usage.fromRows(Config.DatabaseUsage("*"))
    if not loadItems(60000) then
        Console.error("shops", "the item list is still empty after 60 s, the shops stay closed until it is there")
        loadItems()
    end
    checkItems()
    ready = true
    local offers = 0
    for _, shop in ipairs(catalog.list) do
        offers = offers + #shop.offers
    end
    Console.loaded(#catalog.list, "shops")
    Console.loaded(offers, "offers")
end)

AddEventHandler(Config.EventRoute.itemsRefreshed, function()
    if ready and loadItems(0) then
        checkItems()
    end
end)

Config.FrameworkOnItems(function()
    if ready and loadItems(10000) then
        checkItems()
    end
end)

for i = 1, #problems do
    Console.warning("config", "%s", problems[i])
end

--@ What one player has left of an offer now: left (per player), stock (shared), reset (unix time)
exports("getRemaining", function(playerId, shopId, offerId)
    local player = Config.FrameworkPlayer(tonumber(playerId))
    local shop = catalog.byId[shopId]
    local offer = shop and shop.byId[offerId]
    if not player or not offer then
        return nil
    end
    local rows = loadPlayer(player.identifier) or {}
    claim(player.source or tonumber(playerId), player)
    return Usage.status(offer, Usage.scope(shopId, offerId), rows, global, os.time(), utcOffset())
end)

--@ Clears the usage of an offer for one identifier, or for everyone and the shared stock when identifier is nil
exports("resetUsage", function(shopId, offerId, identifier)
    local shop = catalog.byId[shopId]
    if not shop or not shop.byId[offerId] then
        return false
    end
    local scope = Usage.scope(shopId, offerId)
    if identifier then
        if players[identifier] then
            players[identifier][scope] = nil
        end
        Config.DatabaseResetUsage(scope, identifier)
    else
        global[scope] = nil
        for _, rows in pairs(players) do
            rows[scope] = nil
        end
        Config.DatabaseResetUsage(scope)
    end
    return true
end)

RegisterCommand("economy_reset", function(src, args)
    local shopId, offerId, target = args[1], args[2], tonumber(args[3])
    local identifier
    if target then
        local found = Config.FrameworkPlayer(target)
        if not found then
            return Console.reply("player not online")
        end
        identifier = found.identifier
    end
    local ok = exports.raven_economy:resetUsage(shopId, offerId, identifier)
    local text = ok and ("reset %s/%s%s"):format(shopId, offerId, identifier and (" for " .. identifier) or "") or "unknown shop or offer"
    if src == 0 then
        Console.reply(text)
    else
        Config.FrameworkNotify(src, text, "info")
    end
end, true)
