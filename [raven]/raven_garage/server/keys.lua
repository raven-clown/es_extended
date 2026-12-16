local ESX = exports.es_extended:getSharedObject()
local L = Config.Locale
local Rules = RentRules
local busy = Vehicles.busy

local asked = {}

local function now()
    return os.time()
end

local function notify(playerId, text, kind)
    TriggerClientEvent("esx:showNotification", playerId, text, kind or "error")
end

local function log(title, message, actor)
    pcall(ESX.DiscordLog, Config.LogName, title, "default", message, actor)
end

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

local function imagePath()
    local path = Config.Images.path or "img/vehicles/"
    if not path:find("^nui://") and not path:find("^https?://") then
        path = ("nui://%s/html/%s"):format(GetCurrentResourceName(), path)
    end
    return { path = path, ext = Config.Images.ext or ".png" }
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
    if key == "rented_out" and row and row.rentUntil then
        return L.rented_out:format(ExpireDate(row.rentUntil))
    end
    return key and (L[key] or key) or nil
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
        parking = row.parking and (GarageLabels[row.parking] or row.parking) or nil,
        expires = row.expires,
        rentUntil = row.renter and row.rentUntil or nil,
        give = give,
        giveWhy = not give and why(giveWhy, row) or nil,
        rent = rent,
        rentWhy = not rent and why(rentWhy, row) or nil,
    }
end

local function listKeys(xPlayer)
    if not Vehicles.isLoaded(xPlayer.identifier) then
        Vehicles.load(xPlayer.identifier)
    end
    local out, t = {}, now()
    for _, row in pairs(Vehicles.list(xPlayer.identifier)) do
        out[#out + 1] = entry(row, xPlayer.identifier, t)
    end
    table.sort(out, function(a, b)
        return a.plate < b.plate
    end)
    return out
end

local function send(playerId, xPlayer)
    local r = Config.Rent
    TriggerClientEvent("raven_inventory:keys", playerId, {
        keys = listKeys(xPlayer),
        now = now(),
        images = imagePath(),
        rent = { enabled = r.enabled, maxHours = r.maxHours, maxPrice = r.maxPrice, fee = r.fee, feePercent = r.feePercent },
        transferFee = Config.Transfer.fee or 0,
    })
end

RegisterNetEvent("raven_garage:keys", function()
    local playerId = source
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if xPlayer and not limited(playerId, "list", 1000) then
        send(playerId, xPlayer)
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

local function give(playerId, xPlayer, row, value)
    if Config.Hooks.ItemGuarded(playerId) then
        return notify(playerId, L.guarded)
    end
    local cfg = Config.Transfer
    local fresh, wait = settled(row.plate, (tonumber(cfg.cooldown) or 60) * 1000)
    if not fresh then
        return notify(playerId, L.key_cooldown:format(wait))
    end
    local target = math.tointeger(tonumber(type(value) == "table" and value.target or value))
    local ok, role = Rules.canGive(row, xPlayer.identifier, cfg, now())
    if not ok then
        return notify(playerId, why(role, row))
    end
    if not target or target == playerId then
        return notify(playerId, L.rent_self)
    end
    local xTarget = ESX.GetPlayerFromId(target)
    if not xTarget or not Rentals.near(playerId, target, cfg.distance or 5.0) then
        return notify(playerId, L.rent_no_target)
    end

    if role == "renter" then
        if not Rules.passTarget(row, xTarget.identifier) then
            return notify(playerId, L.rent_self)
        end
        if Rentals.pass(row, xPlayer, xTarget) then
            moved[row.plate] = GetGameTimer()
            notify(playerId, L.key_passed:format(row.name or row.plate, xTarget.getName()), "success")
            notify(target, L.key_received_rent:format(row.name or row.plate, Rentals.nameOf(row.owner) or "-", ExpireDate(row.rentUntil)), "success")
        end
        return
    end

    local fee = math.tointeger(cfg.fee) or 0
    if fee > 0 then
        local acc = xPlayer.getAccount(Config.Account)
        if not acc or acc.money < fee then
            return notify(playerId, L.no_money:format(ESX.Math.GroupDigits(fee)))
        end
        xPlayer.removeAccountMoney(Config.Account, fee, "Vehicle transfer " .. row.plate)
    end
    if not Vehicles.changeOwner(row.plate, xTarget.identifier, { by = playerId, reason = "given", price = fee > 0 and fee or nil }) then
        if fee > 0 then
            xPlayer.addAccountMoney(Config.Account, fee, "Refund: vehicle transfer " .. row.plate)
        end
        return notify(playerId, L.key_failed)
    end
    moved[row.plate] = GetGameTimer()
    notify(playerId, L.key_given:format(row.name or row.plate, xTarget.getName()), "success")
    notify(target, L.key_received:format(row.name or row.plate, xPlayer.getName(), row.parking and (GarageLabels[row.parking] or row.parking) or "-"), "success")
    TriggerEvent("raven_garage:given", row.plate, xPlayer.identifier, xTarget.identifier)
    log("Give", ("%s gave %s to %s"):format(xPlayer.identifier, row.plate, xTarget.identifier), playerId)
end

local function info(playerId, xPlayer, row)
    local renterName = row.renter and Rentals.nameOf(row.renter) or nil
    TriggerClientEvent("raven_inventory:keyInfo", playerId, {
        plate = row.plate,
        now = now(),
        owner = Rentals.nameOf(row.owner),
        renter = renterName,
        rentUntil = row.renter and row.rentUntil or nil,
        rentGarage = row.rentGarage and (GarageLabels[row.rentGarage] or row.rentGarage) or nil,
        history = Rentals.history(row.plate, xPlayer.identifier, 20),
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
            TriggerClientEvent("raven_inventory:keyInfo", playerId, { plate = plate, error = true })
        end
        return
    end
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer or not plate then
        return
    end
    local row = Vehicles.mine(xPlayer.identifier, plate)
    if not row then
        return notify(playerId, L.not_owner)
    end
    if action == "info" then
        return info(playerId, xPlayer, row)
    end
    if busy[plate] then
        return notify(playerId, L.key_failed)
    end

    busy[plate] = true
    local ok, err = pcall(function()
        if action == "give" then
            give(playerId, xPlayer, row, value)
        elseif action == "rent" then
            Rentals.offer(playerId, xPlayer, nil, row, value)
        end
    end)
    busy[plate] = nil
    if not ok then
        print(("^1[raven_garage] key %s failed for %s: %s^7"):format(action, plate, tostring(err)))
    end
    send(playerId, xPlayer)
end)

AddEventHandler("raven_garage:keysChanged", function(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if xPlayer then
        send(playerId, xPlayer)
    end
end)

AddEventHandler("playerDropped", function()
    asked[source] = nil
end)
