local Text = load_module("raven_phone/shared/domain/text.lua")
local Number = load_module("raven_phone/shared/domain/number.lua")
local Settings = load_module("raven_phone/shared/domain/settings.lua")
local Picture = load_module("raven_phone/shared/domain/picture.lua")
local Apps = load_module("raven_phone/shared/domain/apps.lua")
local Secret = load_module("raven_phone/shared/domain/secret.lua")
local Plan = load_module("raven_phone/shared/domain/plan.lua")

for _, name in ipairs({ "general", "models", "apps", "pictures", "sounds" }) do
    vector3 = vector3 or function(x, y, z) return { x = x, y = y, z = z } end
    load_module(("raven_phone/config/config.%s.lua"):format(name))
end

test("a_message_read_outside_the_phone_has_names_for_what_is_in_it", function()
    local Plain = load_module("raven_phone/shared/domain/plain.lua")
    eq(Plain.read(1, "2 5 hi"), { kind = "text", text = "2 5 hi" })
    eq(Plain.read(2, "abcdefghij12 640 480 look at this"), { kind = "picture", picture = "abcdefghij12", width = 640, height = 480, text = "look at this" })
    eq(Plain.read(2, "abcdefghij12 640 480 "), { kind = "picture", picture = "abcdefghij12", width = 640, height = 480 })
    eq(Plain.read(3, "-12.5 300.0"), { kind = "place", x = -12.5, y = 300.0 })
    eq(Plain.read(4, "0812345678 Kit Arden"), { kind = "contact", number = "0812345678", name = "Kit Arden" })
    eq(Plain.read(5, "add Kit Arden"), { kind = "event", event = "add", text = "Kit Arden" })
    eq(Plain.read(5, "made"), { kind = "event", event = "made" })
    eq(Plain.read(6, "12 1767225600 At the pier"), { kind = "date", starts = 1767225600, text = "At the pier" })
    eq(Plain.read(8, "3 500 2 lunch"), { kind = "bill", amount = 500, text = "lunch" })
    eq(Plain.read(9, "T12 4 500 "), { kind = "paid", amount = 500 })
    eq(Plain.read(11, "7 900 Police"), { kind = "due", bill = 7, amount = 900, text = "Police" })
    eq({ Plain.read(0, "").kind, Plain.read(99, "x").kind, Plain.read(3, "broken") }, { "gone", "gone", { kind = "place" } })
end)

test("a_text_loses_what_is_not_text_and_never_gets_longer_than_allowed", function()
    eq(Text.clean("  hi\0 there\27 ", 20), "hi there")
    eq(Text.clean("a\226\128\174b", 20), "ab")
    eq(Text.clean("สวัสดี", 6), "สวัสดี")
    eq(Text.clean("สวัสดีค", 6), nil)
    eq(Text.clean("one\ntwo", 20), "onetwo")
    eq(Text.clean("one\n\n\n\n\ntwo", 20, true), "one\n\ntwo")
    eq(Text.clean("\255\254", 20), nil)
    eq(Text.clean(("x"):rep(10000), 20), nil)
    eq(Text.clean({}, 20), nil)
end)

test("a_number_is_its_digits_however_it_is_written", function()
    eq(Number.clean("081-234-5678"), "0812345678")
    eq(Number.clean("+66 (81) 234.5678"), "66812345678")
    eq(Number.clean(911), "911")
    eq({ Number.clean("12"), Number.clean("08x1234"), Number.clean(("1"):rep(16)), Number.clean(1.5), Number.clean(nil) }, {})
end)

test("a_drawn_number_follows_the_pattern_and_is_shown_like_it", function()
    local at = 0
    local number = Number.draw("08#-###-####", function()
        at = at + 1
        return at % 10
    end)
    eq(number, "0812345678")
    eq(Number.show(number, "08#-###-####"), "081-234-5678")
    eq(Number.show("911", "08#-###-####"), "911")
    eq(Number.problem({ pattern = "08#-###-####" }), nil)
    eq(Number.problem({ pattern = "08##" }) ~= nil, true)
    eq(Number.problem({}) ~= nil, true)
end)

