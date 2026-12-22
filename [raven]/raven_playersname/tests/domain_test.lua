local Rules = load_module("raven_playersname/shared/domain/rules.lua")
local Mode = load_module("raven_playersname/shared/domain/mode.lua")
local Layers = load_module("raven_playersname/shared/domain/layers.lua")
local Slots = load_module("raven_playersname/shared/domain/slots.lua")
local Label = load_module("raven_playersname/shared/domain/label.lua")

local admin = { group = "admin", job = "unemployed", grade = 0 }
local medic = { group = "user", job = "ambulance", grade = 1 }
local cop = { group = "user", job = "police", grade = 3 }
local rookie = { group = "user", job = "police", grade = 0 }

local function config()
    Config = nil
    load_module("raven_playersname/config/config.general.lua")
    load_module("raven_playersname/config/config.parts.lua")
    load_module("raven_playersname/config/config.look.lua")
    load_module("raven_playersname/config/config.locale.lua")
    return Config
end

test("a_rule_fits_groups_and_jobs_from_a_grade", function()
    local rule = { groups = { "admin" }, jobs = { "ambulance", police = 2 } }
    eq({ Rules.fits(rule, admin), Rules.fits(rule, medic), Rules.fits(rule, cop), Rules.fits(rule, rookie) }, { true, true, true, false })
    eq({ Rules.fits(true, nil), Rules.fits(false, admin), Rules.fits(nil, admin), Rules.fits({}, admin) }, { true, false, false, false })
    eq(Rules.fits({ groups = "admin" }, admin), true)
    eq(Rules.fits(rule, nil), false, "a player without a character")
end)

test("a_rule_can_leave_players_out", function()
    local others = { except = { jobs = { "police" } } }
    eq({ Rules.fits(others, cop), Rules.fits(others, medic), Rules.fits(others, nil) }, { false, true, true })
    local both = { groups = { "user" }, except = { jobs = { police = 1 } } }
    eq({ Rules.fits(both, cop), Rules.fits(both, rookie), Rules.fits(both, admin) }, { false, true, false })
end)

test("same_job_needs_both_players", function()
    local rule = { sameJob = true }
    eq({ Rules.fits(rule, cop, rookie), Rules.fits(rule, cop, medic), Rules.fits(rule, {}, {}), Rules.fits(rule, cop) }, { true, false, false, false })
end)

test("hidden_players_show_only_to_who_may_see_them", function()
    local cfg = config()
    cfg.Hidden = { { of = cfg.Staff, see = { jobs = { "police" } } } }
    eq({ Rules.visible(cfg, medic, admin), Rules.visible(cfg, cop, admin), Rules.visible(cfg, admin, medic) }, { false, true, true })
    cfg.Hidden = { { of = cfg.Staff } }
    eq(Rules.visible(cfg, admin, admin), false, "without see nobody")
    eq({ Rules.visible(cfg, medic, cop, true), Rules.visible(cfg, admin, cop, true) }, { false, true }, "hidden by a command")
    local owner = { group = "superadmin" }
    cfg.Hidden = { { of = { groups = { "superadmin" } }, see = { groups = { "superadmin" } } } }
    eq({ Rules.visible(cfg, admin, owner), Rules.visible(cfg, admin, owner, true), Rules.visible(cfg, owner, owner, true) }, { false, false, true }, "a command never shows more than the config")
end)

test("a_part_has_its_own_viewers_targets_and_distance", function()
    local part = { see = { jobs = { "ambulance" } }, of = { except = { groups = { "admin" } } }, distance = 8.0, own = true }
    eq(Rules.part(part, medic, cop, false, 5.0), true)
    eq(Rules.part(part, medic, admin, false, 5.0), false)
    eq(Rules.part(part, cop, medic, false, 5.0), false)
    eq(Rules.part(part, medic, cop, false, 8.5), false)
    eq(Rules.part(part, cop, cop, true, 0.0), true)
    eq(Rules.part(nil, medic, cop, false, 1.0), false)
end)

