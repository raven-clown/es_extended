local Ledger = ExpireLedger

Expire = {}

local players = {}
local items, weapons = {}, {}

local itemCount, weaponCount = 0, 0
for name, cfg in pairs(Config.Items) do
    items[name] = { mode = cfg.mode == "stack" and "stack" or "pass", vault = cfg.vault == true }
    itemCount = itemCount + 1
end
for name in pairs(Config.Weapons) do
    weapons[string.upper(name)] = true
    weaponCount = weaponCount + 1
end
Console.loaded(itemCount, "items that expire")
Console.loaded(weaponCount, "weapons that expire")

Expire.items, Expire.weapons = items, weapons

local function now()
    return os.time()
end

Expire.notify, Expire.log = Config.FrameworkNotify, Config.FrameworkLog

local function started(resource)
    return GetResourceState(resource) == "started"
end

local function checkNames()
    local known = Config.FrameworkItems()
    if not known then
        return
    end
    for name in pairs(items) do
        if not known[name] then
            Console.warning("config", "item %s is not in the items table", name)
        end
    end
    for name in pairs(weapons) do
        if not Config.FrameworkWeaponExists(name) then
            Console.warning("config", "weapon %s is not in config/weapons.lua of raven_core", name)
        end
    end
end

local warned = 0