test("a_new_phone_has_every_app_once", function()
    local s = Settings.fresh(Config)
    eq(s.dock, { "calls", "messages", "contacts", "photos" })
    eq(s.pages, { { "feed", "camera", "music", "clock", "calendar", "bank", "bills", "weather", "notes", "calculator", "store", "settings" } })
    eq(Settings.clean(nil, Config), s)
    eq(Settings.clean(s, Config), s)
end)

test("settings_keep_only_what_is_known", function()
    local s = Settings.clean({
        theme = "pink", clock = "game", hour24 = "yes", text = 9, lock = "p:0123456789ab", home = "../../x", ring = "harbor", ping = "nothing", finish = "ink",
        quiet = { on = 1, from = 1320, to = 9999 }, apps = { "bank", "bank", "BAD ID", "taxi" }, gone = { "notes" }, away = "x", mute = { chat = 2, x = 16, ["A B"] = 1 },
        pages = { { "clock", "clock", "notes" }, {}, { "clock" } }, dock = { "a", "b", "c", "d", "e" }, evil = true,
    }, Config)
    eq({ s.theme, s.clock, s.hour24, s.text, s.lock, s.home, s.ring, s.ping, s.finish }, { "dark", "game", true, 1, "p:0123456789ab", "wine", "harbor", "drop", "ink" })
    eq(s.quiet, { on = false, ["until"] = 0, from = 1320, to = 0, days = 127, calls = 1, again = true, apps = {} })
    local quiet = Settings.clean({ quiet = { on = true, ["until"] = 1893456000000, days = 62, calls = 9, again = false, apps = { "taxi", "taxi", 4 } } }, Config).quiet
    eq(quiet, { on = true, ["until"] = 1893456000000, from = 0, to = 0, days = 62, calls = 1, again = false, apps = { "taxi" } })
    eq({ s.apps, s.gone, s.away, s.mute }, { { "bank", "taxi" }, { "notes" }, {}, { chat = 2 } })
    eq(s.pages, { { "clock", "notes" } })
    eq(s.dock, { "a", "b", "c", "d" })
    eq(s.evil, nil)
end)

test("an_appointment_comes_again_at_the_same_time", function()
    local function at(y, m, d, h) return os.time({ year = y, month = m, day = d, hour = h, min = 0, sec = 0 }) - os.time({ year = 2026, month = 1, day = 1, hour = 0, min = 0, sec = 0 }) + 1767225600 end
    local first = at(2026, 1, 31, 20)
    local plan = { at = first, again = Plan.MONTH, zone = 0, remind = 30 }
    eq({ Plan.time(plan, 1), Plan.time(plan, 2), Plan.time(plan, 12) }, { at(2026, 2, 28, 20), at(2026, 3, 31, 20), at(2027, 1, 31, 20) })
    --@ 20:00 UTC is the first of February already in Bangkok
    plan.zone = 420
    eq({ Plan.time(plan, 1), Plan.time(plan, 11) }, { at(2026, 2, 28, 20), at(2026, 12, 31, 20) })
    eq(Plan.time({ at = at(2028, 2, 29, 9), again = Plan.YEAR, zone = 0 }, 1), at(2029, 2, 28, 9))
    eq({ Plan.time({ at = first, again = Plan.WEEK }, 3), Plan.time({ at = first, again = Plan.ONCE }, 3) }, { first + 21 * 86400, first })
    for again = 1, 4 do
        plan.again = again
        for _, days in ipairs({ 0, 1, 27, 30, 31, 59, 365, 366, 800, 1500 }) do
            local from = first + days * 86400 + 1
            local got, n = Plan.next(plan, from), 0
            while Plan.time(plan, n) < from do
                n = n + 1
            end
            eq(got, Plan.time(plan, n))
        end
    end
end)

test("a_reminder_is_due_before_and_never_twice", function()
    local plan = { at = 100000, again = 0, zone = 0, remind = 10 }
    eq({ Plan.due(plan, 0), Plan.due(plan, 99399), Plan.due(plan, 99400) }, { 99400, 99400, nil })
    plan.again = Plan.DAY
    eq(Plan.due(plan, 99400), 99400 + 86400)
    plan.remind = -1
    eq(Plan.due(plan, 0), nil)
    plan.again, plan.remind = 0, 0
    eq({ Plan.due(plan, 99999), Plan.due(plan, 100000) }, { 100000, nil })
end)

