load_module("raven_lib/shared/domain/row.lua")

local ROW <const> = RavenRow.new({ "plate", "state", "free", "fuel" }, { state = { "here", "out" } })

test("a_row_travels_without_field_names", function()
    eq(ROW.pack({ plate = "ABC", state = "out", free = false, fuel = 40 }), { "ABC", 2, false, 40 })
end)

test("a_row_with_gaps_reads_back_the_same", function()
    local entry = { plate = "ABC", fuel = 40 }
    eq(ROW.unpack(ROW.pack(entry)), entry)
    eq(ROW.unpackAll(ROW.packAll({ entry, { state = "here", free = true } })), { entry, { state = "here", free = true } })
end)

test("an_unknown_word_and_an_unknown_field_are_safe", function()
    eq(ROW.unpack(ROW.pack({ state = "lost", secret = 1 })), { state = "lost" })
    eq(ROW.unpack({ [9] = "x", [1] = "ABC" }), { plate = "ABC" })
    eq(ROW.unpackAll(nil), {})
end)
