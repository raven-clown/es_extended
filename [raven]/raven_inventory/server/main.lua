local ESX = exports.raven_core:getSharedObject()

local MAX_NAME <const> = 64
local MAX_AMOUNT <const> = 2147483647
local sessions = {}
local searchedBy = {}
local buckets = {}
local policies = {}

local function lookup(rule)
    local set = {}
    for _, name in ipairs(rule and rule.list or {}) do
        set[string.lower(name)] = true
    end
    return { type = rule and rule.type or "whitelist", set = set, list = rule and rule.list or {} }
end

for job, cfg in pairs(Config.Search.jobs) do
    policies[job] = { items = lookup(cfg.items), weapons = lookup(cfg.weapons), accounts = lookup(cfg.accounts) }
end

local OPEN <const> = { type = "blacklist", list = {} }
local adminPolicy = { items = lookup(OPEN), weapons = lookup(OPEN), accounts = lookup(OPEN) }

local Rob = Config.Rob or { enabled = false }
local robTake = Rob.take or {}
local robPolicy = { items = lookup(robTake.items), weapons = lookup(robTake.weapons), accounts = lookup(robTake.accounts) }
local robJobs = Rob.jobs and RobRules.set(Rob.jobs) or false
local robWeapons = RobRules.hashes(Rob.weapons, GetHashKey)
local pending = {}

local function allowed(policy, kind, name)
    local rule = policy[kind == "weapon" and "weapons" or kind]
    if not rule then
        return false
    end

    local listed = rule.set[string.lower(name)] == true

    if rule.type == "blacklist" then
        return not listed
    end

    return listed
end

local function limited(playerId, key, burst, refill)
    local now = GetGameTimer()
    local id = playerId .. ":" .. key
    local b = buckets[id]

    if not b then
        b = { tokens = burst, at = now }
        buckets[id] = b
    else
        b.tokens = math.min(burst, b.tokens + (now - b.at) / refill)
        b.at = now
    end

    if b.tokens < 1 then
        return true
    end

    b.tokens = b.tokens - 1
    return false
end

local function toAmount(v)
    v = tonumber(v)
    if not v or v ~= v or v < 1 or v > MAX_AMOUNT or v ~= math.floor(v) then
        return nil
    end
    return v
end

local function validName(name)
    return type(name) == "string" and name ~= "" and #name <= MAX_NAME
end

local function gap(a, b)
    local pedA, pedB = GetPlayerPed(a), GetPlayerPed(b)
    if pedA == 0 or pedB == 0 or GetPlayerRoutingBucket(a) ~= GetPlayerRoutingBucket(b) then
        return math.huge
    end
    return #(GetEntityCoords(pedA) - GetEntityCoords(pedB))
end

local function near(a, b)
    return gap(a, b) <= Config.Search.distance
end

