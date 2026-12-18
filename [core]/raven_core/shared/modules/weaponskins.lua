local settings = Config.WeaponSkins or {}
local enabled <const> = settings.Enabled ~= false and type(settings.Weapons) == "table"
local index = {}
local indexByHash = {}
local managedComponents = {}

local function toHash(value)
    return type(value) == "string" and joaat(value) or value
end

local function normalize(entry, weapon, weaponName)
    entry.component = toHash(entry.component)

    if entry.component then
        weapon.managed[entry.component] = true
    end

    if entry.parts then
        for i = 1, #entry.parts do
            entry.parts[i] = toHash(entry.parts[i])
            weapon.managed[entry.parts[i]] = true
        end
    end

    if entry.effect then
        local anchor = entry.component or (entry.parts and entry.parts[1])
        local effect = settings.Effects and settings.Effects[entry.effect]

        if anchor and effect then
            weapon.effects[anchor] = effect
        else
            ESX.Trace('warn', ("Weapon skin effect ^5%s^7 on ^5%s^7 needs a component and an entry in Effects"):format(tostring(entry.effect), weaponName), true)
        end
    end
end

local function normalizeVariants(variants, weapon, weaponName)
    if variants then
        for _, variant in pairs(variants) do
            normalize(variant, weapon, weaponName)
        end
    end
end

if enabled then
    for weaponName, source in pairs(settings.Weapons) do
        local weapon = {
            name = weaponName,
            hash = joaat(weaponName),
            skins = source.skins or {},
            upgrades = source.upgrades or {},
            managed = {},
            effects = {},
        }

        for _, skin in pairs(weapon.skins) do
            normalize(skin, weapon, weaponName)
            normalizeVariants(skin.variants, weapon, weaponName)

            local highest = 1

            if skin.levels then
                for level, entry in pairs(skin.levels) do
                    normalize(entry, weapon, weaponName)
                    normalizeVariants(entry.variants, weapon, weaponName)
                    highest = math.max(highest, level)
                end
            end

            skin.maxLevel = skin.maxLevel or highest
        end

        for _, track in pairs(weapon.upgrades) do
            track.levels = track.levels or {}
            track.maxLevel = 0

            for level, entry in pairs(track.levels) do
                normalize(entry, weapon, weaponName)
                track.maxLevel = math.max(track.maxLevel, level)
            end
        end

        weapon.managedList = {}
        for hash in pairs(weapon.managed) do
            weapon.managedList[#weapon.managedList + 1] = hash
            managedComponents[hash] = weaponName
        end
        table.sort(weapon.managedList)

        weapon.hasEffects = next(weapon.effects) ~= nil

        index[weaponName] = weapon
        indexByHash[weapon.hash] = weapon
        indexByHash[weapon.hash & 0xFFFFFFFF] = weapon
    end
end

local function addParts(want, entry)
    if entry and entry.parts then
        for i = 1, #entry.parts do
            want[entry.parts[i]] = true
        end
    end
end

local function levelEntry(skin, level)
    if not skin.levels then
        return nil
    end

    for i = math.min(tonumber(level) or 1, skin.maxLevel), 2, -1 do
        if skin.levels[i] then
            return skin.levels[i]
        end
    end

    return nil
end

---@param weaponName string
---@return table? cosmetics index of the weapon (skins, upgrades, managed components, effects)
function ESX.GetWeaponCosmetics(weaponName)
    return type(weaponName) == "string" and index[string.upper(weaponName)] or nil
end

---@param weaponHash number
---@return table?
function ESX.GetWeaponCosmeticsFromHash(weaponHash)
    return indexByHash[weaponHash]
end

---@param weaponName string
---@param skinName string
---@return table?
function ESX.GetWeaponSkin(weaponName, skinName)
    local weapon = ESX.GetWeaponCosmetics(weaponName)

    return weapon and weapon.skins[skinName] or nil
end

---@param weaponName string
---@return table?
function ESX.GetWeaponSkins(weaponName)
    local weapon = ESX.GetWeaponCosmetics(weaponName)

    return weapon and weapon.skins or nil
end

---@param weaponName string
---@param track? string
---@return table?
function ESX.GetWeaponUpgrades(weaponName, track)
    local weapon = ESX.GetWeaponCosmetics(weaponName)

    if not weapon then
        return nil
    end

    if track then
        return weapon.upgrades[track]
    end

    return weapon.upgrades
end

---@param rarity string
---@return table?
function ESX.GetWeaponSkinRarity(rarity)
    return settings.Rarities and settings.Rarities[rarity] or nil
end

---@param componentHash number
---@return string? weaponName the component belongs to when it is a managed skin or upgrade component
function ESX.GetWeaponCosmeticOwner(componentHash)
    return managedComponents[componentHash]
end

---@param weaponName string
---@param state? table per weapon cosmetic state { skin, owned = { [skin] = { lv, var, vars } }, up = { [track] = level } }
---@return table? want set of component hashes that should be on the weapon
---@return number? tint
function ESX.ResolveWeaponCosmetics(weaponName, state)
    local weapon = index[weaponName]

    if not weapon then
        return nil
    end

    local want, tint = {}, nil

    if type(state) ~= "table" then
        return want, tint
    end

    local skin = state.skin and weapon.skins[state.skin]
    local owned = skin and type(state.owned) == "table" and state.owned[state.skin]

    if skin and type(owned) == "table" then
        local variantName = owned.var or skin.defaultVariant
        local variant = skin.variants and variantName and skin.variants[variantName]
        local level = levelEntry(skin, owned.lv)
        local levelVariant = level and level.variants and variantName and level.variants[variantName]
        local main = (levelVariant and levelVariant.component) or (level and level.component) or (variant and variant.component) or skin.component

        if main then
            want[main] = true
        end

        addParts(want, skin)
        addParts(want, variant)
        addParts(want, level)
        addParts(want, levelVariant)

        tint = (levelVariant and levelVariant.tint) or (level and level.tint) or (variant and variant.tint) or skin.tint
    end

    if type(state.up) == "table" then
        for trackName, level in pairs(state.up) do
            local track = weapon.upgrades[trackName]
            local entry = track and track.levels[level]

            if entry then
                if entry.component then
                    want[entry.component] = true
                end

                addParts(want, entry)
            end
        end
    end

    return want, tint
end
