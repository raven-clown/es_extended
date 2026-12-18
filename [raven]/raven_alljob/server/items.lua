local ESX = exports.raven_core:getSharedObject()

local Items = {}
AllJobItems = Items

local cache = ESX.Items or {}
local lastSync = 0

local function sync()
    local ok, items = pcall(ESX.GetItems)
    if ok and type(items) == "table" and next(items) ~= nil then
        cache = items
    end
    lastSync = GetGameTimer()
end

AddEventHandler("esx:ready", sync)
AddEventHandler("esx:itemsRefreshed", sync)

if next(cache) == nil then
    sync()
end

function Items.info(name)
    if type(name) ~= "string" then
        return nil
    end
    if RavenStorage and RavenStorage.item then
        local item = RavenStorage.item(name)
        if item then
            return item
        end
    end
    local item = cache[name]
    if not item and GetGameTimer() - lastSync > 30000 then
        sync()
        item = cache[name]
    end
    return item
end

function Items.label(name)
    local item = Items.info(name)
    return item and item.label or name
end

return Items
