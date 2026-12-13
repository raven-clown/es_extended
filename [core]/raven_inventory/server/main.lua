local ESX = exports.es_extended:getSharedObject()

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

local function near(a, b)
    local pedA, pedB = GetPlayerPed(a), GetPlayerPed(b)
    if pedA == 0 or pedB == 0 or GetPlayerRoutingBucket(a) ~= GetPlayerRoutingBucket(b) then
        return false
    end
    return #(GetEntityCoords(pedA) - GetEntityCoords(pedB)) <= Config.Search.distance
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

    TriggerClientEvent("raven_inventory:searchClosed", searcher, reason)
end

local function log(title, message)
    pcall(ESX.DiscordLog, "Inventory", title, "default", message)
end

local function stillAllowed(searcher, s)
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

local function startSession(searcher, targetId, isAdmin, needsAdmin)
    local xPlayer, xTarget = ESX.GetPlayerFromId(searcher), ESX.GetPlayerFromId(targetId)
    if not xPlayer or not xTarget or searcher == targetId then
        return
    end

    if sessions[searcher] then
        endSession(searcher)
    end

    if searchedBy[targetId] then
        return notify(searcher, "search_busy")
    end

    if searchedBy[searcher] then
        return notify(searcher, "search_refused")
    end

    local policy = adminPolicy
    local job = Config.Search.jobs[xPlayer.job.name]

    if not isAdmin then
        if not job or xPlayer.job.grade < (job.minGrade or 0) or not near(searcher, targetId) then
            return notify(searcher, "search_refused")
        end
        policy = policies[xPlayer.job.name]
    end

    if Config.Hooks.CanSearch(searcher, targetId, isAdmin) == false then
        return notify(searcher, "search_refused")
    end

    sessions[searcher] = {
        target = targetId,
        admin = isAdmin,
        needsAdmin = isAdmin and needsAdmin == true,
        job = not isAdmin and xPlayer.job.name or nil,
        policy = policy,
        confiscate = not isAdmin and job and job.confiscate == true,
    }
    searchedBy[targetId] = searcher
    Player(targetId).state:set("searched", true, true)

    TriggerClientEvent("raven_inventory:searchOpen", searcher, snapshot(xTarget), {
        items = { type = policy.items.type, list = policy.items.list },
        weapons = { type = policy.weapons.type, list = policy.weapons.list },
        accounts = { type = policy.accounts.type, list = policy.accounts.list },
    }, xTarget.getName())

    log("Search", ("%s [%d] searched %s [%d]%s"):format(xPlayer.getName(), searcher, xTarget.getName(), targetId, isAdmin and " as admin" or ""))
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

    startSession(searcher, targetId, false)
end)

RegisterNetEvent("raven_inventory:searchClose", function()
    endSession(source)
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
    if not confiscate then
        to.addInventoryItem(name, amount, "searched")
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

    if not stillAllowed(searcher, s) then
        return endSession(searcher, "search_refused")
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
    local bound = kind ~= "accounts" and not exports.es_extended:itemAllowed(kind == "weapon" and "weapon" or "item", name, "give")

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
    TriggerClientEvent("raven_inventory:searchUpdate", searcher, snapshot(xTarget))

    log("Search move", ("%s [%d] %s %s x%d %s %s [%d]%s%s"):format(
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

    local searcher = searchedBy[playerId]
    if searcher then
        endSession(searcher)
    end

    for id in pairs(buckets) do
        if id:find("^" .. playerId .. ":") then
            buckets[id] = nil
        end
    end
end)

RegisterNetEvent("esx:onPlayerDeath", function()
    local playerId = source
    if sessions[playerId] then
        endSession(playerId)
    end
end)

local function recheck(playerId)
    local s = sessions[playerId]
    if s and not stillAllowed(playerId, s) then
        endSession(playerId, "search_refused")
    end
end

AddEventHandler("esx:setJob", recheck)
AddEventHandler("esx:setGroup", recheck)

CreateThread(function()
    while true do
        Wait(1000)
        for searcher, s in pairs(sessions) do
            if not stillAllowed(searcher, s) then
                endSession(searcher, "search_refused")
            elseif not s.admin and not near(searcher, s.target) then
                endSession(searcher, "search_too_far")
            end
        end
    end
end)

if Config.Search.adminCommand and Config.Search.adminCommand ~= "" then
    ESX.RegisterCommand(Config.Search.adminCommand, "admin", function(xPlayer, args)
        if xPlayer then
            startSession(xPlayer.source, args.playerId.source, true, true)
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
    startSession(tonumber(searcher), tonumber(targetId), asAdmin == true)
end)

exports("endSearch", function(searcher)
    endSession(tonumber(searcher))
end)

exports("isSearched", function(targetId)
    return searchedBy[tonumber(targetId)] ~= nil
end)