test("the_mode_travels_as_one_number", function()
    local value = Mode.with(0, "staff")
    value = Mode.withPart(value, "ping", false)
    value = Mode.withPart(value, "tag", false)
    eq({ Mode.name(value), Mode.partOn(value, "ping"), Mode.partOn(value, "health"), Mode.partOn(value, "tag") }, { "staff", false, true, false })
    value = Mode.withPart(Mode.with(value, "off"), "ping", true)
    eq({ Mode.name(value), Mode.partOn(value, "ping"), Mode.partOn(value, "tag") }, { "off", true, false })
    eq({ Mode.name(nil), Mode.partOn(nil, "id"), Mode.name("x") }, { "everyone", true, "everyone" })
end)

test("every_part_of_the_config_can_be_switched", function()
    for name in pairs(config().Parts) do
        eq(Mode.isPart(name), true, name)
    end
end)

test("scripts_change_a_player_without_taking_each_others_changes", function()
    local layers = Layers.new()
    eq(layers.set(4, "duel", { color = "danger", tag = "Red" }), { c = "danger", t = "Red" })
    eq(layers.set(4, "mask", { hidden = true, name = "?" }), { c = "danger", t = "Red", h = true, n = "?" })
    eq(layers.set(4, "event", { tag = "event" }), { c = "danger", t = "event", h = true, n = "?" })
    eq(layers.set(4, "other", { hidden = false }), { c = "danger", t = "event", h = true, n = "?" })
    eq(layers.clear(4, "event"), { c = "danger", t = "Red", h = true, n = "?" })
    eq(layers.set(4, "mask", { hidden = false }), { c = "danger", t = "Red", n = "?" })
    eq(layers.set(4, "mask", { name = false }), { c = "danger", t = "Red" })
    eq({ layers.players("duel"), layers.players("mask") }, { { 4 }, {} })
    eq(layers.clear(4, "duel"), nil)
end)

test("a_name_from_a_script_is_cut_between_letters", function()
    local layers = Layers.new()
    eq(layers.set(1, "a", { name = ("\u{0E01}"):rep(80) }).n, ("\u{0E01}"):rep(48))
    eq(layers.set(1, "a", { name = "\xff\xfe" }), nil)
    eq(layers.set(1, "a", { name = "", tag = 5 }), nil)
end)

test("only_labels_that_changed_are_sent", function()
    local slots = Slots.new()
    eq(slots.take(7), 0)
    eq(slots.take(9), 1)
    eq(slots.change(7, "a", "A"), { place = 0, serial = 1, label = "A" })
    eq(slots.change(7, "a", "A"), nil)
    eq(slots.change(7, "b", "B"), { place = 0, serial = 1, label = "B" })
    slots.free(7)
    eq(slots.take(12), 0)
    eq(slots.change(12, "b", "B"), { place = 0, serial = 3, label = "B" }, "a new player in the same place")
    slots.forget()
    eq(slots.change(12, "b", "B"), { place = 0, serial = 3, label = "B" })
    eq(slots.change(99, "b", "B"), nil)
end)

test("there_are_32_places", function()
    local slots = Slots.new()
    for id = 1, 32 do
        slots.take(id)
    end
    eq(slots.take(33), nil)
    slots.free(5)
    eq(slots.take(33), 4)
end)

local function all() return true end