local function snapshot(xTarget)
    local accounts = {}
    for _, acc in ipairs(xTarget.getAccounts()) do
        if not Config.HiddenAccounts[acc.name] then
            accounts[#accounts + 1] = { name = acc.name, label = acc.label, money = acc.money }
        end
    end

    local inventory = {}
    for _, item in ipairs(xTarget.getInventory()) do
        if item.count > 0 then
            inventory[#inventory + 1] = { name = item.name, label = item.label, count = item.count }
        end
    end

    local loadout = {}
    for _, weapon in ipairs(xTarget.getLoadout()) do
        loadout[#loadout + 1] = { name = weapon.name, label = weapon.label, ammo = weapon.ammo }
    end

    return { accounts = accounts, inventory = inventory, loadout = loadout }
end

local function notify(playerId, key)
    TriggerClientEvent("esx:showNotification", playerId, Config.Locale.GAME[key] or key, "error")
end

local raised = {}
local robbedAt = {}

local function handsUp(playerId)
    return raised[playerId] == true
end

function IsHandsUp(playerId)
    return raised[tonumber(playerId)] == true
end

local function isLocked(playerId)
    local by = searchedBy[playerId]
    return RobRules.locked(raised[playerId] == true, by, by and sessions[by], playerId)
end

local function hook(name, fallback, ...)
    local value, err = RobRules.call(Config.Hooks[name], fallback, ...)
    if err ~= nil then
        print(("^1[raven_inventory] Config.Hooks.%s failed: %s^7"):format(name, tostring(err)))
    end
    return value
end

local function dead(playerId)
    return hook("IsDead", false, playerId) and true or false
end

local function setHandsUp(playerId, up)
    if GetPlayerPed(playerId) == 0 then
        raised[playerId] = nil
        return
    end
    raised[playerId] = up or nil
    if Player(playerId).state.handsUp ~= up then
        Player(playerId).state:set("handsUp", up, true)
    end
end

AddStateBagChangeHandler("handsUp", nil, function(bagName, _, value)
    local playerId = GetPlayerFromStateBagName(bagName)
    if not playerId or playerId == 0 then
        return
    end
    local want = raised[playerId] == true
    if (value == true) ~= want then
        SetTimeout(0, function()
            if GetPlayerPed(playerId) ~= 0 and (Player(playerId).state.handsUp == true) ~= (raised[playerId] == true) then
                Player(playerId).state:set("handsUp", raised[playerId] == true, true)
            end
        end)
    end
end)

local function robEnded(target)
    robbedAt[target] = GetGameTimer()
    if GetPlayerPed(target) ~= 0 and not dead(target) then
        setHandsUp(target, false)
    end
end

local function robCheck(robber, targetId, ongoing)
    local ped, tped = GetPlayerPed(robber), GetPlayerPed(targetId)
    if ped == 0 or tped == 0 then
        return false, "no_player_near"
    end

    local xPlayer = ESX.GetPlayerFromId(robber, "job")
    if not xPlayer or not xPlayer.job or not ESX.GetPlayerFromId(targetId, "source") then
        return false, "no_player_near"
    end

    local busy = searchedBy[targetId]
    local ok, reason = RobRules.canStart({
        enabled = Rob.enabled == true,
        job = xPlayer.job.name,
        jobs = robJobs,
        weapon = GetSelectedPedWeapon(ped),
        weapons = robWeapons,
        robberDown = dead(robber) or isLocked(robber),
        robberInVehicle = GetVehiclePedIsIn(ped, false) ~= 0,
        targetInVehicle = GetVehiclePedIsIn(tped, false) ~= 0,
        distance = gap(robber, targetId),
        maxDistance = ongoing and math.max((tonumber(Rob.distance) or 1.5) + 0.5, tonumber(Config.Search.distance) or 3.0) or (tonumber(Rob.distance) or 1.5) + 0.5,
        cooling = not ongoing and RobRules.cooling(robbedAt[targetId], GetGameTimer(), tonumber(Rob.cooldown) or 0),
        targetHelpless = hook("CanBeRobbed", false, targetId) == true,
        targetBusy = busy ~= nil and busy ~= robber,
        inZone = RobRules.inZone(Rob.zones, GetEntityCoords(ped)),
    })

    if ok and hook("CanRob", false, robber, targetId) == false then
        return false, "rob_refused"
    end

    return ok, reason
end

local function endSession(searcher, reason)
    local s = sessions[searcher]
    if not s then
        return
    end

    sessions[searcher] = nil
    searchedBy[s.target] = nil

    if GetPlayerPed(s.target) ~= 0 then
        Player(s.target).state:set("searched", false, true)
    end

    if s.mode == "rob" then
        robEnded(s.target)
    end

    TriggerClientEvent("raven_inventory:searchClosed", searcher, reason)
end

local function log(title, message)
    pcall(ESX.DiscordLog, "Inventory", title, "default", message)
end

local function stillAllowed(searcher, s)
    if s.mode == "rob" then
        if GetGameTimer() >= s.untilAt then
            return false, "rob_over"
        end
        return robCheck(searcher, s.target, true)
    end

    local xPlayer = ESX.GetPlayerFromId(searcher)
    if not xPlayer then
        return false
    end

    if s.admin then
        return not s.needsAdmin or xPlayer.isAdmin()
    end

    local job = Config.Search.jobs[s.job]
    return job ~= nil and xPlayer.job.name == s.job and xPlayer.job.grade >= (job.minGrade or 0)
end

local function startSession(searcher, targetId, mode, needsAdmin)
    local xPlayer, xTarget = ESX.GetPlayerFromId(searcher), ESX.GetPlayerFromId(targetId)
    if not xPlayer or not xTarget or searcher == targetId then
        return
    end

    local isAdmin = mode == "admin"

    if pending[searcher] then
        return notify(searcher, "search_refused")
    end

    if sessions[searcher] then
        endSession(searcher)
    end

    if searchedBy[targetId] then
        return notify(searcher, "search_busy")
    end

    if not isAdmin and isLocked(searcher) then
        return notify(searcher, "locked")
    end

    local policy = adminPolicy
    local job = mode == "job" and Config.Search.jobs[xPlayer.job.name] or nil

    if mode == "job" then
        if not job or xPlayer.job.grade < (job.minGrade or 0) or not near(searcher, targetId) then
            return notify(searcher, "search_refused")
        end
        policy = policies[xPlayer.job.name]
        if Config.Hooks.CanSearch(searcher, targetId, false) == false then
            return notify(searcher, "search_refused")
        end
    elseif mode == "rob" then
        policy = robPolicy
    elseif Config.Hooks.CanSearch(searcher, targetId, true) == false then
        return notify(searcher, "search_refused")
    end

    local s = {
        target = targetId,
        mode = mode,
        admin = isAdmin,
        needsAdmin = isAdmin and needsAdmin == true,
        job = mode == "job" and xPlayer.job.name or nil,
        policy = policy,
        confiscate = job ~= nil and job.confiscate == true,
        put = mode ~= "rob" or Rob.put == true,
        untilAt = GetGameTimer() + (tonumber(Rob.maxTime) or 60) * 1000,
    }
    sessions[searcher] = s
    searchedBy[targetId] = searcher
    Player(targetId).state:set("searched", true, true)

    TriggerClientEvent("raven_inventory:searchOpen", searcher, snapshot(xTarget), {
        items = { type = policy.items.type, list = policy.items.list },
        weapons = { type = policy.weapons.type, list = policy.weapons.list },
        accounts = { type = policy.accounts.type, list = policy.accounts.list },
    }, xTarget.getName(), {
        mode = mode,
        put = s.put,
        takeBound = isAdmin or s.confiscate,
        putBound = isAdmin,
        id = targetId,
    })

    if mode == "rob" then
        Config.Hooks.OnRob(searcher, targetId)
    end

    log(mode == "rob" and "Rob" or "Search", ("%s [%d] %s %s [%d]%s"):format(
        xPlayer.getName(), searcher, mode == "rob" and "robbed" or "searched", xTarget.getName(), targetId, isAdmin and " as admin" or ""))
end

RegisterNetEvent("raven_inventory:search", function(targetId)
    local searcher = source
    if not Config.Search.enabled or limited(searcher, "search", 2, 2000) then
        return
    end

    targetId = tonumber(targetId)
    if not targetId or targetId ~= math.floor(targetId) then
        return
    end

    startSession(searcher, targetId, "job")
end)

RegisterNetEvent("raven_inventory:searchClose", function()
    endSession(source)
end)

local function dropPending(robber, reason)
    local p = pending[robber]
    if not p then
        return
    end

    pending[robber] = nil
    if searchedBy[p.target] == robber and not (sessions[robber] and sessions[robber].target == p.target) then
        searchedBy[p.target] = nil
        if GetPlayerPed(p.target) ~= 0 then
            Player(p.target).state:set("searched", false, true)
        end
        robEnded(p.target)
    end

    TriggerClientEvent("raven_inventory:robStopped", robber, reason)
end

RegisterNetEvent("raven_inventory:robStart", function(targetId)
    local robber = source
    if not Rob.enabled or limited(robber, "rob", 2, 3000) then
        return
    end

    targetId = tonumber(targetId)
    if not targetId or targetId ~= math.floor(targetId) or targetId == robber or pending[robber] or sessions[robber] then
        return
    end

    local ok, reason = robCheck(robber, targetId)
    if not ok then
        return notify(robber, reason)
    end

    pending[robber] = { target = targetId, at = GetGameTimer() }
    searchedBy[targetId] = robber
    Player(targetId).state:set("searched", true, true)

    TriggerClientEvent("raven_inventory:robProgress", robber, targetId, tonumber(Rob.duration) or 7000)
    TriggerClientEvent("esx:showNotification", targetId, Config.Locale.GAME.rob_target, "error")
end)

RegisterNetEvent("raven_inventory:robFinish", function()
    local robber = source
    local p = pending[robber]
    if not p then
        return
    end

    if not RobRules.finished(p.at, GetGameTimer(), tonumber(Rob.duration) or 7000) then
        return dropPending(robber)
    end

    local ok, reason = robCheck(robber, p.target, true)
    pending[robber] = nil
    local held = searchedBy[p.target] == robber
    if held then
        searchedBy[p.target] = nil
    end

    if ok then
        startSession(robber, p.target, "rob")
        if sessions[robber] then
            return
        end
    end

    if held then
        if GetPlayerPed(p.target) ~= 0 then
            Player(p.target).state:set("searched", false, true)
        end
        robEnded(p.target)
    end
    TriggerClientEvent("raven_inventory:robStopped", robber)
    if not ok then
        notify(robber, reason)
    end
end)

RegisterNetEvent("raven_inventory:robCancel", function()
    dropPending(source)
end)

local function heldByRobber(playerId)
    local by = searchedBy[playerId]
    return by ~= nil and (pending[by] ~= nil or (sessions[by] ~= nil and sessions[by].mode == "rob"))
end

RegisterNetEvent("raven_inventory:handsUp", function(up)
    local playerId = source
    if not Config.HandsUp or not Config.HandsUp.enabled or limited(playerId, "handsUp", 3, 1500) then
        return
    end

    up = up == true
    if up == handsUp(playerId) then
        return
    end

    if up then
        local ped = GetPlayerPed(playerId)
        if ped == 0 or GetVehiclePedIsIn(ped, false) ~= 0 or dead(playerId) or sessions[playerId] or pending[playerId] then
            return
        end
    elseif heldByRobber(playerId) then
        return notify(playerId, "hands_held")
    end

    setHandsUp(playerId, up)
end)

local function moveItem(from, to, name, amount, confiscate)
    local owned = from.getInventoryItem(name)
    if not owned or owned.count < amount then
        return false
    end

    if not confiscate and not to.canCarryItem(name, amount) then
        return false, "search_full"
    end

    from.removeInventoryItem(name, amount, confiscate and "confiscated" or "searched")
    if not confiscate and not to.addInventoryItem(name, amount, "searched") then
        from.addInventoryItem(name, amount, "Refund of a failed search move", true)
        return false, "search_full"
    end

    return true
end

local function moveAccount(from, to, name, amount, confiscate)
    if Config.HiddenAccounts[name] then
        return false
    end

    local acc = from.getAccount(name)
    if not acc or acc.money < amount or (not confiscate and not to.getAccount(name)) then
        return false
    end

    if from.removeAccountMoney(name, amount, "Searched") == false then
        return false
    end

    if not confiscate and to.addAccountMoney(name, amount, "Searched") == false then
        from.addAccountMoney(name, amount, "Refund of a failed search move")
        return false
    end

    return true
end

local function moveWeapon(from, to, name, confiscate)
    local _, weapon = from.getWeapon(name)
    if not weapon or (not confiscate and to.hasWeapon(name)) then
        return false
    end

    local ammo, tint, components = weapon.ammo, weapon.tintIndex, {}
    for i = 1, #(weapon.components or {}) do
        components[i] = weapon.components[i]
    end

    from.removeWeapon(name)

    if not confiscate then
        to.addWeapon(name, ammo)
        if tint and tint > 0 then
            to.setWeaponTint(name, tint)
        end
        for i = 1, #components do
            to.addWeaponComponent(name, components[i])
        end
    end

    return true, ammo
end

RegisterNetEvent("raven_inventory:searchAction", function(act, kind, name, amount)
    local searcher = source
    local s = sessions[searcher]

    if not s or limited(searcher, "searchAction", 4, 250) then
        return
    end

    if (act ~= "put" and act ~= "take") or (kind ~= "items" and kind ~= "accounts" and kind ~= "weapon") or not validName(name) then
        return
    end

    if act == "put" and not s.put then
        return
    end

    if not s.admin and isLocked(searcher) then
        return notify(searcher, "locked")
    end

    local still, why = stillAllowed(searcher, s)
    if not still then
        return endSession(searcher, why or "search_refused")
    end

    if not s.admin and not near(searcher, s.target) then
        return endSession(searcher, "search_too_far")
    end

    if kind == "weapon" then
        name = string.upper(name)
        amount = 1
    else
        amount = toAmount(amount)
        if not amount then
            return
        end
    end

    if not allowed(s.policy, kind, name) then
        return
    end

    local xPlayer, xTarget = ESX.GetPlayerFromId(searcher), ESX.GetPlayerFromId(s.target)
    if not xPlayer or not xTarget then
        return endSession(searcher)
    end

    local from, to = xTarget, xPlayer
    if act == "put" then
        from, to = xPlayer, xTarget
    end

    local confiscate = act == "take" and s.confiscate
    local bound = kind ~= "accounts" and not exports.raven_core:itemAllowed(kind == "weapon" and "weapon" or "item", name, "give")

    if bound and not s.admin and not confiscate then
        return notify(searcher, "bound")
    end

    local ok, extra

    if kind == "items" then
        ok, extra = moveItem(from, to, name, amount, confiscate)
    elseif kind == "accounts" then
        ok = moveAccount(from, to, name, amount, confiscate)
    else
        ok, extra = moveWeapon(from, to, name, confiscate)
        if ok then
            amount = extra
        end
    end

    if not ok then
        if extra then
            notify(searcher, extra)
        end
        return
    end

    if confiscate then
        Config.Hooks.OnConfiscate(searcher, s.target, kind, name, amount)
    end

    Config.Hooks.OnSearchMove(searcher, s.target, act, kind, name, amount)
    if kind == "items" and xPlayer.flushInventory then
        xPlayer.flushInventory()
        xTarget.flushInventory()
    end
    TriggerClientEvent("raven_inventory:searchUpdate", searcher, snapshot(xTarget))

    log(s.mode == "rob" and "Rob move" or "Search move", ("%s [%d] %s %s x%d %s %s [%d]%s%s"):format(
        xPlayer.getName(), searcher,
        act == "take" and (confiscate and "confiscated" or "took") or "put",
        name, amount,
        act == "take" and "from" or "on",
        xTarget.getName(), s.target,
        s.admin and " (admin)" or "",
        bound and " [bound]" or ""
    ))
end)

AddEventHandler("playerDropped", function()
    local playerId = source

    if sessions[playerId] then
        endSession(playerId)
    end

    dropPending(playerId)

    local searcher = searchedBy[playerId]
    if searcher then
        if pending[searcher] then
            dropPending(searcher)
        else
            endSession(searcher)
        end
    end

    raised[playerId] = nil
    robbedAt[playerId] = nil

    for id in pairs(buckets) do
        if id:find("^" .. playerId .. ":") then
            buckets[id] = nil
        end
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    for playerId in pairs(raised) do
        if GetPlayerPed(playerId) ~= 0 then
            Player(playerId).state:set("handsUp", false, true)
        end
    end
    for target in pairs(searchedBy) do
        if GetPlayerPed(target) ~= 0 then
            Player(target).state:set("searched", false, true)
        end
    end
end)

RegisterNetEvent("esx:onPlayerDeath", function()
    local playerId = source
    if sessions[playerId] then
        endSession(playerId)
    end
    dropPending(playerId)
    if not heldByRobber(playerId) or dead(playerId) then
        setHandsUp(playerId, false)
    end
end)

local function recheck(playerId)
    local s = sessions[playerId]
    if not s then
        return
    end
    local ok, why = stillAllowed(playerId, s)
    if not ok then
        endSession(playerId, why or "search_refused")
    end
end

AddEventHandler("esx:setJob", recheck)
AddEventHandler("esx:setGroup", recheck)

local function sweepFailed(what, playerId, err)
    print(("^1[raven_inventory] %s check for %s failed: %s^7"):format(what, tostring(playerId), tostring(err)))
end

CreateThread(function()
    while true do
        Wait(1000)
        RobRules.sweep(sessions, function(searcher, s)
            local still, why = stillAllowed(searcher, s)
            if not still then
                endSession(searcher, why or (s.mode == "rob" and "rob_over" or "search_refused"))
            elseif not s.admin and not near(searcher, s.target) then
                endSession(searcher, "search_too_far")
            end
        end, function(searcher, s, err)
            sweepFailed("session", searcher, err)
            endSession(searcher, s.mode == "rob" and "rob_over" or "search_refused")
        end)

        local late = GetGameTimer() - (tonumber(Rob.duration) or 7000) - 5000
        RobRules.sweep(pending, function(robber, p)
            if p.at < late or dead(robber) or gap(robber, p.target) > (tonumber(Rob.distance) or 1.5) + 1.5 then
                dropPending(robber, "rob_stopped")
            end
        end, function(robber, _, err)
            sweepFailed("pending robbery", robber, err)
            dropPending(robber, "rob_stopped")
        end)

        RobRules.sweep(raised, function(playerId)
            if not heldByRobber(playerId) and dead(playerId) then
                setHandsUp(playerId, false)
            end
        end, function(playerId, _, err)
            sweepFailed("hands up", playerId, err)
        end)
    end
end)

if Config.Search.adminCommand and Config.Search.adminCommand ~= "" then
    ESX.RegisterCommand(Config.Search.adminCommand, "admin", function(xPlayer, args)
        if xPlayer then
            startSession(xPlayer.source, args.playerId.source, "admin", true)
        end
    end, false, {
        help = "Search a player's inventory",
        validate = true,
        arguments = {
            { name = "playerId", help = "Player id", type = "player" },
        },
    })
end

exports("searchPlayer", function(searcher, targetId, asAdmin)
    startSession(tonumber(searcher), tonumber(targetId), asAdmin == true and "admin" or "job")
end)

exports("isRobbing", function(robber)
    robber = tonumber(robber)
    return pending[robber] ~= nil or (sessions[robber] ~= nil and sessions[robber].mode == "rob")
end)

exports("isHandsUp", IsHandsUp)

exports("isLocked", function(playerId)
    playerId = tonumber(playerId)
    return playerId ~= nil and isLocked(playerId), Config.Locale.GAME.locked
end)

exports("setHandsUp", function(playerId, up)
    playerId = tonumber(playerId)
    if playerId and (up == true or not heldByRobber(playerId)) then
        setHandsUp(playerId, up == true)
    end
end)

exports("endSearch", function(searcher)
    endSession(tonumber(searcher))
end)

exports("isSearched", function(targetId)
    return searchedBy[tonumber(targetId)] ~= nil
end)
