load_module("raven_skin/tests/world.lua")

local ANNA <const>, BEN <const> = "char1:anna", "char1:ben"
local MALE <const>, WHOLE <const> = 0, -1

--@ Anna is staff, Ben is not
local function start(rights, change)
    W.fresh()
    W.character(ANNA, 1000)
    W.character(BEN, 1000)
    W.admin = { [1] = rights == nil and true or rights }
    W.boot(change)
    local anna, ben = W.enter(1, ANNA), W.enter(2, BEN)
    if W.commands.clothes then
        W.commands.clothes(1, {})
    end
    W.run(100)
    return anna, ben
end

local function torso()
    return SkinParts.byName.torso.index
end

local POLICE <const> = { { 1, "police", 2 } }

test("the menu opens only for staff", function()
    start()
    eq(W.last("window", 1).args[1], -2)
    W.commands.clothes(2, {})
    W.run(100)
    eq({ W.last("window", 2), W.said[#W.said].key }, { nil, "no_right" })
    eq({ W.call(W.out.openStaff, 2) }, { false, "no_right" })
end)

test("a piece is locked while looking at it, and works at once", function()
    local _, ben = start()
    W.open(2, "clothes")
    eq({ W.click(1, "lock", MALE, torso(), 5, WHOLE, POLICE, { "Police" }) }, { true })
    W.run(300)
    local row = SkinWire.unpackLock(W.last("lock", 2).args[1])
    eq({ row.piece, row.by, W.last("locks", 2) }, { 5 })
    W.click(1, "lock", MALE, torso(), 5, WHOLE, { { 1, "none", 0 } })
    eq(W.last("lock", 2).args[1], row.id)
    W.click(1, "lock", MALE, torso(), 5, WHOLE, POLICE)
    eq({ W.buy(2, { torso_1 = 5 }) }, { false, "piece_locked", "error", "torso" })
    eq(ben.money.money, 1000)
    ben.job, ben.grade = "police", 1
    eq({ W.buy(2, { torso_1 = 5 }) }, { false, "piece_locked", "error", "torso" })
    ben.grade = 2
    eq({ W.buy(2, { torso_1 = 5 }) }, { true })
    eq({ W.logs[1], W.locks[1].by }, { "Locked", "Name " .. ANNA })
    eq({ W.click(1, "unlock", W.locks[1].id) }, { true })
    eq({ #W.locks, SkinStock.locks:all() }, { 0, {} })
end)

test("one colour can be locked, and the same piece again only changes the rule", function()
    local _, ben = start()
    W.click(1, "lock", MALE, torso(), 5, 3, { { 3, "vip", 2 } })
    W.click(1, "lock", MALE, torso(), 5, 3, { { 3, "vip", 1 }, { 4, "ticket", 2 } })
    eq({ #W.locks, #W.locks[1].who }, { 1, 2 })
    W.open(2, "clothes")
    eq({ W.buy(2, { torso_1 = 5, torso_2 = 3 }) }, { false, "piece_locked", "error", "torso" })
    eq({ W.buy(2, { torso_1 = 5, torso_2 = 2 }) }, { true })
    ben.items.ticket = 2
    eq({ W.buy(2, { torso_2 = 3 }) }, { true })
end)

test("locks are there again after a start", function()
    start()
    W.click(1, "lock", MALE, torso(), 5, WHOLE, { { 2, 12, 1 } })
    W.crash()
    local ben = W.enter(2, BEN)
    eq(W.out.mayWear(2, "torso", 5), false)
    ben.gangs = { { id = 12, tag = "HWK" } }
    eq(W.out.mayWear(2, "torso", 5), true)
    eq(W.out.getLocks()[1].who, { { kind = "gang", name = 12, level = 1 } })
end)

test("a lock that makes no sense is refused", function()
    start()
    for _, bad in ipairs({
        { 2, torso(), 5, WHOLE, POLICE }, { MALE, 999, 5, WHOLE, POLICE }, { MALE, SkinParts.byName.nose.index, 5, WHOLE, POLICE }, { MALE, torso(), -1, WHOLE, POLICE },
        { MALE, torso(), 5, -2, POLICE }, { MALE, torso(), 5, WHOLE, {} }, { MALE, torso(), 5, WHOLE, { { 9, "x", 1 } } }, { MALE, torso(), 5, WHOLE, { { 1, "", 1 } } },
        { MALE, torso(), 5, WHOLE, { { 1, "police", -1 } } }, { MALE, torso(), 5.5, WHOLE, POLICE }, { MALE, SkinParts.byName.beard.index, 5, 2, POLICE },
    }) do
        eq({ W.click(1, "lock", table.unpack(bad)) }, { false, "bad_lock", "error" })
    end
    eq(#W.locks, 0)
end)

test("every button has its own right, and only the menu can press them", function()
    start({ open = true })
    for _, what in ipairs({ { "lock", MALE, torso(), 5, WHOLE, POLICE }, { "unlock", 1 }, { "players", "" }, { "copy", 2 }, { "put" }, { "give", 2 }, { "store", "x" }, { "text" } }) do
        eq({ W.click(1, table.unpack(what)) }, { false, "no_right", "error" }, what[1])
    end
    W.open(2, "clothes")
    W.admin[2] = { copy = true, lock = true }
    eq({ W.click(2, "copy", 1) }, { false, "no_right", "error" })
    W.admin[2] = true
    eq({ W.click(2, "copy", 1) }, { false, "no_right", "error" })
end)

test("the right can be lost while the menu is open", function()
    start()
    W.admin[1] = nil
    eq({ W.click(1, "lock", MALE, torso(), 5, WHOLE, POLICE) }, { false, "no_right", "error" })
end)

test("an outfit is copied, worn, given and taken back", function()
    local anna, ben = start()
    ben.skin.torso_1, ben.skin.pants_1 = 77, 8
    local ok, copied = W.click(1, "copy", 2)
    eq({ ok, copied[1], copied[2], copied[3] }, { true, 2, "Name " .. BEN, 0 })
    ben.skin.torso_1 = 78
    eq({ W.click(1, "put") }, { true })
    eq({ anna.skin.torso_1, anna.skin.pants_1, W.users[ANNA].skin.torso_1 }, { 77, 8, 77 })
    eq({ W.click(1, "undo") }, { true })
    eq({ anna.skin.torso_1, anna.skin.pants_1 }, { 1, 0 })
    eq({ W.click(1, "give", 2) }, { true })
    eq({ ben.skin.torso_1, W.said[#W.said].key }, { 77, "staff_gave" })
    eq({ W.click(1, "undo") }, { true })
    eq(ben.skin.torso_1, 78)
    eq({ W.click(1, "undo") }, { false, "no_undo", "error" })
    eq({ W.click(1, "store", "From Ben") }, { true })
    eq({ W.outfits[1].identifier, W.outfits[1].clothes.torso_1 }, { ANNA, 77 })
    eq({ W.click(1, "text") }, { true })
    eq(W.logs, { "Outfit copied", "Outfit put on", "Outfit taken back", "Outfit given", "Outfit taken back", "Outfit stored", "Outfit as text" })
end)

test("somebody who left does not hold up the others", function()
    local _, ben = start()
    W.character("char1:carl")
    W.enter(3, "char1:carl")
    ben.skin.torso_1 = 78
    W.click(1, "copy", 1)
    W.click(1, "give", 2)
    W.click(1, "give", 3)
    eq(W.last("undo", 1).args[1], 2)
    W.quit(3)
    eq({ W.click(1, "undo") }, { false, "gone", "error" })
    eq({ W.last("undo", 1).args[1], ben.skin.torso_1 }, { 1, 1 })
    eq({ W.click(1, "undo") }, { true })
    eq({ W.last("undo", 1).args[1], ben.skin.torso_1 }, { 0, 78 })
end)

test("a script can only make locks that can be saved", function()
    start()
    for _, who in ipairs({ { jobs = { police = { 2, 4 } } }, { jobs = { police = 0 }, ranks = { vip = 1 }, all = true }, { jobs = { police = 0 }, duty = true }, { duty = true } }) do
        eq({ W.call(W.out.lock, "male", "torso", 5, nil, who) }, { false, "bad_lock" })
    end
    eq(#W.locks, 0)
    eq((W.call(W.out.lock, "male", "torso", 5, nil, { jobs = { police = 2 }, ranks = { vip = 1 } })), true)
end)

test("nothing without a copy, not for another body, not for who left, not for the boss", function()
    local anna = start()
    for _, what in ipairs({ { "put" }, { "give", 2 }, { "store", "x" }, { "text" } }) do
        eq({ W.click(1, table.unpack(what)) }, { false, "no_copy", "error" })
    end
    eq({ W.click(1, "copy", 9) }, { false, "gone", "error" })
    W.click(1, "copy", 2)
    anna.skin.sex = 1
    eq({ W.click(1, "put") }, { false, "wrong_sex", "error" })
    W.boss = 2
    eq({ W.click(1, "copy", 2) }, { false, "no_right", "error" })
    eq({ W.click(1, "give", 2) }, { false, "no_right", "error" })
    W.boss = nil
end)

test("players are found by id and by name", function()
    start()
    eq({ W.click(1, "players", "BEN") }, { true, { { 2, "Name " .. BEN } } })
    eq({ W.click(1, "players", "1") }, { true, { { 1, "Name " .. ANNA }, { 2, "Name " .. BEN } } })
    eq({ W.click(1, "players", "nobody") }, { true, {} })
end)

test("a clothes panel never sells out of the staff menu", function()
    local anna = start()
    eq({ W.buy(1, { torso_1 = 5 }) }, { false, "refused", "error" })
    eq(anna.skin.torso_1, 1)
end)

test("turned off is turned off", function()
    start(true, function(config)
        config.Features.staff = false
    end)
    eq({ W.commands.clothes, W.last("window", 1) }, {})
end)

test("without locks nothing is locked and nothing can be", function()
    start(true, function(config)
        config.Features.locks = false
        config.Locks.list = { { part = "torso", pieces = 5, who = { nobody = true } } }
    end)
    eq({ W.click(1, "lock", MALE, torso(), 5, WHOLE, POLICE) }, { false, "not_here", "error" })
    W.open(2, "clothes")
    eq({ W.buy(2, { torso_1 = 5 }) }, { true })
end)
