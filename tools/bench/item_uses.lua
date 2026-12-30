--@ What items with a number of uses add to the item list: what goes over the network, how long the client needs to fill it out, what it keeps
load_module("raven_core/shared/modules/itemuses.lua")

local clock = os.clock

local function encode(value)
    if type(value) == "table" then
        local parts = {}
        if #value > 0 then
            for i, entry in ipairs(value) do parts[i] = encode(entry) end
            return "[" .. table.concat(parts, ",") .. "]"
        end
        for key, entry in pairs(value) do parts[#parts + 1] = ("%q:%s"):format(key, encode(entry)) end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return type(value) == "string" and ("%q"):format(value) or tostring(value)
end

local function kept(make)
    collectgarbage() collectgarbage()
    local before = collectgarbage("count")
    local value = make()
    collectgarbage() collectgarbage()
    return value, collectgarbage("count") - before
end

local catalog = {}
for i = 1, 600 do
    catalog["mat_thing_" .. i] = { "Thing number " .. i, 1, -1 }
end

for _, case in ipairs({ { 0, 0 }, { 10, 10 }, { 20, 16 }, { 40, 20 }, { 10, 100 } }) do
    local config = {}
    for i = 1, case[1] do
        config["mat_thing_" .. i] = {
            uses = case[2], carry = 1, images = { low = "worn_" .. i, empty = "empty_" .. i }, refill = { price = { { item = "food_water", count = 1 } } },
            upgrades = { { uses = case[2], label = "Better thing " .. i, price = { { account = "money", count = 2500 } } } },
        }
    end
    local families = ItemUses.read(config, function() end)
    local names = 0
    for _, family in pairs(families) do
        ItemUses.each(family, function() names = names + 1 end)
    end
    local at = clock()
    for _ = 1, 20 do ItemUses.expand(catalog, families) end
    local expand = (clock() - at) / 20 * 1000
    local list, listKept = kept(function() return ItemUses.expand(catalog, families) end)
    local _, pageKept = kept(function() return ItemUses.pieces(families) end)
    print(("%2d items with %3d uses and an upgrade = %4d names: list %.1f KB, rule %.1f KB, every name instead %.1f KB, %.2f ms to fill out, %.0f KB kept, %.0f KB more for pages"):format(
        case[1], case[2], names, #encode(catalog) / 1024, #encode(families) / 1024, (#encode(list) - #encode(catalog)) / 1024, expand, listKept, pageKept))
end
