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

local function notify(playerId, key, kind, ...)
    Config.FrameworkNotify(playerId, key, kind or "error", ...)
end

local tell = Vehicles.say
local log = Config.FrameworkLog

local function terms(hours, untilUnix, fee, garage)
    return ("h=%d;until=%d;fee=%d;g=%s"):format(hours or 0, untilUnix or 0, fee or 0, tostring(garage or "-"):gsub("[;=]", " "):sub(1, 32))
end

local money = Config.FrameworkMoneyText

local function detailOf(key, cfg, row)
    if key == "rent_bad_hours" then
        return cfg.maxHours
    elseif key == "rent_bad_price" then
        return money(cfg.maxPrice)
    elseif key == "rented_out" then
        return ExpireDate(row.rentUntil or now())
    end
end

local function payTo(identifier, account, amount, reason)
    if not amount or amount <= 0 then
        return
    end
    local giveUp = GetGameTimer() + 30000
    while true do
        local player = Config.FrameworkPlayerByIdentifier(identifier)
        if not player then
            break
        end
        if not player.leaving() then
            return player.addMoney(account, amount, reason)
        end
        if GetGameTimer() > giveUp then
            break
        end
        Wait(100)
    end
    local paid, err = Config.DatabaseAddMoney(identifier, account, amount)
    log("Offline payment", ("%s got $%d while offline: %s%s"):format(identifier, amount, reason, paid and "" or (" (failed: " .. tostring(err) .. ")")), identifier)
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
    local player = Config.FrameworkPlayerByIdentifier(identifier)
    if player then
        return player.name()
    end
    local hit = names[identifier]
    if hit and hit.stale > GetGameTimer() then
        return hit.name
    end
    local name = Config.DatabaseCharacterName(identifier)
    names[identifier] = { name = name, stale = GetGameTimer() + 300000 }
    return name
end

local function closeHistory(plate, reason)
    Config.DatabaseCloseRental(plate, now(), reason)
end

local function openHistory(row, owner, ownerName, renter, renterName, hours, price, fee, untilUnix)
    Config.DatabaseOpenRental({
        plate = row.plate, model = row.props and row.props.model, owner = owner, ownerName = ownerName,
        renter = renter, renterName = renterName, hours = hours, price = price, fee = fee,
        startedAt = now(), endsAt = untilUnix,
    })
end

CreateThread(function()
    Wait(60000)
    while true do
        local days = math.tointeger(tonumber(Config.Rent.historyDays)) or 0
        if days > 0 then
            local ok, removed = Config.DatabasePurgeRentals(now() - days * 86400)
            if ok and (tonumber(removed) or 0) > 0 then
                Console.info("rentals", "removed %d old rental records", removed)
            end
        end
        Wait(6 * 3600000)
    end
end)

function Rentals.history(plate, identifier, limit)
    local row = Vehicles.find(plate)
    return Config.DatabaseRentals(plate, (not row or row.owner ~= identifier) and identifier or nil, limit or 20)
end

Rentals.near = near

