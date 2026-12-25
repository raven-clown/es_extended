local settings = Config.WeaponSkins or {}

if settings.Enabled == false or type(settings.Weapons) ~= "table" then
    return
end

local verify = settings.Verify or {}
local STATE_KEY <const> = "wsk"
local signatures = {}
local signatureLists = {}
local reports = {}
local reportHistory = {}
local holdItems = {}
local poolCache = {}

local function clamp(value, low, high)
    value = math.floor(tonumber(value) or low)

    return math.max(low, math.min(high, value))
end

local function getState(xPlayer, weaponName, create)
    local all = xPlayer.metadata.weaponSkins

    if type(all) ~= "table" then
        if not create then
            return nil
        end

        all = {}
        xPlayer.metadata.weaponSkins = all
    end

    local state = all[weaponName]

    if type(state) ~= "table" then
        if not create then
            return nil
        end

        state = {}
        all[weaponName] = state
    end

    if type(state.owned) ~= "table" then
        state.owned = {}
    end

    return state
end

local function publish(xPlayer, force)
    if verify.Enabled == false then
        return
    end

    local list, n = {}, 0
    local all = xPlayer.metadata.weaponSkins

    if type(all) == "table" then
        for weaponName, state in pairs(all) do
            local want = ESX.ResolveWeaponCosmetics(weaponName, state)

            if want then
                for hash in pairs(want) do
                    n = n + 1
                    list[n] = hash
                end
            end
        end
    end

    table.sort(list)

    local signature = table.concat(list, ",")

    if force or signatures[xPlayer.source] ~= signature then
        signatures[xPlayer.source] = signature
        signatureLists[xPlayer.source] = list
        Player(xPlayer.source).state:set(STATE_KEY, list, true)
    end
end

local function sync(xPlayer, weaponName)
    local state = getState(xPlayer, weaponName)

    xPlayer.triggerEvent("esx:weaponCosmetics", weaponName, state or false)
    publish(xPlayer)
    TriggerEvent("esx:onWeaponCosmetics", xPlayer.source, weaponName, state)
end

local function ownedSkin(xPlayer, weaponName, skinName)
    if type(weaponName) ~= "string" then
        return nil
    end

    weaponName = string.upper(weaponName)

    local skin = ESX.GetWeaponSkin(weaponName, skinName)
    local state = skin and getState(xPlayer, weaponName)
    local owned = state and state.owned[skinName]

    if type(owned) ~= "table" then
        return nil
    end

    return owned, skin, state, weaponName
end

local function addSkin(xPlayer, weaponName, skinName, level, holdItem)
    if type(weaponName) ~= "string" then
        return false
    end

    weaponName = string.upper(weaponName)

    local skin = ESX.GetWeaponSkin(weaponName, skinName)
    if not skin then
        return false
    end

    local state = getState(xPlayer, weaponName, true)
    local owned = state.owned[skinName]

    if type(owned) == "table" then
        if holdItem then
            return false
        end

        if owned.tmp then
            owned.tmp = nil
        elseif settings.DuplicateAddsLevel ~= false and (owned.lv or 1) < skin.maxLevel then
            owned.lv = (owned.lv or 1) + 1
        else
            return false
        end
    else
        state.owned[skinName] = { lv = clamp(level, 1, skin.maxLevel), tmp = holdItem }

        if not state.skin and settings.AutoEquipFirst ~= false then
            state.skin = skinName
        end
    end

    sync(xPlayer, weaponName)

    return true
end

local function removeSkin(xPlayer, weaponName, skinName)
    local owned, _, state, name = ownedSkin(xPlayer, weaponName, skinName)

    if not owned then
        return false
    end

    state.owned[skinName] = nil

    if state.skin == skinName then
        state.skin = nil
    end

    sync(xPlayer, name)

    return true
end

