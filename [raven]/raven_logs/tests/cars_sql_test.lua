load_module("raven_logs/shared/domain/text.lua")
local Id = load_module("raven_logs/server/lib/id.lua")
local Sql = load_module("raven_logs/server/lib/cars_sql.lua")

test("insert_has_no_nil_params", function()
    local sql, params = Sql.insert({
        { id = 1, vid = 7, plate = "ABC 123", action = "created", resource = "shop" },
        { id = 2, vid = 7, plate = "ABC 123", model = -1, modelName = "sultan", name = "Blue", action = "owner", owner = "char1:a", other = "char1:b", by = 3, resource = "raven_garage", reason = "given", price = 500 },
    })
    eq(#params, #Sql.COLUMNS * 2)
    for i = 1, #params do
        eq(params[i] ~= nil, true, "param " .. i)
    end
    eq(sql:find("^INSERT IGNORE INTO `raven_logs_vehicles`") ~= nil, true)
    eq(params[#Sql.COLUMNS + 4], 0xFFFFFFFF)
    eq(params[#Sql.COLUMNS + 6], "Blue")
end)

test("valid_needs_known_action_vid_and_plate", function()
    eq(Sql.valid({ vid = 1, plate = "A", action = "created" }), true)
    eq(Sql.valid({ vid = 1, plate = "A", action = "drop table" }), false)
    eq(Sql.valid({ plate = "A", action = "created" }), false)
    eq(Sql.valid({ vid = 1, plate = "", action = "created" }), false)
end)

test("find_unions_every_given_key", function()
    local sql, params = Sql.find({ plate = "abc 123", identifiers = { "char1:a" }, model = 5, from = 100 }, Id.floor)
    eq(select(2, sql:gsub("UNION ALL", "")), 3)
    eq(params, { "ABC 123", Id.floor(100), { "char1:a" }, Id.floor(100), { "char1:a" }, Id.floor(100), 5, Id.floor(100) })
end)

test("find_with_nothing_lists_newest", function()
    local sql, params = Sql.find({}, Id.floor)
    eq(sql:find("1 = 1", 1, true) ~= nil, true)
    eq(#params, 0)
end)

test("summary_tells_origin_owners_and_flags_plate_and_model_swaps", function()
    local list = {
        { id = 1, time = 10, vid = 9, plate = "OLD 1", model = 100, modelName = "sultan", action = "created", owner = "a", resource = "gacha", reason = "gold box", price = 0 },
        { id = 2, time = 20, vid = 9, plate = "OLD 1", model = 100, action = "owner", owner = "b", other = "a" },
        { id = 3, time = 30, vid = 9, plate = "NEW 2", model = 100, action = "plate", owner = "b", prev = "OLD 1" },
        { id = 4, time = 40, vid = 9, plate = "NEW 2", model = 200, action = "impound", owner = "b" },
        { id = 5, time = 50, vid = 9, plate = "NEW 2", model = 200, action = "owner", owner = "a", other = "b", name = "Mine" },
    }
    local s = Sql.summarize(9, list)
    eq(s.owners, 2)
    eq(s.owner, "a")
    eq(s.plates, { "OLD 1", "NEW 2" })
    eq(s.models, { 100, 200 })
    eq(s.flags, { plate = true, model = true })
    eq(s.origin.resource, "gacha")
    eq(s.origin.reason, "gold box")
    eq(s.plate, "NEW 2")
    eq(s.model, 200)
    eq(s.modelName, nil)
    eq(list[2].modelName, "sultan")
    eq(list[4].modelName, nil)
    eq(s.name, "Mine")
    eq(list[3].plateChanged, "OLD 1")
    eq(list[4].modelChanged, 100)
    eq(list[2].plateChanged, nil)
end)

test("summary_of_removed_car_keeps_last_owner", function()
    local s = Sql.summarize(1, {
        { id = 1, time = 1, plate = "P", model = 5, action = "found", owner = "a" },
        { id = 2, time = 2, plate = "P", model = 5, action = "removed", owner = "a", reason = "expired" },
    })
    eq(s.owner, "a")
    eq(s.flags, { removed = true })
    eq(s.lastAction, "removed")
end)

test("moves_go_to_their_own_table", function()
    local writes = Sql.writes({
        { id = 1, vid = 7, plate = "A", action = "rent", resource = "raven_garage" },
        { id = 2, vid = 7, plate = "A", action = "out", resource = "raven_garage", detail = "g=main" },
        { id = 3, vid = 7, plate = "A", action = "in", resource = "raven_garage" },
    })
    eq(#writes, 2)
    eq(writes[1][1]:find("^INSERT IGNORE INTO `raven_logs_vehicles` ") ~= nil, true)
    eq(#writes[1][2], #Sql.COLUMNS)
    eq(writes[2][1]:find("^INSERT IGNORE INTO `raven_logs_vehicle_moves` ") ~= nil, true)
    eq(#writes[2][2], #Sql.COLUMNS * 2)
    eq(writes[2][2][1], 2)
    eq(writes[2][2][#Sql.COLUMNS + 1], 3)
end)

test("writes_skip_an_empty_table", function()
    local writes = Sql.writes({ { id = 4, vid = 7, plate = "A", action = "in", resource = "x" } })
    eq(#writes, 1)
    eq(writes[1][1]:find("`raven_logs_vehicle_moves`", 1, true) ~= nil, true)
    eq(#Sql.writes({}), 0)
end)

test("new_actions_are_valid", function()
    for _, a in ipairs({ "out", "in", "pound_send", "refused", "expired", "expiry", "suspect" }) do
        eq(Sql.valid({ vid = 1, plate = "A", action = a }), true, a)
    end
end)

test("moves_read_newest_first_and_purge_by_age", function()
    local sql, params = Sql.moves(9, 300)
    eq(sql:find("FROM `raven_logs_vehicle_moves` WHERE `vid` = %? ORDER BY `id` DESC LIMIT %?") ~= nil, true)
    eq(params, { 9, 300 })
    local purge, p = Sql.purgeMoves(77)
    eq(purge, "DELETE FROM `raven_logs_vehicle_moves` WHERE `id` < ? LIMIT 5000")
    eq(p, { 77 })
end)

test("summary_flags_refused_stores_and_a_shell_until_extended", function()
    local list = {
        { id = 1, time = 1, plate = "P", model = 5, action = "found", owner = "a" },
        { id = 2, time = 2, plate = "P", model = 5, action = "refused", owner = "a", prev = "6", reason = "model" },
        { id = 3, time = 3, plate = "P", model = 5, action = "expired", owner = "a" },
    }
    local s = Sql.summarize(1, list)
    eq(s.flags, { refused = true, expired = true })
    eq(list[2].modelChanged, nil)
    list[4] = { id = 4, time = 4, plate = "P", model = 5, action = "expiry", owner = "a", prev = "3", detail = "until=99" }
    eq(Sql.summarize(1, list).flags, { refused = true })
    list[5] = { id = 5, time = 5, plate = "P", model = 5, action = "suspect", owner = "a", prev = "9", reason = "model" }
    eq(Sql.summarize(1, list).flags, { refused = true, suspect = true })
    eq(list[5].modelChanged, nil)
end)

test("a_shell_seen_again_after_a_restart_is_told_once", function()
    local list = Sql.fold({
        { id = 1, action = "found" },
        { id = 2, action = "expired", prev = "500" },
        { id = 3, action = "expired", prev = "500" },
        { id = 4, action = "expiry", prev = "500", detail = "until=900" },
        { id = 5, action = "expired", prev = "900" },
    })
    local ids = {}
    for i, e in ipairs(list) do ids[i] = e.id end
    eq(ids, { 1, 2, 4, 5 })
end)

test("payments_look_near_paid_events_only", function()
    local sql, params = Sql.payments({
        { id = Id.floor(1000), action = "created", owner = "a", resource = "shop" },
        { id = Id.floor(1100), action = "impound", owner = "a", resource = "raven_garage" },
        { id = Id.floor(1200), action = "owner", owner = "b", other = "a", resource = "raven_garage" },
    }, Id.floor, Id.time)
    eq(select(2, sql:gsub("`resource` = %?", "")), 2)
    eq(params, { Id.floor(998), Id.floor(1003), "shop", { "a" }, Id.floor(1198), Id.floor(1203), "raven_garage", { "b", "a" } })
    eq(Sql.payments({ { id = 1, action = "impound", owner = "a", resource = "x" } }, Id.floor, Id.time), nil)
    local again = Sql.payments({
        { id = Id.floor(2000), action = "release", owner = "a", resource = "raven_garage" },
        { id = Id.floor(2100), action = "pound_send", owner = "a", resource = "raven_garage" },
    }, Id.floor, Id.time)
    eq(select(2, again:gsub("`resource` = %?", "")), 2)
end)
