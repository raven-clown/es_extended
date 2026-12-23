load_module("raven_squad/shared/domain/wire.lua")
load_module("raven_squad/shared/domain/book.lua")
load_module("raven_squad/shared/domain/roster.lua")
load_module("raven_squad/shared/domain/changes.lua")
load_module("raven_squad/shared/domain/board.lua")

local function record(x, change)
    local out = { x = x, y = 0.0, z = 0.0, heading = 0.0, kind = 1, dead = false }
    for key, value in pairs(change or {}) do out[key] = value end
    return out
end

local function ids(bytes)
    local out = {}
    for _, entry in ipairs(SquadWire.unpack(bytes or "")) do out[#out + 1] = entry.gone and -entry.id or entry.id end
    table.sort(out)
    return out
end

test("a_member_travels_as_ten_bytes", function()
    local bytes = SquadWire.pack(4711, { x = -1234.6, y = 8000.13, z = -12.0, heading = 90.0, kind = SquadWire.kind("heli"), dead = true })
    eq(#bytes, 10)
    eq(SquadWire.unpack(bytes), { { id = 4711, x = -1234.5, y = 8000.25, z = -12.0, heading = 90.0, kind = "heli", dead = true } })
    eq(SquadWire.unpack(SquadWire.pack(7) .. SquadWire.pack(65535, record(99999.0, { heading = 359.9 }))), {
        { id = 7, gone = true },
        { id = 65535, x = 8191.75, y = 0.0, z = 0.0, heading = 0.0, kind = "default", dead = false },
    })
end)

test("an_unknown_vehicle_is_the_default_picture", function()
    eq({ SquadWire.kind("blimp"), SquadWire.kind(nil), SquadWire.kind("train") }, { 1, 1, 9 })
end)

local function config(squads)
    return {
        Update = 1000,
        Blip = { sprites = { default = 1, boat = 427 }, color = 0, heading = "arrow", show = "both", scale = 1.0 },
        Dead = { show = true, sprite = 84, color = 1, heading = false },
        Squads = squads,
    }
end

test("a_squad_changes_only_the_fields_it_names", function()
    local book, problems = SquadBook.read(config({ b = { blip = { color = 5, sprites = { boat = 9 } }, dead = { show = false } }, a = { update = 10 } }))
    eq(problems, {})
    eq({ book.list[1].name, book.list[2].name, book.byName.b.number }, { "a", "b", 2 })
    local b = book.byName.b
    eq({ b.blip.color, b.blip.sprites, b.blip.heading, b.deadShown }, { 5, { default = 1, boat = 9 }, "arrow", false })
    eq({ b.dead.color, b.dead.sprite, b.dead.scale, b.dead.show }, { 1, 84, 1.0, "both" })
    eq({ book.byName.a.update, book.byName.a.deadShown }, { 200, true })
end)

test("mistakes_in_the_config_are_named", function()
    local _, problems = SquadBook.read(config({
        a = { blip = { heading = "up", show = "phone" }, dead = { heading = "arrow" }, members = { squads = { "b" } } },
        b = { viewers = { squads = { "nobody" } } }, c = 5,
    }))
    eq(#problems, 6)
end)

test("who_fits_a_rule", function()
    local book = SquadBook.read(config({
        s = { members = { jobs = { "mechanic", police = 2 }, groups = { "admin" }, duty = true }, viewers = { squads = { "x" } } },
        all = { members = true }, none = {},
    }))
    local rule = book.byName.s.members
    local function fits(change)
        local person = { job = "unemployed", grade = 0, group = "user", onDuty = true }
        for key, value in pairs(change) do person[key] = value end
        return SquadBook.fits(rule, person)
    end
    eq({ fits({ job = "police", grade = 1 }), fits({ job = "police", grade = 2 }), fits({ job = "police", grade = 2, onDuty = false }) }, { false, true, false })
    eq({ fits({ job = "mechanic" }), fits({ group = "admin" }), fits({}) }, { true, true, false })
    eq({ SquadBook.fits(rule, nil), SquadBook.fits(book.byName.all.members, {}), SquadBook.fits(book.byName.all.members, nil), SquadBook.fits(book.byName.none.members, {}) }, { false, true, false, false })
    local viewers = book.byName.s.viewers
    eq({ SquadBook.fits(viewers, {}, { x = true }), SquadBook.fits(viewers, {}, { y = true }), SquadBook.fits(viewers, {}) }, { true, false, false })
end)

test("a_squad_of_a_script_looks_like_its_model", function()
    local book = SquadBook.read(config({ team = { label = "[T]", blip = { color = 2 }, members = true } }))
    local squad = SquadBook.like(book.byName.team, "red", 9, { label = "[RED]", color = 6 })
    eq({ squad.name, squad.number, squad.label, squad.blip.color, squad.dead.color, squad.members }, { "red", 9, "[RED]", 6, 1, false })
    eq({ book.byName.team.blip.color, book.byName.team.label }, { 2, "[T]" })
end)

test("a_member_stays_until_the_last_owner_lets_go", function()
    local roster = SquadRoster.new()
    eq({ roster.set("member", "a", 1, "config", true), roster.set("member", "a", 1, "script", true) }, { true, false })
    eq({ roster.set("member", "a", 1, "config", false), roster.has("member", "a", 1) }, { false, true })
    eq({ roster.set("member", "a", 1, "config", false), roster.set("member", "a", 1, "script", false), roster.has("member", "a", 1) }, { false, true, false })
    roster.set("viewer", "a", 2, "script", true)
    roster.set("member", "b", 2, "script", true)
    eq({ #roster.of("script"), roster.squads("member", 2), roster.has("member", "a", 2) }, { 2, { b = true }, false })
    roster.drop(2)
    eq(#roster.of("script"), 0)
end)

test("only_members_who_moved_far_enough_are_sent", function()
    local changes = SquadChanges.new({ move = 2.0, turn = 12 })
    eq(ids(changes.next({ [0] = { [1] = record(0.0), [2] = record(50.0) } })[0]), { 1, 2 })
    eq(changes.next({ [0] = { [1] = record(1.5), [2] = record(50.0, { heading = 355.0 }) } }), {})
    --@ Small steps add up
    eq(ids(changes.next({ [0] = { [1] = record(3.0), [2] = record(50.0, { heading = 345.0 }) } })[0]), { 1, 2 })
    eq(ids(changes.next({ [0] = { [1] = record(3.0, { dead = true }), [2] = record(50.0, { heading = 345.0, kind = 2 }) } })[0]), { 1, 2 })
    eq(ids(changes.next({ [0] = { [1] = record(3.0, { dead = true }) } })[0]), { -2 })
    eq({ ids(changes.all(0)), changes.all(5) }, { { 1 }, "" })
    eq(ids(changes.next({})[0]), { -1 })
    eq(changes.next({}), {})
end)

test("a_member_who_changes_dimension_leaves_one_and_enters_the_other", function()
    local changes = SquadChanges.new({ move = 2.0, turn = false })
    changes.next({ [0] = { [1] = record(0.0), [2] = record(0.0) } })
    local out = changes.next({ [0] = { [2] = record(0.0, { heading = 180.0 }) }, [7] = { [1] = record(0.0) } })
    eq({ ids(out[0]), ids(out[7]) }, { { -1 }, { 1 } })
end)

test("a_player_on_two_squads_has_the_blip_of_the_higher_one", function()
    local board = SquadBoard.new()
    local low, high = { name = "low", priority = 0 }, { name = "high", priority = 1 }
    board.show(1, low)
    board.show(2, high)
    eq(board.move(1, { { id = 5 } }, false, { 5, "Ann" }), { 5 })
    eq(select(3, board.best(5)), "Ann")
    board.move(2, { { id = 5 } })
    eq({ board.best(5).name, board.players() }, { "high", { 5 } })
    eq(board.move(2, { { id = 5, gone = true } }), { 5 })
    eq(board.best(5).name, "low")
    eq(board.move(1, { { id = 6 } }, true), { 5, 6 })
    eq({ board.best(5), board.hide(1), board.players() }, { nil, { 6 }, {} })
    eq(board.move(1, { { id = 6 } }), {})
end)

test("a_name_goes_with_its_member", function()
    local board = SquadBoard.new()
    board.show(1, { priority = 0 })
    board.move(1, { { id = 5 } }, true, { 5, "Ann" })
    eq(board.move(1, {}, false, { 5, "Eve" }), { 5 })
    eq(select(3, board.best(5)), "Eve")
    board.move(1, { { id = 5, gone = true } })
    board.move(1, { { id = 5 } })
    eq(select(3, board.best(5)), nil)
end)

test("a_record_that_can_not_be_packed_is_not_taken_as_sent", function()
    local changes = SquadChanges.new({ move = 2.0, turn = 12 })
    eq(pcall(changes.next, { [0] = { [1] = record(0.0, { heading = 0 / 0 }) } }), false)
    local out, came = changes.next({ [0] = { [1] = record(0.0) } })
    eq({ ids(out[0]), came }, { { 1 }, { [0] = { 1 } } })
    eq(select(2, changes.next({ [0] = { [1] = record(9.0) } })), {})
    local many = { [1] = record(50.0), [2] = record(0.0), [3] = record(0.0), [4] = record(0.0, { heading = 0 / 0 }) }
    eq(pcall(changes.next, { [0] = many }), false)
    many[4] = nil
    eq(ids(changes.next({ [0] = many })[0]), { 1, 2, 3 })
end)
