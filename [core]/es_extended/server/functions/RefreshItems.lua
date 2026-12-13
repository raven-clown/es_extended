return function()
    local rows = MySQL.query.await("SELECT name, label, weight, `limit` FROM items")
    local items = {}

    for i = 1, #rows do
        local row = rows[i]
        items[row.name] = {
            name = row.name,
            label = row.label,
            weight = row.weight,
            limit = row.limit,
        }
    end

    ESX.Items = items

    local catalog = ESX.CompactCatalog(items)
    Core.ItemCatalog = catalog
    Core.ItemCatalogVersion = ESX.CatalogVersion(catalog)
    GlobalState["esx:items"] = Core.ItemCatalogVersion
    GlobalState.Items = nil

    return #rows
end
