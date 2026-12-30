for _, name in ipairs({ "rules", "book", "frequency", "settings", "rooms", "tries", "desk", "secret", "picture" }) do
    load_module(("raven_radiolist/shared/domain/%s.lua"):format(name))
end

local BOOK <const> = RadioBook.new({ min = 1, max = 999, list = { { 1, label = "Police", jobs = { "police" } }, { 900, to = 949, private = true } } })

local clock
local function now()
    return clock
end

local function rooms(change)
    clock = 1000
    local options = { most = 200, perPlayer = 1, empty = 60, owner = "next" }
    for key, value in pairs(change or {}) do options[key] = value end
    return RadioRooms.new(options, now)
end

test("radio frequency: what a player can type", function()
    local frequency = RadioFrequency.new({ min = 1, max = 999.99, decimals = 2, numbers = 1000000 }, BOOK)
    for text, wanted in pairs({ ["67.67"] = 6767, ["67,6"] = 6760, [" 67 "] = 6700, ["067.05"] = 6705, ["67."] = 6700, ["5.000"] = 500 }) do
        eq(frequency.read(text), wanted, text)
    end
    eq({ frequency.read(67), frequency.read(67.67) }, { 6700, 6767 })
    for _, bad in ipairs({ "", ".", "-5", "6 7", "67.671", "1e3", "0x10", "12345678", "67.67.1", {}, true, 0 / 0, math.huge }) do
        eq(frequency.read(bad), nil, tostring(bad))
    end
end)

test("radio frequency: a channel for every one, never one of another script", function()
    local frequency = RadioFrequency.new({ min = 1, max = 999.99, decimals = 2, numbers = 1000000 }, BOOK)
    local seen = {}
    for number = frequency.min, frequency.max do
        local channel = frequency.channel(number)
        eq(seen[channel], nil)
        seen[channel] = true
        if frequency.of(channel) ~= number then error(("%d came back as %s"):format(number, tostring(frequency.of(channel)))) end
        if channel <= 1000000 then error("a room on a channel somebody can type") end
    end
    eq({ frequency.channel(6700), frequency.channel(6767), frequency.open(6700), frequency.open(6767) }, { 1006700, 1006767, 67 })
    eq({ frequency.text(67), frequency.text(1006700), frequency.text(1006767), frequency.text(1006705) }, { "67", "67", "67.67", "67.05" })
    eq({ frequency.of(67), frequency.of(0), frequency.of(1.5) }, {})
    local far = RadioFrequency.new({ numbers = 100000 }, RadioBook.new({ min = 1, max = 999, list = { { 200000, to = 200010, label = "Far" } } }))
    eq(far.channel(100) > 200010, true)
end)

test("radio frequency: the fixed and the private channels are nobody's room", function()
    local frequency = RadioFrequency.new({ min = 1, max = 999.99, decimals = 2, numbers = 1000000 }, BOOK)
    eq({ frequency.fits(6767) }, { true })
    for _, number in ipairs({ 100, 90000, 92500, 94900 }) do
        eq({ frequency.fits(number) }, { false, "room_fixed" })
    end
    eq({ frequency.fits(95000), frequency.fits(90050) }, { true, true })
    for _, number in ipairs({ 99, 100000, 67.5, false }) do
        eq({ frequency.fits(number) }, { false, "bad_frequency" })
    end
    eq({ frequency.fits(nil) }, { false, "bad_frequency" })
    local one = RadioFrequency.new({ decimals = 1 }, BOOK)
    eq({ one.fits(6770), (one.fits(6767)) }, { true, false })
    eq({ (RadioFrequency.new({ decimals = 0 }, BOOK).fits(6770)) }, { false })
    eq(RadioFrequency.new({ numbers = 5 }, BOOK).channel(150) > 999, true)
end)

