--@ Where the files of the pictures are: a folder, or a store that speaks the S3 protocol

local convars, asked, answer, timers, said

function GetConvar(name, value) return convars[name] or value end
function GetCurrentResourceName() return "raven_phone" end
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
    raven_phone_store = "https://store.example.com:9000/some/", raven_phone_store_bucket = "phone", raven_phone_store_region = "eu-west-1",
    raven_phone_store_key = "KEYID", raven_phone_store_secret = "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY",
}

local function start(values, public)
    convars, asked, answer, timers, said = values or {}, {}, nil, {}, {}
    Config = { Pictures = { folder = "pictures", public = public } }
    load_module("raven_phone/shared/domain/secret.lua")
    load_module("raven_phone/shared/domain/sign.lua")
    load_module("raven_phone/config/functions/config.storage.server.lua")
end

test("the_signature_is_the_one_every_store_works_out", function()
    start()
    local got = PhoneSign.headers({ method = "PUT", host = "store.example.com:9000", path = "/some/phone/k3f0x9a2m7qd_s.webp", region = "eu-west-1", key = "KEYID", secret = FULL.raven_phone_store_secret, now = 1798160523 })
    eq(got["x-amz-date"], "20261225T010203Z")
    eq(got.Authorization, "AWS4-HMAC-SHA256 Credential=KEYID/20261225/eu-west-1/s3/aws4_request, SignedHeaders=host;x-amz-content-sha256;x-amz-date, Signature=3f9edde3b7c26652c1d0b315461eac3cf70dd9f502208690ad57e03569196a5b")
    eq((PhoneSign.hmac(("k"):rep(100), "text"):gsub(".", function(c) return ("%02x"):format(c:byte()) end)), "5964a5c58b736800917a8e85cf03892e9ab8a997a15175b1d876119624a9b699")
end)

test("an_address_is_https_and_nothing_else", function()
    start()
    eq({ PhoneSign.address("https://a.b/") }, { "a.b", "" })
    eq({ PhoneSign.address("https://a.b:9000/some/") }, { "a.b:9000", "/some" })
    for _, bad in ipairs({ "http://a.b", "https://", "https://a.b/x y", "https://a.b/?x=1", "a.b", "https://u:p@a.b" }) do
        eq({ bad, PhoneSign.address(bad) }, { bad })
    end
end)

test("pictures_go_to_the_store_and_come_back", function()
    start(FULL, "https://pictures.example.com")
    eq(said, {})
    answer = { 200, "" }
    eq(Config.StorageSave("k3f0x9a2m7qd.webp", "data"), true)
    eq({ asked[1].url, asked[1].method, asked[1].data, asked[1].headers["Content-Type"], asked[1].options.followLocation }, { "https://store.example.com:9000/some/phone/k3f0x9a2m7qd.webp", "PUT", "data", "image/webp", false })
    answer = { 200, "data" }
    eq(Config.StorageRead("k3f0x9a2m7qd.webp"), "data")
    answer = { 204 }
    eq(Config.StorageRemove("k3f0x9a2m7qd.webp"), true)
    eq({ asked[3].method, #said }, { "DELETE", 0 })
    answer = { 404 }
    eq({ select("#", Config.StorageRead("k3f0x9a2m7qd.webp")), select(2, Config.StorageRead("k3f0x9a2m7qd.webp")) }, { 2, true })
    eq(Config.StorageRemove("k3f0x9a2m7qd.webp"), true)
    eq(#said, 0)
    --@ A store that is away does not say that the picture is gone
    for _, status in ipairs({ 0, 403, 500 }) do
        answer = { status }
        eq({ status, select(2, Config.StorageRead("a.webp")), Config.StorageRemove("a.webp") }, { status, false, false })
    end
end)

test("a_store_that_fails_or_does_not_answer_saves_nothing_and_never_tells_its_key", function()
    start(FULL, "https://pictures.example.com")
    answer = { 403, "" }
    eq(Config.StorageSave("a.webp", "data"), false)
    answer = nil
    eq({ Config.StorageSave("a.webp", "data"), (Config.StorageRead("a.webp")) }, { false })
    eq(#said, 2)
    for _, line in ipairs(said) do
        eq({ line:find("KEYID", 1, true), line:find("wJalr", 1, true) }, {})
    end
end)

test("a_store_that_is_set_up_wrong_is_said_once_and_asked_never", function()
    for name, value in pairs({ raven_phone_store = "http://store.example.com", raven_phone_store_bucket = "a/b", raven_phone_store_key = "", raven_phone_store_secret = "" }) do
        local values = {}
        for k, v in pairs(FULL) do
            values[k] = v
        end
        values[name] = value
        start(values, "https://pictures.example.com")
        eq({ name, #said, Config.StorageSave("a.webp", "data"), #asked }, { name, 1, false, 0 })
    end
    start(FULL)
    eq({ #said, said[1]:sub(1, 7) }, { 1, "warning" })
end)

test("without_a_store_the_files_are_in_the_folder", function()
    start()
    local saved
    function SaveResourceFile(resource, path, data, size) saved = { resource, path, data, size } return 1 end
    eq(Config.StorageSave("a.webp", "data"), true)
    eq({ saved, #asked }, { { "raven_phone", "pictures/a.webp", "data", 4 }, 0 })
end)

--@ Players can read what is set with setr and every file the game loads for them
test("the_keys_of_the_store_are_only_known_to_the_server", function()
    local manifest = __read("raven_phone/fxmanifest.lua")
    for block in manifest:gmatch("%w+_scripts%s*%b{}") do
        if not block:find("^server") then
            eq({ block:find("storage", 1, true), block:find("domain/sign", 1, true) }, {})
        end
    end
end)
