load_module("raven_lib/shared/domain/things.lua")
load_module("raven_vault/shared/domain/vault.lua")
load_module("raven_vault/shared/domain/owned.lua")

local Owned = OwnedRules

local function read(cfg)
    local said = {}
    local kind = Owned.read(cfg, function(text, ...)
        said[#said + 1] = text:format(...)
    end)
    return kind, said
end

test("a_vault_of_an_old_config_is_what_it_was", function()
    local kind, said = read({ capacity = 500, slots = nil })
    eq({ kind.automatic, kind.kept, kind.capacity, #said }, { true, false, 500, 0 })
    eq({ kind.slots, kind.create, kind.share, kind.levels }, {})
    eq(Owned.rights(kind, {}, "personal", { identifier = "a" }, nil), Owned.ALL)
end)

test("a_level_keeps_what_it_does_not_say", function()
    local kind = read({ capacity = 10, slots = 2, levels = { { capacity = 20 }, { slots = 5 }, { capacity = 0, slots = 0 } } })
    eq({ Owned.room(kind, 0) }, { 10, 2 })
    eq({ Owned.room(kind, 1) }, { 20, 2 })
    eq({ Owned.room(kind, 2) }, { 20, 5 })
    eq({ Owned.room(kind, 3) }, {})
    eq(Owned.level(kind, { level = 9 }), 3)
end)

test("levels_can_be_left_out_or_turned_off", function()
    eq(read({ capacity = 10, levels = false }).levels, nil)
    local kind = Owned.read({ capacity = 10, slots = 2, levels = { { capacity = 20 } } }, nil, true)
    eq(kind.levels, nil)
    eq(Owned.level(kind, { level = 1 }), 0)
    eq({ Owned.room(kind, 0) }, { 10, 2 })
end)

test("mistakes_in_the_config_are_named", function()
    local kind, said = read({ automatic = false, shared = true, share = {}, create = true, levels = { "big" } })
    eq({ kind.create, kind.share, kind.levels }, {})
    eq(#said, 4)
    kind, said = read({ share = { rights = { "put", "fly" }, default = { "put", "take" } } })
    eq({ kind.share.offer, kind.share.default, said }, { 1, 1, { "share rights: there is no right called fly" } })
    kind = read({ create = { price = { { item = "wood", count = 1.5 }, { item = "stone" } } } })
    eq({ #kind.create.price, kind.create.price.broken }, { 1, true })
end)

test("a_price_with_the_same_thing_twice_needs_both", function()
    local price = { { kind = "item", name = "wood", count = 2 }, { kind = "item", name = "wood", count = 3 } }
    eq(Owned.missing(price, function() return 4 end), price[2])
    eq(Owned.missing(price, function() return 5 end), nil)
end)

test("names_are_cleaned_and_measured_in_letters", function()
    local rules = { least = 2, most = 6, blocked = { "Admin" } }
    local thai = "\u{e15}\u{e39}\u{e49}\u{e40}\u{e0b}\u{e1f}"
    eq(Owned.name("  a \n b  ", rules), "a b")
    eq(Owned.name("<>~a", rules), nil)
    eq(Owned.name(thai, rules), thai)
    eq(Owned.name("\xff\xfe\xfd", rules), nil)
    eq(Owned.name("ADMIN", rules), nil)
    eq(Owned.name({}, rules), nil)
end)

test("a_list_from_the_net_is_checked_entry_by_entry", function()
    eq(Owned.wanted({ { 1, "bread" }, { 3, "WEAPON_BAT" }, { 1, "bread" } }, 10), { { kind = "items", name = "bread" }, { kind = "weapon", name = "WEAPON_BAT" } })
    for _, bad in ipairs({ { { 9, "bread" } }, { { 1, 5 } }, { "bread" }, { { 1, ("x"):rep(65) } }, { { 1.5, "bread" } }, { { "a", "bread" } } }) do
        eq(Owned.wanted(bad, 10), nil)
    end
    eq({ Owned.wanted("bread", 10), #Owned.wanted({ { 1, "a" }, { 1, "b" }, { 1, "c" } }, 2) }, { nil, 2 })
end)
