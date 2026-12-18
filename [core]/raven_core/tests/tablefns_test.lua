ESX = {}

load_module("raven_core/shared/modules/table.lua")

local contains = ESX.Table.TableContains

test("tablecontains: value present", function()
    eq(contains({ 1, 2, 3 }, 2), true)
end)

test("tablecontains: value missing", function()
    eq(contains({ 1, 2, 3 }, 4), false)
end)

test("tablecontains: checks values not keys", function()
    eq(contains({ a = "x" }, "x"), true)
    eq(contains({ a = "x" }, "a"), false)
end)

test("tablecontains: tables sharing a value", function()
    eq(contains({ 1, 2 }, { 3, 2 }), true)
end)

test("tablecontains: tables sharing nothing", function()
    eq(contains({ 1, 2 }, { 3, 4 }), false)
end)

test("tablecontains: empty haystack", function()
    eq(contains({}, 1), false)
    eq(contains({}, { 1 }), false)
end)

test("tablecontains: empty needle table", function()
    eq(contains({ 1 }, {}), false)
end)

test("tablecontains: nested tables recurse", function()
    eq(contains({ { 5, 6 } }, { 6 }), true)
    eq(contains({ { 5, 6 } }, { 7 }), false)
end)

local function collect(iter)
    local keys, values = {}, {}
    for k, v in iter do
        keys[#keys + 1] = k
        values[#values + 1] = v
    end
    return keys, values
end

test("tablesort: string keys ascending", function()
    local keys, values = collect(ESX.Table.Sort({ b = 2, a = 1, c = 3 }))
    eq(keys, { "a", "b", "c" })
    eq(values, { 1, 2, 3 })
end)

test("tablesort: custom order gets table and keys", function()
    local keys = collect(ESX.Table.Sort({ b = 2, a = 1, c = 3 }, function(t, a, b) return t[a] > t[b] end))
    eq(keys, { "c", "b", "a" })
end)

test("tablesort: empty table yields nothing", function()
    local keys = collect(ESX.Table.Sort({}))
    eq(#keys, 0)
end)

test("tablesort: numeric keys ascending", function()
    local keys = collect(ESX.Table.Sort({ [10] = "x", [2] = "y", [7] = "z" }))
    eq(keys, { 2, 7, 10 })
end)

test("tablesort: values are read live", function()
    local t = { a = 1, b = 2 }
    local iter = ESX.Table.Sort(t)
    t.b = 20
    local _, values = collect(iter)
    eq(values, { 1, 20 })
end)

test("tablesort: a false key ends iteration", function()
    local keys = collect(ESX.Table.Sort({ [false] = 1, [true] = 2 }, function(_, a) return a == false end))
    eq(#keys, 0)
end)

test("tablesort: mixed key types error without order", function()
    eq(pcall(ESX.Table.Sort, { 1, a = 2 }), false)
end)
