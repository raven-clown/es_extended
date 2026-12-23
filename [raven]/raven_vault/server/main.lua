local Rules = VaultRules

local store = RavenStorage.new({
    table = "raven_vault",
    key = "id",
    event = "raven_vault:update",
    flushInterval = Config.FlushInterval,
    idle = Config.IdleUnload,
    adapter = {
        db = {
            ready = Config.DatabaseReady,
            prepare = Config.DatabaseCreate,
            fetch = function(_, _, id)
                return Config.DatabaseLoad(id)
            end,
            fetchMany = function(_, _, ids)
                return Config.DatabaseLoadMany(ids)
            end,
            save = function(_, _, rows)
                return Config.DatabaseSave(rows)
            end,
            delete = function(_, _, ids)
                return Config.DatabaseDelete(ids)
            end,
            find = function(_, _, column, name, after, limit)
                return Config.DatabaseFind(column, name, after, limit)
            end,
            rename = function(_, _, old, new)
                return Config.DatabaseRename(old, new)
            end,
        },
    },
})

local vaults = {}
local sessions = {}
local configs = {}
local OPEN_RULES = RavenStorage.rules({
    items = { type = "blacklist", list = {} },
    weapons = { type = "blacklist", list = {} },
    accounts = { type = "blacklist", list = {} },
})
OPEN_RULES.admin = true
local vaultCount = 0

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

    --@ What an admin may put in: only what the owner can take out again, with no capacity limit
    local adminPut = { items = rules.items, weapons = rules.weapons, accounts = rules.accounts, admin = true }

    vaults[key] = { key = key, cfg = cfg, rules = rules, noTake = noTake, adminPut = adminPut, items = items }
    configs[key] = cfg
    vaultCount = vaultCount + 1
end
Console.loaded(vaultCount, "vaults")

local function notify(playerId, key, ...)
    Config.FrameworkNotify(playerId, key, "error", ...)
end

local function storageId(player, v)
    return Rules.storageId(v.cfg, v.key, player.identifier)
end

local function rulesFor(player, v, s)
    if s and s.admin then
        return OPEN_RULES
    end
    if not Rules.gradeOk(v.cfg.take, player.job, player.grade) then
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

local function forget(playerId, s)
    sessions[playerId] = nil
    store:unwatch(s.id, playerId)
    RavenHooks.run("OnClosed", playerId, s.key, s.id)
end

local function close(playerId, reason)
    local s = sessions[playerId]
    if not s then
        return
    end
    forget(playerId, s)
    TriggerClientEvent("raven_vault:closed", playerId, reason and Config.FrameworkMessage(reason, "error") or nil)
end

local function accessError(playerId, player, v, s)
    return Rules.accessError(player, v, s, function()
        return within(playerId, s.coords, s.radius, v.cfg.bucket)
    end)
end

local function log(title, message)
    if not Config.Logs or Config.Logs[title] ~= false then
        RavenStorage.log(Config.LogName, title, message)
    end
end

local function begin(playerId, key, locIndex, opts)
    local v, player = vaults[key], Config.FrameworkPlayer(playerId)
    if not v or not player then
        return false
    end

    local before = sessions[playerId]
    close(playerId)

    local s = { key = key, admin = opts.admin == true, remote = opts.remote == true }

    if not s.remote and not s.admin then
        local loc = v.cfg.locations and v.cfg.locations[locIndex]
        if not loc then
            return false
        end
        s.coords, s.radius = loc.coords, loc.radius or 1.5
    end

    local function refused()
        local err = accessError(playerId, player, v, s)
        if err == "need_item" then
            notify(playerId, err, v.items[1])
        elseif err then
            notify(playerId, err)
        end
        return err ~= nil
    end

    if refused() then
        return false
    end

    s.id = opts.id or storageId(player, v)
    s.title = opts.title

    local allowed, why = RavenHooks.allow("CanOpen", playerId, key, s.id)
    if not allowed then
        notify(playerId, why or "no_access")
        return false
    end

    if not store:load(s.id) then
        notify(playerId, "unavailable")
        return false
    end
    --@ The hook or the database may have taken a while, and the player may have walked off
    if refused() then
        return false
    end

    --@ Opening the vault that is still open again is paid already
    local paid = before ~= nil and not before.admin and before.id == s.id
    local cost = not s.admin and not paid and v.cfg.cost
    if cost then
        local count = cost.count or 1
        if player.count(cost.item) < count or not player.removeItem(cost.item, count) then
            notify(playerId, "need_item", cost.item)
            return false
        end
    end

    sessions[playerId] = s
    store:watch(s.id, playerId)

    TriggerClientEvent("raven_vault:opened", playerId, s.id, key, store:compact(s.id), store:capacityText(s.id, v.rules), s.admin or nil, s.title)
    RavenHooks.run("OnOpened", playerId, key, s.id)
    return true
