local ESX = exports.raven_core:getSharedObject()
local L = Config.Locale
local Ledger = ExpireLedger

Expire = {}

local players = {}
local items, weapons = {}, {}

for name, cfg in pairs(Config.Items) do
    items[name] = { mode = cfg.mode == "stack" and "stack" or "pass", vault = cfg.vault == true }
end
for name in pairs(Config.Weapons) do
    weapons[string.upper(name)] = true
end

Expire.items, Expire.weapons = items, weapons

local function now()
    return os.time()
end

function Expire.notify(playerId, text, kind)
    pcall(Config.Hooks.Notify, playerId, text, kind)
end

function Expire.log(title, message)
    pcall(ESX.DiscordLog, Config.LogName, title, "default", message)
end

local function started(resource)
    return GetResourceState(resource) == "started"
end

local function applyRules()
    pcall(function()
        exports.raven_core:clearItemRules()
    end)
    for name, cfg in pairs(items) do
        exports.raven_core:setItemRules("item", name, { give = false, drop = false, store = cfg.vault and "personal" or "none" })
    end
    for name in pairs(weapons) do
        exports.raven_core:setItemRules("weapon", name, { give = false, drop = false, store = "none" })
    end
end

local function checkNames()
    local known = ESX.GetItems and ESX.GetItems() or ESX.Items or {}
    for name in pairs(items) do
        if not known[name] then
            print(("^3[raven_expire] item %s is not in the items table^7"):format(name))
        end
    end
    for name in pairs(weapons) do
        if not ESX.GetWeapon(name) then
            print(("^3[raven_expire] weapon %s is not in Config.Weapons of raven_core^7"):format(name))
        end
    end
end

local warned = 0

local function unknownCount(name)
    local t = GetGameTimer()
    if t > warned then
        warned = t + 300000
        print(("^3[raven_expire] vault count for %s is unknown (raven_vault stopped or a read failed), expiry waits until it is back^7"):format(name))
    end
end

local function vaultIds(identifier)
    local state = GetResourceState("raven_vault")
    if state == "missing" then
        return {}
    end
    if state ~= "started" then
        return nil
    end
    local ok, ids = pcall(exports.raven_vault.personalIds, exports.raven_vault, identifier)
    return ok and type(ids) == "table" and ids or nil
end

