local ESX = exports.es_extended:getSharedObject()
local L = Config.Locale
local busy = Vehicles.busy
local Rules = RentRules

Rentals = {}

local offers, byPlate, byTarget = {}, {}, {}
local nextId = 0
local cooled = {}
local COOLDOWN <const> = 60000

local function pairKey(a, b)
    return tostring(a) .. ">" .. tostring(b)
end

local function cool(o)
    cooled[pairKey(o.ownerSrc, o.target)] = GetGameTimer() + COOLDOWN
end

local function now()
    return os.time()
end

local function notify(playerId, text, kind)
    TriggerClientEvent("esx:showNotification", playerId, text, kind or "error")
end

local function tell(identifier, text, kind)
    Vehicles.tell(identifier, "esx:showNotification", text, kind or "info")
end

local function log(title, message, actor)
    pcall(ESX.DiscordLog, Config.LogName, title, "default", message, actor)
end

local function terms(hours, untilUnix, fee, garage)
    return ("h=%d;until=%d;fee=%d;g=%s"):format(hours or 0, untilUnix or 0, fee or 0, tostring(garage or "-"):gsub("[;=]", " "):sub(1, 32))
end

local function money(n)
    return ESX.Math.GroupDigits(n)
end

local function reason(key, cfg)
    if key == "rent_bad_hours" then
        return L.rent_bad_hours:format(cfg.maxHours)
    elseif key == "rent_bad_price" then
        return L.rent_bad_price:format(money(cfg.maxPrice))
    end
    return L[key] or key
end

local function payTo(identifier, account, amount, reason)
    if not amount or amount <= 0 then
        return
    end
    local giveUp = GetGameTimer() + 30000
    while true do
        local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
        if not xPlayer then
            break
        end
        if not xPlayer.dropping then
            return xPlayer.addAccountMoney(account, amount, reason)
        end
        if GetGameTimer() > giveUp then
            break
        end
        Wait(100)
    end
    local ok, err = pcall(MySQL.update.await,
        "UPDATE `users` SET `accounts` = JSON_SET(`accounts`, CONCAT('$.', ?), COALESCE(JSON_EXTRACT(`accounts`, CONCAT('$.', ?)), 0) + ?) WHERE `identifier` = ?",
        { account, account, amount, identifier })
    local paid = ok and (tonumber(err) or 0) > 0
    log("Offline payment", ("%s got $%d while offline: %s%s"):format(identifier, amount, reason, paid and "" or (" (failed: " .. tostring(err) .. ")")))
end

local function drop(id)
    local o = offers[id]
    if not o then
        return nil
    end
    offers[id] = nil
    if byPlate[o.plate] == id then
        byPlate[o.plate] = nil
    end
    if byTarget[o.target] == id then
        byTarget[o.target] = nil
    end
    return o
end

local function near(a, b, distance)
    local pa, pb = GetPlayerPed(a), GetPlayerPed(b)
    if pa == 0 or pb == 0 or GetPlayerRoutingBucket(a) ~= GetPlayerRoutingBucket(b) then
        return false
    end
    return #(GetEntityCoords(pa) - GetEntityCoords(pb)) <= distance
end

local names = {}

function Rentals.nameOf(identifier)
    if not identifier then
        return nil
    end
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    if xPlayer then
        return xPlayer.getName()
    end
    local hit = names[identifier]
    if hit and hit.stale > GetGameTimer() then
        return hit.name
    end
    local name
    local ok, r = pcall(MySQL.single.await, "SELECT `firstname`, `lastname` FROM `users` WHERE `identifier` = ? LIMIT 1", { identifier })
    if ok and r and (r.firstname or r.lastname) then
        name = (("%s %s"):format(r.firstname or "", r.lastname or ""):gsub("^%s+", ""):gsub("%s+$", ""))
    end
    names[identifier] = { name = name, stale = GetGameTimer() + 300000 }
    return name
end

local function closeHistory(plate, reason)
    pcall(MySQL.update.await, "UPDATE `raven_garage_rentals` SET `ended_at` = ?, `end_reason` = ? WHERE `plate` = ? AND `ended_at` IS NULL", { now(), reason, plate })
end

local function openHistory(row, owner, ownerName, renter, renterName, hours, price, fee, untilUnix)
    pcall(MySQL.insert.await,
        "INSERT INTO `raven_garage_rentals` (`plate`, `model`, `owner`, `owner_name`, `renter`, `renter_name`, `hours`, `price`, `fee`, `started_at`, `ends_at`) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
        { row.plate, row.props and row.props.model, owner, ownerName, renter, renterName, hours, price, fee, now(), untilUnix })
