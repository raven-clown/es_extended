local Text = load_module("raven_phone/shared/domain/text.lua")
local Number = load_module("raven_phone/shared/domain/number.lua")
local Settings = load_module("raven_phone/shared/domain/settings.lua")
local Picture = load_module("raven_phone/shared/domain/picture.lua")
local Apps = load_module("raven_phone/shared/domain/apps.lua")
local Secret = load_module("raven_phone/shared/domain/secret.lua")

for _, name in ipairs({ "general", "models", "apps", "pictures", "sounds" }) do
    vector3 = vector3 or function(x, y, z) return { x = x, y = y, z = z } end
    load_module(("raven_phone/config/config.%s.lua"):format(name))
end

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
    eq(s.dock, { "contacts", "photos", "clock", "settings" })
    eq(s.pages, { { "weather", "notes", "calculator", "store" } })
    eq(Settings.clean(nil, Config), s)
    eq(Settings.clean(s, Config), s)
end)

test("settings_keep_only_what_is_known", function()
    local s = Settings.clean({
        theme = "pink", clock = "game", hour24 = "yes", text = 9, lock = "p:0123456789ab", home = "../../x", ring = "harbor", ping = "nothing", finish = "ink",
        quiet = { on = 1, from = 1320, to = 9999 }, apps = { "bank", "bank", "BAD ID", "taxi" }, gone = { "notes" }, away = "x", mute = { chat = 2, x = 9, ["A B"] = 1 },
        pages = { { "clock", "clock", "notes" }, {}, { "clock" } }, dock = { "a", "b", "c", "d", "e" }, evil = true,
    }, Config)
    eq({ s.theme, s.clock, s.hour24, s.text, s.lock, s.home, s.ring, s.ping, s.finish }, { "dark", "game", true, 1, "p:0123456789ab", "wine", "harbor", "drop", "ink" })
    eq(s.quiet, { on = false, from = 1320, to = 0 })
    eq({ s.apps, s.gone, s.away, s.mute }, { { "bank", "taxi" }, { "notes" }, {}, { chat = 2 } })
    eq(s.pages, { { "clock", "notes" } })
    eq(s.dock, { "a", "b", "c", "d" })
    eq(s.evil, nil)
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