local function vaultCounts(identifier, name)
    local ids = vaultIds(identifier)
    if not ids then
        return {}, nil
    end
    local out, total = {}, 0
    for _, id in ipairs(ids) do
        local ok, data = pcall(exports.raven_vault.getVault, exports.raven_vault, id)
        if not ok or type(data) ~= "table" then
            return out, nil
        end
        local n = data.items and tonumber(data.items[name]) or 0
        if n > 0 then
            out[#out + 1] = { id = id, count = n }
            total = total + n
        end
    end
    return out, total
end

local function invCount(xPlayer, name)
    local item = xPlayer.getInventoryItem(name)
    return item and item.count or 0
end

local function have(xPlayer, kind, name)
    if kind == "weapon" then
        return xPlayer.hasWeapon(name) and 1 or 0
    end
    local inVault = 0
    if items[name].vault then
        local _, counted = vaultCounts(xPlayer.identifier, name)
        if counted == nil then
            unknownCount(name)
            return nil
        end
        inVault = counted
    end
    return invCount(xPlayer, name) + inVault
end

local function takeAway(xPlayer, kind, name, count)
    if kind == "weapon" then
        if xPlayer.hasWeapon(name) then
            xPlayer.removeWeapon(name)
        end
        return
    end
    local fromInv = math.min(count, invCount(xPlayer, name))
    if fromInv > 0 then
        xPlayer.removeInventoryItem(name, fromInv)
    end
    local left = count - fromInv
    if left <= 0 or not items[name].vault then
        return
    end
    local stores = vaultCounts(xPlayer.identifier, name)
    for _, s in ipairs(stores) do
        local n = math.min(left, s.count)
        pcall(exports.raven_vault.removeItem, exports.raven_vault, s.id, "items", name, n)
        left = left - n
        if left <= 0 then
            break
        end
    end
end

local function lock(p)
    local waited = 0
    while p.busy do
        Wait(25)
        waited = waited + 25
        if waited > 10000 then
            return false
        end
    end
    p.busy = true
    return true
end

local function unlock(p)
    p.busy = false
end

function Expire.payload(p)
    local out = { now = now(), warn = Config.Warn, item = {}, weapon = {} }
    for kind, set in pairs({ item = p.item, weapon = p.weapon }) do
        for name, list in pairs(set) do
            out[kind][name] = Ledger.soonest(list)
        end
    end
    return out
end

local function send(playerId, p)
    TriggerClientEvent("raven_inventory:expiry", playerId, Expire.payload(p))
end

local function store(p, kind, name, before, after)
    ExpireDB.sync(p.identifier, kind, name, before, after)
    p[kind][name] = #after > 0 and after or nil
end

local function labelOf(kind, name)
    if kind == "weapon" then
        return ESX.GetWeaponLabel and ESX.GetWeaponLabel(name) or name
    end
    return ESX.GetItemLabel and ESX.GetItemLabel(name) or name
end

local function live(playerId, p)
    return not p.dead and players[playerId] == p
end

local function process(playerId, p, xPlayer, kind, name, t)
    local before = p[kind][name]
    if not before or not Ledger.tracked(items, weapons, kind, name) then
        return false
    end
    local held = have(xPlayer, kind, name)
    if held == nil or not live(playerId, p) then
        return false
    end
    local list = Ledger.trim(before, held)
    local due, keep = Ledger.due(list, t)
    if due > 0 then
        takeAway(xPlayer, kind, name, due)
        local label = labelOf(kind, name)
        if kind == "weapon" then
            Expire.notify(playerId, L.expired_weapon:format(label), "error")
        else
            Expire.notify(playerId, L.expired_item:format(due, label), "error")
        end
        pcall(Config.Hooks.OnExpired, p.identifier, kind, name, due)
        Expire.log("Expired", ("%s [%d] lost %s x%d (expired)"):format(xPlayer.getName(), playerId, name, due))
    end
    local changed = #keep ~= #before
    if not changed then
        for i = 1, #keep do
            if keep[i].id ~= before[i].id or keep[i].count ~= before[i].count or keep[i].expires ~= before[i].expires then
                changed = true
                break
            end
        end
    end
    if changed then
        store(p, kind, name, before, keep)
    end
    return changed
end

local SWEEP_FIELDS <const> = { "identifier", "getName", "hasWeapon", "removeWeapon", "getInventoryItem", "removeInventoryItem" }

function Expire.sweep(playerId, force)
    local p = players[playerId]
    if not p or not lock(p) then
        return
    end

    local t, changed = now(), force == true
    local kinds, names, n = {}, {}, 0
    for name, list in pairs(p.item) do
        if p.dirty[name] or changed or (Ledger.soonest(list) or math.huge) <= t then
            n = n + 1
            kinds[n], names[n] = "item", name
        end
    end
    for name in pairs(p.weapon) do
        n = n + 1
        kinds[n], names[n] = "weapon", name
    end
    if n == 0 and not changed then
        return unlock(p)
    end

    local xPlayer = ESX.GetPlayerFromId(playerId, SWEEP_FIELDS)
    if not xPlayer or not live(playerId, p) then
        return unlock(p)
    end
    local ok, err = pcall(function()
        for i = 1, n do
            p.dirty[names[i]] = nil
            if process(playerId, p, xPlayer, kinds[i], names[i], t) then
                changed = true
            end
        end
    end)
    unlock(p)
    if not ok then
        print(("^1[raven_expire] sweep failed for %d: %s^7"):format(playerId, tostring(err)))
    end
    if changed then
        send(playerId, p)
    end
end

local function attach(playerId, xPlayer)
    if not xPlayer then
        return
    end
    local data = ExpireDB.load(xPlayer.identifier)
    players[playerId] = { identifier = xPlayer.identifier, item = data.item, weapon = data.weapon, dirty = {} }
    Expire.sweep(playerId, true)
end

function Expire.player(playerId)
    return players[playerId]
end

local function target(playerId)
    playerId = tonumber(playerId)
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId)
    if not xPlayer then
        return nil
    end
    if not players[playerId] then
        attach(playerId, xPlayer)
    end
    return players[playerId], xPlayer, playerId
