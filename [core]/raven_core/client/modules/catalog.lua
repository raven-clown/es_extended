local KVP_VERSION <const> = "esx:items:version"
local KVP_DATA <const> = "esx:items:data"
local KVP_USES <const> = "esx:items:uses"
local RETRY <const> = 10000

local catalog, uses, version = nil, nil, nil
local requestedAt = nil
local spread = nil

local function spreadDelay()
    local ms = tonumber(Config.CatalogRefreshSpread) or 15000

    if not (ms >= 1) then
        return 0
    end

    return math.random(0, math.floor(math.min(ms, 3600000)) - 1)
end

local function wanted()
    return GlobalState["esx:items"]
end

local function hold(newVersion, data, rules)
    local pages = uses and next(uses) or rules and next(rules)
    catalog, uses, version = rules and ItemUses.expand(data, rules) or data, rules, newVersion

    if pages then
        TriggerEvent("esx:itemPieces")
    end
end

local function fromCache(target)
    if GetResourceKvpString(KVP_VERSION) ~= target then
        return false
    end

    local ok, data = pcall(json.decode, GetResourceKvpString(KVP_DATA) or "")

    if not ok or type(data) ~= "table" then
        return false
    end

    local stored = GetResourceKvpString(KVP_USES)
    local read, rules = pcall(json.decode, stored or "null")
    rules = read and type(rules) == "table" and rules or nil

    local hashed, found = pcall(ESX.CatalogVersion, data, rules)

    if not hashed or found ~= target then
        return false
    end

    hold(target, data, rules)
    return true
end

local function relabel()
    local inventory = ESX.PlayerData.inventory

    if catalog and inventory and ESX.RelabelInventory(inventory, catalog) then
        ESX.SetPlayerData("inventory", inventory)
    end
end

local function sync()
    local target = wanted()

    if not target or target == version then
        if spread == "due" then
            spread = nil
        end

        return
    end

    if fromCache(target) then
        return relabel()
    end

    if catalog and spread ~= "due" then
        if spread == "waiting" then
            return
        end

        local delay = spreadDelay()

        if delay > 0 then
            spread = "waiting"
            SetTimeout(delay, function()
                spread = "due"
                sync()
            end)
            return
        end
    end

    local now = GetGameTimer()

    if requestedAt and now - requestedAt < RETRY then
        return
    end

    requestedAt = now
    TriggerServerEvent("esx:itemCatalog", version)
end

ESX.SecureNetEvent("esx:itemCatalog", function(newVersion, data, rules)
    if type(newVersion) ~= "string" or type(data) ~= "table" then
        return
    end

    rules = type(rules) == "table" and rules or nil
    requestedAt = nil
    hold(newVersion, data, rules)

    if spread == "due" then
        spread = nil
    end

    SetResourceKvp(KVP_DATA, json.encode(data))
    SetResourceKvp(KVP_USES, json.encode(rules or {}))
    SetResourceKvp(KVP_VERSION, newVersion)
    relabel()
end)

AddStateBagChangeHandler("esx:items", "global", function()
    SetTimeout(0, sync)
end)

CreateThread(function()
    while not wanted() do
        Wait(250)
    end

    sync()

    while true do
        Wait(RETRY)

        if version ~= wanted() then
            sync()
        end
    end
end)

---@return table? catalog name -> { label, weight, limit }
function Core.ItemCatalog()
    return catalog
end

---@param timeout number ms
---@return boolean ready
function Core.AwaitItemCatalog(timeout)
    local deadline = GetGameTimer() + timeout

    while version ~= wanted() and GetGameTimer() < deadline do
        sync()

        if spread == "waiting" then
            break
        end

        Wait(50)
    end

    return catalog ~= nil
end

exports("GetItemInfo", function(name)
    local def = ESX.ItemDef(catalog, name)

    if def then
        return def[1], def[2], def[3], def[4]
    end
end)

local pieces, piecesOf

--@ Items with a number of uses, by every name they can have: { base, tier, left, max, state, pictures }. The main name stands for a new one
---@param known string? the version from last time, nothing is sent when it is still that one
---@return table<string, table>? pieces, string? version
exports("GetItemPieces", function(known)
    if known ~= nil and known == version then
        return nil, version
    end

    if piecesOf ~= version then
        pieces, piecesOf = ItemUses.pieces(uses or {}), version
    end

    return pieces, version
end)

---@param name string
---@return table<string, table>? works refill, repair and upgrade as { price, left, max }
exports("GetItemWorks", function(name)
    local base, tier, left = ItemUses.parse(name)
    local family = base and uses and uses[base]

    return family and ItemUses.widest(family, tier) and ItemUses.works(family, tier, left) or nil
end)

exports("GetItemCatalog", function(known)
    if known ~= nil and known == version then
        return nil, version
    end

    return catalog, version
end)
