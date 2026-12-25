--@ What a logo may be, who it belongs to and where its file is: a folder, or a store that speaks the S3 protocol

local convars, asked, answer, timers, said

function GetConvar(name, value) return convars[name] or value end
function GetCurrentResourceName() return "raven_gangsystem" end
function GetResourcePath() return "/res" end
function SetTimeout(_, run) timers[#timers + 1] = run end
promise = { new = function() return { resolve = function(self, value) self.value = value end } end }
Citizen = { Await = function(got)
    for _, run in ipairs(got.value and {} or timers) do run() end
    timers = {}
    return got.value
end }
function PerformHttpRequest(url, cb, method, data, headers, options)
    asked[#asked + 1] = { url = url, method = method, data = data, headers = headers, options = options }
    if answer then
        cb(answer[1], answer[2])
    end
end
Console = {}
for _, kind in ipairs({ "error", "warning" }) do
    Console[kind] = function(_, text, ...) said[#said + 1] = kind .. " " .. text:format(...) end
end

local FULL <const> = {
    raven_gangsystem_store = "https://store.example.com:9000/some/", raven_gangsystem_store_bucket = "gangs", raven_gangsystem_store_region = "eu-west-1",
    raven_gangsystem_store_key = "KEYID", raven_gangsystem_store_secret = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
}

local function start(values, public)
    convars, asked, answer, timers, said = values or {}, {}, nil, {}, {}
    Config = { Logo = { folder = "uploads", public = public } }
    load_module("raven_gangsystem/shared/domain/logo.lua")
    load_module("raven_gangsystem/shared/domain/sign.lua")
    load_module("raven_gangsystem/config/functions/config.logos.server.lua")
end

local function part(name, data) return string.pack(">I4", #data) .. name .. data .. "\0\0\0\0" end

local MARK <const> = "\x89PNG\r\n\x1a\n"
local BODY <const> = "\x78\x9c" .. ("x"):rep(40)

local function head(width, height, colour, depth) return part("IHDR", string.pack(">I4I4BBBBB", width, height, depth or 8, colour or 6, 0, 0, 0)) end

---@param parts string|nil Between the head and the picture
local function png(width, height, colour, parts, body)
    return MARK .. head(width, height, colour) .. (parts or "") .. part("IDAT", body or BODY) .. part("IEND", "")
end

test("a_whole_picture_is_kept_and_everything_beside_it_goes", function()
    start()
    local plain = png(512, 512)
    eq({ GangLogo.clean(plain) }, { plain, 512, 512, true })
    local told = MARK .. head(512, 512) .. part("tEXt", "Author\0Ann") .. part("eXIf", "place") .. part("gAMA", "\0\0\177\143") .. part("IDAT", BODY) .. part("tIME", "1234567") .. part("IEND", "")
    eq((GangLogo.clean(told)), png(512, 512, 6, part("gAMA", "\0\0\177\143")))
end)

test("a_file_that_only_says_it_is_a_picture_is_none", function()
    start()
    local good = png(512, 512)
    for name, bad in pairs({
        nothing = "", text = ("a"):rep(400), page = "<html><script>alert(1)</script></html>" .. (" "):rep(100),
        jpeg = "\xff\xd8\xff\xe0\0\16JFIF\0" .. ("x"):rep(200), gif = "GIF89a" .. ("x"):rep(200), webp = "RIFF\0\1\0\0WEBPVP8 " .. ("x"):rep(200),
        only_the_mark = MARK .. ("x"):rep(200), cut = good:sub(1, -5), without_an_end = good:sub(1, -13), more_behind = good .. "PK\3\4", twice = good .. good,
        without_a_picture = MARK .. head(512, 512) .. part("IEND", ""), no_sizes = png(0, 512), odd_colour = png(512, 512, 5),
        odd_depth = MARK .. head(512, 512, 6, 4) .. part("IDAT", BODY) .. part("IEND", ""), not_packed = png(512, 512, 6, nil, ("x"):rep(40)),
        head_twice = png(512, 512, 6, head(64, 64)), a_part_nobody_knows = png(512, 512, 6, part("ABCD", "x")), no_palette = png(512, 512, 3),
        longer_than_the_file = MARK .. head(512, 512) .. string.pack(">I4", 0xFFFFFFF0) .. "IDAT" .. BODY .. part("IEND", ""),
        split_picture = MARK .. head(512, 512) .. part("IDAT", BODY) .. part("tEXt", "x") .. part("IDAT", BODY) .. part("IEND", ""),
    }) do
        eq({ name, GangLogo.keep(bad, 512, 512, 100000) }, { name, nil, "logo_type" })
    end
    for _, bad in ipairs({ 1, true, {} }) do eq({ GangLogo.keep(bad, 512, 512, 100000) }, { nil, "logo_type" }) end
end)

test("the_size_and_the_shape_come_from_the_bytes", function()
    start()
    local function why(...) return select(2, GangLogo.keep(...)) end
    eq(why(png(512, 511), 512, 512, 100000), "logo_shape")
    eq(why(png(1024, 1024), 512, 512, 100000), "logo_shape")
    eq(why(png(4294967295, 4294967295), 512, 512, 100000), "logo_shape")
    eq(why(png(256, 256), 512, 512, 100000), "logo_small")
    eq(why(png(512, 512, 2), 512, 512, 100000), "logo_solid")
    eq(why(png(512, 512, 6, part("tEXt", ("x"):rep(500))), 512, 512, 400), "logo_big")
    eq(why(png(512, 512, 2, part("tRNS", "\0\0\0\0\0\0")), 512, 512, 100000), nil)
    eq(why(png(512, 512, 3, part("PLTE", ("x"):rep(6)) .. part("tRNS", "\0")), 512, 512, 100000), nil)
end)

test("the_name_of_a_file_never_leaves_the_folder", function()
    start()
    eq({ GangLogo.name("/k3f0x9a2m7qd"), GangLogo.files("k3f0x9a2m7qd") }, { "k3f0x9a2m7qd", "k3f0x9a2m7qd.png", "k3f0x9a2m7qd_s.png" })
    for _, bad in ipairs({ "k3f0x9a2m7qd", "/K3F0X9A2M7QD", "/../../server", "/k3f0x9a2m7q", "/k3f0x9a2m7qdd", "/k3f0x9a2m7q.", "/k3f0x9a2m7q\n", "", 5, {} }) do eq(GangLogo.name(bad), nil) end
    eq({ GangLogo.file("/logo/k3f0x9a2m7qd.png"), GangLogo.file("/logo/k3f0x9a2m7qd_s.png") }, { "k3f0x9a2m7qd.png", "k3f0x9a2m7qd_s.png" })
    for _, bad in ipairs({ "/", "/logo/", "/logo/../config/config.lua", "/logo/k3f0x9a2m7qd.lua", "/logo/k3f0x9a2m7qds.png", "/logo/k3f0x9a2m7qd_.png", "/logo/k3f0x9a2m7qd.png/..", "/logo/%2e%2e.png", "/logo/k3f0x9a2m7qd__s.png" }) do
        eq({ bad, GangLogo.file(bad) }, { bad })
    end
end)

test("a_logo_becomes_an_address_an_img_can_use", function()
    start()
    eq(GangLogo.address("https://a.b/c.png", "raven_gangsystem"), "https://a.b/c.png")
    eq(GangLogo.address("hawks.png", "raven_gangsystem"), "https://cfx-nui-raven_gangsystem/html/logos/hawks.png")
    eq(GangLogo.address("/k3f0x9a2m7qd", "raven_gangsystem", "http://1.2.3.4:30120/raven_gangsystem/logo"), "http://1.2.3.4:30120/raven_gangsystem/logo/k3f0x9a2m7qd.png")
    eq({ GangLogo.address("/k3f0x9a2m7qd", "raven_gangsystem"), GangLogo.address(nil, "x"), GangLogo.address("", "x") }, {})
    eq({ GangLogo.base({}, "http://a/r") }, { "http://a/r/logo", "http://a/r" })
    eq({ GangLogo.base({ url = "https://g.example.com/r/" }, "http://a/r") }, { "https://g.example.com/r/logo", "https://g.example.com/r" })
    eq({ GangLogo.base({ url = "javascript:x", public = "https://pics.example.com/" }, "http://a/r") }, { "https://pics.example.com", "http://a/r" })
end)

test("the_wait_is_counted_from_the_last_logo", function()
    start()
    eq({ GangLogo.waits(1000, 7, 1000), GangLogo.waits(1000, 7, 1000 + 7 * 86400), GangLogo.waits(nil, 7, 1000), GangLogo.waits(1000, 0, 1000) }, { 1000 + 7 * 86400 })
    eq(GangLogo.waits(1000, 0.5, 1000), 1000 + 43200)
end)

test("the_signature_is_the_one_every_store_works_out", function()
    start()
    local got = GangSign.headers({ method = "PUT", host = "store.example.com:9000", path = "/some/phone/k3f0x9a2m7qd_s.webp", region = "eu-west-1", key = "KEYID", secret = FULL.raven_gangsystem_store_secret, now = 1798160523 })
    eq(got["x-amz-date"], "20261225T010203Z")
    eq(got.Authorization, "AWS4-HMAC-SHA256 Credential=KEYID/20261225/eu-west-1/s3/aws4_request, SignedHeaders=host;x-amz-content-sha256;x-amz-date, Signature=3f9edde3b7c26652c1d0b315461eac3cf70dd9f502208690ad57e03569196a5b")
    eq(GangSign.sha256("abc"), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
end)

test("names_are_new_every_time_and_fit_as_a_logo", function()
    start()
    local make, seen = GangSign.maker("seed"), {}
    for i = 1, 200 do
        local name = GangSign.short(make(i))
        eq({ seen[name], GangLogo.name("/" .. name) }, { nil, name })
        seen[name] = true
    end
end)

test("without_a_store_the_files_are_in_the_folder", function()
    start()
    local saved
    function SaveResourceFile(resource, path, data, size) saved = { resource, path, data, size } return 1 end
    eq(Config.LogoSave("a.png", "data"), true)
    eq({ saved, #asked, Config.LogosOutside }, { { "raven_gangsystem", "uploads/a.png", "data", 4 }, 0 })
    function SaveResourceFile() return false end
    eq(Config.LogoSave("a.png", "data"), false)
end)

test("logos_go_to_the_store_and_come_back", function()
    start(FULL, "https://logos.example.com")
    eq({ said, Config.LogosOutside }, { {}, true })
    answer = { 200, "" }
    eq(Config.LogoSave("k3f0x9a2m7qd.png", "data"), true)
    eq({ asked[1].url, asked[1].method, asked[1].data, asked[1].headers["Content-Type"], asked[1].options.followLocation }, { "https://store.example.com:9000/some/gangs/k3f0x9a2m7qd.png", "PUT", "data", "image/png", false })
    answer = { 200, "data" }
    eq(Config.LogoRead("k3f0x9a2m7qd.png"), "data")
    for _, status in ipairs({ 204, 404 }) do
        answer = { status }
        eq(Config.LogoRemove("k3f0x9a2m7qd.png"), true)
    end
    eq(#said, 0)
end)

test("a_store_that_fails_or_does_not_answer_saves_nothing_and_never_tells_its_key", function()
    start(FULL, "https://logos.example.com")
    answer = { 403, "" }
    eq({ Config.LogoSave("a.png", "data"), Config.LogoRemove("a.png") }, { false, false })
    answer = nil
    eq({ Config.LogoSave("a.png", "data"), (Config.LogoRead("a.png")) }, { false })
    eq(#said, 3)
    for _, line in ipairs(said) do eq({ line:find("KEYID", 1, true), line:find("wJalr", 1, true) }, {}) end
end)

test("a_store_that_is_set_up_wrong_is_said_once_and_asked_never", function()
    for name, value in pairs({ raven_gangsystem_store = "http://store.example.com", raven_gangsystem_store_bucket = "a/b", raven_gangsystem_store_key = "", raven_gangsystem_store_secret = "" }) do
        local values = {}
        for k, v in pairs(FULL) do values[k] = v end
        values[name] = value
        start(values, "https://logos.example.com")
        eq({ name, #said, Config.LogoSave("a.png", "data"), #asked }, { name, 1, false, 0 })
    end
    start(FULL)
    eq({ #said, said[1]:sub(1, 7) }, { 1, "warning" })
end)

--@ Players can read what is set with setr and every file the game loads for them
test("the_keys_of_the_store_are_only_known_to_the_server", function()
    local manifest = __read("raven_gangsystem/fxmanifest.lua")
    for block in manifest:gmatch("%w+_scripts%s*%b{}") do
        if not block:find("^server") then
            eq({ block:find("config.logos", 1, true), block:find("domain/sign", 1, true) }, {})
        end
    end
    local files = manifest:match("files%s*(%b{})") or ""
    eq(files:find("uploads", 1, true), nil)
end)