end

function Expire.giveItem(playerId, name, count, time, force)
    force = force == true
    local cfg = items[name]
    local seconds = ExpireTime.seconds(time)
    count = math.floor(tonumber(count) or 1)
    if not cfg or not seconds or count < 1 then
        return false
    end
    local p, xPlayer
    p, xPlayer, playerId = target(playerId)
    if not p or not lock(p) then
        return false
    end
    local ok, result = pcall(function()
        local before = p.item[name] or {}
        local held = have(xPlayer, "item", name)
        if held == nil or not live(playerId, p) then
            return false
        end
        local base = Ledger.trim(before, held)
        local after, added = Ledger.grant(base, cfg.mode, count, seconds, now())
        if added > 0 then
            if not force and not xPlayer.canCarryItem(name, added) then
                return false
            end
            if not xPlayer.addInventoryItem(name, added, nil, force) then
                return false
            end
            if xPlayer.flushInventory then
                xPlayer.flushInventory()
            end
        end
        store(p, "item", name, before, after)
        local label = labelOf("item", name)
        if cfg.mode == "pass" then
            local key = added == 0 and L.extended_item or L.received_item
            Expire.notify(playerId, key:format(label, ExpireTime.date(after[1].expires)), "success")
        else
            Expire.notify(playerId, L.received_item:format(added .. "x " .. label, ExpireTime.date(now() + seconds)), "success")
        end
        Expire.log("Granted", ("%s [%d] got %s x%d for %ds"):format(xPlayer.getName(), playerId, name, cfg.mode == "pass" and 1 or count, seconds))
        return true
    end)
    unlock(p)
    if not ok then
        print(("^1[raven_expire] give %s failed: %s^7"):format(name, tostring(result)))
        return false
    end
    if result then
        send(playerId, p)
    end
    return result
end

function Expire.giveWeapon(playerId, name, ammo, time)
    name = type(name) == "string" and string.upper(name) or nil
    local seconds = ExpireTime.seconds(time)
    if not name or not weapons[name] or not seconds then
        return false
    end
    local p, xPlayer
    p, xPlayer, playerId = target(playerId)
    if not p or not lock(p) then
        return false
    end
    local ok, result = pcall(function()
        if not live(playerId, p) then
            return false
        end
        local before = p.weapon[name] or {}
        local held = xPlayer.hasWeapon(name)
        local after = Ledger.grant(Ledger.trim(before, held and 1 or 0), "pass", 1, seconds, now())
        if not held then
            xPlayer.addWeapon(name, math.max(0, math.floor(tonumber(ammo) or 0)))
        end
        store(p, "weapon", name, before, after)
        Expire.notify(playerId, L.received_weapon:format(labelOf("weapon", name), ExpireTime.date(after[1].expires)), "success")
        Expire.log("Granted", ("%s [%d] got %s for %ds"):format(xPlayer.getName(), playerId, name, seconds))
        return true
    end)
    unlock(p)
    if not ok then
        print(("^1[raven_expire] give %s failed: %s^7"):format(name, tostring(result)))
        return false
    end
    send(playerId, p)
    return result
end

function Expire.giveVehicle(playerId, model, vtype, time, garage)
    local xPlayer = ESX.GetPlayerFromId(tonumber(playerId) or -1)
    if not xPlayer or not started("raven_garage") or type(model) ~= "string" then
        return nil
    end
    local seconds = time ~= nil and ExpireTime.seconds(time) or nil
    if time ~= nil and not seconds then
        return nil
    end
    local plate = exports.raven_garage:newPlate()
    local expires = seconds and (now() + seconds) or nil
    if not plate or not exports.raven_garage:addVehicle(xPlayer.identifier, plate, { model = model }, vtype or "car", garage or Config.DefaultGarage, { expires = expires }) then
        return nil
    end
    if expires then
        Expire.notify(xPlayer.source, L.received_vehicle:format(model, ExpireTime.date(expires)), "success")
    end
    Expire.log("Vehicle", ("%s [%d] got %s %s%s"):format(xPlayer.getName(), xPlayer.source, model, plate, expires and (" until " .. ExpireTime.date(expires)) or ""))
    return plate
end

