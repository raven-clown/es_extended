local KVP_VERSION <const> = "esx:items:version"
local KVP_DATA <const> = "esx:items:data"
local RETRY <const> = 10000

local catalog, version = nil, nil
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

local function fromCache(target)
    if GetResourceKvpString(KVP_VERSION) ~= target then
        return false
    end

    local ok, data = pcall(json.decode, GetResourceKvpString(KVP_DATA) or "")

    if not ok or type(data) ~= "table" then
        return false
    end

    local hashed, version = pcall(ESX.CatalogVersion, data)

    if not hashed or version ~= target then
        return false
    end

    catalog, version = data, target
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

ESX.SecureNetEvent("esx:itemCatalog", function(newVersion, data)
    if type(newVersion) ~= "string" or type(data) ~= "table" then
        return
    end

    catalog, version, requestedAt = data, newVersion, nil

    if spread == "due" then
        spread = nil
    end

    SetResourceKvp(KVP_DATA, json.encode(data))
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
    local def = catalog and catalog[name]

    if def then
        return def[1], def[2], def[3]
    end
end)

exports("GetItemCatalog", function(known)
    if known ~= nil and known == version then
        return nil, version
    end

    return catalog, version
end)