end

CreateThread(function()
    Wait(60000)
    while true do
        local days = math.tointeger(tonumber(Config.Rent.historyDays)) or 0
        if days > 0 then
            local ok, removed = pcall(MySQL.update.await, "DELETE FROM `raven_garage_rentals` WHERE `ended_at` IS NOT NULL AND `ended_at` < ?", { now() - days * 86400 })
            if ok and (tonumber(removed) or 0) > 0 then
                print(("[raven_garage] removed %d old rental history rows"):format(removed))
            end
        end
        Wait(6 * 3600000)
    end
end)

function Rentals.history(plate, identifier, limit)
    local row = Vehicles.find(plate)
    local params, where = { plate }, "`plate` = ?"
    if not row or row.owner ~= identifier then
        where = where .. " AND `renter` = ?"
        params[#params + 1] = identifier
    end
    params[#params + 1] = limit or 20
    local ok, rows = pcall(MySQL.query.await,
        ("SELECT `owner_name`, `renter_name`, `hours`, `price`, `fee`, `started_at`, `ends_at`, `ended_at`, `end_reason` FROM `raven_garage_rentals` WHERE %s ORDER BY `id` DESC LIMIT ?"):format(where),
        params)
    return ok and rows or {}
end

Rentals.near = near

function Rentals.offer(playerId, xPlayer, garage, row, value)
    local cfg = Config.Rent
    value = type(value) == "table" and value or {}
    local target, hours, price = math.tointeger(tonumber(value.target)), math.tointeger(tonumber(value.hours)), math.tointeger(tonumber(value.price))

    local ok, why = Rules.validate(row, xPlayer.identifier, garage, hours, price, cfg, now())
    if not ok then
        return notify(playerId, reason(why, cfg))
    end
    if not target or target == playerId then
        return notify(playerId, L.rent_self)
    end
    local xTarget = ESX.GetPlayerFromId(target)
    if not xTarget or not near(playerId, target, cfg.distance) then
        return notify(playerId, L.rent_no_target)
    end
    if byPlate[row.plate] or byTarget[target] or (cooled[pairKey(playerId, target)] or 0) > GetGameTimer() then
        return notify(playerId, L.rent_pending)
    end

    local quote = Rules.quote(price, cfg)
    local acc = xPlayer.getAccount(cfg.account)
    if quote.fee > 0 and (not acc or acc.money < quote.fee) then
        return notify(playerId, L.no_money:format(money(quote.fee)))
    end

    nextId = nextId + 1
    local id = nextId
    offers[id] = {
        id = id, plate = row.plate, owner = xPlayer.identifier, ownerSrc = playerId,
        target = target, renter = xTarget.identifier, hours = hours, price = price,
        fee = quote.fee, garage = garage,
    }
    byPlate[row.plate], byTarget[target] = id, id

    TriggerClientEvent("raven_garage:rentOffered", target, {
        id = id,
        plate = row.plate,
        model = row.props.model,
        type = row.type,
        name = row.name,
        hours = hours,
        price = price,
        untilUnix = Rules.untilOf(hours, now()),
        now = now(),
        from = xPlayer.getName(),
        timeout = cfg.timeout,
    })
    notify(playerId, L.rent_offer_sent:format(xTarget.getName()), "success")
    log("Rent offer", ("%s offered %s to %s for %dh at $%d (fee $%d)"):format(xPlayer.identifier, row.plate, xTarget.identifier, hours, price, quote.fee), playerId)

    SetTimeout(cfg.timeout * 1000, function()
        local o = drop(id)
        if o then
            cool(o)
            TriggerClientEvent("raven_garage:rentClosed", o.target, id)
            notify(o.ownerSrc, L.rent_expired_offer)
            log("Rent offer", ("%s did not answer the offer of %s from %s in time"):format(o.renter, o.plate, o.owner), o.ownerSrc)
        end
    end)
end

local function accept(o, xTarget)
    local cfg = Config.Rent
    local xOwner = ESX.GetPlayerFromIdentifier(o.owner)
    local row = Vehicles.find(o.plate)
    if not xOwner or not row then
        return false
    end
    local ok = Rules.validate(row, o.owner, o.garage, o.hours, o.price, cfg, now())
    if not ok then
        return false
    end

    local racc, oacc = xTarget.getAccount(cfg.account), xOwner.getAccount(cfg.account)
    if not racc or racc.money < o.price then
        notify(xTarget.source, L.no_money:format(money(o.price)))
        return nil
    end
    if o.fee > 0 and (not oacc or oacc.money < o.fee) then
        notify(xTarget.source, L.rent_owner_money)
        notify(xOwner.source, L.no_money:format(money(o.fee)))
        return nil
    end
    if o.fee > 0 and Config.Hooks.ItemGuarded(xOwner.source) then
        notify(xOwner.source, L.guarded)
        return false
    end

    if xTarget.removeAccountMoney(cfg.account, o.price, "Rent " .. o.plate) == false then
        return false
    end
    if o.fee > 0 and xOwner.removeAccountMoney(cfg.account, o.fee, "Rent fee " .. o.plate) == false then
        xTarget.addAccountMoney(cfg.account, o.price, "Refund: rent " .. o.plate)
        return false
    end

    local untilUnix = Rules.untilOf(o.hours, now())
    row.rentUntil, row.rentGarage = untilUnix, o.garage or row.parking
    Vehicles.setRenter(row, o.renter)
    local ownerName, renterName = xOwner.getName(), xTarget.getName()
    if not Vehicles.save(row, { "renter", "rentUntil", "rentGarage" }) then
        row.rentUntil, row.rentGarage = nil, nil
        Vehicles.setRenter(row, nil)
        payTo(o.renter, cfg.account, o.price, "Refund: rent " .. o.plate)
        payTo(o.owner, cfg.account, o.fee, "Refund: rent fee " .. o.plate)
        return false
    end
    payTo(o.owner, cfg.account, o.price, "Rent income " .. o.plate)
    History.add(row, "rent", { other = o.renter, by = xTarget.source, price = o.price, detail = terms(o.hours, untilUnix, o.fee, row.rentGarage) })
    Vehicles.track(row)
    Vehicles.forget(row.plate)
    closeHistory(row.plate, "replaced")
    openHistory(row, o.owner, ownerName, o.renter, renterName, o.hours, o.price, o.fee, untilUnix)

    local label, date = row.name or row.plate, ExpireDate(untilUnix)
    tell(o.owner, L.rent_started_owner:format(renterName, label, date, money(o.price)), "success")
    tell(o.renter, L.rent_started_renter:format(label, date), "success")
    Vehicles.tell(o.owner, "raven_garage:changed")
    Vehicles.tell(o.renter, "raven_garage:changed")
    TriggerEvent("raven_garage:rentStarted", o.plate, o.owner, o.renter, untilUnix)
    log("Rent", ("%s rented %s from %s for %dh at $%d (fee $%d) until %s"):format(o.renter, o.plate, o.owner, o.hours, o.price, o.fee, date), xTarget.source)
    return true
end

RegisterNetEvent("raven_garage:rentAnswer", function(id, yes)
    local playerId = source
    local o = offers[id]
    if not o or o.target ~= playerId then
        return
    end
    local xTarget = ESX.GetPlayerFromId(playerId)
    if not xTarget or xTarget.identifier ~= o.renter then
        return
    end
    drop(id)
    TriggerClientEvent("raven_garage:rentClosed", playerId, id)

    if yes ~= true then
        cool(o)
        log("Rent offer", ("%s declined the offer of %s from %s"):format(o.renter, o.plate, o.owner), playerId)
        return notify(o.ownerSrc, L.rent_declined:format(xTarget.getName()))
    end
    if busy[o.plate] then
        return notify(playerId, L.rent_offer_void)
    end
    if Config.Hooks.ItemGuarded(playerId) then
        notify(o.ownerSrc, L.rent_offer_void)
        return notify(playerId, L.guarded)
    end

    busy[o.plate] = true
    local ok, result = pcall(accept, o, xTarget)
    busy[o.plate] = nil
    if not ok then
        print(("^1[raven_garage] rent of %s failed: %s^7"):format(o.plate, tostring(result)))
    end
    if not ok or result == false then
        notify(playerId, L.rent_offer_void)
        notify(o.ownerSrc, L.rent_offer_void)
    end
end)

function Rentals.finish(plate, why)
    if busy[plate] then
        return false
    end
    busy[plate] = true
    local ok, err = pcall(function()
        local row = Vehicles.find(plate)
        if not row then
            Timers[plate] = nil
            return
        end
        local renter = row.renter
        if not renter then
            local was = { row.rentUntil, row.rentGarage }
            row.rentUntil, row.rentGarage = nil, nil
            if not Vehicles.save(row, { "rentUntil", "rentGarage" }) then
                row.rentUntil, row.rentGarage = was[1], was[2]
                return
            end
            Vehicles.track(row)
            return
        end
        local was = { stored = row.stored, parking = row.parking, rentUntil = row.rentUntil, rentGarage = row.rentGarage }
        if not row.pound then
            row.stored = true
            row.parking = row.rentGarage or row.parking or Config.DefaultGarage
        end
        local garage = row.parking
        row.rentUntil, row.rentGarage = nil, nil
        Vehicles.setRenter(row, nil)
        if not Vehicles.save(row, { "stored", "parking", "renter", "rentUntil", "rentGarage" }) then
            row.stored, row.parking, row.rentUntil, row.rentGarage = was.stored, was.parking, was.rentUntil, was.rentGarage
            Vehicles.setRenter(row, renter)
            return
        end
        Vehicles.despawn(row.plate)
        Vehicles.track(row)
        Vehicles.forget(row.plate)
        closeHistory(row.plate, why or "time")
        History.add(row, "rent_end", { other = renter, reason = why or "time", detail = History.place(row.pound and ("pound " .. row.pound) or garage, nil, nil) })

        local label = row.name or row.plate
        tell(row.owner, L.rent_ended_owner:format(label, garage or "-"), "info")
        tell(renter, L.rent_ended_renter:format(label), "info")
        Vehicles.tell(row.owner, "raven_garage:changed")
        Vehicles.tell(renter, "raven_garage:changed")
        TriggerEvent("raven_garage:rentEnded", row.plate, row.owner, renter)
        log("Rent end", ("%s rented by %s from %s ended (%s)"):format(row.plate, renter, tostring(row.owner), why or "time"))
    end)
    busy[plate] = nil
    if not ok then
        print(("^1[raven_garage] ending rent of %s failed: %s^7"):format(plate, tostring(err)))
    end
    return ok
end

function Rentals.pass(row, xFrom, xTo)
    local before = row.renter
    Vehicles.setRenter(row, xTo.identifier)
    if not Vehicles.save(row, { "renter" }) then
        Vehicles.setRenter(row, before)
        return false
    end
    Vehicles.forget(row.plate)
    History.add(row, "rent_move", { other = xTo.identifier, prev = before, by = xFrom.source })
    local left = math.max(0, (row.rentUntil or now()) - now())
    closeHistory(row.plate, "passed")
    openHistory(row, row.owner, Rentals.nameOf(row.owner), xTo.identifier, xTo.getName(), math.ceil(left / 3600), 0, 0, row.rentUntil or now())
    local label = row.name or row.plate
    tell(row.owner, L.rent_passed_owner:format(xFrom.getName(), label, xTo.getName()), "info")
    Vehicles.tell(row.owner, "raven_garage:changed")
    TriggerClientEvent("raven_garage:changed", xFrom.source)
    TriggerClientEvent("raven_garage:changed", xTo.source)
    TriggerEvent("raven_garage:rentPassed", row.plate, row.owner, before, xTo.identifier)
    log("Rent pass", ("%s passed the rental of %s (owner %s) to %s"):format(before, row.plate, tostring(row.owner), xTo.identifier), xFrom.source)
    return true
end

AddEventHandler("playerDropped", function()
    local playerId = source
    for id, o in pairs(offers) do
        if o.target == playerId or o.ownerSrc == playerId then
            drop(id)
            if o.target ~= playerId then
                TriggerClientEvent("raven_garage:rentClosed", o.target, id)
            end
        end
    end
end)

if Config.Rent.endCommand and Config.Rent.endCommand ~= "" then
    ESX.RegisterCommand(Config.Rent.endCommand, "admin", function(xPlayer, args)
        local target = args.playerId
        if not target then
            return
        end
        local by = "admin " .. (xPlayer and xPlayer.identifier or "console")
        for plate, row in pairs(Vehicles.list(target.identifier)) do
            if row.renter == target.identifier then
                Rentals.finish(plate, by)
            end
        end
    end, true, {
        help = "End every rental of a player (as renter) now",
        validate = false,
        arguments = {
            { name = "playerId", help = "Renter's player id", type = "player" },
        },
    })
end

exports("endRental", function(plate)
    plate = Vehicles.plate(plate)
    return plate ~= nil and Rentals.finish(plate, "export")
end)