local function unknownCount(name)
    local t = GetGameTimer()
    if t > warned then
        warned = t + 300000
        Console.warning("vault", "how many %s are in vaults is unknown (raven_vault is stopped or a read failed), nothing expires until it is back", name)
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
        for stored, count in pairs(data.items or {}) do
            local n = tonumber(count) or 0
            if n > 0 and (stored == name or Config.FrameworkItemBase and Config.FrameworkItemBase(stored) == name) then
                out[#out + 1] = { id = id, name = stored, count = n }
                total = total + n
            end
        end
    end
    return out, total
end

--@ expected is what the list says they have
local function have(player, kind, name, expected)
    if kind == "weapon" then
        return player.hasWeapon(name) and 1 or 0
    end
    local inVault = 0
    if items[name].vault then
        local _, counted = vaultCounts(player.identifier, name)
        --@ A vault that was read just now took time, and one may have been put away meanwhile. Now all of them are at hand
        if counted and expected and player.count(name) + counted < expected then
            _, counted = vaultCounts(player.identifier, name)
        end
        if counted == nil then
            unknownCount(name)
            return nil
        end
        inVault = counted
    end
    return player.count(name) + inVault
end

local function takeAway(player, kind, name, count)
    if kind == "weapon" then
        if player.hasWeapon(name) then
            player.removeWeapon(name)
        end
        return
    end
    local fromInv = math.min(count, player.count(name))
    if fromInv > 0 then
        player.removeItem(name, fromInv)
    end
    local left = count - fromInv
    if left <= 0 or not items[name].vault then
        return
    end
    local stores = vaultCounts(player.identifier, name)
    for _, s in ipairs(stores) do
        local n = math.min(left, s.count)
        pcall(exports.raven_vault.removeItem, exports.raven_vault, s.id, "items", s.name, n)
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
    TriggerClientEvent(Config.EventRoute.expiry, playerId, Expire.payload(p))
end

local function store(p, kind, name, before, after)
    ExpireDB.sync(p.identifier, kind, name, before, after)
    p[kind][name] = #after > 0 and after or nil
end

local function live(playerId, p)
    return not p.dead and players[playerId] == p
end

local function process(playerId, p, player, kind, name, t)
    local before = p[kind][name]
    if not before or not Ledger.tracked(items, weapons, kind, name) then
        return false
    end
    local held = have(player, kind, name, Ledger.total(before))
    if held == nil or not live(playerId, p) then
        return false
    end
    local list = Ledger.trim(before, held)
    local due, keep = Ledger.due(list, t)
    if due > 0 then
        takeAway(player, kind, name, due)
        if kind == "weapon" then
            Expire.notify(playerId, "expired_weapon", "error", name)
        else
            Expire.notify(playerId, "expired_item", "error", due, name)
        end
        RavenHooks.run("OnExpired", p.identifier, kind, name, due)
        Expire.log("Expired", ("%s [%d] lost %s x%d (expired)"):format(player.name(), playerId, name, due), playerId)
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

    local player = Config.FrameworkPlayer(playerId, SWEEP_FIELDS)
    if not player or not live(playerId, p) then
        return unlock(p)
    end
    local ok, err = pcall(function()
        for i = 1, n do
            p.dirty[names[i]] = nil
            if process(playerId, p, player, kinds[i], names[i], t) then
                changed = true
            end
        end
    end)
    unlock(p)
    if not ok then
        Console.error("sweep", "looking for expired things of %s (id %d) failed: %s", GetPlayerName(playerId), playerId, tostring(err))
    end
    if changed then
        send(playerId, p)
    end
end

local function attach(playerId, player)
    if not player then
        return
    end
    local data = ExpireDB.load(player.identifier)
    --@ They may have left, or somebody else asked for the same list meanwhile
    local still = Config.FrameworkPlayer(playerId, { "identifier" })
    local known = players[playerId]
    if not still or still.identifier ~= player.identifier or known and known.identifier == player.identifier then
        return
    end
    players[playerId] = { identifier = player.identifier, item = data.item, weapon = data.weapon, dirty = {} }
    Expire.sweep(playerId, true)
end

function Expire.player(playerId)
    return players[playerId]
end

local function target(playerId)
    playerId = tonumber(playerId)
    local player = playerId and Config.FrameworkPlayer(playerId)
    if not player then
        return nil
    end
    if not players[playerId] then
        attach(playerId, player)
    end
    return players[playerId], player, playerId
end

function Expire.giveItem(playerId, name, count, time, force)
    force = force == true
    local cfg = items[name]
    local seconds = ExpireTime.seconds(time)
    count = math.floor(tonumber(count) or 1)
    if not cfg or not seconds or count < 1 then
        return false
    end
    local p, player
    p, player, playerId = target(playerId)
    if not p or not lock(p) then
        return false
    end
    local ok, result = pcall(function()
        local before = p.item[name] or {}
        local held = have(player, "item", name, Ledger.total(before))
        if held == nil or not live(playerId, p) then
            return false
        end
        local base = Ledger.trim(before, held)
        local after, added = Ledger.grant(base, cfg.mode, count, seconds, now())
        if added > 0 and not force and not player.canCarry(name, added) then
            return false
        end
        --@ The date is written first: without it the item would stay forever
        store(p, "item", name, before, after)
        if added > 0 then
            if not live(playerId, p) or not player.addItem(name, added, nil, force) then
                store(p, "item", name, after, base)
                return false
            end
            player.flush()
        end
        if cfg.mode == "pass" then
            Expire.notify(playerId, added == 0 and "extended_item" or "received_item", "success", name, ExpireTime.date(after[1].expires))
        else
            Expire.notify(playerId, "received_items", "success", added, name, ExpireTime.date(now() + seconds))
        end
        Expire.log("Granted", ("%s [%d] got %s x%d for %ds"):format(player.name(), playerId, name, cfg.mode == "pass" and 1 or count, seconds), playerId)
        return true
    end)
    unlock(p)
    if not ok then
        Console.error("give", "giving %s to id %s failed: %s", name, playerId, tostring(result))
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
    local p, player
    p, player, playerId = target(playerId)
    if not p or not lock(p) then
        return false
    end
    local ok, result = pcall(function()
        if not live(playerId, p) then
            return false
        end
        local before = p.weapon[name] or {}
        local held = player.hasWeapon(name)
        local base = Ledger.trim(before, held and 1 or 0)
        local after = Ledger.grant(base, "pass", 1, seconds, now())
        store(p, "weapon", name, before, after)
        if not held then
            if not live(playerId, p) then
                store(p, "weapon", name, after, base)
                return false
            end
            player.addWeapon(name, math.max(0, math.floor(tonumber(ammo) or 0)))
        end
        Expire.notify(playerId, "received_weapon", "success", name, ExpireTime.date(after[1].expires))
        Expire.log("Granted", ("%s [%d] got %s for %ds"):format(player.name(), playerId, name, seconds), playerId)
        return true
    end)
    unlock(p)
    if not ok then
        Console.error("give", "giving %s to id %s failed: %s", name, playerId, tostring(result))
        return false
    end
    send(playerId, p)
    return result
end

function Expire.giveVehicle(playerId, model, vtype, time, garage)
    local player = Config.FrameworkPlayer(tonumber(playerId) or -1)
    if not player or not started("raven_garage") or type(model) ~= "string" then
        return nil
    end
    local seconds = time ~= nil and ExpireTime.seconds(time) or nil
    if time ~= nil and not seconds then
        return nil
    end
    local plate = exports.raven_garage:newPlate()
    local expires = seconds and (now() + seconds) or nil
    if not plate or not exports.raven_garage:addVehicle(player.identifier, plate, { model = model }, vtype or "car", garage or Config.DefaultGarage, { expires = expires }) then
        return nil
    end
    if expires then
        Expire.notify(player.source, "received_vehicle", "success", model, ExpireTime.date(expires))
    end
    Expire.log("Vehicle", ("%s [%d] got %s %s%s"):format(player.name(), player.source, model, plate, expires and (" until " .. ExpireTime.date(expires)) or ""),
        player.source, { refs = { "plate:" .. plate } })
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
    Config.DatabaseExpireNow(identifier, kind, name)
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

AddEventHandler(Config.EventRoute.itemRemoved, function(playerId, name)
    if items[name] then
        soon(playerId, name)
    end
end)

AddEventHandler(Config.EventRoute.playerLoaded, function(playerId)
    attach(playerId, Config.FrameworkPlayer(playerId, { "identifier" }))
end)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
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

Config.FrameworkItemRules(items, weapons)

AddEventHandler(Config.EventRoute.ready, checkNames)
checkNames()

CreateThread(function()
    while not ExpireDB.ready() do
        Wait(100)
    end
    for _, playerId in ipairs(Config.FrameworkPlayers()) do
        attach(playerId, Config.FrameworkPlayer(playerId, { "identifier" }))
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
    local xTarget = Config.FrameworkPlayer(tonumber(to) or -1)
    local xFrom = tonumber(from) and Config.FrameworkPlayer(tonumber(from))
    local fromId = xFrom and xFrom.identifier or (type(from) == "string" and from or nil)
    if not xTarget or not fromId then
        return false
    end
    return exports.raven_garage:changeOwner(plate, xTarget.identifier, fromId)
end)
