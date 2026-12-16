local ESX = exports.es_extended:getSharedObject()
local L = Config.Locale

local store = RavenStorage.new({
    table = "raven_vault",
    key = "id",
    event = "raven_vault:update",
    flushInterval = Config.FlushInterval,
    idle = Config.IdleUnload,
})

local vaults = {}
local sessions = {}
local OPEN_RULES = RavenStorage.rules({
    items = { type = "blacklist", list = {} },
    weapons = { type = "blacklist", list = {} },
    accounts = { type = "whitelist", list = { "money", "black_money" } },
})
OPEN_RULES.admin = true

for key, cfg in pairs(Config.Vaults) do
    local rules = RavenStorage.rules(cfg.rules)
    rules.capacity = cfg.capacity
    rules.mode = cfg.mode or Config.Mode
    rules.slots = cfg.slots
    rules.personal = not cfg.shared

    local noTake = setmetatable({ canTake = false }, { __index = rules })
    local items = cfg.item
    if type(items) == "string" then
        items = { items }
    end

    vaults[key] = { key = key, cfg = cfg, rules = rules, noTake = noTake, items = items }
end

local function notify(playerId, text)
    TriggerClientEvent("esx:showNotification", playerId, text, "error")
end

local function gradeOk(xPlayer, map)
    if not map then
        return true
    end
    local min = map[xPlayer.job.name]
    return min ~= nil and xPlayer.job.grade >= min
end

local function hasItem(xPlayer, v)
    if not v.items then
        return true
    end
    for i = 1, #v.items do
        local item = xPlayer.getInventoryItem(v.items[i])
        if item and item.count > 0 then
            return true
        end
    end
    return false
end

local function storageId(xPlayer, v)
    if v.cfg.shared then
        return v.cfg.id or ("shared:" .. v.key)
    end
    return (v.cfg.id or "player") .. ":" .. xPlayer.identifier
end

local function rulesFor(xPlayer, v, s)
    if s and s.admin then
        return OPEN_RULES
    end
    if not gradeOk(xPlayer, v.cfg.take) then
        return v.noTake
    end
    return v.rules
end

local function within(playerId, coords, radius, bucket)
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return false
    end
    if bucket ~= nil and GetPlayerRoutingBucket(playerId) ~= bucket then
        return false
    end
    return #(GetEntityCoords(ped) - coords) <= radius + Config.DistanceSlack
end

local function title(v, id, s)
    local text = s and s.title or v.cfg.label
    local cap = store:capacityText(id, v.rules)
    return cap and (text .. "  " .. cap) or text
end

local function close(playerId, reason)
    local s = sessions[playerId]
    if not s then
        return
    end
    sessions[playerId] = nil
    store:unwatch(s.id, playerId)
    TriggerClientEvent("raven_vault:closed", playerId, reason and L[reason] or nil)
end

local function accessError(playerId, xPlayer, v, s)
    if s.admin then
        return xPlayer.isAdmin() and nil or "no_access"
    end
    if not gradeOk(xPlayer, v.cfg.jobs) then
        return "no_access"
    end
    if not hasItem(xPlayer, v) then
        return "need_item"
    end
    if s.coords and not within(playerId, s.coords, s.radius, v.cfg.bucket) then
        return "too_far"
    end
    return nil
end

local function log(title, message)
    RavenStorage.log(Config.LogName, title, message)
end

local function open(playerId, key, locIndex, opts)
    opts = opts or {}
    local v, xPlayer = vaults[key], ESX.GetPlayerFromId(playerId)
    if not v or not xPlayer then
        return false
    end

    close(playerId)

    local s = { key = key, admin = opts.admin == true, remote = opts.remote == true }

    if not s.remote and not s.admin then
        local loc = v.cfg.locations and v.cfg.locations[locIndex]
        if not loc then
            return false
        end
        s.coords, s.radius = loc.coords, loc.radius or 1.5
    end

    local err = accessError(playerId, xPlayer, v, s)
    if err then
        if err == "need_item" then
            local item = RavenStorage.item(v.items[1])
            notify(playerId, L.need_item:format(item and item.label or v.items[1]))
        else
            notify(playerId, L[err])
        end
        return false
    end

    s.id = opts.id or storageId(xPlayer, v)
    s.title = opts.title

    if Config.Hooks.CanOpen(playerId, key, s.id) == false then
        notify(playerId, L.no_access)
        return false
    end

    if not store:load(s.id) then
        notify(playerId, L.unavailable)
        return false
    end

    sessions[playerId] = s
    store:watch(s.id, playerId)

    TriggerClientEvent("raven_vault:opened", playerId, s.id, store:compact(s.id), RavenStorage.block(rulesFor(xPlayer, v, s)), title(v, s.id, s), v.cfg.label, v.cfg.icon)
    return true
end

RegisterNetEvent("raven_vault:open", function(key, locIndex)
    local playerId = source
    if RavenStorage.limited(playerId, "open", 3, 1000) then
        return
    end
    if type(key) ~= "string" or not vaults[key] or math.type(locIndex) ~= "integer" then
        return
    end
    open(playerId, key, locIndex)
end)

RegisterNetEvent("raven_vault:close", function()
    close(source)
end)