function Rentals.offer(playerId, player, garage, row, value)
    local cfg = Config.Rent
    value = type(value) == "table" and value or {}
    local target, hours, price = math.tointeger(tonumber(value.target)), math.tointeger(tonumber(value.hours)), math.tointeger(tonumber(value.price))

    local ok, why = Rules.validate(row, player.identifier, garage, hours, price, cfg, now())
    if not ok then
        return notify(playerId, why, "error", detailOf(why, cfg, row))
    end
    if not target or target == playerId then
        return notify(playerId, "rent_self")
    end
    local targetPlayer = Config.FrameworkPlayer(target)
    if not targetPlayer or not near(playerId, target, cfg.distance) then
        return notify(playerId, "rent_no_target")
    end
    if byPlate[row.plate] or byTarget[target] or (cooled[pairKey(playerId, target)] or 0) > GetGameTimer() then
        return notify(playerId, "rent_pending")
    end

    local quote = Rules.quote(price, cfg)
    local funds = player.money(cfg.account)
    if quote.fee > 0 and (not funds or funds < quote.fee) then
        return notify(playerId, "no_money", "error", money(quote.fee))
    end

    nextId = nextId + 1
    local id = nextId
    offers[id] = {
        id = id, plate = row.plate, owner = player.identifier, ownerSrc = playerId,
        target = target, renter = targetPlayer.identifier, hours = hours, price = price,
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
        from = player.name(),
    })
    notify(playerId, "rent_offer_sent", "success", targetPlayer.name())
    log("Rent offer", ("%s offered %s to %s for %dh at $%d (fee $%d)"):format(player.identifier, row.plate, targetPlayer.identifier, hours, price, quote.fee), playerId, row.plate, targetPlayer.source)

    SetTimeout(cfg.timeout * 1000, function()
        local o = drop(id)
        if o then
            cool(o)
            TriggerClientEvent("raven_garage:rentClosed", o.target, id)
            notify(o.ownerSrc, "rent_expired_offer")
            log("Rent offer", ("%s did not answer the offer of %s from %s in time"):format(o.renter, o.plate, o.owner), o.owner, o.plate, o.renter)
        end
    end)
end

local function accept(o, targetPlayer)
    local cfg = Config.Rent
    local ownerPlayer = Config.FrameworkPlayerByIdentifier(o.owner)
    local row = Vehicles.find(o.plate)
    if not ownerPlayer or not row then
        return false
    end
    local ok = Rules.validate(row, o.owner, o.garage, o.hours, o.price, cfg, now())
    if not ok then
        return false
    end

    local renterFunds, ownerFunds = targetPlayer.money(cfg.account), ownerPlayer.money(cfg.account)
    if not renterFunds or renterFunds < o.price then
        notify(targetPlayer.source, "no_money", "error", money(o.price))
        return nil
    end
    if o.fee > 0 and (not ownerFunds or ownerFunds < o.fee) then
        notify(targetPlayer.source, "rent_owner_money")
        notify(ownerPlayer.source, "no_money", "error", money(o.fee))
        return nil
    end
    if o.fee > 0 and RavenHooks.blocks("ItemGuarded", ownerPlayer.source) then
        notify(ownerPlayer.source, "guarded")
        return false
    end

    if not targetPlayer.removeMoney(cfg.account, o.price, "Rent " .. o.plate) then
        return false
    end
    if o.fee > 0 and not ownerPlayer.removeMoney(cfg.account, o.fee, "Rent fee " .. o.plate) then
        targetPlayer.addMoney(cfg.account, o.price, "Refund: rent " .. o.plate)
        return false
    end

    local untilUnix = Rules.untilOf(o.hours, now())
    row.rentUntil, row.rentGarage = untilUnix, o.garage or row.parking
    Vehicles.setRenter(row, o.renter)
    local ownerName, renterName = ownerPlayer.name(), targetPlayer.name()
    if not Vehicles.save(row, { "renter", "rentUntil", "rentGarage" }) then
        row.rentUntil, row.rentGarage = nil, nil
        Vehicles.setRenter(row, nil)
        payTo(o.renter, cfg.account, o.price, "Refund: rent " .. o.plate)
        payTo(o.owner, cfg.account, o.fee, "Refund: rent fee " .. o.plate)
        return false
    end
    payTo(o.owner, cfg.account, o.price, "Rent income " .. o.plate)
    History.add(row, "rent", { other = o.renter, by = targetPlayer.source, price = o.price, detail = terms(o.hours, untilUnix, o.fee, row.rentGarage) })
    Vehicles.track(row)
    Vehicles.forget(row.plate)
    closeHistory(row.plate, "replaced")
    openHistory(row, o.owner, ownerName, o.renter, renterName, o.hours, o.price, o.fee, untilUnix)

    local label, date = row.name or row.plate, ExpireDate(untilUnix)
    tell(o.owner, "rent_started_owner", "success", renterName, label, date, money(o.price))
    tell(o.renter, "rent_started_renter", "success", label, date)
    Vehicles.tell(o.owner, "raven_garage:changed")
    Vehicles.tell(o.renter, "raven_garage:changed")
    TriggerEvent("raven_garage:rentStarted", o.plate, o.owner, o.renter, untilUnix)
    log("Rent", ("%s rented %s from %s for %dh at $%d (fee $%d) until %s"):format(o.renter, o.plate, o.owner, o.hours, o.price, o.fee, date), targetPlayer.source, o.plate, o.owner)
    return true