function Expire.remove(identifier, kind, name)
    if kind == "weapon" then
        name = string.upper(name)
    end
    for playerId, p in pairs(players) do
        if p.identifier == identifier then
            if not lock(p) then
                return false
            end
            local list = p[kind] and p[kind][name]
            if list then
                local before, expired = list, {}
                for i = 1, #list do
                    expired[i] = { id = list[i].id, count = list[i].count, expires = 0 }
                end
                store(p, kind, name, before, expired)
            end
            unlock(p)
            Expire.sweep(playerId, true)
            return true
        end
    end
    MySQL.update.await("UPDATE `raven_expire` SET `expires_at` = 0 WHERE `identifier` = ? AND `kind` = ? AND `name` = ?", { identifier, kind, name })
    return true
end

function Expire.list(identifier)
    for _, p in pairs(players) do
        if p.identifier == identifier then
            return json.decode(json.encode({ item = p.item, weapon = p.weapon }))
        end
    end
    return ExpireDB.load(identifier)
end

local pending = {}

local function soon(playerId, name)
    local p = players[playerId]
    if not p then
        return
    end
    if name then
        p.dirty[name] = true
    end
    if pending[playerId] then
        return
    end
    pending[playerId] = true
    SetTimeout(1000, function()
        pending[playerId] = nil
        Expire.sweep(playerId)
    end)
end

AddEventHandler("esx:onRemoveInventoryItem", function(playerId, name)
    if items[name] then
        soon(playerId, name)
    end
end)

AddEventHandler("esx:playerLoaded", function(playerId, xPlayer)
    attach(playerId, xPlayer)
end)

AddEventHandler("esx:playerDropped", function(playerId)
    if players[playerId] then
        players[playerId].dead = true
    end
    players[playerId] = nil
    pending[playerId] = nil
end)

local asked = {}

RegisterNetEvent("raven_expire:request", function()
    local playerId = source
    local p = players[playerId]
    local t = GetGameTimer()
    if p and (asked[playerId] or 0) <= t then
        asked[playerId] = t + 2000
        send(playerId, p)
    end
end)

AddEventHandler("playerDropped", function()
    asked[source] = nil
end)

applyRules()

AddEventHandler("esx:ready", checkNames)

local coreOk, coreReady = pcall(function()
    return exports.raven_core:isReady()
end)
if coreOk and coreReady then
    checkNames()
end

CreateThread(function()
    while not ExpireDB.ready() do
        Wait(100)
    end
    for _, playerId in ipairs(ESX.GetExtendedPlayers(nil, nil, true)) do
        attach(playerId, ESX.GetPlayerFromId(playerId, "identifier"))
    end
    while true do
        local list = {}
        for playerId in pairs(players) do
            list[#list + 1] = playerId
        end
        if #list == 0 then
            Wait(Config.Sweep)
        else
            local step = math.max(0, math.floor(Config.Sweep / #list))
            for i = 1, #list do
                if players[list[i]] then
                    Expire.sweep(list[i])
                end
                Wait(step)
            end
        end
    end
end)

exports("give", Expire.giveItem)
exports("giveWeapon", Expire.giveWeapon)
exports("giveVehicle", Expire.giveVehicle)
exports("list", Expire.list)
exports("remove", Expire.remove)
exports("sweep", function(playerId)
    Expire.sweep(tonumber(playerId), true)
end)

exports("updateCachePlayer", function(playerId)
    playerId = tonumber(playerId)
    if playerId then
        Expire.sweep(playerId, true)
        local p = players[playerId]
        if p then
            send(playerId, p)
        end
    end
end)

exports("setChangeOwnerVehicle", function(plate, from, to)
    if not started("raven_garage") then
        return false
    end
    local info = exports.raven_garage:expiryOf(plate)
    if info and (info.expires or info.renter) then
        return false
    end
    local xTarget = ESX.GetPlayerFromId(tonumber(to) or -1)
    local xFrom = tonumber(from) and ESX.GetPlayerFromId(tonumber(from))
    local fromId = xFrom and xFrom.identifier or (type(from) == "string" and from or nil)
    if not xTarget or not fromId then
        return false
    end
    return exports.raven_garage:changeOwner(plate, xTarget.identifier, fromId)
end)