local function setSkin(xPlayer, weaponName, skinName)
    if type(weaponName) ~= "string" or not ESX.GetWeaponCosmetics(weaponName) then
        return false
    end

    weaponName = string.upper(weaponName)

    if skinName == nil or skinName == false or skinName == "default" then
        local state = getState(xPlayer, weaponName)

        if state and state.skin then
            state.skin = nil
            sync(xPlayer, weaponName)
        end

        return true
    end

    local owned, _, state = ownedSkin(xPlayer, weaponName, skinName)

    if not owned then
        return false
    end

    if state.skin ~= skinName then
        state.skin = skinName
        sync(xPlayer, weaponName)
    end

    return true
end

local function setLevel(xPlayer, weaponName, skinName, level)
    local owned, skin, _, name = ownedSkin(xPlayer, weaponName, skinName)

    if not owned then
        return false
    end

    level = clamp(level, 1, skin.maxLevel)

    if owned.lv == level then
        return false
    end

    owned.lv = level
    sync(xPlayer, name)

    return true
end

local function addLevel(xPlayer, weaponName, skinName, amount)
    local owned = ownedSkin(xPlayer, weaponName, skinName)

    return owned ~= nil and setLevel(xPlayer, weaponName, skinName, (owned.lv or 1) + (tonumber(amount) or 1))
end

local function unlockVariant(xPlayer, weaponName, skinName, variantName)
    local owned, skin, _, name = ownedSkin(xPlayer, weaponName, skinName)

    if not owned or not skin.variants or not skin.variants[variantName] then
        return false
    end

    if type(owned.vars) ~= "table" then
        owned.vars = {}
    end

    if owned.vars[variantName] then
        return false
    end

    owned.vars[variantName] = true
    sync(xPlayer, name)

    return true
end

local function setVariant(xPlayer, weaponName, skinName, variantName)
    local owned, skin, _, name = ownedSkin(xPlayer, weaponName, skinName)
    local variant = owned and skin.variants and skin.variants[variantName]

    if not variant then
        return false
    end

    if variant.locked and not (type(owned.vars) == "table" and owned.vars[variantName]) then
        return false
    end

    if owned.var ~= variantName then
        owned.var = variantName
        sync(xPlayer, name)
    end

    return true
end

local function getUpgrade(xPlayer, weaponName, trackName)
    local state = type(weaponName) == "string" and getState(xPlayer, string.upper(weaponName))

    return state and type(state.up) == "table" and state.up[trackName] or 0
end

local function setUpgrade(xPlayer, weaponName, trackName, level)
    local track = ESX.GetWeaponUpgrades(weaponName, trackName)

    if not track then
        return false
    end

    weaponName = string.upper(weaponName)
    level = clamp(level, 0, track.maxLevel)

    local state = getState(xPlayer, weaponName, true)

    if type(state.up) ~= "table" then
        state.up = {}
    end

    if (state.up[trackName] or 0) == level then
        return false
    end

    state.up[trackName] = level > 0 and level or nil
    sync(xPlayer, weaponName)

    return true
end