RegisterNetEvent("raven_vault:action", function(act, kind, name, amount)
    local playerId = source
    local s = sessions[playerId]
    if not s or RavenStorage.limited(playerId, "action", 6, 150) then
        return
    end

    local xPlayer, v = ESX.GetPlayerFromId(playerId, RavenStorage.MOVE_FIELDS), vaults[s.key]
    if not xPlayer or not v then
        return close(playerId)
    end

    local err = accessError(playerId, xPlayer, v, s)
    if err then
        return close(playerId, err)
    end

    local ok, why, moved = store:move(xPlayer, s.id, act, kind, name, amount, rulesFor(xPlayer, v, s), "Vault " .. s.key)
    if not ok then
        if why then
            notify(playerId, L[why] or why)
        end
        return
    end

    Config.Hooks.OnMove(playerId, s.key, s.id, act, kind, name, moved)
    store:broadcast(s.id, title(v, s.id, s))

    log("Vault " .. act, ("%s [%d] %s %s x%s %s %s%s"):format(
        xPlayer.getName(), playerId, act == "put" and "put" or "took", name, tostring(moved),
        act == "put" and "into" or "from", s.id, s.admin and " (admin)" or ""))
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    local s = sessions[playerId]
    if s then
        sessions[playerId] = nil
        store:unwatch(s.id, playerId)
    end
end)

RegisterNetEvent("esx:onPlayerDeath", function()
    close(source)
end)

local CHECK_FIELDS <const> = { "job", "isAdmin", "getInventoryItem" }

local function recheck(playerId)
    local s = sessions[playerId]
    if not s then
        return
    end
    local xPlayer = ESX.GetPlayerFromId(playerId, CHECK_FIELDS)
    if not xPlayer then
        return close(playerId)
    end
    local err = accessError(playerId, xPlayer, vaults[s.key], s)
    if err then
        close(playerId, err)
    end
end

AddEventHandler("esx:setJob", recheck)
AddEventHandler("esx:setGroup", recheck)

CreateThread(function()
    while true do
        Wait(1000)
        for playerId in pairs(sessions) do
            recheck(playerId)
        end
    end
end)

if Config.AdminCommand and Config.AdminCommand ~= "" then
    ESX.RegisterCommand(Config.AdminCommand, "admin", function(xPlayer, args)
        if not xPlayer then
            return
        end
        local target = args.playerId
        local key = args.vault or "personal"
        local v = vaults[key]
        if not target or not v or v.cfg.shared then
            return notify(xPlayer.source, L.no_access)
        end
        open(xPlayer.source, key, nil, {
            admin = true,
            id = storageId(target, v),
            title = ("%s - %s"):format(v.cfg.label, target.getName()),
        })
        log("Vault inspect", ("%s [%d] opened the %s vault of %s [%d]"):format(xPlayer.getName(), xPlayer.source, key, target.getName(), target.source))
    end, false, {
        help = "Open a player's personal vault",
        validate = false,
        arguments = {
            { name = "playerId", help = "Player id", type = "player" },
            { name = "vault", help = "Vault name (default personal)", type = "string" },
        },
    })
end

local function rebroadcast(id)
    for _, v in pairs(vaults) do
        if v.cfg.shared and (v.cfg.id or ("shared:" .. v.key)) == id then
            return store:broadcast(id, title(v, id))
        end
    end
    store:broadcast(id, nil)
end

exports("openVault", function(playerId, key)
    return open(tonumber(playerId), key, nil, { remote = true })
end)

exports("closeVault", function(playerId)
    close(tonumber(playerId))
end)

exports("getStorageId", function(playerId, key)
    local xPlayer, v = ESX.GetPlayerFromId(tonumber(playerId)), vaults[key or "personal"]
    return xPlayer and v and storageId(xPlayer, v) or nil
end)

exports("personalId", function(identifier, key)
    local v = vaults[key or "personal"]
    return ((v and v.cfg.id) or "player") .. ":" .. tostring(identifier)
end)

exports("personalIds", function(identifier)
    local ids, seen = {}, {}
    for _, v in pairs(vaults) do
        local id = (v.cfg.id or "player") .. ":" .. tostring(identifier)
        if not v.cfg.shared and not seen[id] then
            seen[id] = true
            ids[#ids + 1] = id
        end
    end
    table.sort(ids)
    return ids
end)

exports("fits", function(id, kind, name, amount, key)
    local v = vaults[key or "personal"]
    if not v or not RavenStorage.validName(name) or not RavenStorage.allowed(v.rules, kind, name) then
        return false
    end
    if kind == "weapon" then
        local data = store:load(id)
        if not data then
            return false
        end
        local slots = v.rules.slots
        return not slots or slots <= 0 or data.weapons[string.upper(name)] ~= nil or store:slotsUsed(data) < slots
    end
    if kind ~= "items" then
        return store:load(id) ~= nil
    end
    return store:fits(id, name, amount, v.rules)
end)

exports("getVault", function(id)
    local data = store:load(id)
    if not data then
        return nil
    end
    return json.decode(json.encode({ items = data.items, accounts = data.accounts, weapons = data.weapons }))
end)

exports("addItem", function(id, kind, name, amount, extra)
    amount = RavenStorage.toAmount(amount)
    if not amount or not RavenStorage.validName(name) or not store:add(id, kind, name, amount, extra) then
        return false
    end
    rebroadcast(id)
    return true
end)

exports("removeItem", function(id, kind, name, amount)
    amount = RavenStorage.toAmount(amount)
    if not amount or not RavenStorage.validName(name) or not store:remove(id, kind, name, amount) then
        return false
    end
    rebroadcast(id)
    return true
end)

exports("wipeVault", function(id)
    if store:wipe(id) == false then
        return false
    end
    rebroadcast(id)
    return true
end)

exports("purge", function(kind, name, dry)
    local res = store:purge(kind, name, dry == true, rebroadcast)
    if res and not dry and res.stores > 0 then
        log("Vault purge", ("%s x%d taken out of %d vaults by %s"):format(tostring(name), res.total, res.stores, GetInvokingResource() or "?"))
    end
    return res
end)

exports("moveVault", function(oldId, newId)
    return store:rename(oldId, newId)
end)

exports("flush", function()
    return store:flush()
end)
