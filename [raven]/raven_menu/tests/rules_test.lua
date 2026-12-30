for _, name in ipairs({ "settings", "rows", "answers", "stack" }) do
    load_module("raven_menu/shared/domain/" .. name .. ".lua")
end

local Settings, Rows, Answers, Stack = RavenMenuSettings, RavenRows, RavenAnswers, RavenStack

local function read(config)
    local said = {}
    local settings = Settings.read(config, function(text, ...)
        said[#said + 1] = text:format(...)
    end)
    return settings, said
end

local function labels(count)
    local out = {}
    for i = 1, count do
        out[i] = { label = "row " .. i }
    end
    return { elements = out }
end

test("menu settings: the config that comes with it is right", function()
    Config = nil
    for _, name in ipairs({ "general", "features", "keys", "menus", "locale", "events" }) do
        load_module("raven_menu/config/config." .. name .. ".lua")
    end
    local settings, said = read(Config)
    eq(said, {})
    eq({ settings.position, settings.width.default, settings.rows.default, settings.scale }, { "top-left", 430, 10, 1.0 })
    eq(settings.features.hold, { delay = 320, every = 90, fast = 40, fastAfter = 1400 })
    eq(settings.features.default, {})
    eq(settings.margin.places["bottom-left"], { x = 44, y = 260 })
    for _, key in ipairs(Settings.KEYS) do
        eq(type(settings.keys[key]), "string", key)
        eq(type(Config.Locale["key_" .. key]), "string", key)
    end
end)

test("menu settings: an empty config works and a switch is off, on or a table", function()
    local settings, said = read({})
    eq(said, {})
    eq(settings.features.numbers, { round = true, positive = true })
    settings = read({ Features = { hold = false, list = false, numbers = { positive = false }, wrap = true } })
    eq({ settings.features.hold, settings.features.list }, { false, false })
    eq(settings.features.numbers, { round = true, positive = false })
    eq(settings.features.wrap, {})
end)

test("menu settings: mistakes are named and do no harm", function()
    local settings, said = read({
        Position = "top-lfet", Scale = "big", Width = 5, Rows = { default = 2.5 },
        Features = { holt = true, hold = { delay = "x", evry = 1 }, list = "yes" },
        Keys = { up = 5 }, Menus = { a = 1, b = { align = "nowhere", rows = 0, colour = 1 } },
        Margin = { ["nowhere"] = {} },
    })
    eq(settings.position, "top-left")
    eq({ settings.scale, settings.width.default, settings.rows.default }, { 1.0, 430, 10 })
    eq(settings.features.hold.delay, 320)
    eq(settings.features.list, {})
    eq(settings.keys.up, false)
    eq(settings.menus.b, {})
    local all = table.concat(said, "\n")
    for _, part in ipairs({
        "Config.Position does not know top-lfet", "Config.Scale has to be a number", "Config.Width has to be a table", "Config.Rows.default has to be a whole number",
        "does not know holt", "hold.delay has to be", "hold does not know evry", "Features.list has to be", "Config.Keys.up", "Config.Menus[\"a\"]",
        "Config.Menus[\"b\"].align does not know nowhere", "Config.Menus[\"b\"].rows has to be a whole number from 1 to 20, it is left out", "does not know colour", "Config.Margin does not know nowhere",
    }) do
        eq(all:find(part, 1, true) ~= nil, true, part)
    end
end)

test("menu settings: a name that is written wrong is told, in every table", function()
    local _, said = read({
        Scal = 1, ForcePosition = "true", Width = { defualt = 1 }, Rows = { lists = 1 }, Letters = { bigg = 1 }, Keys = { entr = "RETURN" },
        Sounds = { mvoe = false, turn = 5, back = { name = "BACK" }, enter = "click", refuse = false }, Hooks = {}, FrameworkMenu = function() end,
    })
    table.sort(said)
    eq(said, {
        "Config does not know Scal", "Config.ForcePosition has to be true or false, false is used", "Config.Keys does not know entr", "Config.Letters does not know bigg",
        "Config.Rows does not know lists", "Config.Sounds does not know mvoe",
        "Config.Sounds.back has to be { name = \"...\", set = \"...\" }, the name of a sound of raven_notify, or false",
        "Config.Sounds.turn has to be { name = \"...\", set = \"...\" }, the name of a sound of raven_notify, or false",
        "Config.Width does not know defualt",
    })
    eq(#select(2, read({ Sounds = 5 })), 1)
    eq(select(2, read({ Sounds = false })), {})
end)

test("menu settings: a menu gets its place from its own line, the script, then the config", function()
    local settings = read({ Position = "right", Menus = { shop = { align = "bottom", rows = 5 }, ["shop/pay"] = { rows = 7, title = "Mine" } } })
    local look = Settings.look(settings, "default", "shop", "pay", { align = "top-left", title = "Pay" })
    eq({ look.align, look.rows, look.title }, { "bottom", 7, "Mine" })
    look = Settings.look(settings, "default", "other", "x", { align = "Top_Left", title = "Pay" })
    eq({ look.align, look.rows, look.title }, { "top-left", 10, "Pay" })
    eq(Settings.look(settings, "default", "other", "x", {}).align, "right")
    eq(Settings.look(settings, "default", "other", "x", { align = "what" }).align, "right")
    eq(Settings.look(settings, "dialog", "other", "x", { align = "top-left" }).align, "center")
    settings = read({ ForcePosition = true, Position = "right" })
    eq(Settings.look(settings, "default", "other", "x", { align = "top-left" }).align, "right")
end)

test("menu rows: starts at the first row or the marked one, the last mark counts", function()
    eq(Rows.new(labels(3)).at, 1)
    local data = labels(4)
    data.elements[2].selected, data.elements[3].selected = true, true
    local rows = Rows.new(data)
    eq(rows.at, 3)
    eq({ data.elements[2].selected, data.elements[3].selected }, { false, true })
    eq(Rows.new({}).at, 0)
    eq(Rows.new({ elements = {} }):current(), nil)
end)

test("menu rows: goes on from the end, but not while the key is held", function()
    local rows = Rows.new(labels(3))
    eq(rows:step(-1, true), nil)
    eq(rows:step(-1), { { 1, "selected", false }, { 3, "selected", true } })
    eq(rows.at, 3)
    eq(rows:step(1, true), nil)
    rows:step(1)
    eq(rows.at, 1)
    rows = Rows.new(labels(3), false)
    eq(rows:step(-1), nil)
    eq(Rows.new(labels(1)):step(1), nil)
    eq(Rows.new({}):step(1), nil)
end)

test("menu rows: a slider stays between its ends", function()
    local rows = Rows.new({ elements = { { label = "Mask", type = "slider", value = 0, min = -1, max = 2 } } })
    eq(rows:row(), { label = "Mask", value = "0", less = true, more = true, fill = 1 / 3, digits = 2 })
    eq(rows:turn(1), { { 1, "value", 1 } })
    rows:turn(1)
    eq(rows:turn(1), nil)
    eq({ rows:current().value, rows:row().more, rows:row().fill }, { 2, false, 1 })
    for _ = 1, 3 do rows:turn(-1) end
    eq(rows:turn(-1), nil)
    eq(rows:current().value, -1)
end)

test("menu rows: decimals do not drift", function()
    local rows = Rows.new({ elements = { { label = "x", type = "slider", value = 0, max = 1, decimal = 0.1 } } })
    for _ = 1, 3 do rows:turn(1) end
    eq(rows:row().value, "0.3")
    for _ = 1, 7 do rows:turn(1) end
    eq({ rows:row().value, rows:turn(1) }, { "1" })
    eq(math.type(rows:current().value), "integer")
end)

test("menu rows: options start at 0 and go up by one", function()
    local rows = Rows.new({ elements = { { label = "Car", type = "slider", value = 0, options = { "Red", "Blue", "Green" }, max = 9 } } })
    eq(rows:row(), { label = "Car", value = "Red", less = false, more = true })
    rows:turn(1)
    eq({ rows:current().value, rows:row().value }, { 1, "Blue" })
    rows:turn(1)
    eq({ rows:turn(1), rows:row().value }, { nil, "Green" })
end)

test("menu rows: a slider without an end only goes down, like before", function()
    local rows = Rows.new({ elements = { { label = "x", type = "slider", value = 2 } } })
    eq(rows:turn(1), nil)
    eq(rows:turn(-1), { { 1, "value", 1 } })
    eq(rows:row().fill, nil)
    eq(Rows.new(labels(1)):turn(1), nil)
end)

test("menu rows: odd values do no harm", function()
    local rows = Rows.new({ elements = {
        "only text", { type = "slider", value = "7", max = "9" }, { label = 5, type = "slider", min = 3, max = 3 }, { label = false, right = 12.0, rightStyle = "strong" },
        { label = "x", type = "slider", value = 9, max = 4 },
    } })
    eq(rows.sent[1].label, "only text")
    eq({ rows.sent[2].label, rows.sent[2].value }, { "", "7" })
    eq({ rows.sent[3].label, rows.sent[3].value, rows.sent[3].fill }, { "5", "3", 0 })
    eq({ rows.sent[4].label, rows.sent[4].right, rows.sent[4].strong }, { "false", "12", true })
    eq(rows.sent[5].fill, 1)
    rows.at = 5
    rows:turn(-1)
    eq(rows:current().value, 4)
end)

test("menu rows: a refresh names only the rows that changed", function()
    local rows = Rows.new(labels(5))
    rows:step(1)
    eq(rows:refresh(labels(5)), nil)
    eq(rows.at, 2)
    local data = labels(5)
    data.elements[4].label = "new"
    eq(rows:refresh(data), { count = 5, at = 2, rows = { { 4, { label = "new" } } } })
    eq(rows:refresh(labels(1)), { count = 1, at = 1, rows = {} })
    eq(rows:refresh({ elements = {} }), { count = 0, at = 0, rows = {} })
    eq(rows:refresh(labels(2)).at, 1)
end)

test("menu rows: a refresh follows a mark of the script", function()
    local rows = Rows.new(labels(5))
    local data = labels(5)
    data.elements[4].selected = true
    eq(rows:refresh(data), { count = 5, at = 4, rows = {} })
end)

test("menu answers: numbers are rounded and more than 0, texts stay", function()
    local rule = { round = true, positive = true }
    eq({ Answers.typed("1500", rule) }, { true, "1500" })
    eq({ Answers.typed(" 12.6 ", rule) }, { true, "13" })
    eq({ Answers.typed("0.4", rule) }, { false })
    eq({ Answers.typed("-3", rule) }, { false })
    eq({ Answers.typed("1e999", rule) }, { false })
    eq({ Answers.typed("123456789012345678", rule) }, { true, "123456789012345678" })
    eq({ Answers.typed("  Ann Lee ", rule) }, { true, "Ann Lee" })
    eq({ Answers.typed("", rule) }, { true, "" })
    eq(select("#", Answers.typed(nil, rule)), 2)
    eq({ Answers.typed(nil, rule) }, { true })
    eq({ Answers.typed("0812345678", false) }, { true, "0812345678" })
    eq({ Answers.typed("12.5", { round = false, positive = true }) }, { true, "12.5" })
    eq({ Answers.typed("-2.5", { round = true, positive = false }) }, { true, "-2" })
end)

test("menu answers: a button gives numbers and switches back as such", function()
    eq({ Answers.pressed("5"), Answers.pressed("fire"), Answers.pressed("true"), Answers.pressed("false") }, { 5, "fire", true, false })
    eq({ Answers.pressed("007"), Answers.pressed(""), Answers.pressed("1.5") }, { "007", "", 1.5 })
end)

test("menu stack: the last one opened is in front", function()
    local stack = Stack.new()
    local a = stack:push({ type = "default", namespace = "x", name = "a" })
    local b = stack:push({ type = "dialog", namespace = "x", name = "a" })
    eq({ stack:top() == b, stack:find("default", "x", "a") == a, stack:byId(b.id) == b }, { true, true, true })
    eq(stack:remove(b), true)
    eq(stack:remove(b), false)
    eq(stack:top() == a, true)
    eq(stack:push({}).id, 3)
end)
