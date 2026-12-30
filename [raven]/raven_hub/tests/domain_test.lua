load_module("raven_lib/shared/domain/things.lua")
for _, file in ipairs({ "features", "book", "wire" }) do
    load_module(("raven_hub/shared/domain/%s.lua"):format(file))
end

local function read(config)
    local said = {}
    local book = HubBook.new(config, function(what, text)
        said[#said + 1] = what .. ": " .. text
    end)
    return book, said
end

local function button(change)
    local out = { name = "one", label = "One", resource = "shop", export = "open" }
    for key, value in pairs(change or {}) do
        out[key] = value
    end
    return out
end

local function page(...)
    return { { name = "shops", label = "Shops", buttons = { ... } } }
end

test("every feature is on without a config, and off leaves nothing behind", function()
    local book, said = read({ Categories = page(button()), Banners = { {} }, News = { { title = "Hi" } }, Schedule = { { label = "Race", times = "18:00" } }, Duty = { { name = "police", jobs = "police" } } })
    eq(said, {})
    eq({ #book.categories, #book.banners, #book.news, #book.events, #book.services, #book.rail, book.features.banners.seconds }, { 1, 1, 1, 1, 1, 5, 7 })
    local off = {}
    for name in pairs(book.features) do
        off[name] = false
    end
    book, said = read({ Features = off, Categories = page(button()), Banners = { {} }, News = { { title = "Hi" } }, Schedule = { { label = "Race", times = "18:00" } }, Duty = { { name = "police", jobs = "police" } }, Battles = {} })
    eq(said, {})
    eq({ #book.categories, #book.banners, #book.news, #book.events, #book.services, #book.settings, book.battles, book.rail }, { 0, 0, 0, 0, 0, 0, nil, { { own = "home" } } })
end)

test("a switch that is written wrong is said and works as if it was not there", function()
    local book, said = read({ Features = { profil = true, banners = { seconds = "7", speed = 2 }, news = 5, duty = { police = false } }, Duty = { { name = "police", jobs = "police" }, { name = "medics", jobs = { "ambulance" } } } })
    table.sort(said)
    eq(said, { "features: banners does not know speed", "features: banners.seconds has to be a number from 0 to 120, 7 is used", "features: does not know profil", "features: news has to be true, false or a table, true is used" })
    eq({ book.features.banners.seconds, book.features.news, #book.services, book.services[1].name }, { 7, {}, 1, "medics" })
end)

test("a button does one thing", function()
    local wrong = {
        { { export = nil, resource = nil }, "it does nothing, write export, event, command, waypoint or page" },
        { { command = "shop" }, "export and command, only one of them can happen" },
        { { export = 5 }, "export has to be a name" },
        { { waypoint = 3, export = false }, "export and waypoint, only one of them can happen" },
        { { jobs = "police" }, "jobs has to look like { police = 0 }" },
    }
    for i, case in ipairs(wrong) do
        local raw = button(case[1])
        if i == 1 then
            raw.export, raw.resource = nil, nil
        end
        local book, said = read({ Categories = page(raw) })
        eq({ #book.categories[1].buttons, said }, { 0, { "shops: one: " .. case[2] } })
    end
    local book, said = read({ Categories = page({ name = "a", label = "A", event = "x:open", args = { 1, "b" } }, { name = "b", label = "B", waypoint = { x = 1, y = 2 } }, { name = "c", label = "C", page = "news" }, { name = "d", label = "D", command = "shop" }) })
    local kinds = {}
    for i, one in ipairs(book.categories[1].buttons) do
        kinds[i] = one.action.kind
    end
    eq({ said, kinds, book.categories[1].buttons[1].action.args }, { {}, { "event", "waypoint", "page", "command" }, { 1, "b" } })
end)

test("a list of jobs that is written wrong never shows a button to everybody", function()
    local book = read({ Categories = page(button({ jobs = "police" }), button({ name = "two", jobs = { "police" } })) })
    local left = book.categories[1].buttons
    eq(#left, 1)
    eq(RavenThings.jobOk(left[1].jobs, "police", 4), false)
end)

test("names are there once, and a page that is named has to exist", function()
    local _, said = read({ Categories = { { name = "shops", buttons = { button(), button() } }, { name = "shops", buttons = {} }, { name = "news", buttons = {} }, { name = "more", buttons = { button(), { name = "x", label = "X", page = "gone" } } } }, Rail = { "home", "home", "shop", button({ name = "news" }) } })
    eq(said, {
        "shops: there is another button one", "categories: 2 needs a name of its own", "categories: 3 needs a name of its own", "more: there is another button one",
        "rail: home is not one of home, news, travel, report and settings, or is there twice", "rail: shop is not one of home, news, travel, report and settings, or is there twice",
        "rail: there is another button news", "x: there is no page gone",
    })
end)

test("a wrong page is named wherever it is written, and a page that is switched off is no mistake", function()
    local config = {
        Rail = { "home", button({ name = "a", export = false, resource = false, page = "gone" }) }, Settings = { { name = "b", label = "B", page = "gone" } },
        Banners = { { title = "C", page = "gone" } }, Battles = { join = { page = "gone" } },
    }
    config.Rail[2].export, config.Rail[2].resource = nil, nil
    local _, said = read(config)
    eq(said, { "a: there is no page gone", "b: there is no page gone", "C: there is no page gone", "battles: there is no page gone" })
    _, said = read({ Features = { categories = false, news = false }, Categories = page(button()), Banners = { { page = "shops" }, { page = "news" } } })
    eq(said, {})
end)

test("two settings with one name are said, and the first one stays", function()
    local book, said = read({ Settings = { button(), button({ label = "Again" }), button({ name = "x:1" }) } })
    eq({ #book.settings, book.settings[1].label, said }, { 1, "One", { "settings: there is another line one", "settings: x:1: a name can not have a :" } })
end)

test("jobs that are written wrong leave the entry out, wherever they are", function()
    local line = { name = "hud", label = "Hud", resource = "x", get = "a", set = "b", choices = { { value = 1, label = "A" }, { value = 2, label = "B" } }, jobs = "police" }
    local book, said = read({ Banners = { { title = "A", jobs = "police" } }, Schedule = { { label = "B", times = "18:00", jobs = 5 } }, News = { { title = "C", jobs = true } }, Settings = { line } })
    eq({ #book.banners, #book.events, #book.news, #book.settings }, { 0, 0, 0, 0 })
    local text = "jobs has to look like { police = 0 }"
    eq(said, { "settings: hud: " .. text, "banner 1: " .. text, "event 1: " .. text, "news 1: " .. text })
end)

test("the front page is always on the rail", function()
    local book = read({ Rail = { "news", button() } })
    eq({ book.rail[1].own, book.rail[2].own, book.rail[3].button.name }, { "home", "news", "one" })
end)

test("times of an event are sorted, and a wrong one leaves the event out", function()
    local book, said = read({ Schedule = {
        { label = "Race", times = { "22:00", "9:30" }, days = { "sun", "mon" } }, { label = "A", times = "25:00" }, { label = "B", times = {} }, { label = "C", times = "8:00", days = "someday" },
        { label = "D", times = "8:00", before = -1 }, { label = "E", times = "24:00" }, { times = "8:00" },
    } })
    eq(book.events, { { index = 1, label = "Race", icon = "spark", times = { 570, 1320 }, days = { 6, 0 }, before = 10, lasts = 30 } })
    eq(said, {
        "event 2: 25:00 is no time, write \"18:00\"", "event 3: needs one to 8 times", "event 4: someday is no day, write mon, tue, wed, thu, fri, sat or sun",
        "event 5: before and lasts are minutes, up to 1440", "event 6: 24:00 is no time, write \"18:00\"", "event 7: needs a label",
    })
end)

test("a setting needs everything it works with", function()
    local line = { name = "hud", label = "Hud", resource = "raven_hud", get = "getMode", set = "setMode", choices = { { value = false, label = "Off" }, { value = true, label = "On" } } }
    local book, said = read({ Settings = { line, { name = "bad", label = "Bad", resource = "x", get = "a", choices = line.choices }, { name = "few", label = "Few", resource = "x", get = "a", set = "b", choices = { { value = 1, label = "One" } } }, button() } })
    eq({ #book.settings, book.settings[1].choices, book.settings[2].name }, { 2, line.choices, "one" })
    eq(said, { "settings: bad needs label, resource, get, set and two choices with value and label", "settings: few needs label, resource, get, set and two choices with value and label" })
end)

test("what the server sends comes out the same", function()
    local pages = {
        {
            players = 3, most = 48, clock = 100, duty = { 4, false, 0 }, session = 60, number = "0812345678", battles = { { left = 90, mode = "gangs", note = "Final" }, { left = 100, mode = "open" } },
            rewards = { seconds = 3600, still = true, list = { { minutes = 60, state = "ready", kind = "item", name = "bread", count = 2 }, { minutes = 120, state = "open", count = 1 }, { minutes = 180, state = "locked", count = 1 } } },
        },
        { clock = 0, duty = {}, battles = {} },
    }
    for _, one in ipairs(pages) do
        eq(HubWire.unpack(HubWire.pack(one)), one)
    end
    for _, raw in ipairs({ false, "x", {}, { 1, 2, 3 } }) do
        eq(HubWire.unpack(raw), nil)
    end
end)
