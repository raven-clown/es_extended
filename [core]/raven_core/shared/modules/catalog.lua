---@param items table<string, { label: string, weight: number, limit: number? }>
---@return table<string, table> catalog name -> { label, weight, limit }
function ESX.CompactCatalog(items)
    local out = {}

    for name, item in pairs(items) do
        --@ The pieces of an item with uses are made again on the client, from the rules in itemuses.lua
        if not item.base then
            out[name] = { item.label, item.weight, item.limit }
        end
    end

    return out
end

local function text(v)
    if type(v) == "number" then
        local whole = math.tointeger(v)
        return whole and ("%d"):format(whole) or ("%.14g"):format(v)
    end

    return tostring(v)
end

---@param catalog table<string, table> from ESX.CompactCatalog
---@param uses table<string, table>? the items with uses
---@return string version 8 hex digits, the same for the same catalog on every machine and after a JSON round trip
function ESX.CatalogVersion(catalog, uses)
    local names = {}

    for name in pairs(catalog) do
        names[#names + 1] = name
    end

    table.sort(names)

    local hash = 2166136261
    local byte = string.byte

    for i = 1, #names do
        local name = names[i]
        local entry = catalog[name]
        local line = ("%s\31%s\31%s\31%s\n"):format(name, text(entry[1]), text(entry[2]), text(entry[3]))

        for j = 1, #line do
            hash = ((hash ~ byte(line, j)) * 16777619) & 0xffffffff
        end
    end

    if uses and next(uses) then
        local line = ItemUses.text(uses)

        for j = 1, #line do
            hash = ((hash ~ byte(line, j)) * 16777619) & 0xffffffff
        end
    end

    return ("%08x"):format(hash)
end

--@ Something the list does not have yet, for example while the new one is on its way, still gets the name of its item
---@param catalog table<string, table>?
---@param name string
---@return table? def { label, weight, limit, base }
function ESX.ItemDef(catalog, name)
    local def = catalog and catalog[name]

    if def or not catalog or not ItemUses then
        return def
    end

    local base = ItemUses.parse(name)
    local main = base and catalog[base]

    return main and { main[1], main[2], main[3], base }
end

---@param counts table<string, number> name -> count, as the server sends it at login
---@param catalog table<string, table>? from ESX.CompactCatalog
---@return table[] inventory the same entries xPlayer.getInventory() returns
function ESX.ExpandInventory(counts, catalog)
    local inventory, n = {}, 0
    catalog = catalog or {}

    for name, count in pairs(counts or {}) do
        if type(name) == "string" and type(count) == "number" and count > 0 then
            local def = ESX.ItemDef(catalog, name)
            n = n + 1
            inventory[n] = {
                name = name,
                count = count,
                label = def and def[1] or name,
                weight = def and def[2] or 0,
                limit = def and def[3] or nil,
                base = def and def[4] or nil,
            }
        end
    end

    return inventory
end

---@param inventory table[] entries from ESX.ExpandInventory
---@param catalog table<string, table>
---@return boolean changed
function ESX.RelabelInventory(inventory, catalog)
    local changed = false

    for i = 1, #(inventory or {}) do
        local entry = inventory[i]
        local def = catalog[entry.name]

        if def and (entry.label ~= def[1] or entry.weight ~= def[2] or entry.limit ~= def[3] or entry.base ~= def[4]) then
            entry.label, entry.weight, entry.limit, entry.base = def[1], def[2], def[3], def[4]
            changed = true
        end
    end

    return changed
end