test("a_label_has_its_lines_bars_and_colors", function()
    local cfg = config()
    local labels = Label.new(cfg)
    local label = labels.build({ id = 11, name = "Auto", ping = 134, job = "police", tag = "vip", health = 45.4, armor = 0 }, all)
    eq(label.lines, {
        { { part = "id", text = "11", color = "#b4b9c6" }, { part = "name", text = "Auto", color = "#ffffff" }, { part = "ping", text = "134 ms", color = "#f5b545" } },
        { { part = "tag", text = "VIP", color = "#f5b545" }, { part = "job", text = "Police", color = "#b4b9c6" } },
    })
    eq({ label.health, label.healthColor, label.armor }, { 45, "#e3b723" }, "no bar for armor that is empty")
    cfg.Parts.armor.hideEmpty = false
    eq(labels.build({ id = 1, armor = 0 }, all).armor, 0)
    label = labels.build({ id = 1, name = "A", job = "unemployed", talking = true, color = "#123456" }, all)
    eq({ #label.lines, label.lines[1][2].color, label.talking }, { 1, "#0aaffb", true })
end)

test("parts_that_may_not_show_are_left_out", function()
    local cfg = config()
    cfg.Parts.health.below, cfg.Parts.armor.hideEmpty = 100, true
    local labels = Label.new(cfg)
    local about = { id = 1, name = "A", health = 100, armor = 0, talking = true }
    local label = labels.build(about, function(part) return part ~= "talking" and part ~= "id" end)
    eq({ #label.lines[1], label.health, label.armor, label.talking }, { 1 })
    eq(label.lines[1][1].color, "#ffffff")
    eq(about.talking, true, "what the script gave stays as it was")
    eq(labels.build(about, function() return false end), nil)
    eq(labels.build({ health = 0 / 0 }, all), nil)
end)

test("a_line_is_cut_only_where_the_color_changes", function()
    local function part(name, text, color) return { part = name, text = text, color = color } end
    local line = { part("id", "7", "#111111"), part("name", "Joe~", "#ffffff"), part("job", "Police", "#ffffff"), part("ping", "90 ms", "#222222") }
    eq(Label.pieces(line, "|"), { { text = "7 | Joe | Police | ", color = "#ffffff" }, { text = "90 ms", color = "#222222" } })
    eq(Label.pieces({ line[1] }, "|"), { { text = "7", color = "#111111" } })
    eq({ Label.latin({ lines = { line } }, "|"), Label.latin({ lines = { line } }, "\u{2022}"), Label.latin({ lines = { { line[1] } } }, "\u{2022}") }, { true, false, true })
    eq({ Label.latin({ lines = { line } }), Label.latin({ lines = { { part("name", "Zo\u{EB} \u{17D}", "") } } }), Label.latin({ lines = { { part("name", "\u{0E01}", "") } } }), Label.latin({ lines = { { part("name", "\xff", "") } } }) }, { true, true, false, false })
end)

test("the_key_changes_with_everything_that_shows", function()
    local labels = Label.new(config())
    local function key(about) return labels.key(labels.build(about, all)) end
    local first = key({ id = 1, name = "A", health = 80 })
    eq(first == key({ id = 1, name = "A", health = 80.2 }), true)
    for _, other in ipairs({ { id = 1, name = "B", health = 80 }, { id = 1, name = "A", health = 79 }, { id = 1, name = "A", health = 80, armor = 80 }, { id = 1, name = "A", health = 80, talking = true } }) do
        eq(first == key(other), false)
    end
end)

test("a_label_gets_smaller_and_fades_at_the_end", function()
    local cfg = config()
    cfg.Look.scale, cfg.Look.scaleFar, cfg.Look.fade = 1.0, 0.5, 0.25
    local far = Label.new(cfg).far
    eq({ far(0.0, 20.0) }, { 1.0, 1.0 })
    eq({ far(10.0, 20.0) }, { 0.75, 1.0 })
    eq({ far(30.0, 20.0) }, { 0.5, 0.0 })
    cfg.Look.fade = 0
    eq({ Label.new(cfg).far(20.0, 20.0) }, { 0.5, 1.0 })
end)

test("a_color_that_is_not_one_becomes_the_color_of_text", function()
    local labels = Label.new(config())
    eq({ labels.color("danger"), labels.color("#ABCDEF"), labels.color("red"), labels.color("red", "accent") }, { "#ff5d5d", "#abcdef", "#eceef3", "#0aaffb" })
    eq({ Label.rgb("#0aaffb") }, { 10, 175, 251 })
end)