test("a_link_has_to_be_https_and_to_one_of_the_sites", function()
    local hosts = { "imgur.com", "discordapp.com" }
    local function why(url)
        local ok, reason = Picture.allowed(url, hosts)
        return ok or reason
    end
    eq(why("https://i.imgur.com/a.png"), true)
    eq(why("HTTPS://IMGUR.COM/a.png?x=1"), true)
    eq(why("https://cdn.discordapp.com/attachments/1/2/a.png?ex=6&is=5&hm=" .. ("f"):rep(64)), true)
    eq(why("http://i.imgur.com/a.png"), "link_https")
    eq(why("https://notimgur.com/a.png"), "link_host")
    eq(why("https://imgur.com.evil.net/a.png"), "link_host")
    eq(why("https://imgur.com@evil.net/a.png"), "link_bad")
    eq(why("https://evil.net\\@imgur.com/a.png"), "link_bad")
    eq(why("https://imgur.com:8080/a.png"), "link_bad")
    eq(why("https://127.0.0.1/a.png"), "link_bad")
    eq(why("https://[::1]/a.png"), "link_bad")
    eq(why("https://localhost/a.png"), "link_bad")
    eq(why("https://imgur.com/a b.png"), "link_bad")
    eq(why("file:///etc/passwd"), "link_https")
    eq(why("https://imgur.com/" .. ("a"):rep(1200)), "link_bad")
    eq(why(nil), "link_bad")
end)

