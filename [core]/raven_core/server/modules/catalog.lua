local CATALOG_BPS <const> = 100000
local REQUEST_GAP <const> = 8000

local lastRequest = {}

RegisterNetEvent("esx:itemCatalog", function(known)
    local playerId = source
    local now = GetGameTimer()

    if not Core.ItemCatalog or (lastRequest[playerId] and now - lastRequest[playerId] < REQUEST_GAP) then
        return
    end

    lastRequest[playerId] = now

    if known == Core.ItemCatalogVersion then
        return
    end

    TriggerLatentClientEvent("esx:itemCatalog", playerId, CATALOG_BPS, Core.ItemCatalogVersion, Core.ItemCatalog, Core.ItemCatalogUses)
end)

AddEventHandler("playerDropped", function()
    lastRequest[source] = nil
end)