test("radio settings: the files as they come have no mistake in them", function()
    Config = nil
    for _, name in ipairs({ "general", "features", "rooms", "pictures" }) do
        load_module(("raven_radiolist/config/config.%s.lua"):format(name))
    end
    local said = {}
    local settings = RadioSettings.read(Config, function(text) said[#said + 1] = text end)
    eq(said, {})
    eq({ settings.rooms.most, settings.rooms.perPlayer, settings.rooms.inside, settings.features.window }, { 200, 1, "allowed", true })
end)

test("radio settings: a mistake is told and the usual value counts", function()
    local said = {}
    local settings = RadioSettings.read({
        Features = { window = "yes", password = false, windows = true },
        Rooms = { min = 5, max = 2, owner = "me", empty = false, jobs = { "police" }, tries = { free = 0 }, password = { min = 4, max = 2 } },
    }, function(text) said[#said + 1] = text end)
    eq(#said, 6)
    eq({ settings.features.window, settings.features.password, settings.rooms.owner, settings.rooms.empty }, { true, false, "next", false })
    eq({ settings.rooms.min, settings.rooms.max, settings.rooms.tries.free, settings.rooms.password }, { 5, 999.99, 3, { min = 4, max = 24 } })
    eq({ RadioSettings.locks(settings.rooms, "police"), RadioSettings.locks(settings.rooms, "baker"), RadioSettings.locks(settings.rooms, nil) }, { true, false, false })
    local off = RadioSettings.read({ Features = { window = false } })
    for name, on in pairs(off.features) do eq(on, false, name) end
    eq(RadioSettings.read({}).features.window, true)
end)

test("radio settings: passwords", function()
    local rules = { password = { min = 2, max = 4 } }
    eq(RadioSettings.password(rules, "รหัส"), "รหัส")
    for _, bad in ipairs({ "a", "abcde", "a\n", "\xff\xfe", 1234, {} }) do
        eq(RadioSettings.password(rules, bad), nil)
    end
end)

test("radio rooms: who may come in", function()
    local list = rooms()
    list.add(67, 1, "abc")
    eq({ list.refuses(67, 1, { job = "police" }), list.refuses(67, 2, { job = "police" }) }, { nil, "room_password" })
    eq({ list.refuses(67, 2, {}) }, { "room_password" })
    eq({ list.unlock(67, 2, "abd"), list.refuses(67, 2, {}) }, { false, "room_password" })
    eq(list.unlock(67, 2, "abc"), true)
    eq(list.refuses(67, 2, {}), nil)
    list.setPassword(67, "new")
    eq({ list.refuses(67, 2, {}), list.refuses(67, 1, {}) }, { "room_password" })
    list.setPassword(67, nil)
    eq(list.refuses(67, 2, {}), nil)
    list.setJob(67, "police")
    eq({ list.refuses(67, 1, { job = "baker" }), list.refuses(67, 2, { job = "police" }) }, { "room_job" })
    eq({ list.owns(67, 1, { job = "baker" }), list.owns(67, 1, { job = "police" }), list.owns(68, 1, {}) }, { false, true, false })
end)

test("radio rooms: a new password keeps who is inside", function()
    local list = rooms()
    list.add(67, 1, "abc")
    list.unlock(67, 2, "abc")
    list.came(67, 2)
    list.setPassword(67, "new")
    eq(list.refuses(67, 2, {}), nil)
end)

test("radio rooms: how many there can be", function()
    local list = rooms({ most = 2, perPlayer = 1 })
    eq(list.full(1), nil)
    list.add(1, 1)
    eq({ list.full(1), list.full(2) }, { "room_yours" })
    eq(list.add(1, 2), nil)
    list.add(2, 2)
    eq({ list.full(3), list.full(nil) }, { "room_most", "room_most" })
    list.remove(2)
    eq({ list.full(3), list.many() }, { nil, 1 })
end)

test("radio rooms: the owner leaves", function()
    for how, wanted in pairs({ next = "owner", delete = "delete", keep = false }) do
        local list = rooms({ owner = how })
        list.add(67, 1)
        for id = 1, 3 do list.came(67, id) end
        eq(list.left(67, 1) or false, wanted, how)
        eq(list.at(67).owner, how == "next" and 2 or 1)
        eq(list.left(67, 1), nil)
    end
    local list = rooms()
    list.add(67, 1)
    list.came(67, 1)
    list.came(67, 2)
    eq({ list.left(67, 1, true), list.at(67).owner }, { nil, 1 })
end)

test("radio rooms: an owner who is gone for good", function()
    local list = rooms({ perPlayer = 0 })
    list.add(1, 1)
    list.add(2, 1)
    list.came(2, 5)
    eq({ list.forget(1) }, { {}, { 2 } })
    eq({ list.at(1).owner, list.at(2).owner }, { nil, 5 })
    eq({ list.came(1, 7), list.at(1).owner }, { "owner", 7 })
end)

test("radio rooms: without an end for empty rooms the ones nobody can own any more still go", function()
    local list = rooms({ empty = false })
    list.add(1, 1, "secret")
    clock = clock + 1e7
    eq(list.old(), {})
    eq({ list.forget(1) }, { { 1 }, {} })
end)

test("radio rooms: empty ones go away after a while", function()
    local list = rooms()
    list.add(1, 1)
    list.came(1, 1)
    list.add(2, 2)
    list.add(3, nil).script = "event"
    clock = clock + 59000
    eq(list.old(), {})
    clock = clock + 1000
    eq(list.old(), { 2 })
    list.left(1, 1)
    clock = clock + 59999
    eq(list.old(), { 2 })
    clock = clock + 1
    list.remove(2)
    eq(list.old(), { 1 })
end)

test("radio rooms: another frequency", function()
    local list = rooms()
    list.add(1, 1, "abc")
    list.came(1, 2)
    list.add(2, 3)
    eq({ list.move(1, 2), list.move(9, 10), list.move(1, 5) }, { false, false, true })
    eq({ list.at(5).channel, list.at(5).count, list.at(1) }, { 5, 1 })
    local there, gone = list.news()
    eq({ there, gone }, { { 2, 5 }, { 1 } })
    eq({ list.news() }, { {}, {} })
end)

test("radio rooms: a restart brings everything back but the rooms of scripts and who is gone", function()
    local list = rooms()
    list.add(1, 1, "abc", "police")
    list.came(1, 1)
    list.came(1, 2)
    list.unlock(1, 3, "abc")
    list.add(2, nil).script = "event"
    list.add(3, 9)
    local rows = list.pack()
    local again = rooms()
    again.unpack(rows, function(id) return id ~= 9 and id ~= 2 end, function(channel) return channel ~= 77 end)
    eq({ again.many(), again.at(1).password, again.at(1).job, again.at(1).owner, again.at(3).owner }, { 2, "abc", "police", 1 })
    eq({ again.refuses(1, 3, { job = "police" }), again.refuses(1, 2, { job = "police" }) }, { nil, "room_password" })
    again.came(1, 4)
    again.came(1, 1)
    eq(again.at(1).members[1] < again.at(1).members[4], true)
    again.unpack("nonsense", function() return true end, function() return true end)
    again.unpack({ false, { channel = "x" }, { channel = 8, keys = 5 } }, function() return true end, function() return true end)
    eq(again.many(), 3)
end)

test("radio tries: a few are free, then the wait doubles", function()
    clock = 0
    local tries = RadioTries.new({ free = 3, wait = 5, longest = 30, forget = 900 }, now)
    eq({ tries.wrong("a"), tries.wrong("a"), tries.wait("a") }, { 0, 0, 0 })
    eq({ tries.wrong("a"), tries.wait("a"), tries.wait("b") }, { 5, 5, 0 })
    clock = 5000
    eq({ tries.wait("a"), tries.wrong("a") }, { 0, 10 })
    clock = 15000
    eq(tries.wrong("a"), 20)
    clock = 35000
    eq({ tries.wrong("a"), tries.wrong("a") }, { 30, 30 })
    tries.sweep()
    clock = clock + 901000
    tries.sweep()
    eq(tries.wrong("a"), 0)
end)

local function desk()
    local self = RadioDesk.new()
    local function flush()
        local out = {}
        for i, message in ipairs(self.flush()) do
            out[i] = message
        end
        return out
    end
    return self, flush
end

local function person(channel, name, hidden)
    return { channel = channel, name = name, flags = 0, picture = 0, hidden = hidden or false }
end

test("radio desk: nothing is said while no window is open", function()
    local self, flush = desk()
    self.room(67, { flags = 0, label = "" })
    self.put(1, person(67, "Ann"))
    eq(flush(), {})
    self.open(2, { 1 })
    eq(flush(), { { kind = "all", to = { 2 }, rooms = { 67, 1, 0, "" }, counts = { 1, 0 } } })
    eq(flush(), {})
end)

test("radio desk: only what changed, and counts of fixed channels only to who sees them", function()
    local self, flush = desk()
    self.room(67, { flags = 0, label = "" })
    self.open(2, { 1 })
    self.open(3, {})
    flush()
    self.put(1, person(67, "Ann"))
    self.put(4, person(1, "Bob"))
    self.put(5, person(500, "Cid"))
    self.put(6, person(67, "Dan", true))
    self.room(70, { flags = 3, label = "Police" })
    eq(flush(), {
        { kind = "some", to = { 2, 3 }, rooms = { 70, 0, 3, "Police" }, counts = { 67, 1 }, gone = {} },
        { kind = "some", to = { 2 }, rooms = {}, counts = { 1, 1 }, gone = {} },
    })
    self.room(70, nil)
    self.put(1, nil)
    eq(flush(), { { kind = "some", to = { 2, 3 }, rooms = {}, counts = { 67, 0 }, gone = { 70 } } })
end)

test("radio desk: who is in a room only goes to who looks into it", function()
    local self, flush = desk()
    self.room(67, { flags = 0, label = "" })
    self.put(1, person(67, "Ann"))
    self.open(2, {})
    self.open(3, {})
    flush()
    self.look(2, 67)
    eq(flush(), { { kind = "people", to = { 2 }, channel = 67, people = { 1, "Ann", 0, 0 }, talking = {} } })
    self.put(4, person(67, "Bob"))
    self.talk(67, { 1, 99 })
    local sent = flush()
    eq(sent[2], { kind = "person", to = { 2 }, channel = 67, people = { 4, "Bob", 0, 0 }, gone = {} })
    eq(sent[3], { kind = "talk", to = { 2 }, channel = 67, ids = { 1 } })
    self.talk(67, { 1 })
    eq(flush(), {})
    self.look(3, 67)
    eq(flush()[1].talking, { 1 })
    self.put(1, nil)
    eq(flush()[2], { kind = "person", to = { 2, 3 }, channel = 67, people = {}, gone = { 1 } })
    self.close(2)
    self.look(3, nil)
    self.put(4, nil)
    eq(#flush(), 1)
    eq(self.opened(), {})
end)

test("radio secret: the hash is the one everybody knows, and keys are never the same", function()
    eq(RadioSecret.sha256(""), "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
    eq(RadioSecret.sha256("abc"), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    eq(RadioSecret.sha256(("a"):rep(200)), "c2a908d98f5df987ade41b5fce213067efbcc21ef2240212a41e54b5e7c28ae5")
    local make, seen = RadioSecret.maker("x"), {}
    for i = 1, 200 do
        local key = make(i)
        eq({ #key, seen[key] }, { 32 })
        eq(RadioPicture.isName(RadioSecret.short(key)), true)
        seen[key] = true
    end
end)

test("radio picture: which links the server follows", function()
    local hosts = { "imgur.com" }
    for url, wanted in pairs({
        ["https://i.imgur.com/a.png"] = true, ["https://imgur.com/a"] = true, ["HTTPS://I.IMGUR.COM/a.png?x=1"] = true,
        ["http://i.imgur.com/a.png"] = "link_https", ["https://notimgur.com/a.png"] = "link_host", ["https://imgur.com.evil.net/a"] = "link_host",
        ["https://imgur.com@evil.net/a"] = "link_bad", ["https://evil.net\\@imgur.com/a"] = "link_bad", ["https://127.0.0.1/a"] = "link_bad",
        ["https://imgur.com:8080/a"] = "link_bad", ["https://localhost/a"] = "link_bad", ["https:///a"] = "link_bad", ["file:///etc/passwd"] = "link_https",
    }) do
        local allowed, why = RadioPicture.allowed(url, hosts)
        eq(allowed or why, wanted, url)
    end
    for _, bad in ipairs({ 5, {}, "https://imgur.com/" .. ("a"):rep(1000), "https://imgur.com/a b", "https://ïmgur.com/a" }) do
        eq((RadioPicture.allowed(bad, hosts)), false)
    end
end)

local function webp(w, h, more)
    local body = "WEBPVP8X" .. string.pack("<I4", 10) .. "\0\0\0\0" .. string.pack("<I3I3", w - 1, h - 1) .. ("\0"):rep(20)
    return "RIFF" .. string.pack("<I4", #body) .. body .. (more or "")
end

test("radio picture: what a file really is", function()
    eq({ RadioPicture.read(webp(192, 100)) }, { "webp", 192, 100 })
    eq({ RadioPicture.read("\x89PNG\r\n\x1a\n\0\0\0\13IHDR" .. string.pack(">I4I4", 640, 480) .. ("\0"):rep(20)) }, { "png", 640, 480 })
    eq({ RadioPicture.read("GIF89a" .. string.pack("<I2I2", 20, 30) .. ("\0"):rep(30)) }, { "gif", 20, 30 })
    eq({ RadioPicture.read("\xFF\xD8\xFF\xE0\0\4\0\0\xFF\xC0\0\17\8" .. string.pack(">I2I2", 50, 60) .. ("\0"):rep(20)) }, { "jpg", 60, 50 })
    for _, bad in ipairs({ "", "<html>" .. ("x"):rep(50), "\xFF\xD8\xFF" .. ("\0"):rep(50), "GIF8", false, webp(1, 1):sub(1, 20) }) do
        eq((RadioPicture.read(bad)), nil)
    end
end)

test("radio picture: only a small webp with nothing behind it is kept", function()
    eq(RadioPicture.keep(webp(192, 192), 192, 32768), true)
    eq(RadioPicture.keep(webp(193, 192), 192, 32768), false)
    eq(RadioPicture.keep(webp(192, 192), 192, 40), false)
    eq(RadioPicture.keep(webp(192, 192, "<script>"), 192, 32768), false)
    eq({ RadioPicture.file("/p/abcdefghij12.webp"), RadioPicture.file("/p/../../x.webp"), RadioPicture.file("/p/abc.webp") }, { "abcdefghij12.webp" })
end)
