local ESX = exports.raven_core:getSharedObject()
local Catalog, Period, Usage, Trade = EconomyCatalog, EconomyPeriod, EconomyUsage, EconomyTrade
local L = Config.Locale

local SLACK <const> = tonumber(Config.Slack) or 2.0
local BURST <const> = Config.RateLimit and tonumber(Config.RateLimit.burst) or 4
local REFILL <const> = Config.RateLimit and tonumber(Config.RateLimit.refill) or 600
local REFRESH_GAP <const> = 1000
local TABLE <const> = "raven_economy_usage"

local catalog, problems = Catalog.build(Config.Shops, { max = Config.MaxTimes, resetAt = Catalog.parseAt(Config.Reset and Config.Reset.at) or 0 })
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
end

local function checkItems()
    for _, shop in ipairs(catalog.list) do
        local keep, byId = {}, {}
        for _, offer in ipairs(shop.all) do
            local unknown
            for _, side in ipairs({ offer.give, offer.get }) do
                for _, e in ipairs(side) do
                    if e.t == "item" and not ESX.Items[e.name] then
                        unknown = e.name
                    end
                end
            end
            if unknown then
                print(("^3[raven_economy] shop %s offer %s skipped: item %s does not exist^7"):format(shop.id, offer.id, unknown))
            else
                keep[#keep + 1] = offer
                byId[offer.id] = offer
            end
        end
        shop.offers, shop.byId = keep, byId
    end
end

local function loadItems(timeout)
    local deadline = timeout and GetGameTimer() + timeout
    while true do
        local ok, items = pcall(ESX.GetItems)
        if ok and type(items) == "table" and next(items) then
            ESX.Items = items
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
    local ok, list = pcall(MySQL.query.await, ("SELECT scope, period, used FROM %s WHERE owner = ?"):format(TABLE), { identifier })
    loading[identifier] = nil
    if not ok then
        return nil
    end
    players[identifier] = Usage.fromRows(list)
    return players[identifier]
end

local NEWER <const> = "(LEFT(period, 1) <> LEFT(VALUES(period), 1) OR CAST(CONCAT('0', SUBSTRING(VALUES(period), 2)) AS UNSIGNED) > CAST(CONCAT('0', SUBSTRING(period, 2)) AS UNSIGNED))"
local SAVE <const> =("INSERT INTO %s (scope, owner, period, used) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE used = IF(period = VALUES(period), GREATEST(used, VALUES(used)), IF(" .. NEWER .. ", VALUES(used), used)), period = IF(" .. NEWER .. ", VALUES(period), period)"):format(TABLE)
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

local function save(rows, scope, owner, period)
    local used = Usage.current(rows, scope, period)
    if not used then
        return
    end
    writing[owner] = (writing[owner] or 0) + 1
    CreateThread(function()
        local ok, err = pcall(MySQL.prepare.await, SAVE, { scope, owner, period, used })
        if not ok then
            print(("^3[raven_economy] usage write failed for %s %s (used %d), retrying: %s^7"):format(scope, owner, used, tostring(err)))
            Wait(RETRY)
            used = Usage.current(rows, scope, period)
            if used then
                ok, err = pcall(MySQL.prepare.await, SAVE, { scope, owner, period, used })
            else
                ok = true
            end
        end
        if not ok then
            print(("^1[raven_economy] usage write lost for %s %s (used %d): %s^7"):format(scope, owner, used, tostring(err)))
            pcall(ESX.DiscordLog, "default", "Economy usage not saved", "red", ("%s %s used %d"):format(scope, owner, used))
        end
        writing[owner] = writing[owner] - 1
        if writing[owner] <= 0 then
            writing[owner] = nil
            release(owner)
        end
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
    local ok, allowed, why = pcall(exports.raven_core.meetsRequirement, exports.raven_core, src, req)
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
    if offer.level and (tonumber(Config.Hooks.GetLevel(src)) or 0) < offer.level then
        return "level"
    end
    return nil
end

local function itemLabel(name)
    local def = ESX.Items[name]
    return def and def.label or name
end

local function sideView(side)
    local out = {}
    for i = 1, #side do
        local e = side[i]
        out[i] = { t = e.t, name = e.name, count = e.count }
    end
    return out
end

local function offerLabel(offer)
    if offer.label then
        return offer.label
    end
    local first = offer.trade == "sell" and offer.give[1] or offer.get[1]
    if first.t == "item" then
        return itemLabel(first.name)
    end
    local acc = Config.Accounts[first.name]
    return acc and acc.label or first.name
end

local function buildView(src, xPlayer, shop, rows)
    local now = os.time()
    local tz = utcOffset()
    local active, rotates = Period.active(shop, now, tz)
    local items, accounts = Catalog.names(active)
    local view = {
        shop = { id = shop.id, label = shop.label, description = shop.description, icon = shop.icon, rotates = rotates },
        now = now,
        offers = {},
        have = {},
        labels = {},
        accounts = {},
    }
    for name in pairs(items) do
        view.have[name] = (xPlayer.getInventoryItem(name) or {}).count or 0
        view.labels[name] = itemLabel(name)
    end
    for name in pairs(accounts) do
        local acc = xPlayer.getAccount(name)
        view.accounts[name] = acc and acc.money or 0
    end
    for _, offer in ipairs(active) do
        local why = locked(src, offer)
        if not (why and offer.hideLocked) then
            local s = Usage.status(offer, Usage.scope(shop.id, offer.id), rows, global, now, tz)
            view.offers[#view.offers + 1] = {
                id = offer.id,
                kind = offer.kind,
                trade = offer.trade,
                label = offerLabel(offer),
                description = offer.description,
                give = sideView(offer.give),
                get = sideView(offer.get),
                max = offer.max,
                left = s.left,
                stock = s.stock,
                reset = s.reset,
                period = offer.reset,
                locked = why and (L[why] or L.closed) or nil,
            }
        end
    end
    return view
end

local function log(src, xPlayer, shop, offer, times, give, get)
    local function line(list)
        local parts = {}
        for i = 1, #list do
            parts[i] = ("%s x%d"):format(list[i].name, list[i].count)
        end
        return table.concat(parts, ", ")
    end
    local message = ("%s / %s x%d\ngave: %s\ngot: %s"):format(shop.id, offer.id, times, line(give), line(get))
    local category = Config.LogCategory
    if type(category) == "string" and category ~= "" and GetResourceState("raven_logs") == "started" then
        pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "economy:" .. offer.trade,
                title = ("%s: %s"):format(shop.label, offerLabel(offer)),
                message = message,
                actor = src,
                data = { shop = shop.id, offer = offer.id, times = times, give = give, get = get },
            })
        end)
    elseif Config.DiscordLog then
        pcall(ESX.DiscordLog, Config.DiscordLog, "Economy trade", "default", ("%s (%s)\n%s"):format(xPlayer.getName(), xPlayer.identifier, message))
    end
