load_module("[core]/raven_admin/server/lib/ids.lua")
local Links = load_module("[core]/raven_admin/server/lib/links.lua")

local me = { license = "license:me", steam = "steam:1", discord = "discord:2", fivem = nil, ip = "ip:1.2.3.4" }

test("accounts_that_share_an_identifier_are_listed_with_what_they_share", function()
    local peers = {
        { license = "license:a", name = "A", steam = "steam:1", discord = "discord:2", last_seen = 10 },
        { license = "license:b", name = "B", steam = "steam:9", discord = "discord:2", last_seen = 20 },
        { license = "license:me", name = "Me", steam = "steam:1" },
    }
    local out = Links.collect(me, peers, {}, {})
    eq(#out, 2)
    eq(out[1].license, "license:a")
    eq(out[1].shared, { "steam", "discord" })
    eq(out[2].license, "license:b")
    eq(out[2].shared, { "discord" })
end)

test("hardware_ids_count_and_merge_into_the_same_account", function()
    local peers = { { license = "license:a", name = "A", steam = "steam:1", last_seen = 5 } }
    local hw = { { license = "license:a", n = 3 }, { license = "license:c", n = 1 } }
    local names = { ["license:c"] = { name = "C", last_seen = 50 } }
    local out = Links.collect(me, peers, hw, names)
    eq(#out, 2)
    eq(out[1].license, "license:a")
    eq(out[1].shared, { "steam", "hwid" })
    eq(out[1].hwid, 3)
    eq(out[2].license, "license:c")
    eq(out[2].name, "C")
    eq(out[2].shared, { "hwid" })
end)

test("ip_counts_only_when_asked", function()
    local peers = { { license = "license:d", name = "D", ip = "ip:1.2.3.4", last_seen = 1 } }
    eq(#Links.collect(me, peers, {}, {}), 0)
    local out = Links.collect(me, peers, {}, {}, true)
    eq(out[1].shared, { "ip" })
end)

test("more_shared_ranks_first_then_most_recent", function()
    local peers = {
        { license = "license:x", name = "X", discord = "discord:2", last_seen = 99 },
        { license = "license:y", name = "Y", discord = "discord:2", steam = "steam:1", last_seen = 1 },
        { license = "license:z", name = "Z", discord = "discord:2", last_seen = 100 },
    }
    local out = Links.collect(me, peers, {}, {})
    eq(out[1].license, "license:y")
    eq(out[2].license, "license:z")
    eq(out[3].license, "license:x")
end)

test("names_are_folded_newest_first_per_kind", function()
    local rows = {
        { kind = "name", name = "Old", first_seen = 1, last_seen = 5 },
        { kind = "char", name = "John Doe", first_seen = 2, last_seen = 9 },
        { kind = "name", name = "New", first_seen = 6, last_seen = 10 },
    }
    local out = Links.names(rows)
    eq(out.name[1].name, "New")
    eq(out.name[2].name, "Old")
    eq(out.char[1].name, "John Doe")
end)