end

local opening = {}

--@ One at a time for each player, a second press while the first still waits does nothing
local function open(playerId, key, locIndex, opts)
    if not playerId or opening[playerId] then
        return false
    end
    opening[playerId] = true
    local ok, result = pcall(begin, playerId, key, locIndex, opts or {})
    opening[playerId] = nil
    if not ok then
        Console.error("vaults", "opening %s for %s (id %s) failed: %s", tostring(key), GetPlayerName(playerId), playerId, tostring(result))
        return false
    end
    return result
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

    local player, v = Config.FrameworkPlayer(playerId, RavenStorage.MOVE_FIELDS), vaults[s.key]
    if not player or not v then
        return close(playerId)
    end

    local err = accessError(playerId, player, v, s)
    if err then
        return close(playerId, err)
    end

    local rules = rulesFor(player, v, s)
    if s.admin and act == "put" then
        rules = v.adminPut
    end
    local allowed, refusal = RavenHooks.allow("WillMove", playerId, s.key, s.id, act, kind, name, amount)
    if not allowed then
        if refusal then
            notify(playerId, refusal)
        end
        return
    end
    --@ The hook may have waited, and the vault may have closed meanwhile
    if sessions[playerId] ~= s then
        return
    end
    local ok, why, moved = store:move(player.raw, s.id, act, kind, name, amount, rules, "Vault " .. s.key)
    if not ok then
        if why then
            notify(playerId, why)
        end
        return
    end

    RavenHooks.run("OnMove", playerId, s.key, s.id, act, kind, name, moved)
    --@ Only the count: every viewer keeps the header they opened with
    store:broadcast(s.id, store:capacityText(s.id, v.rules))

    log("Vault " .. act, ("%s [%d] %s %s x%s %s %s%s"):format(
        player.name(), playerId, act == "put" and "put" or "took", name, tostring(moved),
        act == "put" and "into" or "from", s.id, s.admin and " (admin)" or ""))
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    local s = sessions[playerId]
    if s then
        forget(playerId, s)
    end
end)

RegisterNetEvent(Config.EventRoute.playerDeath, function()
    if not Config.UseWhileDead then
        close(source)
    end
end)

local CHECK_FIELDS <const> = { "identifier", "job", "isAdmin", "getInventoryItem" }

local function recheck(playerId)
    local s = sessions[playerId]
    if not s then
        return
    end
    local player = Config.FrameworkPlayer(playerId, CHECK_FIELDS)
    if not player then
        return close(playerId)
    end
    local err = accessError(playerId, player, vaults[s.key], s)
    if err then
        close(playerId, err)
    end
end

AddEventHandler(Config.EventRoute.setJob, recheck)
AddEventHandler(Config.EventRoute.setGroup, recheck)

CreateThread(function()
    while true do
        Wait(1000)
        for playerId in pairs(sessions) do
            recheck(playerId)
        end
    end
end)

if Config.AdminCommand and Config.AdminCommand ~= "" then
    Config.FrameworkAdminCommand(Config.AdminCommand, function(admin, target, key)
        key = key or "personal"
        local v = vaults[key]
        if not target or not v or v.cfg.shared then
            return notify(admin.source, "no_access")
        end
        open(admin.source, key, nil, {
            admin = true,
            id = storageId(target, v),
            title = ("%s - %s"):format(v.cfg.label, target.name()),
        })
        log("Vault inspect", ("%s [%d] opened the %s vault of %s [%d]"):format(admin.name(), admin.source, key, target.name(), target.source))
    end)
end

local function rebroadcast(id)
    local count
    for _, s in pairs(sessions) do
        if s.id == id then
            count = store:capacityText(id, vaults[s.key].rules)
            break
        end
    end
    store:broadcast(id, count)
end

exports("openVault", function(playerId, key)
    return open(tonumber(playerId), key, nil, { remote = true })
end)

