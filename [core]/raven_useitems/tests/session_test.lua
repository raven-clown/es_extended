local Session = load_module("[core]/raven_useitems/server/session.lua")

local items = { i_repair = { duration = 10000 }, card = { duration = 0 } }

test("request_needs_a_string_name_and_positive_integer_token", function()
    local def, token = Session.request(items, "i_repair", 3)
    eq(def, items.i_repair)
    eq(token, 3)
    eq({ Session.request(items, "nope", 3) }, { nil, 3 })
    eq(Session.request(items, 5, 3), nil)
    eq(Session.request(items, "i_repair", 0), nil)
    eq(Session.request(items, "i_repair", 1.5), nil)
    eq(Session.request(items, "i_repair", "x"), nil)
end)

test("one_use_at_a_time_per_player", function()
    local store = {}
    local s = Session.open(store, 1, "i_repair", items.i_repair, 1, 0, { target = 77 })
    eq(s.duration, 10000)
    eq(s.target, 77)
    eq({ Session.open(store, 1, "card", items.card, 2, 5) }, { nil, "busy" })
    eq(Session.open(store, 2, "card", items.card, 1, 5).duration, 0)
end)

test("an_abandoned_use_does_not_block_the_next_one", function()
    local store = {}
    Session.open(store, 1, "i_repair", items.i_repair, 1, 0)
    eq({ Session.open(store, 1, "card", items.card, 2, 15000, nil, 10000) }, { nil, "busy" })
    eq(Session.open(store, 1, "card", items.card, 2, 20001, nil, 10000).token, 2)
end)

test("busy_is_known_before_any_expensive_check", function()
    local store = {}
    eq(Session.busy(store, 1, 0, 10000), false)
    Session.open(store, 1, "i_repair", items.i_repair, 1, 0)
    eq(Session.busy(store, 1, 5000, 10000), true)
    eq(Session.busy(store, 1, 20001, 10000), false)
    eq(Session.busy(store, 2, 5000, 10000), false)
end)

test("ids_keeps_positive_unique_integers_up_to_max", function()
    eq(Session.ids({ 4, 4, 2, -1, "x", 1.5, 9 }, 8), { 4, 2, 9 })
    eq(Session.ids({ 1, 2, 3 }, 2), { 1, 2 })
    eq(Session.ids("1,2", 8), {})
    eq(Session.ids(nil, 8), {})
end)

test("ammo_cap_falls_back_to_the_core_limit", function()
    eq(Session.ammo(9990, 100, nil, 9999), 9)
    eq(Session.ammo(9999, 100, nil, 9999), nil)
    eq(Session.ammo(10, 6, 48, 9999), 6)
end)

test("finish_before_the_time_is_refused_and_ends_the_use", function()
    local store = {}
    Session.open(store, 1, "i_repair", items.i_repair, 4, 1000)
    eq({ Session.close(store, 1, 4, 1000 + 9000, 400, 10000) }, { nil, "early" })
    eq(store[1], nil)
end)

test("finish_inside_the_grace_window_is_accepted", function()
    local store = {}
    Session.open(store, 1, "i_repair", items.i_repair, 4, 1000)
    local s = Session.close(store, 1, 4, 1000 + 9700, 400, 10000)
    eq(s.name, "i_repair")
end)

test("finish_far_too_late_is_refused", function()
    local store = {}
    Session.open(store, 1, "i_repair", items.i_repair, 4, 0)
    eq({ Session.close(store, 1, 4, 20001, 400, 10000) }, { nil, "late" })
end)

test("finish_with_the_wrong_token_does_nothing", function()
    local store = {}
    Session.open(store, 1, "i_repair", items.i_repair, 4, 0)
    eq({ Session.close(store, 1, 5, 10000, 400, 10000) }, { nil, "none" })
    eq(store[1].token, 4)
    eq({ Session.close(store, 9, 4, 10000, 400, 10000) }, { nil, "none" })
end)

test("instant_items_finish_right_away", function()
    local store = {}
    Session.open(store, 1, "card", items.card, 1, 500)
    eq(Session.close(store, 1, 1, 500, 400, 10000).name, "card")
end)

test("cancel_matches_the_token", function()
    local store = {}
    Session.open(store, 1, "i_repair", items.i_repair, 4, 0)
    eq(Session.cancel(store, 1, 3), false)
    eq(Session.cancel(store, 1, 4), true)
    eq(store[1], nil)
    eq(Session.cancel(store, 1, 4), false)
end)

test("sweep_drops_abandoned_uses", function()
    local store = {}
    Session.open(store, 1, "i_repair", items.i_repair, 1, 0)
    Session.open(store, 2, "card", items.card, 1, 15000)
    Session.sweep(store, 20001, 10000)
    eq(store[1], nil)
    eq(store[2].name, "card")
end)

test("gap_limits_rapid_requests", function()
    local store = {}
    eq(Session.limited(store, 1, 1000, 500), false)
    eq(Session.limited(store, 1, 1300, 500), true)
    eq(Session.limited(store, 1, 1500, 500), false)
end)

test("ammo_is_capped_at_the_max", function()
    eq(Session.ammo(0, 6, 48), 6)
    eq(Session.ammo(45, 6, 48), 3)
    eq(Session.ammo(48, 6, 48), nil)
    eq(Session.ammo(500, 100, nil), 100)
    eq(Session.ammo(0, 0, nil), nil)
end)

test("near_lists_dead_players_in_range_except_the_user", function()
    local players = {
        { id = 3, x = 0, y = 0, z = 0, dead = true },
        { id = 1, x = 1, y = 0, z = 0, dead = true },
        { id = 7, x = 5, y = 5, z = 0, dead = true },
        { id = 9, x = 20, y = 0, z = 0, dead = true },
        { id = 4, x = 1, y = 1, z = 0, dead = false },
    }
    eq(Session.near(players, { x = 0, y = 0, z = 0 }, 10, 1), { 3, 7 })
    eq(Session.near(players, { x = 0, y = 0, z = 0 }, 0.5, 3), {})
end)

test("within_checks_straight_line_distance", function()
    eq(Session.within({ x = 0, y = 0, z = 0 }, { x = 3, y = 4, z = 0 }, 5), true)
    eq(Session.within({ x = 0, y = 0, z = 0 }, { x = 3, y = 4, z = 0.1 }, 5), false)
end)
