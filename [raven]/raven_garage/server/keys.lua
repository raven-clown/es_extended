local Rules = RentRules
local busy = Vehicles.busy

local asked = {}

local function now()
    return os.time()
end

local function notify(playerId, key, kind, ...)
    Config.FrameworkNotify(playerId, key, kind or "error", ...)
end

local log = Config.FrameworkLog

local function limited(playerId, bucket, ms)
    local t = GetGameTimer()
    local mine = asked[playerId]
    if not mine then
        mine = {}
        asked[playerId] = mine
    end
    if (mine[bucket] or 0) > t then
        return true
    end
    mine[bucket] = t + ms
    return false
end

local function stateOf(row)
    if Expiry.isShell(row) then
        return "expired"
    elseif row.pound then
        return "pound"
    elseif row.stored then
        return "garage"
    end
    return "out"
end

local function why(key, row)
    return key, key == "rented_out" and row.rentUntil and ExpireDate(row.rentUntil) or nil
end

--@ A reason the client turns into text when it draws the menu
local function reason(key, row)
    return key and { Config.FrameworkMessage(key, "error", select(2, why(key, row))) } or nil
end

local function entry(row, identifier, t)
    local role = row.owner == identifier and "owner" or "renter"
    local give, giveWhy = Rules.canGive(row, identifier, Config.Transfer, t)
    local rent, rentWhy = false, "renter_cannot"
    if role == "owner" then
        rent, rentWhy = Rules.validate(row, identifier, nil, 1, 1, Config.Rent, t)
    end
    return {
        plate = row.plate,
        model = row.props and row.props.model,
        name = row.name,
        role = role,
        state = stateOf(row),
        garage = row.parking,
        expires = row.expires,
        rentUntil = row.renter and row.rentUntil or nil,
        give = give,
        giveWhy = not give and reason(giveWhy, row) or nil,
        rent = rent,
        rentWhy = not rent and reason(rentWhy, row) or nil,
    }
end

local function listKeys(player)
    if not Vehicles.isLoaded(player.identifier) then
        Vehicles.load(player.identifier)
    end
    local out, t = {}, now()
    for _, row in pairs(Vehicles.list(player.identifier)) do
        out[#out + 1] = entry(row, player.identifier, t)
    end
    table.sort(out, function(a, b)
        return a.plate < b.plate
    end)
    return out
end

local function send(playerId, player)
    TriggerClientEvent("raven_garage:keyList", playerId, GarageWire.key.packAll(listKeys(player)), now())
end

RegisterNetEvent("raven_garage:keys", function()
    local playerId = source
    local player = Config.FrameworkPlayer(playerId)
    if player and not limited(playerId, "list", 1000) then
        send(playerId, player)
    end
end)

local moved = {}

local function settled(plate, cooldown)
    local t = GetGameTimer()
    local last = moved[plate]
    if last and t - last < cooldown then
        return false, math.ceil((cooldown - (t - last)) / 1000)
    end
    return true
end

CreateThread(function()
    while true do
        Wait(300000)
        local t = GetGameTimer()
        for plate, at in pairs(moved) do
            if t - at > 3600000 then
                moved[plate] = nil
            end
        end
    end
end)

local function give(playerId, player, row, value)
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return notify(playerId, "guarded")
    end
    local cfg = Config.Transfer
    local fresh, wait = settled(row.plate, (tonumber(cfg.cooldown) or 60) * 1000)
    if not fresh then
        return notify(playerId, "key_cooldown", "error", wait)
    end
    local target = math.tointeger(tonumber(type(value) == "table" and value.target or value))
    local ok, role = Rules.canGive(row, player.identifier, cfg, now())
    if not ok then
        local key, detail = why(role, row)
        return notify(playerId, key, "error", detail)
    end
    if not target or target == playerId then
        return notify(playerId, "rent_self")
    end
    local targetPlayer = Config.FrameworkPlayer(target)
    if not targetPlayer or not Rentals.near(playerId, target, cfg.distance or 5.0) then
        return notify(playerId, "rent_no_target")
    end

    if role == "renter" then
        if not Rules.passTarget(row, targetPlayer.identifier) then
            return notify(playerId, "rent_self")
        end
        if Rentals.pass(row, player, targetPlayer) then
            moved[row.plate] = GetGameTimer()
            notify(playerId, "key_passed", "success", row.name or row.plate, targetPlayer.name())
            notify(target, "key_received_rent", "success", row.name or row.plate, Rentals.nameOf(row.owner) or "-", ExpireDate(row.rentUntil))
        end
        return
    end

    local fee = math.tointeger(cfg.fee) or 0
    if fee > 0 then
        local funds = player.money(Config.Account)
        if not funds or funds < fee then
            return notify(playerId, "no_money", "error", Config.FrameworkMoneyText(fee))
        end
        player.removeMoney(Config.Account, fee, "Vehicle transfer " .. row.plate)
    end
    if not Vehicles.changeOwner(row.plate, targetPlayer.identifier, { by = playerId, reason = "given", price = fee > 0 and fee or nil }) then
        if fee > 0 then
            player.addMoney(Config.Account, fee, "Refund: vehicle transfer " .. row.plate)
        end
        return notify(playerId, "key_failed")
    end
    moved[row.plate] = GetGameTimer()
    notify(playerId, "key_given", "success", row.name or row.plate, targetPlayer.name())
    notify(target, "key_received", "success", row.name or row.plate, player.name(), row.parking and (GarageLabels[row.parking] or row.parking) or "-")
    TriggerEvent("raven_garage:given", row.plate, player.identifier, targetPlayer.identifier)
    log("Give", ("%s gave %s to %s"):format(player.identifier, row.plate, targetPlayer.identifier), playerId, row.plate, targetPlayer.source)
end

local function info(playerId, player, row)
    local renterName = row.renter and Rentals.nameOf(row.renter) or nil
    TriggerClientEvent("raven_garage:keyInfo", playerId, {
        plate = row.plate,
        now = now(),
        owner = Rentals.nameOf(row.owner),
        renter = renterName,
        rentUntil = row.renter and row.rentUntil or nil,
        rentGarage = row.rentGarage,
        history = GarageWire.rental.packAll(Rentals.history(row.plate, player.identifier, 20)),
    })
end

RegisterNetEvent("raven_garage:keyAction", function(action, plate, value)
    local playerId = source
    if type(action) ~= "string" then
        return
    end
    plate = Vehicles.plate(plate)
    if limited(playerId, action == "info" and "info" or "act", 600) then
        if action == "info" and plate then
            TriggerClientEvent("raven_garage:keyInfo", playerId, { plate = plate, error = true })
        end
        return
    end
    local player = Config.FrameworkPlayer(playerId)
    if not player or not plate then
        return
    end
    local row = Vehicles.mine(player.identifier, plate)
    if not row then
        return notify(playerId, "not_owner")
    end
    if action == "info" then
        return info(playerId, player, row)
    end
    if busy[plate] then
        return notify(playerId, "key_failed")
    end

    busy[plate] = true
    local ok, err = pcall(function()
        if action == "give" then
            give(playerId, player, row, value)
        elseif action == "rent" then
            Rentals.offer(playerId, player, nil, row, value)
        end
    end)
    busy[plate] = nil
    if not ok then
        Console.error("keys", "%s of a key for %s failed: %s", action, plate, tostring(err))
    end
    send(playerId, player)
end)

AddEventHandler("raven_garage:keysChanged", function(playerId)
    local player = Config.FrameworkPlayer(playerId)
    if player then
        send(playerId, player)
    end
end)

AddEventHandler("playerDropped", function()
    asked[source] = nil
end)
