local TOKEN <const> = "a-long-key-for-the-log-page"
local KIT <const> = "a-key-that-only-kit-has-got"
local page

local function boot(proxies)
    Config = { Http = { Enabled = true, MaxFails = 2, LockSeconds = 60, Proxies = proxies }, Categories = {}, Labels = {} }
    GetCurrentResourceName = function() return "raven_logs" end
    GetConvar = function(name) return name == "raven_logs_key_kit" and KIT or TOKEN end
    SetHttpHandler = function(fn) page = fn end
    CreateThread = function() end
    AddEventHandler = function() end
    json = { encode = function() return "{}" end }
    History = { enabled = true }
    Economy = { enabled = true }
    Store, Media = {}, {}
    City = { enabled = true, may = function(reader) return reader.may end, view = function() end, calls = function() end, chats = function() end, chat = function() end }
    Config.City = { Parts = { gang = true, messages = true } }
    Config.Roles = { shared = { gang = true, messages = true }, lead = { messages = true } }
    Config.Staff = { kit = "lead" }
    load_module("raven_logs/shared/domain/access.lua")
    load_module("raven_logs/server/http.lua")
end

local function ask(address, key, forwarded, path)
    local status
    page({ path = path or "/api/nothing", method = "GET", address = address, headers = { Authorization = "Bearer " .. key, ["X-Forwarded-For"] = forwarded } },
        { writeHead = function(code) status = code end, send = function() end })
    return status
end

test("an_address_is_locked_after_too_many_wrong_keys", function()
    boot()
    eq({ ask("1.1.1.1:5000", "x"), ask("1.1.1.1:5001", "x"), ask("1.1.1.1:5002", TOKEN) }, { 401, 401, 429 })
    eq(ask("2.2.2.2:5000", TOKEN) ~= 429, true)
end)

test("chats_open_with_the_key_of_a_person_only", function()
    boot()
    eq({ ask("1.1.1.1:1", TOKEN, nil, "/api/chat?chat=5"), ask("1.1.1.1:1", TOKEN, nil, "/api/chats") }, { 403, 403 })
    eq({ ask("1.1.1.1:1", KIT, nil, "/api/chat?chat=5"), ask("1.1.1.1:1", KIT, nil, "/api/calls") }, { nil, 403 })
end)

test("a_visitor_can_not_choose_an_address", function()
    boot({ "127.0.0.1" })
    eq({ ask("1.1.1.1:1", "x", "3.3.3.3"), ask("1.1.1.1:1", "x", "4.4.4.4"), ask("1.1.1.1:1", TOKEN, "5.5.5.5") }, { 401, 401, 429 })
end)

test("behind_the_own_proxy_each_visitor_has_their_own_address", function()
    boot({ "127.0.0.1" })
    eq({ ask("127.0.0.1:1", "x", "9.9.9.9, 3.3.3.3"), ask("127.0.0.1:1", "x", "8.8.8.8, 3.3.3.3") }, { 401, 401 })
    eq(ask("127.0.0.1:1", TOKEN, "7.7.7.7, 3.3.3.3"), 429)
    eq(ask("127.0.0.1:1", TOKEN, "3.3.3.3, 6.6.6.6") ~= 429, true)
end)

test("addresses_with_old_wrong_keys_are_forgotten", function()
    local real, now = os.time, 1000
    os.time = function() return now end
    boot()
    collectgarbage()
    local before = collectgarbage("count")
    for i = 1, 20000 do
        ask(("2001:db8::%x"):format(i), "x")
    end
    now = now + 61
    ask("1.1.1.1:1", "x")
    collectgarbage()
    local grown = collectgarbage("count") - before
    os.time = real
    eq(grown < 400, true)
    eq(ask("1.1.1.1:1", "x"), 401)
end)