end

local function stillHere(src, xPlayer)
    local now = ESX.GetPlayerFromId(src)
    return now ~= nil and now.identifier == xPlayer.identifier
end

local function claim(src, xPlayer)
    local identifier = xPlayer.identifier
    if not stillHere(src, xPlayer) then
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
    cb({ ok = false, reason = reason, message = L[reason] or reason, view = view })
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
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then
        return nil, nil, "failed"
    end
    if not nearShop(src, shop, pointIndex) then
        return nil, nil, "far"
    end
    local ok, why = requirement(src, shop.require)
    if not ok then
        return nil, nil, why == "job" and "closed" or (why or "closed")
    end
    return shop, xPlayer
end

local function openView(src, cb, shopId, pointIndex)
    local shop, xPlayer, why = playerShop(src, shopId, pointIndex)
    if not shop then
        return refuse(cb, why)
    end
    local rows = loadPlayer(xPlayer.identifier)
    if not rows or not claim(src, xPlayer) then
        return refuse(cb, "failed")
    end
    local ok, view = pcall(buildView, src, xPlayer, shop, rows)
    if not ok then
        print(("^1[raven_economy] view error: %s^7"):format(tostring(view)))
        return refuse(cb, "failed")
    end
    cb({ ok = true, view = view })
end

ESX.RegisterServerCallback("raven_economy:open", function(src, cb, shopId, pointIndex)
    if limited(src) then
        return refuse(cb, "slow")
    end
    openView(src, cb, shopId, pointIndex)
end)

ESX.RegisterServerCallback("raven_economy:refresh", function(src, cb, shopId, pointIndex)
    local now = GetGameTimer()
    if refreshed[src] and now - refreshed[src] < REFRESH_GAP then
        return refuse(cb, "slow")
    end
    refreshed[src] = now
    openView(src, cb, shopId, pointIndex)
end)

