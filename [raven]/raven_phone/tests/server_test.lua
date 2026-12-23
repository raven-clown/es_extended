function vector3(x, y, z) return { x = x, y = y, z = z } end

local world

function GetGameTimer() return world.time end
function GetCurrentResourceName() return "raven_phone" end
function GetInvokingResource() return world.invoking end
function GetResourceState() return "missing" end
function GetResourcePath() return "/res" end
function RegisterCommand(name, fn) world.commands[name] = fn end
function SaveResourceFile(_, path, data) world.files[path] = data return 1 end
function LoadResourceFile(_, path) return world.files[path] end
os.remove = function(path) world.files[path:sub(6)] = nil end
function SetHttpHandler(fn) world.http = fn end
function PerformHttpRequest(url, cb, _, _, headers, options)
    world.asked[#world.asked + 1] = { url, headers.Range, options.followLocation }
    local answer = world.web[url]
    if answer then
        cb(answer[1], answer[2])
    end
end
function AddEventHandler(name, fn)
    world.handlers[name] = world.handlers[name] or {}
    table.insert(world.handlers[name], fn)
end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name:gsub("raven_phone:", ""), target, ... } end
function GetPlayers()
    local out = {}
    for id in pairs(world.players) do
        out[#out + 1] = tostring(id)
    end
    return out
end
function GetPlayerPed(id) return id end
function GetEntityHealth(id) return world.dead[id] and 0 or 200 end
function Player(id)
    return { state = { set = function(_, key, value) world.state[id] = value end } }
end

local function go(thread)
    local ok, wait = coroutine.resume(thread)
    if not ok then
        error(wait, 0)
    end
    if coroutine.status(thread) ~= "dead" then
        world.threads[#world.threads + 1] = { thread, world.time + (wait or 0) }
    end
end

function CreateThread(fn) go(coroutine.create(fn)) end
function Wait(ms) coroutine.yield(ms) end
function SetTimeout(ms, fn) world.threads[#world.threads + 1] = { coroutine.create(fn), world.time + ms } end

--@ Lets ms pass
local function pass(ms)
    local stop = world.time + ms
    while true do
        local at
        for i, entry in ipairs(world.threads) do
            if entry[2] <= stop and (not at or entry[2] < world.threads[at][2]) then
                at = i
            end
        end
        if not at then
            break
        end
        local entry = table.remove(world.threads, at)
        world.time = math.max(world.time, entry[2])
        go(entry[1])
    end
    world.time = stop
end

promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = {
    Await = function(p)
        while p.value == nil do
            coroutine.yield(10)
        end
        return p.value
    end,
    CreateThreadNow = CreateThread,
}

json = {
    encode = function(value)
        world.texts[#world.texts + 1] = value
        return "#" .. #world.texts
    end,
    decode = function(text)
        return world.texts[tonumber(text:match("^#(%d+)$"))]
    end,
}

MySQL = { ready = function(cb) cb() end, query = { await = function() end } }

local ESX = {
    GetPlayerIdFromIdentifier = function(identifier)
        for id, p in pairs(world.players) do
            if p.identifier == identifier then
                return id
            end
        end
    end,
    RegisterUsableItem = function(name, fn) world.usable[name] = fn end,
    DiscordLog = function(_, title, _, message) world.logs[#world.logs + 1] = title .. ": " .. message end,
}

exports = setmetatable({
    raven_core = {
        getSharedObject = function() return ESX end,
        secureEvent = function(_, name, options, fn) world.net[name:gsub("raven_phone:", "")] = { options, fn } return true end,
        getIdentifier = function(_, id) return world.players[id] and world.players[id].identifier end,
        getName = function(_, id) return "Player " .. id end,
        getItemCounts = function(_, id) return world.players[id] and world.players[id].items end,
        getJob = function(_, id) return world.players[id].job end,
        isItemGuarded = function(_, id) return world.guarded[id] == true end,
    },
}, { __call = function(_, name, fn) world.api[name] = fn end })

Console = { reply = function(text) world.console[#world.console + 1] = text end, loaded = function() end }
for _, kind in ipairs({ "error", "warning" }) do
    Console[kind] = function(part, text, ...) world.console[#world.console + 1] = kind .. " " .. part .. " " .. text:format(...) end
end

local function lossy(w, h, size)
    local body = "WEBPVP8 " .. string.pack("<I4", 10) .. "\0\0\0\x9d\x01\x2a" .. string.pack("<I2I2", w, h) .. ("\0"):rep(size or 20)
    return "RIFF" .. string.pack("<I4", #body) .. body
end

--@ A database of tables in place of the queries, with the same answers
local function database()
    local users, contacts, notes, media = {}, {}, {}, {}
    world.db = { users = users, contacts = contacts, notes = notes, media = media }
    local function by(key, value)
        for _, row in ipairs(users) do
            if row[key] == value then
                return row
            end
        end
    end
    local D = {}
    function D.Create() end
    function D.People(list)
        world.reads = world.reads + 1
        local out = {}
        for _, identifier in ipairs(list) do
            out[#out + 1] = by("identifier", identifier)
        end
        return out
    end
    function D.AddPerson(identifier, number)
        if by("identifier", identifier) or by("number", number) then
            return nil
        end
        users[#users + 1] = { uid = #users + 1, identifier = identifier, number = number, named = 0, code_size = 0 }
        Wait(5)
        return #users
    end
    function D.Open(uid) return users[uid] end
    function D.Who(number) return (by("number", number) or {}).identifier end
    function D.NumberOf(identifier) return (by("identifier", identifier) or {}).number end
    function D.SetNumber(identifier, number)
        local row = by("identifier", identifier)
        if not row or by("number", number) then
            return false
        end
        row.number = number
        return true
    end
    function D.Settings(uid, text) users[uid].settings = text end
    function D.Profile(uid, name, about, picture, named)
        local row = users[uid]
        row.name, row.about, row.picture, row.named = name, about, picture, named
    end
    function D.SetCode(uid, code) users[uid].code, users[uid].code_size = code, code and #code or 0 end
    function D.CheckCode(uid, code) return users[uid].code == code end
    function D.Contacts(uid)
        local out = {}
        for number, c in pairs(contacts[uid] or {}) do
            local u = by("number", number) or {}
            out[#out + 1] = { number = number, name = c.name, note = c.note, picture = c.picture, flags = c.flags, shown = u.name, about = u.about, face = u.picture }
        end
        return out
    end
    function D.CountContacts(uid, number, before)
        local own = contacts[uid] or {}
        local all = #D.Contacts(uid)
        Wait(5)
        return all, (own[number] or own[before]) ~= nil
    end
    function D.SaveContact(uid, c) contacts[uid] = contacts[uid] or {} contacts[uid][c.number] = c end
    function D.DropContact(uid, number) (contacts[uid] or {})[number] = nil end
    function D.Card(number) return by("number", number) end
    function D.Notes(uid)
        local out = {}
        for _, n in pairs(notes[uid] or {}) do
            out[#out + 1] = n
        end
        return out
    end
    function D.CountNotes(uid, id)
        local all = #D.Notes(uid)
        Wait(5)
        return all, (notes[uid] or {})[id] ~= nil
    end
    function D.SaveNote(uid, n) notes[uid] = notes[uid] or {} notes[uid][n.id] = n end
    function D.DropNote(uid, id) (notes[uid] or {})[id] = nil end
    function D.Pictures(uid)
        local out = {}
        for _, m in pairs(media) do
            if m.owner == uid then
                out[#out + 1] = m
            end
        end
        return out
    end
    function D.CountPictures(uid) return #D.Pictures(uid), #D.Pictures(uid) end
    function D.AddPicture(uid, p)
        p.owner = uid
        media[p.name] = p
        return 7
    end
    function D.OwnsPicture(uid, name)
        local m = media[name]
        return m and (not uid or m.owner == uid) and m.owner or nil
    end
    function D.DropPicture(_, name) media[name] = nil return true end
    function D.Wipe(uid)
        local rows = D.Pictures(uid)
        for _, m in ipairs(rows) do
            media[m.name] = nil
        end
        contacts[uid], notes[uid] = nil, nil
        users[uid].settings, users[uid].picture, users[uid].code, users[uid].code_size = nil, nil, nil, 0
        return rows
    end
    for name, fn in pairs(D) do
        Config["Database" .. name] = function(...)
            if world.dbDown and name ~= "Create" then
                error("no database")
            end
            return fn(...)
        end
    end
end

local function run(manifest, block)
    for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        if path ~= "@oxmysql/lib/MySQL.lua" and path ~= "@raven_core/console.lua" then
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_phone/" .. path)
        end
        if path == "config/config.database.lua" then
            database()
        end
    end
end

local function start(before)
    world = {
        time = 100000, handlers = {}, sent = {}, logs = {}, api = {}, threads = {}, console = {}, commands = {}, dead = {}, guarded = {}, texts = {}, usable = {},
        files = {}, web = {}, asked = {}, net = {}, state = {}, reads = 0,
        players = {
            [1] = { identifier = "char:one", items = { phone_pro_max = 1 }, job = { name = "taxi", grade = 1 } },
            [2] = { identifier = "char:two", items = {}, job = { name = "none", grade = 0 } },
        },
    }
    for _, name in ipairs({ "Config", "PhoneText", "PhoneNumber", "PhoneSettings", "PhoneApps", "PhonePicture", "PhoneSecret", "PhonePeople", "PhonePictures", "PhoneServerApps" }) do
        _G[name] = nil
    end
    local manifest = __read("raven_phone/fxmanifest.lua")
    run(manifest, "shared_scripts")
    if before then
        before()
    end
    run(manifest, "server_scripts")
    pass(1000)
end

local function fire(id, name, ...)
    pass(1000)
    world.net[name][2](id, ...)
    pass(20000)
end

local function last(name, id)
    for i = #world.sent, 1, -1 do
        if world.sent[i][1] == name and (not id or world.sent[i][2] == id) then
            return world.sent[i]
        end
    end
end

local function key(value)
    return type(value) == "number" and RavenNotice.new(Config.Locale).key(value) or value
end

--@ What the page gets for a request: the value and why
local function ask(id, name, what, ...)
    world.sent = {}
    fire(id, name, 5, what, ...)
    local answer = last("answer", id)
    if not answer then
        return "silent"
    end
    return answer[4], key(answer[5])
end

local function request(method, path, body, headers)
    local got = {}
    headers = headers or body and { ["Content-Length"] = tostring(#body) }
    world.http({ method = method, path = path, headers = headers or {}, setDataHandler = function(fn) fn(body) end },
        { writeHead = function(status, h) got.status, got.headers = status, h end, send = function(text) got.body = text end })
    pass(100)
    return got
end

test("a_phone_opens_with_the_item_and_gets_one_number_for_ever", function()
    start()
    fire(1, "open", true, 1, false, true)
    local opened = last("open", 1)
    eq({ opened[3], opened[4], #opened[5].number, opened[5].name }, { true, 1, 10, "Player 1" })
    eq(world.state[1], 1)
    eq(world.api.getNumber(1), opened[5].number)
    eq(world.api.getNumber("char:one"), opened[5].number)
    eq({ world.api.getPlayer(opened[5].number) }, { 1, "char:one" })
    eq(world.api.isOpen(1), true)
    fire(1, "open", false, 1, true)
    eq({ world.api.isOpen(1), world.state[1] }, { false, 17 })
    fire(1, "open", false, 1, false)
    eq(world.state[1], nil)
    fire(1, "open", true, 1, false, false)
    eq(last("open", 1)[5], nil)
end)

test("no_item_dead_or_cuffed_keeps_the_phone_away_and_says_why", function()
    start()
    fire(2, "open", true, 1, false, true)
    eq({ last("open", 2)[3], key(last("open", 2)[4]) }, { false, "no_phone" })
    world.dead[1] = true
    fire(1, "open", true, 1, false, true)
    eq({ last("open", 1)[3], key(last("open", 1)[4]) }, { false, "dead" })
    world.dead[1] = nil
    world.guarded[1] = true
    fire(1, "open", true, 1, false, true)
    eq(key(last("open", 1)[4]), "guarded")
    eq({ ask(1, "self", "contacts") }, { false, "guarded" })
    eq(world.state[1], nil)
end)

test("a_hook_can_say_no_with_its_own_words", function()
    start()
    Config.Hooks.CanOpen = function() return false, "Not in here" end
    fire(1, "open", true, 1, false, true)
    eq({ last("open", 1)[3], last("open", 1)[4] }, { false, "Not in here" })
end)

test("many_players_at_once_are_read_in_one_query", function()
    start(function()
        for i = 3, 80 do
            world.players[i] = { identifier = "char:" .. i, items = { phone_pro_max = 1 } }
        end
    end)
    eq(world.reads, 1)
end)

test("a_broken_database_is_said_and_the_next_try_works", function()
    start()
    world.dbDown = true
    fire(1, "open", true, 1, false, true)
    eq(key(last("open", 1)[4]), "failed")
    world.dbDown = false
    fire(1, "open", true, 1, false, true)
    eq(last("open", 1)[3], true)
    world.dbDown = true
    eq({ ask(1, "self", "note", 1, "a", "b", 0, true) }, { false, "failed" })
end)

test("contacts_are_checked_and_show_the_card_of_the_other", function()
    start()
    world.players[2].items.phone_pro_max = 1
    local other = world.api.getNumber(2) or (pass(1000) and nil) or world.api.getNumber(2)
    ask(2, "self", "profile", "Mint", "Taxi driver", false)
    eq(ask(1, "self", "contact", other, "My driver", "", false, 1, false), { "Mint", "Taxi driver", false })
    eq(ask(1, "self", "contacts"), { { other, "My driver", "", false, 1, "Mint", "Taxi driver", false } })
    eq({ ask(1, "self", "contact", "abc", "x", "", false, 0, false) }, { false, "number_bad" })
    eq({ ask(1, "self", "contact", "0812345678", "", "", false, 0, false) }, { false, "contact_name" })
    eq({ ask(1, "self", "contact", "0812345678", "x", "", "k3f0x9a2m7qd", 0, false) }, { false, "picture_gone" })
    ask(1, "self", "contact", "0812345678", "Moved", "", false, 9, other)
    eq(ask(1, "self", "contacts"), { { "0812345678", "Moved", "", false, 0, false, false, false } })
    Config.Limits.contacts = 1
    eq({ ask(1, "self", "contact", "0812345679", "x", "", false, 0, false) }, { false, "contacts_full" })
end)

test("the_limits_hold_whatever_the_page_says", function()
    start()
    fire(1, "open", true, 1, false, true)
    Config.Limits.notes, Config.Limits.contacts = 2, 2
    for i = 1, 5 do
        world.net.self[2](1, i, "note", i, "a", "b", 0, false)
        world.net.self[2](1, i, "contact", "081234567" .. i, "x", "", false, 0, "0899999999")
    end
    pass(5000)
    eq(#Config.DatabaseNotes(1), 2)
    eq(#Config.DatabaseContacts(1), 2)
    eq({ ask(1, "self", "note", 9, "a", "b", 0) }, { false, "notes_full" })
    eq(type(ask(1, "self", "note", 1, "again", "b", 0)), "number")
    eq(type(ask(1, "self", "contact", "0812345679", "moved", "", false, 0, "0812345671")), "table")
    eq({ #Config.DatabaseContacts(1), ask(1, "self", "contact", "0812345671", "x", "", false, 0, "0812345675") }, { 2, false, "contacts_full" })
end)

test("the_light_alone_asks_the_same_as_the_phone", function()
    start()
    world.guarded[1] = true
    fire(1, "open", false, 1, true)
    eq(world.state[1], nil)
    world.guarded[1] = nil
    fire(1, "open", false, 1, true)
    eq(world.state[1], 17)
    Config.Hooks.CanOpen = function() return false end
    fire(1, "open", false, 1, true)
    eq(world.state[1], nil)
end)

test("a_name_changes_once_a_day_and_the_picture_always", function()
    start()
    eq(ask(1, "self", "profile", "Fern", "", false), 0)
    eq(type(ask(1, "self", "profile", "Fern B", "", false)), "number")
    eq({ ask(1, "self", "profile", "Fern C", "", false) }, { false, "name_wait" })
    eq(type(ask(1, "self", "profile", "Fern B", "Hello", false)), "number")
    eq({ ask(1, "self", "profile", "", "", false) }, { false, "name_bad" })
end)

test("the_passcode_is_checked_here_and_wrong_tries_wait", function()
    start()
    fire(1, "open", true, 1, false, true)
    eq({ ask(1, "self", "passcode", false, "12") }, { false, "code_wrong" })
    eq(ask(1, "self", "passcode", false, "1234"), true)
    eq({ ask(1, "self", "passcode", false, false) }, { false, "code_wrong" })
    eq(ask(1, "self", "unlock", "1234"), { true })
    for _ = 1, 4 do
        eq(ask(1, "self", "unlock", "0000"), { false, 0 })
    end
    eq(ask(1, "self", "unlock", "0000"), { false, 60 })
    eq(ask(1, "self", "unlock", "1234")[1], false)
    pass(60000)
    eq(ask(1, "self", "unlock", "1234"), { true })
    eq(ask(1, "self", "passcode", "1234", false), true)
    eq(ask(1, "self", "unlock", "x"), { true })
end)

test("settings_are_cleaned_before_they_are_saved", function()
    start()
    fire(1, "open", true, 1, false, true)
    world.texts[1] = { theme = "light", evil = ("x"):rep(5000) }
    eq(ask(1, "self", "settings", "#1"), true)
    local saved = world.texts[tonumber(world.db.users[1].settings:sub(2))]
    eq({ saved.theme, saved.evil }, { "light", nil })
    eq({ ask(1, "self", "settings", "nonsense") }, { false, "failed" })
end)

test("a_link_becomes_a_picture_of_the_server_and_the_link_is_gone", function()
    start()
    fire(1, "open", true, 1, false, true)
    local url = "https://cdn.discordapp.com/attachments/1/2/cat.png?ex=" .. ("f"):rep(200)
    world.web[url] = { 200, lossy(3000, 2000) }
    local token = ask(1, "picture", "link", url)
    eq(#token, 32)
    eq(world.asked[1], { url, "bytes=0-8388608", false })
    local got = request("GET", "/in/" .. token)
    eq({ got.status, got.body, got.headers["Content-Type"] }, { 200, lossy(3000, 2000), "image/webp" })
    eq(request("GET", "/in/" .. token).status, 404)

    local big, small = lossy(1280, 853, 900), lossy(256, 170, 60)
    local ticket = ask(1, "picture", "ticket", #big, #small)
    got = request("POST", "/up/" .. ticket, big .. small, { ["Content-Length"] = tostring(#big + #small) })
    eq(got.status, 200)
    local row = world.texts[tonumber(got.body:sub(2))]
    eq({ #row.name, row.width, row.height, row.id }, { 12, 1280, 853, 7 })
    eq({ world.files["pictures/" .. row.name .. ".webp"], world.files["pictures/" .. row.name .. "_s.webp"] }, { big, small })
    eq(request("POST", "/up/" .. ticket, big .. small).status, 404)
    got = request("GET", "/p/" .. row.name .. ".webp")
    eq({ got.status, got.body, got.headers["Cache-Control"] }, { 200, big, "public, max-age=31536000, immutable" })
    eq(type(ask(1, "self", "profile", "Fern", "", row.name)), "number")

    eq({ ask(1, "picture", "drop", "k3f0x9a2m7qd") }, { false, "picture_gone" })
    eq(world.api.removePicture(row.name), true)
    eq(next(world.files), nil)
end)

test("links_and_files_that_are_no_pictures_are_refused", function()
    start()
    fire(1, "open", true, 1, false, true)
    local function why(url)
        local _, reason = ask(1, "picture", "link", url)
        return reason
    end
    world.web["https://imgur.com/page"] = { 200, "<html>" .. ("x"):rep(100) }
    world.web["https://imgur.com/moved"] = { 302, "" }
    world.web["https://imgur.com/gone"] = { 404, "" }
    world.web["https://imgur.com/big"] = { 200, ("x"):rep(8192 * 1024 + 1) }
    eq(why("https://imgur.com/page"), "link_type")
    eq(why("https://imgur.com/moved"), "link_moved")
    eq(why("https://imgur.com/gone"), "link_gone")
    eq(why("https://imgur.com/big"), "link_big")
    eq(why("https://imgur.com/silent"), "link_slow")
    eq(why("http://10.0.0.1/"), "link_https")
    eq(#world.asked, 5)

    local function send(big, small, body)
        local ticket = ask(1, "picture", "ticket", #big, #small)
        return request("POST", "/up/" .. ticket, body or big .. small).status
    end
    eq(send(lossy(9000, 10), lossy(10, 10)), 400)
    eq(send(lossy(10, 10), ("<html>"):rep(20)), 400)
    eq(send(lossy(10, 10), lossy(10, 10), "short"), 413)
    eq(send(lossy(10, 10), lossy(10, 10)), 200)
    eq({ ask(1, "picture", "ticket", 99999999, 100) }, { false, "picture_big" })
    eq({ ask(1, "picture", "ticket", "9", {}) }, { false, "picture_big" })
    Config.Pictures.most = 1
    eq({ ask(1, "picture", "ticket", 100, 100) }, { false, "picture_most" })
    eq(request("GET", "/p/../fxmanifest.lua").status, 404)
    eq(request("GET", "/").status, 404)
end)

test("removing_pictures_gives_no_new_tries", function()
    start()
    fire(1, "open", true, 1, false, true)
    Config.Pictures.hourly, Config.Pictures.links = 2, 3
    local one = lossy(10, 10)
    for _ = 1, 2 do
        eq(request("POST", "/up/" .. ask(1, "picture", "ticket", #one, #one), one .. one).status, 200)
        eq(world.api.removePicture((next(world.db.media))), true)
    end
    eq({ ask(1, "picture", "ticket", #one, #one) }, { false, "picture_hourly" })
    pass(3600000)
    local ticket = ask(1, "picture", "ticket", #one, #one)
    eq(request("POST", "/up/" .. ticket, one .. one, {}).status, 411)
    ticket = ask(1, "picture", "ticket", #one, #one)
    eq(request("POST", "/up/" .. ticket, one .. one, { ["transfer-encoding"] = "chunked", ["Content-Length"] = tostring(#one * 2) }).status, 411)

    world.web["https://imgur.com/a"] = { 200, one }
    local first = ask(1, "picture", "link", "https://imgur.com/a")
    local second = ask(1, "picture", "link", "https://imgur.com/a")
    eq({ request("GET", "/in/" .. first).status, request("GET", "/in/" .. second).status }, { 404, 200 })
    ask(1, "picture", "link", "https://imgur.com/a")
    eq({ ask(1, "picture", "link", "https://imgur.com/a") }, { false, "picture_hourly" })
end)

test("another_resource_adds_an_app_and_takes_it_along_when_it_stops", function()
    start()
    world.invoking = "my_taxi"
    local seen
    eq(world.api.addApp({ id = "taxi", label = "Taxi", jobs = { taxi = 1 }, page = function(id, page, data)
        seen = { id, page, data }
        return { title = "Rides", rows = { { title = "Bank", action = "take", data = 3 } } }
    end, action = function(_, name, data) return { say = name .. data } end }), true)
    eq(last("apps")[3][1].label, "Taxi")
    world.invoking = "other"
    eq(world.api.addApp({ id = "taxi", label = "Fake", page = print }), false)
    eq(world.api.removeApp("taxi"), false)
    eq(ask(1, "app", "page", "taxi", "rides", 4).title, "Rides")
    eq(seen, { 1, "rides", 4 })
    eq(ask(1, "app", "action", "taxi", "take", 3).say, "take3")
    world.players[2].items.phone_pro_max = 1
    eq({ ask(2, "app", "page", "taxi") }, { false, "app_job" })
    eq({ ask(1, "app", "page", "nothing") }, { false, "app_gone" })
    for _, fn in ipairs(world.handlers.onResourceStop) do
        fn("my_taxi")
    end
    eq({ last("apps")[3], last("apps")[4] }, { nil, "taxi" })
    eq({ ask(1, "app", "page", "taxi") }, { false, "app_gone" })
end)

test("a_slow_or_broken_app_never_holds_the_phone", function()
    start()
    world.api.addApp({ id = "slow", label = "Slow", page = function() Wait(60000) end, action = function() error("oh") end })
    eq({ ask(1, "app", "page", "slow") }, { false, "app_slow" })
    eq({ ask(1, "app", "action", "slow", "x") }, { false, "app_failed" })
end)

test("a_notification_reaches_who_has_a_phone", function()
    start()
    eq(world.api.notify(1, { app = "taxi", title = "Taxi", text = "Your ride is here", sound = false }), true)
    eq(last("push", 1)[4], { app = "taxi", title = "Taxi", text = "Your ride is here", silent = true })
    eq(world.api.notify(2, { title = "x", text = "y" }), false)
    eq(world.api.notify({ 1, 2 }, { title = "x", text = "y" }), true)
    eq(world.api.notify(1, { title = "", text = "" }), false)
    eq(world.api.notify(1, "x"), false)
    local number
    CreateThread(function() number = world.api.getNumber(1) end)
    pass(1000)
    eq(world.api.notify(number, { title = "x", text = "y" }), true)
end)

test("a_number_can_be_changed_but_never_shared", function()
    start()
    CreateThread(function() world.api.getNumber(1) world.api.getNumber(2) end)
    pass(1000)
    eq({ world.api.setNumber(1, "099-999-9999") }, { true })
    eq({ world.api.setNumber("char:two", "0999999999") }, { false, "taken" })
    eq({ world.api.setNumber(1, "x") }, { false, "bad" })
    eq({ world.api.getPlayer("099 999 9999") }, { 1, "char:one" })
    eq(last("push", 1), { "push", 1, "number", "0999999999" })
end)

test("erasing_needs_the_passcode_and_keeps_the_number", function()
    start()
    fire(1, "open", true, 1, false, true)
    local number = last("open", 1)[5].number
    ask(1, "self", "passcode", false, "1234")
    ask(1, "self", "contact", "0812345678", "x", "", false, 0, false)
    eq({ ask(1, "self", "wipe", "0000") }, { false, "code_wrong" })
    local new = ask(1, "self", "wipe", "1234")
    eq({ new.number, new.code, #world.db.users }, { number, nil, 1 })
    eq(ask(1, "self", "contacts"), {})
end)

test("requests_nobody_knows_are_ignored", function()
    start()
    eq(ask(1, "self", "drop table"), "silent")
    eq(ask(1, "self", {}), "silent")
    eq(ask(9, "self", "contacts"), false)
end)

test("leaving_takes_the_phone_out_of_the_hand", function()
    start()
    fire(1, "open", true, 1, false, true)
    world.handlers["esx:playerLogout"][1](1)
    eq({ world.state[1], world.api.isOpen(1), world.api.hasPhone(1) }, { nil, false, true })
    eq({ world.api.getPlayer(world.db.users[1].number) }, { false, "char:one" })
end)
