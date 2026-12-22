load_module("raven_lib/shared/domain/notice.lua")

local TEXTS <const> = {
    b_two = "Two %s and %d",
    a = "One",
    ["b2"] = "Digit",
    bb = "Bee",
    UI = { title = "skipped" },
}

test("a_message_is_one_number_and_reads_back", function()
    local server, client = RavenNotice.new(TEXTS), RavenNotice.new(TEXTS)
    local code = server.pack("a", "error")
    eq(math.type(code), "integer")
    eq({ client.read(code) }, { "One", "error", "a" })
    eq({ client.read(server.pack("b_two", "success", "x", 3)) }, { "Two x and 3", "success", "b_two" })
    eq({ client.read(server.pack("bb")) }, { "Bee", "info", "bb" })
end)

test("numbers_follow_byte_order_on_every_machine", function()
    local n = RavenNotice.new(TEXTS)
    eq({ n.key(1), n.key(2), n.key(3), n.key(4), n.key(5) }, { "a", "b2", "b_two", "bb" })
    eq(n.id("bb"), 4)
    eq(n.id("UI"), nil)
end)

test("text_that_is_not_in_the_locale_is_sent_as_it_is", function()
    local n = RavenNotice.new(TEXTS)
    eq({ n.pack("My own text", "error") }, { "My own text", 2 })
    eq({ n.read(n.pack("My own text", "error")) }, { "My own text", "error" })
end)

test("a_missing_value_or_an_unknown_number_does_not_error", function()
    local n = RavenNotice.new(TEXTS)
    eq({ n.read(n.pack("b_two", "info", "x")) }, { "Two %s and %d", "info", "b_two" })
    eq({ n.read(4000) }, { nil, "info" })
end)

test("the_client_can_turn_a_name_into_a_label", function()
    local n = RavenNotice.new(TEXTS, function(value)
        return value == "work_stone" and "Stone" or value
    end)
    eq({ n.read(n.pack("b_two", "info", "work_stone", 2)) }, { "Two Stone and 2", "info", "b_two" })
end)
