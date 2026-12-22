load_module("raven_lib/shared/domain/row.lua")
load_module("raven_notify/shared/domain/note.lua")

local function make(extra)
    local config = {
        Position = "top-right",
        Duration = { default = 5000, perLetter = 0, min = 1000, max = 60000 },
        MaxLetters = { text = 20, title = 10 },
        Kinds = {
            info = { icon = "info" }, success = { icon = "check" }, error = { icon = "error" },
            police = { icon = "shield", title = "Police", duration = 8000 },
        },
        DefaultKind = "info",
        KindNames = { inform = "info", danger = "error", odd = "nothing" },
        Items = { position = "bottom-right", duration = 3000 },
    }
    for key, value in pairs(extra or {}) do
        config[key] = value
    end
    return RavenNote.new(config)
end

test("a_plain_text_gets_every_default", function()
    eq(make().read("Hello"), { text = "Hello", kind = "info", icon = "info", duration = 5000, position = "top-right" })
    eq(make().read(42).text, "42")
end)

test("nothing_to_show_is_nil", function()
    local notes = make()
    eq({ notes.read(nil), notes.read(""), notes.read({}), notes.read({ kind = "error" }), notes.read({ text = {} }), notes.read(print) }, {})
    eq(notes.read({ title = "Only" }).title, "Only")
end)

test("a_kind_brings_its_looks_and_the_script_wins", function()
    local notes = make()
    local note = notes.read({ text = "a", kind = "police" })
    eq({ note.title, note.icon, note.duration }, { "Police", "shield", 8000 })
    note = notes.read({ text = "a", kind = "police", title = "T", icon = "car", duration = 2000 })
    eq({ note.title, note.icon, note.duration }, { "T", "car", 2000 })
end)

test("other_names_and_unknown_kinds", function()
    local notes = make()
    eq({ notes.kind("inform"), notes.kind("danger"), notes.kind("odd"), notes.kind("what"), notes.kind(nil), notes.kind({}) },
        { "info", "error", "info", "info", "info", "info" })
end)

test("the_time_is_kept_in_its_limits", function()
    local notes = make()
    eq({ notes.duration(10, 0), notes.duration(1e12, 0), notes.duration("2500", 0), notes.duration(1500.7, 0) }, { 1000, 60000, 2500, 1500 })
    eq({ notes.duration(0, 0), notes.duration(-5, 0), notes.duration(0 / 0, 0), notes.duration(math.huge, 0), notes.duration({}, 0) },
        { 5000, 5000, 5000, 5000, 5000 })
    eq(notes.duration(false, 0), false)
    eq(make({ Duration = { default = 1000, perLetter = 100, min = 1000, max = 2500 } }).read("1234567890").duration, 2000)
end)

test("a_thai_text_is_cut_between_letters", function()
    local text = ("ก"):rep(30)
    local note = make().read(text)
    eq(note.text, ("ก"):rep(20))
    eq(utf8.len(note.text), 20)
    eq(make().read(("ก"):rep(20)).text, ("ก"):rep(20))
end)

test("positions_by_any_of_their_names", function()
    local notes = make()
    eq({ notes.position("top-middle"), notes.position("bottom"), notes.position("center-left"), notes.position("nowhere"), notes.position(5) },
        { "top-center", "bottom-center", "middle-left", "top-right", "top-right" })
end)

test("items_in_and_out", function()
    local notes = make()
    local note = notes.itemNote("bread", "Bread", 2)
    eq({ note.kind, note.duration, note.position, note.item }, { "success", 3000, "bottom-right", { name = "bread", label = "Bread", count = 2 } })
    eq(notes.itemNote("bread", nil, -1).item, { name = "bread", label = "bread", count = -1 })
    eq(notes.itemNote("bread", nil, -1).kind, "error")
    eq({ notes.itemNote("bread", "Bread", 0), notes.itemNote(nil, nil, 1), notes.itemNote({}, {}, 1) }, {})
    eq(notes.read(note), note, "reading a finished note again changes nothing")
    local list = { "x", { name = "a", count = 1 }, { label = "B", count = -2 }, { count = 5 } }
    eq(notes.read({ items = list }).items, { { name = "a", label = "a", count = 1 }, { label = "B", count = -2 } })
end)

test("reading_a_finished_note_again_changes_nothing", function()
    local notes = make()
    for _, options in ipairs({ "x", { text = "x", kind = "police", duration = false, id = "me", position = "bottom" } }) do
        local note = notes.read(options)
        eq(notes.read(note), note)
    end
end)

test("changes_go_on_top_of_what_shows", function()
    local notes = make()
    local note = notes.read({ text = "a", kind = "police", id = "x", duration = false })
    local after = notes.merge(note, { text = "b", kind = "error", id = "other" })
    eq({ after.text, after.kind, after.icon, after.id, after.duration }, { "b", "error", "error", "x", false })
    eq(notes.merge(note, "c").text, "c")
end)

test("the_server_row_has_no_names_in_it", function()
    local notes = make()
    local packed = notes.row.pack({ text = "Hi", kind = "error", position = "top-left", duration = false, secret = 1 })
    eq(packed, { [1] = "Hi", [3] = 1, [5] = false, [6] = 1 })
    eq(notes.row.unpack(packed), { text = "Hi", kind = "error", position = "top-left", duration = false })
end)

test("only_the_texts_of_the_templates", function()
    eq(RavenNote.texts({ a = { text = "A %s" }, b = "wrong", c = {} }), { a = "A %s" })
    eq(RavenNote.texts(nil), {})
end)

test("false_is_not_a_text", function()
    local note = make().read({ text = "a", title = false, id = false })
    eq({ note.title, note.id }, {})
    eq(make().read(false), nil)
end)

test("a_new_kind_takes_the_looks_of_the_old_one_away", function()
    local notes = make()
    local after = notes.merge(notes.read({ text = "a", kind = "police" }), { kind = "info" })
    eq({ after.title, after.icon, after.duration }, { nil, "info", 5000 })
    after = notes.merge(notes.read({ text = "a", kind = "police", title = "Mine", duration = 2000 }), { kind = "info" })
    eq({ after.title, after.duration }, { "Mine", 2000 })
end)

test("an_item_card_can_be_changed", function()
    local notes = make()
    local card = notes.itemNote("bread", "Bread", 1)
    eq(notes.merge(card, { item = { name = "water", count = -2 } }).item, { name = "water", label = "water", count = -2 })
    local text = notes.merge(card, "Full")
    eq({ text.text, text.item }, { "Full" })
end)
