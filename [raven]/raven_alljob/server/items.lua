local Items = {}
AllJobItems = Items

local cache = {}
local lastSync = -math.huge

local function sync()
    local ok, items = pcall(Config.FrameworkItems)
    if ok and type(items) == "table" and next(items) ~= nil then
        cache = items
    end
    lastSync = GetGameTimer()
end

AddEventHandler(Config.EventRoute.ready, sync)
AddEventHandler(Config.EventRoute.itemsRefreshed, sync)

sync()

function Items.info(name)
    if type(name) ~= "string" then
        return nil
    end
    local item = cache[name]
    if not item and GetGameTimer() - lastSync > 30000 then
        sync()
        item = cache[name]
    end
    return item
end

return Items
