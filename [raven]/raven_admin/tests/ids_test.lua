local Ids = load_module("raven_admin/server/lib/ids.lua")

local OPTS = { TokenMatch = 2, BanIp = false }

test("identifiers_are_split_by_kind_and_unknown_kinds_dropped", function()
    local ids = Ids.parse({ "license:aa", "license2:bb", "steam:110000100000001", "discord:123", "fivem:9", "xbl:1", "live:2", "ip:1.2.3.4", "weird:x", 5 })
    eq(ids.license, "license:aa")
    eq(ids.license2, "license2:bb")
    eq(ids.steam, "steam:110000100000001")
    eq(ids.ip, "ip:1.2.3.4")
    eq(ids.weird, nil)
end)

test("lookup_values_skip_ip_unless_ip_bans_are_on_and_prefix_tokens", function()
    local ids = Ids.parse({ "license:aa", "ip:1.2.3.4" })
    local v = Ids.values(ids, { "3:abc", "4:def" }, OPTS)
    eq(v, { { "license", "license:aa" }, { "token", "token:3:abc" }, { "token", "token:4:def" } })
    local w = Ids.values(ids, {}, { TokenMatch = 2, BanIp = true })
    eq(w, { { "license", "license:aa" }, { "ip", "ip:1.2.3.4" } })
end)

test("one_strong_identifier_matches_a_ban", function()
    local ban, strong = Ids.decide({ { ban_id = 4, kind = "discord", value = "discord:1" } }, OPTS)
    eq(ban, 4)
    eq(strong, true)
end)

test("every_ban_that_matches_is_named_the_best_first", function()
    local list = Ids.matches({
        { ban_id = 20, kind = "license", value = "license:a" },
        { ban_id = 10, kind = "license", value = "license:a" },
        { ban_id = 30, kind = "license", value = "license:a" },
        { ban_id = 30, kind = "discord", value = "discord:1" },
        { ban_id = 40, kind = "token", value = "token:1:a" },
    }, OPTS)
    eq({ #list, list[1].id, list[2].id, list[3].id }, { 3, 30, 10, 20 })
end)

test("one_token_alone_does_not_match_but_two_do", function()
    eq(Ids.decide({ { ban_id = 4, kind = "token", value = "token:3:a" } }, OPTS), nil)
    local ban = Ids.decide({
        { ban_id = 4, kind = "token", value = "token:3:a" },
        { ban_id = 4, kind = "token", value = "token:4:b" },
    }, OPTS)
    eq(ban, 4)
end)

test("a_hardware_match_blocks_the_machine_but_never_links_the_new_account", function()
    local ban, link = Ids.decide({
        { ban_id = 4, kind = "token", value = "token:3:a" },
        { ban_id = 4, kind = "token", value = "token:4:b" },
        { ban_id = 4, kind = "token", value = "token:5:c" },
    }, OPTS)
    eq(ban, 4)
    eq(link, false)
    local _, linked = Ids.decide({
        { ban_id = 4, kind = "token", value = "token:3:a" },
        { ban_id = 4, kind = "discord", value = "discord:1" },
    }, OPTS)
    eq(linked, true)
end)

test("tokens_from_two_different_bans_do_not_add_up", function()
    eq(Ids.decide({
        { ban_id = 4, kind = "token", value = "token:3:a" },
        { ban_id = 5, kind = "token", value = "token:4:b" },
    }, OPTS), nil)
end)

test("ip_matches_only_when_ip_bans_are_on_and_never_counts_as_strong", function()
    local rows = { { ban_id = 7, kind = "ip", value = "ip:1.2.3.4" } }
    eq(Ids.decide(rows, OPTS), nil)
    local ban, strong = Ids.decide(rows, { TokenMatch = 2, BanIp = true })
    eq(ban, 7)
    eq(strong, false)
end)

test("the_ban_with_the_most_evidence_wins_then_the_oldest", function()
    eq(Ids.decide({
        { ban_id = 9, kind = "steam", value = "steam:1" },
        { ban_id = 3, kind = "discord", value = "discord:1" },
        { ban_id = 9, kind = "license", value = "license:1" },
    }, OPTS), 9)
    eq(Ids.decide({
        { ban_id = 9, kind = "steam", value = "steam:1" },
        { ban_id = 3, kind = "discord", value = "discord:1" },
    }, OPTS), 3)
end)

test("linking_adds_only_values_the_ban_does_not_have", function()
    local values = { { "license", "license:new" }, { "discord", "discord:1" }, { "token", "token:3:a" } }
    local add = Ids.missing({ ["discord:1"] = true }, values)
    eq(add, { { "license", "license:new" }, { "token", "token:3:a" } })
end)