exports("closeVault", function(playerId)
    close(tonumber(playerId))
end)

exports("getStorageId", function(playerId, key)
    local player, v = Config.FrameworkPlayer(tonumber(playerId)), vaults[key or "personal"]
    return player and v and storageId(player, v) or nil
end)

--@ The storage id when the player may take from this vault right now, for scripts that use what is in it.
--@ Job, grade, item, take grade, routing bucket and the CanOpen hook count, the distance does not. A vault that costs
--@ something to open is never open this way
local function reach(playerId, key)
    local v = vaults[key or "personal"]
    local player = v and not v.cfg.cost and Config.FrameworkPlayer(playerId, CHECK_FIELDS) or nil
    if not player or accessError(playerId, player, v, {}) or not Rules.gradeOk(v.cfg.take, player.job, player.grade) then
        return nil
    end
    if v.cfg.bucket ~= nil and GetPlayerRoutingBucket(playerId) ~= v.cfg.bucket then
        return nil
    end
    return storageId(player, v), v, player
end

exports("canTake", function(playerId, key)
    playerId = tonumber(playerId)
    local id, v = reach(playerId, key)
    return id and RavenHooks.allow("CanOpen", playerId, v.key, id) and id or nil
end)

local function moved(playerId, key, id, act, kind, name, amount, by, logged)
    rebroadcast(id)
    RavenHooks.run("OnMove", playerId, key, id, act, kind, name, amount)
    if logged == true then
        return
    end
    log("Vault script " .. act, ("%s [%s] %s %s x%s %s %s with %s"):format(GetPlayerName(playerId) or "?", playerId, act == "put" and "put" or "took",
        name, amount, act == "put" and "back into" or "from", id, by))
end

local SCRIPTS_MOVE <const> = { items = true, accounts = true }

--@ Takes from a vault for a player who does not have it open, with every rule, hook and log of taking it by hand.
--@ id is what canTake returned, kind is "items" or "accounts". true when all of it is out of the vault.
--@ logged = true writes no log here, for a script that puts it in a log of its own
exports("takeFor", function(playerId, key, id, kind, name, amount, logged)
    local by = GetInvokingResource() or "?"
    playerId, amount = tonumber(playerId), RavenStorage.toAmount(amount)
    local mine, v = reach(playerId, key)
    if not mine or mine ~= id or not amount or not SCRIPTS_MOVE[kind] or not RavenStorage.validName(name) or not RavenStorage.allowed(v.rules, kind, name) then
        return false
    end
    if not RavenHooks.allow("WillMove", playerId, v.key, id, "take", kind, name, amount) then
        return false
    end
    --@ The hook may have waited. A script that stopped meanwhile can not give back what it takes
    if by ~= "?" and GetResourceState(by) ~= "started" or reach(playerId, key) ~= id or not store:remove(id, kind, name, amount) then
        return false
    end
    moved(playerId, v.key, id, "take", kind, name, amount, by, logged)
    return true
end)

--@ Puts back what takeFor took. The player may have left meanwhile, and a vault that is full takes it anyway
exports("returnFor", function(playerId, key, id, kind, name, amount, logged)
    local by = GetInvokingResource() or "?"
    local v = vaults[key or "personal"]
    playerId, amount = tonumber(playerId), RavenStorage.toAmount(amount)
    if not playerId or not v or not amount or not SCRIPTS_MOVE[kind] or not RavenStorage.validName(name) or not store:add(id, kind, name, amount) then
        return false
    end
    moved(playerId, v.key, id, "put", kind, name, amount, by, logged)
    return true
end)

exports("personalId", function(identifier, key)
    local v = vaults[key or "personal"]
    return Rules.personalId(v and v.cfg, identifier)
end)

exports("personalIds", function(identifier)
    return Rules.personalIds(configs, identifier)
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

--@ With the name of a vault only what may be stored there, everything otherwise
exports("getVault", function(id, key)
    local data = store:load(id)
    if not data then
        return nil
    end
    local out = json.decode(json.encode({ items = data.items, accounts = data.accounts, weapons = data.weapons }))
    local v = key and vaults[key]
    if v then
        for _, kind in ipairs({ "items", "accounts" }) do
            for name in pairs(data[kind]) do
                if not RavenStorage.allowed(v.rules, kind, name) then
                    out[kind][name] = nil
                end
            end
        end
    end
    return out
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