local function trade(src, cb, shopId, pointIndex, offerId, times)
    local shop, xPlayer, why = playerShop(src, shopId, pointIndex)
    if not shop then
        return refuse(cb, why)
    end
    local rows = loadPlayer(xPlayer.identifier)
    if not rows or not claim(src, xPlayer) then
        return refuse(cb, "failed")
    end

    local function deny(reason)
        local viewOk, view = pcall(buildView, src, xPlayer, shop, rows)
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

    local hookOk, hookWhy = Config.Hooks.CanTrade(src, shop, offer, times)
    if hookOk == false then
        return deny(hookWhy or "failed")
    end
    if not stillHere(src, xPlayer) then
        return refuse(cb, "failed")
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

    pcall(exports.raven_core.ledgerContext, exports.raven_core, { place = "economy:" .. shop.id, reason = offer.id })
    local ok, reason, name, broken = Trade.run(xPlayer, give, get, ESX.Items, ("Economy %s/%s"):format(shop.id, offer.id))
    pcall(exports.raven_core.ledgerContext, exports.raven_core, {})

    if broken and #broken > 0 then
        print(("^1[raven_economy] refund incomplete for %s (%s) at %s/%s: %s^7"):format(xPlayer.getName(), xPlayer.identifier, shop.id, offer.id, json.encode(broken)))
        pcall(ESX.DiscordLog, "default", "Economy refund incomplete", "red", ("%s %s/%s %s"):format(xPlayer.identifier, shop.id, offer.id, json.encode(broken)))
    end
    if not ok then
        local res = { ok = false, reason = reason, message = L[reason] or L.failed }
        if reason == "missing" and name then
            res.message = ("%s: %s"):format(L.missing, ESX.Items[name] and ESX.Items[name].label or (Config.Accounts[name] and Config.Accounts[name].label) or name)
        end
        res.view = buildView(src, xPlayer, shop, rows)
        return cb(res)
    end

    if offer.limit then
        Usage.add(rows, scope, status.period, times)
        save(rows, scope, xPlayer.identifier, status.period)
    end
    if offer.stock then
        Usage.add(global, scope, status.period, times)
        save(global, scope, "*", status.period)
    end

    pcall(log, src, xPlayer, shop, offer, times, give, get)
    pcall(Config.Hooks.OnTrade, src, shop, offer, times)
    local viewOk, view = pcall(buildView, src, xPlayer, shop, rows)
    cb({ ok = true, view = viewOk and view or nil })
end

ESX.RegisterServerCallback("raven_economy:trade", function(src, cb, shopId, pointIndex, offerId, times)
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
        print(("^1[raven_economy] trade error: %s^7"):format(tostring(err)))
        refuse(once, "failed")
    end
end)

local function forget(src)
    local identifier = owners[src]
    owners[src] = nil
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

AddEventHandler("esx:playerDropped", function(playerId)
    forget(tonumber(playerId))
end)

MySQL.ready(function()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `scope` VARCHAR(96) NOT NULL,
            `owner` VARCHAR(64) NOT NULL,
            `period` VARCHAR(16) NOT NULL,
            `used` INT UNSIGNED NOT NULL DEFAULT 0,
            `updated` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`scope`, `owner`),
            KEY `owner` (`owner`),
            KEY `updated` (`updated`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]]):format(TABLE))
    MySQL.query.await(("DELETE FROM `%s` WHERE period <> 'n' AND updated < NOW() - INTERVAL 14 DAY"):format(TABLE))
    global = Usage.fromRows(MySQL.query.await(("SELECT scope, period, used FROM `%s` WHERE owner = '*'"):format(TABLE)))
    if not loadItems(60000) then
        print("^1[raven_economy] item list from raven_core is still empty after 60s, shops stay closed until it loads^7")
        loadItems()
    end
    checkItems()
    ready = true
end)

AddEventHandler("esx:itemsRefreshed", function()
    if ready and loadItems(0) then
        checkItems()
    end
end)

AddStateBagChangeHandler("esx:items", "global", function()
    if not ready then
        return
    end
    SetTimeout(1000, function()
        if loadItems(10000) then
            checkItems()
        end
    end)
end)

for i = 1, #problems do
    print(("^3[raven_economy] %s^7"):format(problems[i]))
end

--@ What one player has left of an offer now: left (per player), stock (shared), reset (unix time)
exports("getRemaining", function(playerId, shopId, offerId)
    local xPlayer = ESX.GetPlayerFromId(tonumber(playerId))
    local shop = catalog.byId[shopId]
    local offer = shop and shop.byId[offerId]
    if not xPlayer or not offer then
        return nil
    end
    local rows = loadPlayer(xPlayer.identifier) or {}
    claim(xPlayer.source or tonumber(playerId), xPlayer)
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
        MySQL.prepare(("DELETE FROM `%s` WHERE scope = ? AND owner = ?"):format(TABLE), { scope, identifier })
    else
        global[scope] = nil
        for _, rows in pairs(players) do
            rows[scope] = nil
        end
        MySQL.prepare(("DELETE FROM `%s` WHERE scope = ?"):format(TABLE), { scope })
    end
    return true
end)

RegisterCommand("economy_reset", function(src, args)
    local shopId, offerId, target = args[1], args[2], tonumber(args[3])
    local identifier
    if target then
        local xTarget = ESX.GetPlayerFromId(target)
        if not xTarget then
            return print("[raven_economy] player not online")
        end
        identifier = xTarget.identifier
    end
    local ok = exports.raven_economy:resetUsage(shopId, offerId, identifier)
    local text = ok and ("reset %s/%s%s"):format(shopId, offerId, identifier and (" for " .. identifier) or "") or "unknown shop or offer"
    if src == 0 then
        print("[raven_economy] " .. text)
    else
        TriggerClientEvent("esx:showNotification", src, text)
    end
end, true)