local function lossy(w, h, more)
    local body = "WEBPVP8 " .. string.pack("<I4", 10) .. "\0\0\0\x9d\x01\x2a" .. string.pack("<I2I2", w, h) .. ("\0"):rep(20)
    return "RIFF" .. string.pack("<I4", #body) .. body .. (more or "")
end

test("a_file_is_what_its_bytes_say", function()
    eq({ Picture.read(lossy(640, 480)) }, { "webp", 640, 480 })
    eq({ Picture.read("\x89PNG\r\n\x1a\n\0\0\0\13IHDR" .. string.pack(">I4I4", 300, 200) .. ("\0"):rep(20)) }, { "png", 300, 200 })
    eq({ Picture.read("GIF89a" .. string.pack("<I2I2", 10, 20) .. ("\0"):rep(30)) }, { "gif", 10, 20 })
    eq({ Picture.read("\xFF\xD8\xFF\xE0\0\4ab\xFF\xC0\0\17\8" .. string.pack(">I2I2", 90, 160) .. ("\0"):rep(30)) }, { "jpg", 160, 90 })
    eq({ Picture.read("<!DOCTYPE html><html><body>" .. ("x"):rep(50)) }, {})
    eq({ Picture.read("\xFF\xD8\xFF\xE0\255\255" .. ("\0"):rep(40)) }, {})
    eq({ Picture.read("") }, {})
end)

test("only_a_small_webp_or_jpg_is_kept_with_nothing_behind_it", function()
    eq({ Picture.keep(lossy(640, 480), 1280, 1000) }, { "webp", 640, 480 })
    eq({ Picture.keep(lossy(1300, 480), 1280, 1000) }, {})
    eq({ Picture.keep(lossy(640, 480), 1280, 20) }, {})
    eq({ Picture.keep(lossy(640, 480, "<script>alert(1)</script>"), 1280, 1000) }, {})
    eq({ Picture.keep("GIF89a" .. string.pack("<I2I2", 10, 20) .. ("\0"):rep(30), 1280, 1000) }, {})
    eq({ Picture.keep("nothing at all, but long enough for it", 1280, 1000) }, {})
end)

test("a_picture_is_twelve_letters_and_never_a_path", function()
    eq(Picture.isName("k3f0x9a2m7qd"), true)
    eq({ Picture.isName("k3f0x9a2m7q"), Picture.isName("../3f0x9a2m7"), Picture.isName("K3F0X9A2M7QD"), Picture.isName(nil) }, { false, false, false, false })
    eq(Picture.file("/p/k3f0x9a2m7qd.webp"), "k3f0x9a2m7qd.webp")
    eq(Picture.file("/p/k3f0x9a2m7qd_s.webp"), "k3f0x9a2m7qd_s.webp")
    eq({ Picture.file("/p/../k3f0x9a2m7qd.webp"), Picture.file("/p/k3f0x9a2m7qds.webp"), Picture.file("/p/k3f0x9a2m7qd.lua"), Picture.file("/p/k3f0x9a2m7qd_.webp") }, {})
end)

test("keys_are_hashes_and_never_come_twice", function()
    eq(Secret.sha256("abc"), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    eq(Secret.sha256(""), "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
    eq(Secret.sha256(("a"):rep(200)), "c2a908d98f5df987ade41b5fce213067efbcc21ef2240212a41e54b5e7c28ae5")
    local make, seen = Secret.maker("seed"), {}
    for i = 1, 200 do
        local key = make(i)
        eq({ #key, seen[key] }, { 32 })
        seen[key] = true
        eq(Picture.isName(Secret.short(key)), true)
    end
end)

local function def(more)
    local out = { id = "taxi", label = "Taxi", category = "city", color = { "#ffcc00", "#aa8800" }, page = function() end }
    for key, value in pairs(more or {}) do
        out[key] = value
    end
    return out
end

test("an_app_of_another_resource_is_checked", function()
    local app = Apps.read(def({ jobs = { "police", taxi = 2 }, icon = "M4 4h16" }), "my_taxi", {}, Config.Categories)
    eq({ app.id, app.label, app.category, app.jobs, app.icon, app.owner }, { "taxi", "Taxi", "city", { police = 0, taxi = 2 }, "M4 4h16", "my_taxi" })
    eq(Apps.read(def({ category = "nothing" }), "x", {}, Config.Categories).category, "tools")
    eq(Apps.read(def(), "x", { taxi = true }, Config.Categories), nil)
    eq(Apps.read(def({ id = "Bad Id" }), "x", {}, Config.Categories), nil)
    eq(Apps.read(def({ label = "" }), "x", {}, Config.Categories), nil)
    eq(Apps.read(def({ ui = "../other/x.html" }), "x", {}, Config.Categories), nil)
    eq(Apps.read(def({ ui = "https://evil.net/x.html" }), "x", {}, Config.Categories), nil)
    eq(Apps.read(def({ ui = "html/phone.html" }), "x", {}, Config.Categories).ui, "html/phone.html")
    eq(Apps.read(def({ icon = "M4 4\"/><script>" }), "x", {}, Config.Categories).icon, nil)
    eq(Apps.read(def({ picture = "https://evil.net/a.png" }), "x", {}, Config.Categories).picture, nil)
end)

test("a_job_needs_the_grade", function()
    eq({ Apps.jobOk(nil, "x", 0), Apps.jobOk({ taxi = 2 }, "taxi", 2), Apps.jobOk({ taxi = 2 }, "taxi", 1), Apps.jobOk({ taxi = 2 }, "police", 9) }, { true, true, false, false })
end)

test("a_page_of_rows_holds_only_what_the_phone_draws", function()
    local page = Apps.page({ title = "Cars", rows = {
        { title = "Sultan", value = 12, tone = "good", action = "take", data = 7, evil = "x" }, "nothing", { title = ("x"):rep(500), data = { 1 } }, { title = "third" },
    } }, 3)
    eq(page.title, "Cars")
    eq(page.rows[1], { title = "Sultan", value = "12", tone = 1, action = "take", data = 7 })
    eq(page.rows[2], { title = "" })
    eq(#page.rows, 2)
    eq(Apps.page("text", 3), nil)
end)

local Chat = load_module("raven_phone/shared/domain/chat.lua")
local Quota = load_module("raven_phone/shared/domain/quota.lua")

test("message_numbers_only_go_up_and_carry_the_time", function()
    local make = Chat.maker(Chat.START + 86400, 5000)
    local a, b, c = make(6000), make(6000), make(5500)
    eq(a < b and b < c, true)
    eq(Chat.secondsOf(a), Chat.START + 86401)
    eq(Chat.idOf(Chat.START + 86401) <= a, true)
    eq(Chat.isId(Chat.idOf(Chat.START + 86400 * 36500)), true)
    eq({ Chat.isId(0), Chat.isId(1.5), Chat.isId("5"), Chat.isId(1 << 53) }, { false, false, false, false })
    eq(Chat.pair(17, 3), "3:17")
end)

test("a_quota_forgets_after_its_time", function()
    local quota = Quota.new(2, 1000)
    quota.add("a", 0)
    quota.add("a", 500)
    eq({ quota.full("a", 900), quota.full("b", 900), quota.full("a", 1000) }, { true, false, false })
end)

local Money = load_module("raven_phone/shared/domain/money.lua") or PhoneMoney

test("only_whole_amounts_account_numbers_and_refs_go_to_the_bank", function()
    eq({ Money.amount(5), Money.amount(5.0), Money.account("1000000001"), Money.isRef("abcdefgh1") }, { 5, 5, "1000000001", true })
    for _, bad in ipairs({ 0, -1, 1.5, 0 / 0, math.huge, 1e13, "5", true, {} }) do
        eq(Money.amount(bad), nil)
    end
    for _, bad in ipairs({ "", "12a", "main:x", ("1"):rep(21), 5, {} }) do
        eq(Money.account(bad), nil)
    end
    for _, bad in ipairs({ "short", "with space", ("a"):rep(33), 5 }) do
        eq(Money.isRef(bad), false)
    end
end)

local Shop = load_module("raven_phone/shared/domain/shop.lua") or PhoneShop

test("shops_are_found_on_both_sides_of_a_line_and_the_closest_first", function()
    local grid = Shop.grid(25)
    local a, b, c = { x = -1.0, y = -1.0, z = 0.0 }, { x = 24.0, y = 1.0, z = 0.0 }, { x = 1.0, y = 1.0, z = 60.0 }
    for _, shop in ipairs({ a, b, c }) do
        grid.add(shop)
    end
    local at = { x = 1.0, y = 1.0, z = 0.0 }
    local found = grid.near(at, 25)
    eq({ #found, found[1][1] == a, found[2][1] == b, found[2][2] }, { 2, true, true, 23.0 })
    eq(#grid.near(at, 25, 1), 1)
    a.x = 900.0
    grid.add(a)
    grid.remove(b)
    grid.remove(b)
    eq(#grid.near(at, 25), 0)
    eq(#grid.near({ x = 901.0, y = 0.0, z = 0.0 }, 25), 1)
end)

test("the_config_of_shops_says_what_is_wrong", function()
    local function wrong(change)
        local config = { most = 1, hours = { 1 }, reach = 3, see = 25, pay = 3, apart = 1.5 }
        for key, value in pairs(change) do
            config[key] = value
        end
        return Shop.problem(config) or false
    end
    eq({ wrong({}), wrong({ more = { { job = "taxi", most = 2 } }, closed = { { x = 1.0, y = 1, z = 1, radius = 2 } } }) }, { false, false })
    eq(Shop.problem(nil) ~= nil, true)
    for _, bad in ipairs({ { most = "1" }, { most = 1.5 }, { hours = {} }, { hours = { "1" } }, { hours = { 0 } }, { see = 0 }, { pay = "3" }, { more = { { most = 2 } } }, { more = { { job = "a", hours = 5 } } }, { closed = { { x = 1 } } } }) do
        eq(type(wrong(bad)), "string")
    end
end)

test("the_pictures_of_a_post_are_each_there_once", function()
    local Post = load_module("raven_phone/shared/domain/post.lua")
    local isName = function(v) return type(v) == "string" and #v == 3 end
    eq(Post.names(false, 4, isName), {})
    eq(Post.names({ "abc", "def", "abc" }, 4, isName), { "abc", "def" })
    eq(Post.names({ "abc", 5 }, 4, isName), nil)
    eq(Post.names({ "abc", "def" }, 1, isName), nil)
    eq(Post.names("abc", 4, isName), nil)
    eq(Post.pictures({ { name = "abc", width = 9, height = 12 }, { name = "def", width = 3, height = 4 } }), "abc 9 12,def 3 4")
end)
