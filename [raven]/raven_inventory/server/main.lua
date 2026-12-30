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
local robOffDuty = RobRules.set(Rob.offDuty)
local robWeapons = RobRules.hashes(Rob.weapons, GetHashKey)
local pending = {}

local function allowed(policy, kind, name, base)
    local rule = policy[kind == "weapon" and "weapons" or kind]
    if not rule then
        return false
    end

    local listed = rule.set[string.lower(name)] == true or base ~= nil and rule.set[string.lower(base)] == true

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

local function snapshot(target)
    local accounts = {}
    for _, acc in ipairs(target.accounts()) do
        if not Config.HiddenAccounts[acc.name] then
            accounts[#accounts + 1] = { name = acc.name, money = acc.money }
        end
    end

    local inventory = {}
    for _, item in ipairs(target.items()) do
        if item.count > 0 then
            inventory[#inventory + 1] = { name = item.name, count = item.count }
        end
    end

    local loadout = {}
    for _, weapon in ipairs(target.weapons()) do
        loadout[#loadout + 1] = { name = weapon.name, ammo = weapon.ammo }
    end

    return { accounts = accounts, inventory = inventory, loadout = loadout }
end

local function notify(playerId, key)
    Config.FrameworkNotify(playerId, key, "error")
end

local raised = {}
local robbedAt = {}

local function handsUp(playerId)
    return raised[playerId] == true
end

function IsHandsUp(playerId)
    return raised[tonumber(playerId)] == true
end

local function cuffed(playerId)
    return RavenHooks.ask("IsCuffed", false, playerId) == true
end

local function isLocked(playerId)
    local by = searchedBy[playerId]
    return RobRules.locked(raised[playerId] == true, by, by and sessions[by], playerId) or cuffed(playerId)
end

local function dead(playerId)
    return RavenHooks.ask("IsDead", false, playerId) and true or false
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
    if RobBans.has(targetId) then
        return false, "rob_refused"
    end
    local ped, tped = GetPlayerPed(robber), GetPlayerPed(targetId)
    if ped == 0 or tped == 0 then
        return false, "no_player_near"
    end

    local player = Config.FrameworkPlayer(robber, "job")
    if not player or not player.job or not Config.FrameworkPlayer(targetId, "source") then
        return false, "no_player_near"
    end

    local busy = searchedBy[targetId]
    local ok, reason = RobRules.canStart({
        enabled = Rob.enabled == true,
        job = player.job.name,
        jobs = not (player.job.onDuty == false and robOffDuty[player.job.name:lower()]) and robJobs,
        weapon = GetSelectedPedWeapon(ped),
        weapons = robWeapons,
        robberDown = dead(robber) or isLocked(robber),
        robberInVehicle = GetVehiclePedIsIn(ped, false) ~= 0,
        targetInVehicle = GetVehiclePedIsIn(tped, false) ~= 0,
        distance = gap(robber, targetId),
        maxDistance = ongoing and math.max((tonumber(Rob.distance) or 1.5) + 0.5, tonumber(Config.Search.distance) or 3.0) or (tonumber(Rob.distance) or 1.5) + 0.5,
        cooling = not ongoing and RobRules.cooling(robbedAt[targetId], GetGameTimer(), tonumber(Rob.cooldown) or 0),
        targetHelpless = RavenHooks.ask("CanBeRobbed", false, targetId) == true,
        targetBusy = busy ~= nil and busy ~= robber,
        inZone = RobRules.inZone(Rob.zones, GetEntityCoords(ped)),
    })

    if ok then
        local may, why = RavenHooks.allow("CanRob", robber, targetId)
        if not may then
            return false, why or "rob_refused"
        end
    end

    return ok, reason
end

local function tellEnd(event, playerId, reason)
    if reason then
        TriggerClientEvent(event, playerId, Config.FrameworkMessage(reason, "error"))
    else
        TriggerClientEvent(event, playerId)
    end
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

    tellEnd("raven_inventory:searchClosed", searcher, reason)
    RavenHooks.run("OnSearchEnded", searcher, s.target, s.mode)
end

local log = Config.FrameworkLog

local function mayWork(job)
    return Config.Search.duty ~= true or job.onDuty ~= false
end

local function stillAllowed(searcher, s)
    if s.mode == "rob" then
        if GetGameTimer() >= s.untilAt then
            return false, "rob_over"
        end
        return robCheck(searcher, s.target, true)
    end

    local player = Config.FrameworkPlayer(searcher)
    if not player then
        return false
    end

    if s.admin then
        return not s.needsAdmin or player.admin()
    end

    local job = Config.Search.jobs[s.job]
    return job ~= nil and player.job.name == s.job and player.job.grade >= (job.minGrade or 0) and mayWork(player.job)
end

local function startSession(searcher, targetId, mode, needsAdmin)
    local player, target = Config.FrameworkPlayer(searcher), Config.FrameworkPlayer(targetId)
    if not player or not target or searcher == targetId then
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
    local job = mode == "job" and Config.Search.jobs[player.job.name] or nil

    if mode == "job" then
        if not job or player.job.grade < (job.minGrade or 0) or not near(searcher, targetId) or RobBans.has(targetId) then
            return notify(searcher, "search_refused")
        elseif not mayWork(player.job) then
            return notify(searcher, "search_duty")
        end
        policy = policies[player.job.name]
    elseif mode == "rob" then
        policy = robPolicy
    end
    if mode ~= "rob" then
        local may, why = RavenHooks.allow("CanSearch", searcher, targetId, isAdmin)
        if not may then
            return notify(searcher, why or "search_refused")
        end
        --@ The hook may have waited
        if sessions[searcher] or searchedBy[targetId] or GetPlayerPed(targetId) == 0 or GetPlayerPed(searcher) == 0 then
            return notify(searcher, "search_busy")
        elseif not isAdmin and RobBans.has(targetId) then
            return notify(searcher, "search_refused")
        end
    end

    local s = {
        target = targetId,
        mode = mode,
        admin = isAdmin,
        needsAdmin = isAdmin and needsAdmin == true,
        job = mode == "job" and player.job.name or nil,
        policy = policy,
        confiscate = job ~= nil and job.confiscate == true,
        put = mode ~= "rob" or Rob.put == true,
        untilAt = GetGameTimer() + (tonumber(Rob.maxTime) or 60) * 1000,
    }
    sessions[searcher] = s
    searchedBy[targetId] = searcher
    Player(targetId).state:set("searched", true, true)

    TriggerClientEvent("raven_inventory:searchOpen", searcher, snapshot(target), {
        items = { type = policy.items.type, list = policy.items.list },
        weapons = { type = policy.weapons.type, list = policy.weapons.list },
        accounts = { type = policy.accounts.type, list = policy.accounts.list },
    }, target.name(), {
        mode = mode,
        put = s.put,
        takeBound = isAdmin or s.confiscate,
        putBound = isAdmin,
        id = targetId,
    })

    RavenHooks.run("OnSearchStarted", searcher, targetId, mode)
    if mode == "rob" then
        RavenHooks.run("OnRob", searcher, targetId)
    end

    log(mode == "rob" and "Rob" or "Search", ("%s [%d] %s %s [%d]%s"):format(
        player.name(), searcher, mode == "rob" and "robbed" or "searched", target.name(), targetId, isAdmin and " as admin" or ""), searcher, targetId)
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

    tellEnd("raven_inventory:robStopped", robber, reason)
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
    Config.FrameworkNotify(targetId, "rob_target", "error")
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
        if ped == 0 or GetVehiclePedIsIn(ped, false) ~= 0 or dead(playerId) or cuffed(playerId) or sessions[playerId] or pending[playerId] then
            return
        end
    elseif heldByRobber(playerId) then
        return notify(playerId, "hands_held")
    end

    setHandsUp(playerId, up)
end)

local function moveItem(from, to, name, amount, confiscate)
    if from.count(name) < amount then
        return false
    end

    if not confiscate and not to.canCarry(name, amount) then
        return false, "search_full"
    end

    if from.removeItem(name, amount, confiscate and "confiscated" or "searched") == false then
        return false
    end
    if not confiscate and not to.addItem(name, amount, "searched") then
        from.addItem(name, amount, "Refund of a failed search move", true)
        return false, "search_full"
    end

    return true
end

local function moveAccount(from, to, name, amount, confiscate)
    if Config.HiddenAccounts[name] then
        return false
    end

    local held = from.money(name)
    if not held or held < amount or (not confiscate and not to.money(name)) then
        return false
    end

    if not from.removeMoney(name, amount, "Searched") then
        return false
    end

    if not confiscate and not to.addMoney(name, amount, "Searched") then
        from.addMoney(name, amount, "Refund of a failed search move")
        return false
    end

    return true
end

local function moveWeapon(from, to, name, confiscate)
    local weapon = from.weapon(name)
    if not weapon or (not confiscate and to.weapon(name)) then
        return false
    end

    from.removeWeapon(name)
    if not confiscate then
        to.giveWeapon(name, weapon)
    end

    return true, weapon.ammo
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

    local player, target = Config.FrameworkPlayer(searcher), Config.FrameworkPlayer(s.target)
    if not player or not target then
        return endSession(searcher)
    end

    local from, to = target, player
    if act == "put" then
        from, to = player, target
    end

    local base, main
    if kind == "items" and from.piece then
        base, main = from.piece(name)
    end
    if main or not allowed(s.policy, kind, name, base) then
        return
    end

    local confiscate = act == "take" and s.confiscate
    local bound = kind ~= "accounts" and not Config.FrameworkCanGive(kind == "weapon" and "weapon" or "item", name)

    if bound and not s.admin and not confiscate then
        return notify(searcher, "bound")
    end

    local may, refusal = RavenHooks.allow("WillSearchMove", searcher, s.target, act, kind, name, amount)
    if not may then
        return refusal and notify(searcher, refusal)
    end
    --@ The hook may have waited, and the search may have ended or someone may have left meanwhile
    if sessions[searcher] ~= s then
        return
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

    if not confiscate and Config.FrameworkSaveTogether then
        Config.FrameworkSaveTogether(searcher, s.target)
    end

    if confiscate then
        RavenHooks.run("OnConfiscate", searcher, s.target, kind, name, amount)
    end

    RavenHooks.run("OnSearchMove", searcher, s.target, act, kind, name, amount)
    if kind == "items" then
        player.flush()
        target.flush()
    end
    TriggerClientEvent("raven_inventory:searchUpdate", searcher, snapshot(target))

    log(s.mode == "rob" and "Rob move" or "Search move", ("%s [%d] %s %s x%d %s %s [%d]%s%s"):format(
        player.name(), searcher,
        act == "take" and (confiscate and "confiscated" or "took") or "put",
        name, amount,
        act == "take" and "from" or "on",
        target.name(), s.target,
        s.admin and " (admin)" or "",
        bound and " [bound]" or ""
    ), searcher, s.target)
end)

--@ Ends what this player searches or robs, and what somebody does to them
local function leave(playerId)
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
end

--@ The same player goes on with another character
AddEventHandler(Config.EventRoute.serverPlayerLogout or "esx:playerLogout", function(playerId)
    leave(playerId)
    if raised[playerId] then
        setHandsUp(playerId, false)
    end
    robbedAt[playerId] = nil
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    leave(playerId)
    raised[playerId] = nil
    robbedAt[playerId] = nil
    RobBans.leave(playerId)

    for id in pairs(buckets) do
        if id:find("^" .. playerId .. ":") then
            buckets[id] = nil
        end
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return RobBans.stopped(name)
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

RegisterNetEvent(Config.EventRoute.playerDeath, function()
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

AddEventHandler(Config.EventRoute.setJob, recheck)
AddEventHandler(Config.EventRoute.setGroup, recheck)

local function sweepFailed(what, playerId, err)
    Console.error("checks", "the %s check of id %s failed: %s", what, tostring(playerId), tostring(err))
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
    Config.FrameworkAdminCommand(Config.Search.adminCommand, function(adminId, targetId)
        startSession(adminId, targetId, "admin", true)
    end)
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

--@ Nobody robs this player and no job searches them until the same resource says false. What runs is over, only staff goes on
---@param playerId integer
---@param on boolean
exports("forbidRob", function(playerId, on)
    local by = GetInvokingResource() or GetCurrentResourceName()
    playerId = tonumber(playerId)
    if not playerId or GetPlayerPed(playerId) == 0 then
        return false
    end
    if RobBans.set(by, playerId, on) then
        local robber = searchedBy[playerId]
        if pending[robber] then
            dropPending(robber, "rob_stopped")
        elseif robber and sessions[robber] and not sessions[robber].admin then
            endSession(robber, sessions[robber].mode == "rob" and "rob_over" or "search_refused")
        end
    end
    return true
end)