end

RegisterNetEvent("raven_garage:rentAnswer", function(id, yes)
    local playerId = source
    local o = offers[id]
    if not o or o.target ~= playerId then
        return
    end
    local targetPlayer = Config.FrameworkPlayer(playerId)
    if not targetPlayer or targetPlayer.identifier ~= o.renter then
        return
    end
    drop(id)
    TriggerClientEvent("raven_garage:rentClosed", playerId, id)

    if yes ~= true then
        cool(o)
        log("Rent offer", ("%s declined the offer of %s from %s"):format(o.renter, o.plate, o.owner), playerId, o.plate, o.owner)
        return notify(o.ownerSrc, "rent_declined", "error", targetPlayer.name())
    end
    if busy[o.plate] then
        return notify(playerId, "rent_offer_void")
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        notify(o.ownerSrc, "rent_offer_void")
        return notify(playerId, "guarded")
    end

    busy[o.plate] = true
    local ok, result = pcall(accept, o, targetPlayer)
    busy[o.plate] = nil
    if not ok then
        Console.error("rentals", "renting out %s failed: %s", o.plate, tostring(result))
    end
    if not ok or result == false then
        notify(playerId, "rent_offer_void")
        notify(o.ownerSrc, "rent_offer_void")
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
        tell(row.owner, "rent_ended_owner", "info", label, garage or "-")
        tell(renter, "rent_ended_renter", "info", label)
        Vehicles.tell(row.owner, "raven_garage:changed")
        Vehicles.tell(renter, "raven_garage:changed")
        TriggerEvent("raven_garage:rentEnded", row.plate, row.owner, renter)
        log("Rent end", ("%s rented by %s from %s ended (%s)"):format(row.plate, renter, tostring(row.owner), why or "time"), renter, row.plate, row.owner)
    end)
    busy[plate] = nil
    if not ok then
        Console.error("rentals", "ending the rent of %s failed: %s", plate, tostring(err))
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
    openHistory(row, row.owner, Rentals.nameOf(row.owner), xTo.identifier, xTo.name(), math.ceil(left / 3600), 0, 0, row.rentUntil or now())
    local label = row.name or row.plate
    tell(row.owner, "rent_passed_owner", "info", xFrom.name(), label, xTo.name())
    Vehicles.tell(row.owner, "raven_garage:changed")
    TriggerClientEvent("raven_garage:changed", xFrom.source)
    TriggerClientEvent("raven_garage:changed", xTo.source)
    TriggerEvent("raven_garage:rentPassed", row.plate, row.owner, before, xTo.identifier)
    log("Rent pass", ("%s passed the rental of %s (owner %s) to %s"):format(before, row.plate, tostring(row.owner), xTo.identifier), xFrom.source, row.plate, xTo.source)
    return true
end

local function left(playerId)
    for id, o in pairs(offers) do
        if o.target == playerId or o.ownerSrc == playerId then
            drop(id)
            if o.target ~= playerId then
                TriggerClientEvent("raven_garage:rentClosed", o.target, id)
            end
        end
    end
end

AddEventHandler(Config.EventRoute.playerDropped, left)

AddEventHandler("playerDropped", function()
    left(source)
end)

if Config.Rent.endCommand and Config.Rent.endCommand ~= "" then
    Config.FrameworkAdminCommand(Config.Rent.endCommand, "End every rental of a player (as renter) now", function(admin, target)
        local by = "admin " .. (admin or "console")
        for plate, row in pairs(Vehicles.list(target.identifier)) do
            if row.renter == target.identifier then
                Rentals.finish(plate, by)
            end
        end
    end)
end

exports("endRental", function(plate)
    plate = Vehicles.plate(plate)
    return plate ~= nil and Rentals.finish(plate, "export")
end)