local function getPool(poolName)
    local cached = poolCache[poolName]

    if cached ~= nil then
        return cached
    end

    local pool = settings.Pools and settings.Pools[poolName]

    if not pool then
        poolCache[poolName] = false
        return false
    end

    local allowed

    if pool.weapons then
        allowed = {}

        for key, value in pairs(pool.weapons) do
            allowed[type(key) == "string" and key or value] = true
        end
    end

    local candidates, total = {}, 0

    for weaponName in pairs(settings.Weapons) do
        local skins = (not allowed or allowed[weaponName]) and ESX.GetWeaponSkins(weaponName)

        if skins then
            for skinName, skin in pairs(skins) do
                local rarity = skin.rarity or "common"

                if (pool.rates[rarity] or 0) > 0 then
                    candidates[rarity] = candidates[rarity] or {}
                    candidates[rarity][#candidates[rarity] + 1] = { weapon = weaponName, skin = skinName }
                end
            end
        end
    end

    local rarities = {}

    for rarity in pairs(candidates) do
        rarities[#rarities + 1] = rarity
        total = total + pool.rates[rarity]
    end

    table.sort(rarities)

    cached = { rates = pool.rates, candidates = candidates, rarities = rarities, total = total }
    poolCache[poolName] = cached

    return cached
end

local function roll(xPlayer, poolName)
    local pool = getPool(poolName)

    if not pool or pool.total <= 0 then
        return nil
    end

    local pick = math.random() * pool.total
    local rarity = pool.rarities[#pool.rarities]

    for i = 1, #pool.rarities do
        pick = pick - pool.rates[pool.rarities[i]]

        if pick <= 0 then
            rarity = pool.rarities[i]
            break
        end
    end

    local list = pool.candidates[rarity]
    local result = list[math.random(1, #list)]
    local duplicate = ownedSkin(xPlayer, result.weapon, result.skin) ~= nil
    local granted = addSkin(xPlayer, result.weapon, result.skin)
    local owned = ownedSkin(xPlayer, result.weapon, result.skin)

    TriggerEvent("esx:onRollWeaponSkin", xPlayer.source, poolName, result.weapon, result.skin, rarity, duplicate)

    return {
        weapon = result.weapon,
        skin = result.skin,
        rarity = rarity,
        duplicate = duplicate,
        granted = granted,
        level = owned and owned.lv or 1,
    }
end

Core.RegisterPlayerMethod("addWeaponSkin", function(self, weaponName, skinName, level)
    return addSkin(self, weaponName, skinName, level)
end)

Core.RegisterPlayerMethod("removeWeaponSkin", removeSkin)
Core.RegisterPlayerMethod("setWeaponSkin", setSkin)
Core.RegisterPlayerMethod("setWeaponSkinLevel", setLevel)
Core.RegisterPlayerMethod("addWeaponSkinLevel", addLevel)
Core.RegisterPlayerMethod("unlockWeaponSkinVariant", unlockVariant)
Core.RegisterPlayerMethod("setWeaponSkinVariant", setVariant)
Core.RegisterPlayerMethod("getWeaponUpgrade", getUpgrade)
Core.RegisterPlayerMethod("setWeaponUpgrade", setUpgrade)
Core.RegisterPlayerMethod("rollWeaponSkin", roll)

Core.RegisterPlayerMethod("hasWeaponSkin", function(self, weaponName, skinName)
    return ownedSkin(self, weaponName, skinName) ~= nil
end)

Core.RegisterPlayerMethod("getWeaponSkinLevel", function(self, weaponName, skinName)
    local owned = ownedSkin(self, weaponName, skinName)

    return owned and (owned.lv or 1) or 0
end)

Core.RegisterPlayerMethod("getWeaponSkin", function(self, weaponName)
    local state = type(weaponName) == "string" and getState(self, string.upper(weaponName))

    if not state or not state.skin then
        return nil
    end

    return state.skin, state.owned[state.skin]
end)

Core.RegisterPlayerMethod("getWeaponSkins", function(self, weaponName)
    local state = type(weaponName) == "string" and getState(self, string.upper(weaponName))

    return state and state.owned or {}
end)

Core.RegisterPlayerMethod("getWeaponCosmetics", function(self, weaponName)
    if weaponName == nil then
        return type(self.metadata.weaponSkins) == "table" and self.metadata.weaponSkins or {}
    end

    return type(weaponName) == "string" and getState(self, string.upper(weaponName)) or nil
end)

local function applyGrant(xPlayer, grant)
    if grant.roll then
        local result = roll(xPlayer, grant.roll)

        if result and result.granted then
            local skin = ESX.GetWeaponSkin(result.weapon, result.skin)
            xPlayer.showNotification(TranslateCap(result.duplicate and "weaponskin_roll_duplicate" or "weaponskin_roll", skin.label, result.rarity, result.level))
        end

        return result ~= nil and result.granted
    end

    if grant.upgrade then
        return setUpgrade(xPlayer, grant.weapon, grant.upgrade, grant.level or (getUpgrade(xPlayer, grant.weapon, grant.upgrade) + (grant.addLevel or 1)))
    end

    if grant.variant then
        return unlockVariant(xPlayer, grant.weapon, grant.skin, grant.variant)
    end

    if grant.addLevel then
        return addLevel(xPlayer, grant.weapon, grant.skin, grant.addLevel)
    end

    return addSkin(xPlayer, grant.weapon, grant.skin, grant.level)
end

for itemName, grant in pairs(settings.Items or {}) do
    if grant.mode == "hold" then
        if grant.weapon and grant.skin then
            holdItems[itemName] = grant
        end
    else
        ESX.RegisterUsableItem(itemName, function(playerId)
            local xPlayer = ESX.Players[playerId]
            local owned = xPlayer and xPlayer.inventory[itemName]

            if not owned or owned.count < 1 then
                return
            end

            if applyGrant(xPlayer, grant) then
                xPlayer.removeInventoryItem(itemName, 1)
            else
                xPlayer.showNotification(TranslateCap("weaponskin_item_nothing"))
            end
        end)
    end
end

local function dropHoldSkins(xPlayer, itemName, silent)
    local all = xPlayer.metadata.weaponSkins

    if type(all) ~= "table" then
        return
    end

    for weaponName, state in pairs(all) do
        local changed = false

        if type(state) == "table" and type(state.owned) == "table" then
            for skinName, owned in pairs(state.owned) do
                if type(owned) == "table" and owned.tmp == itemName then
                    state.owned[skinName] = nil
                    changed = true

                    if state.skin == skinName then
                        state.skin = nil
                    end
                end
            end
        end

        if changed and not silent then
            sync(xPlayer, weaponName)
        end
    end
end

AddEventHandler("esx:onAddInventoryItem", function(playerId, itemName)
    local grant = holdItems[itemName]
    local xPlayer = grant and ESX.Players[playerId]

    if xPlayer then
        addSkin(xPlayer, grant.weapon, grant.skin, grant.level, itemName)
    end
end)

AddEventHandler("esx:onRemoveInventoryItem", function(playerId, itemName, count)
    local xPlayer = count == 0 and holdItems[itemName] and ESX.Players[playerId]

    if xPlayer then
        dropHoldSkins(xPlayer, itemName)
    end
end)

local function sanitize(xPlayer)
    local all = xPlayer.metadata.weaponSkins

    if type(all) ~= "table" then
        xPlayer.metadata.weaponSkins = nil
        return
    end

    for weaponName, state in pairs(all) do
        local weapon = ESX.GetWeaponCosmetics(weaponName)

        if not weapon or type(state) ~= "table" then
            all[weaponName] = nil
        else
            if type(state.owned) ~= "table" then
                state.owned = {}
            end

            for skinName, owned in pairs(state.owned) do
                local skin = weapon.skins[skinName]
                local held = type(owned) == "table" and owned.tmp

                if not skin or type(owned) ~= "table" or (held and not (holdItems[held] and xPlayer.inventory[held])) then
                    state.owned[skinName] = nil
                else
                    owned.lv = clamp(owned.lv, 1, skin.maxLevel)

                    if owned.var and not (skin.variants and skin.variants[owned.var]) then
                        owned.var = nil
                    end
                end
            end

            if state.skin and not state.owned[state.skin] then
                state.skin = nil
            end

            if type(state.up) == "table" then
                for trackName, level in pairs(state.up) do
                    local track = weapon.upgrades[trackName]

                    if not track or type(level) ~= "number" or not track.levels[level] then
                        state.up[trackName] = nil
                    end
                end
            else
                state.up = nil
            end
        end
    end
end

AddEventHandler("esx:playerLoaded", function(playerId, xPlayer)
    sanitize(xPlayer)

    for itemName, grant in pairs(holdItems) do
        if xPlayer.inventory[itemName] and not ownedSkin(xPlayer, grant.weapon, grant.skin) then
            local state = getState(xPlayer, string.upper(grant.weapon), true)
            local skin = ESX.GetWeaponSkin(grant.weapon, grant.skin)

            if skin then
                state.owned[grant.skin] = { lv = clamp(grant.level, 1, skin.maxLevel), tmp = itemName }
            end
        end
    end

    publish(xPlayer, true)
end)

AddEventHandler("playerDropped", function()
    signatures[source] = nil
    signatureLists[source] = nil
    reports[source] = nil
end)

AddStateBagChangeHandler(STATE_KEY, nil, function(bagName, _, value)
    local playerId = GetPlayerFromStateBagName(bagName)
    local expected = playerId ~= 0 and signatures[playerId]

    if not expected then
        return
    end

    local ok, got = pcall(table.concat, type(value) == "table" and value or {}, ",")

    if ok and got == expected then
        return
    end

    SetTimeout(0, function()
        if signatures[playerId] == expected then
            Player(playerId).state:set(STATE_KEY, signatureLists[playerId], true)
            Core.Flag(playerId, "statebag", STATE_KEY)
        end
    end)
end)

RegisterNetEvent("esx:weaponSkinReport", function(target, componentHash)
    local reporter = source

    if verify.Enabled == false or type(target) ~= "number" or type(componentHash) ~= "number" then
        return
    end

    if not Core.RateLimit(reporter, "skinReport", 3, 2000) then
        return
    end

    local xTarget = ESX.Players[target]
    local weaponName = ESX.GetWeaponCosmeticOwner(componentHash)

    if not ESX.Players[reporter] or not xTarget or not weaponName then
        return
    end

    local state = getState(xTarget, weaponName)
    local want = ESX.ResolveWeaponCosmetics(weaponName, state)

    if want[componentHash] then
        return
    end

    if target == reporter then
        return Core.Flag(target, "weaponskin_self", ("%s component %d"):format(weaponName, componentHash))
    end

    local reporterPed, targetPed = GetPlayerPed(reporter), GetPlayerPed(target)

    if reporterPed == 0 or targetPed == 0 or GetPlayerRoutingBucket(reporter) ~= GetPlayerRoutingBucket(target) then
        return
    end

    if #(GetEntityCoords(reporterPed) - GetEntityCoords(targetPed)) > (verify.MaxDistance or 80.0) then
        return
    end

    local now = os.time()
    local maxTargets = verify.MaxTargets or 5
    local witness = ESX.Players[reporter].identifier
    local history = reportHistory[witness]

    if not history or now - history.at > 600 then
        history = { at = now, count = 0, targets = {} }
        reportHistory[witness] = history
    end

    if not history.targets[target] then
        history.targets[target] = true
        history.count = history.count + 1

        if history.count == maxTargets + 1 then
            Core.Flag(reporter, "weaponskinReport", "reported the weapon skins of too many players")
        end
    end

    if history.count > maxTargets then
        return
    end

    local entry = reports[target]

    if not entry or now - entry.at > (verify.Window or 60) then
        entry = { at = now, witnesses = {}, count = 0 }
        reports[target] = entry
    end

    if entry.witnesses[witness] or (entry.notBefore and now < entry.notBefore) then
        return
    end

    entry.witnesses[witness] = true
    entry.count = entry.count + 1

    if entry.count < (verify.Witnesses or 2) then
        return
    end

    if not entry.resynced then
        entry.resynced = true
        entry.witnesses = {}
        entry.count = 0
        entry.at = now
        entry.notBefore = now + math.ceil((verify.Interval or 2000) * (verify.Strikes or 2) / 1000)
        xTarget.triggerEvent("esx:weaponCosmetics", weaponName, state or false)

        return publish(xTarget, true)
    end

    local witnesses = entry.count
    reports[target] = nil
    Core.Flag(target, "weaponskin", ("%s component %d, %d witnesses after a resync"):format(weaponName, componentHash, witnesses))

    if verify.Action == "kick" then
        if not (Core.IsBeingBanned and Core.IsBeingBanned(target)) then
            DropPlayer(tostring(target), TranslateCap("anticheat_kick"))
        end
    elseif verify.Action == "strip" then
        pcall(function()
            RemoveWeaponComponentFromPed(targetPed, joaat(weaponName), componentHash)
        end)

        xTarget.triggerEvent("esx:weaponCosmetics", weaponName, state or false)
    end
end)

CreateThread(function()
    while true do
        Wait(600000)

        local now = os.time()

        for witness, history in pairs(reportHistory) do
            if now - history.at > 600 then
                reportHistory[witness] = nil
            end
        end
    end
end)

local commands = settings.Commands or {}

local function listOwned(xPlayer, weaponName)
    local state = getState(xPlayer, weaponName)
    local names = {}

    if state then
        for skinName, owned in pairs(state.owned) do
            names[#names + 1] = ("%s (lv %d)"):format(skinName, owned.lv or 1)
        end
    end

    table.sort(names)

    return names
end

if commands.use then
    ESX.RegisterCommand(commands.use, "user", function(xPlayer, args, showError)
        local limit = Config.RateLimits and Config.RateLimits.weaponskin or {}

        if not xPlayer or not Core.RateLimit(xPlayer.source, "weaponskin", limit.burst or 2, limit.refill or 1000) then
            return
        end

        local cosmetics = ESX.GetWeaponCosmeticsFromHash(GetSelectedPedWeapon(GetPlayerPed(xPlayer.source)))

        if not cosmetics or not xPlayer.hasWeapon(cosmetics.name) then
            return showError(TranslateCap("weaponskin_noweapon"))
        end

        local weaponLabel = ESX.GetWeaponLabel(cosmetics.name)

        if not args.skin then
            local names = listOwned(xPlayer, cosmetics.name)

            if #names == 0 then
                return showError(TranslateCap("weaponskin_none", weaponLabel))
            end

            return xPlayer.showNotification(TranslateCap("weaponskin_list", weaponLabel, table.concat(names, ", ")))
        end

        local skinName = tostring(args.skin)

        if not setSkin(xPlayer, cosmetics.name, skinName) then
            return showError(TranslateCap("weaponskin_notowned", skinName))
        end

        if args.variant and skinName ~= "default" and not setVariant(xPlayer, cosmetics.name, skinName, tostring(args.variant)) then
            return showError(TranslateCap("weaponskin_variant_locked", tostring(args.variant)))
        end

        local skin = ESX.GetWeaponSkin(cosmetics.name, skinName)
        xPlayer.showNotification(TranslateCap("weaponskin_set", weaponLabel, skin and skin.label or TranslateCap("weaponskin_default")))
    end, false, {
        help = TranslateCap("command_weaponskin"),
        arguments = {
            { name = "skin", help = TranslateCap("command_weaponskin_skin"), type = "any" },
            { name = "variant", help = TranslateCap("command_weaponskin_variant"), type = "any" },
        },
    })
end

local function adminCommand(key, help, extra, handler)
    if not commands[key] then
        return
    end

    local arguments = {
        { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
    }

    for i = 1, #extra do
        arguments[#arguments + 1] = { name = extra[i], help = extra[i], type = "any" }
    end

    ESX.RegisterCommand(commands[key], "admin", function(_, args, showError)
        if not args.playerId or not handler(args.playerId, args) then
            showError(TranslateCap("weaponskin_command_failed"))
        end
    end, true, { help = TranslateCap(help), arguments = arguments })
end

adminCommand("give", "command_giveweaponskin", { "weapon", "skin", "level" }, function(target, args)
    return addSkin(target, args.weapon, args.skin, args.level)
end)

adminCommand("remove", "command_removeweaponskin", { "weapon", "skin" }, function(target, args)
    return removeSkin(target, args.weapon, args.skin)
end)

adminCommand("level", "command_setweaponskinlevel", { "weapon", "skin", "level" }, function(target, args)
    return setLevel(target, args.weapon, args.skin, args.level)
end)

adminCommand("variant", "command_unlockweaponskinvariant", { "weapon", "skin", "variant" }, function(target, args)
    return unlockVariant(target, args.weapon, args.skin, args.variant)
end)

adminCommand("upgrade", "command_setweaponupgrade", { "weapon", "track", "level" }, function(target, args)
    return type(args.weapon) == "string" and setUpgrade(target, args.weapon, args.track, args.level)
end)

adminCommand("roll", "command_rollweaponskin", { "pool" }, function(target, args)
    local result = roll(target, args.pool)

    if result then
        Console.staff("skins", "%s (id %s) got %s for %s (%s%s) from %s", target.name, target.source, result.skin, result.weapon, result.rarity, result.duplicate and ", had it already" or "", tostring(args.pool))
    end

    return result ~= nil
end)
