local floor <const> = math.floor

local function effectiveLimit(name, dbLimit)
    local override = Config.ItemLimits and Config.ItemLimits[name]
    local limit = (type(override) == "number" and override == override) and override or tonumber(dbLimit)

    if not limit or limit ~= limit or limit < 0 then
        return -1
    end

    return floor(limit)
end

local function updateOnline(items)
    for _, xPlayer in pairs(ESX.Players or {}) do
        local weight = 0

        for name, owned in pairs(xPlayer.inventory or {}) do
            local item = items[name]

            if item then
                owned.label, owned.weight, owned.limit = item.label, item.weight, item.limit
            end

            weight = weight + (owned.weight or 0) * (owned.count or 0)
        end

        xPlayer.weight = weight
    end
end

return function()
    local rows = MySQL.query.await("SELECT name, label, weight, `limit` FROM items")
    local items = {}

    for i = 1, #rows do
        local row = rows[i]
        items[row.name] = {
            name = row.name,
            label = row.label,
            weight = row.weight,
            limit = effectiveLimit(row.name, row.limit),
        }
    end

    ESX.Items = items
    updateOnline(items)

    local catalog = ESX.CompactCatalog(items)
    Core.ItemCatalog = catalog
    Core.ItemCatalogVersion = ESX.CatalogVersion(catalog)
    GlobalState["esx:items"] = Core.ItemCatalogVersion
    GlobalState.Items = nil

    TriggerEvent("esx:itemsRefreshed")

    return #rows
end
