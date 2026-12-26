load_module("raven_skin/tests/world.lua")

local ANNA <const>, BEN <const> = "char1:anna", "char1:ben"

local function start(change)
    W.fresh()
    W.character(ANNA, 20000, 20000)
    W.character(BEN, 1000, 1000)
    W.boot(change)
    return W.enter(1, ANNA), W.enter(2, BEN)
end

local function closet(playerId)
    local message = W.last("closet", playerId)
    local out = {}
    for i, row in ipairs(message and message.args[1][1] or {}) do
        out[i] = SkinWire.outfit.unpack(row)
    end
    return out, message and message.args[1][2]
end

test("an outfit is kept, worn, renamed and deleted", function()
    local anna = start()
    W.open(1, "clothes")
    eq({ W.click(1, "save", "  Work ") }, { true })
    local list, slots = closet(1)
    eq({ #list, list[1].name, slots }, { 1, "Work", 5 })
    W.buy(1, { torso_1 = 5 })
    eq({ W.click(1, "wear", list[1].id) }, { true })
    eq({ anna.skin.torso_1, W.users[ANNA].skin.torso_1, anna.money.money }, { 1, 1, 19850 })
    eq({ W.click(1, "rename", list[1].id, "Home") }, { true })
    eq({ closet(1)[1].name, W.outfits[1].name }, { "Home", "Home" })
    eq({ W.click(1, "delete", list[1].id) }, { true })
    eq({ #closet(1), #W.outfits }, { 0, 0 })
    eq({ W.click(1, "wear", list[1].id) }, { false, "no_outfit", "error" })
    eq(W.errors, {})
end)

test("only what the player owns is kept, whatever the panel shows", function()
    start()
    W.open(1, "clothes")
    W.click(1, "save", "Mine")
    eq(W.outfits[1].clothes.torso_1, 1)
    eq(W.outfits[1].clothes.hair_1, nil)
end)

test("a name has to be one", function()
    start()
    W.open(1, "clothes")
    for _, name in ipairs({ "", "   ", ("x"):rep(31), 5, "\n" }) do
        eq({ W.click(1, "save", name) }, { false, "bad_name", "error" })
    end
    eq({ W.click(1, "save", ("ก"):rep(30)) }, { true })
end)

test("slots run out, more cost money, and there is a last one", function()
    local anna = start(function(config)
        config.Wardrobe.slots, config.Wardrobe.most, config.Wardrobe.price = 1, 2, 5000
    end)
    W.open(1, "clothes")
    W.click(1, "save", "One")
    eq({ W.click(1, "save", "Two") }, { false, "no_slot", "error" })
    eq({ W.click(1, "slot", 1) }, { true })
    eq({ anna.money.money, anna.note.slots, W.out.getSlots(1) }, { 15000, 1, 2 })
    eq({ W.click(1, "save", "Two") }, { true })
    eq({ W.click(1, "slot", 1) }, { false, "most_slots", "error" })
    eq(anna.money.money, 15000)
    W.quit(1)
    W.enter(1, ANNA)
    eq(W.out.getSlots(1), 2)
end)

test("a slot is paid and there, or none of it", function()
    for _, how in ipairs({ "take", "half", "note" }) do
        local anna = start()
        W.open(1, "clothes")
        W.refuse = how
        eq({ W.click(1, "slot", 1) }, { false, "failed", "error" }, how)
        eq({ anna.money.money, anna.note }, { 20000, {} }, how)
    end
    local _, ben = start()
    W.open(2, "clothes")
    eq({ W.click(2, "slot", 1) }, { false, "no_cash", "error", 4000 })
    eq(ben.money.money, 1000)
end)

test("no slot while somebody has their hands in the bag", function()
    local anna = start()
    W.open(1, "clothes")
    W.locked = true
    eq({ W.click(1, "slot", 1) }, { false, "locked", "error" })
    eq(anna.money.money, 20000)
end)

test("a purchase keeps the slots, and a slot keeps a purchase that is on its way", function()
    local anna = start()
    W.open(1, "clothes")
    W.click(1, "slot", 1)
    W.buy(1, { torso_1 = 5 })
    W.run(1000)
    eq(anna.note, { slots = 1 })
    Config.FrameworkSaveSkin = function()
        return false
    end
    W.buy(1, { torso_1 = 6 })
    W.click(1, "slot", 1)
    eq({ anna.note.slots, anna.note.wait.skin.torso_1 }, { 2, 6 })
end)

test("an outfit of another body can not be worn", function()
    local anna = start()
    W.open(1, "clothes")
    W.click(1, "save", "Man")
    anna.skin.sex = 1
    eq({ W.click(1, "wear", W.outfits[1].id) }, { false, "wrong_sex", "error" })
end)

test("a locked piece in an outfit counts when it is worn", function()
    local anna = start()
    W.open(1, "clothes")
    W.click(1, "save", "Old")
    eq(W.out.lock("male", "torso", 1, nil, { jobs = { police = 0 } }), true)
    W.run(500)
    eq(W.last("marks", 1).args[1], { { W.outfits[1].id, SkinParts.byName.torso.index } })
    eq({ W.click(1, "wear", W.outfits[1].id) }, { false, "piece_locked", "error", "torso" })
    anna.job = "police"
    eq({ W.click(1, "wear", W.outfits[1].id) }, { true })
end)

test("nobody gets at the outfits of somebody else", function()
    start()
    W.open(1, "clothes")
    W.click(1, "save", "Mine")
    W.open(2, "clothes")
    local id = W.outfits[1].id
    for _, what in ipairs({ { "wear", id }, { "rename", id, "x" }, { "delete", id }, { "send", id, 1 } }) do
        eq({ W.click(2, table.unpack(what)) }, { false, "no_outfit", "error" })
    end
    eq({ #W.outfits, W.outfits[1].name }, { 1, "Mine" })
end)

local function offer(playerId)
    local message = W.last("offer", playerId)
    return message and message.args
end

test("an outfit is sent, and only kept after a yes", function()
    local _, ben = start()
    W.open(1, "clothes")
    W.click(1, "save", "Gift")
    eq({ W.click(1, "near", { 2, 7, "x" }) }, { true, { { 2, "Name " .. BEN } } })
    eq({ W.click(1, "send", W.outfits[1].id, 2) }, { true })
    eq({ offer(2)[2], offer(2)[3], offer(2)[4], #W.outfits }, { 1, "Name " .. ANNA, "Gift", 1 })
    W.events["raven_skin:offer"](2, offer(2)[1] + 1, true)
    W.run(200)
    eq(#W.outfits, 1)
    W.events["raven_skin:offer"](2, offer(2)[1], true)
    W.events["raven_skin:offer"](2, offer(2)[1], true)
    W.run(500)
    eq({ #W.outfits, W.outfits[2].identifier, W.outfits[2].name, ben.skin.torso_1 }, { 2, BEN, "Gift", 1 })
    eq({ W.said[#W.said].key, W.said[#W.said].to }, { "offer_yes", 1 })
    eq(W.logs[#W.logs], "Outfit sent")
end)

test("no, too late, too far, one question at a time, and no free slot", function()
    local _, ben = start(function(config)
        config.Wardrobe.slots = 1
    end)
    W.open(1, "clothes")
    W.click(1, "save", "Gift")
    local id = W.outfits[1].id
    ben.coords = vector3(9.0, 0.0, 0.0)
    eq({ W.click(1, "send", id, 2) }, { false, "not_near", "error" })
    eq({ W.click(1, "near", { 2 }) }, { true, {} })
    ben.coords, ben.bucket = vector3(1.0, 0.0, 0.0), 5
    eq({ W.click(1, "send", id, 2) }, { false, "not_near", "error" })
    ben.bucket = 0
    eq({ W.click(1, "send", id, 1) }, { false, "not_near", "error" })
    W.click(1, "send", id, 2)
    eq({ W.click(1, "send", id, 2) }, { false, "has_offer", "error" })
    W.events["raven_skin:offer"](2, offer(2)[1], false)
    W.run(200)
    eq(W.said[#W.said].key, "offer_no")
    W.click(1, "send", id, 2)
    W.run(25000)
    eq({ W.said[#W.said].key, W.last("offerGone", 2) ~= nil }, { "offer_late", true })
    W.click(1, "send", id, 2)
    W.events["raven_skin:offer"](2, offer(2)[1], true)
    W.run(500)
    eq(#W.outfits, 2)
    W.click(1, "send", id, 2)
    W.events["raven_skin:offer"](2, offer(2)[1], true)
    W.run(500)
    eq({ #W.outfits, W.said[#W.said].key }, { 2, "offer_failed" })
end)

test("who came with the number of the sender gave nothing", function()
    start()
    W.open(1, "clothes")
    W.click(1, "save", "Gift")
    W.click(1, "send", W.outfits[1].id, 2)
    W.quit(1)
    W.character("char1:carl")
    W.enter(1, "char1:carl")
    W.events["raven_skin:offer"](2, offer(2)[1], true)
    W.run(500)
    eq(#W.outfits, 1)
end)

test("parts of the wardrobe can be turned off, and a shop without one has none", function()
    start(function(config)
        config.Features.wardrobe = { send = false, buy = false, save = false }
    end)
    W.open(1, "clothes")
    for _, what in ipairs({ { "save", "x" }, { "slot", 1 }, { "send", 1, 2 }, { "near", {} } }) do
        eq({ W.click(1, table.unpack(what)) }, { false, "not_here", "error" })
    end
    W.open(1, "barber")
    eq({ W.click(1, "wear", 1) }, { false, "not_here", "error" })
    start(function(config)
        config.Features.wardrobe = false
    end)
    eq({ W.out.openWardrobe(1) }, { false, "not_here" })
end)

test("a wardrobe on the map and one of a script", function()
    start(function(config)
        config.Wardrobe.places = { { points = vector3(0.0, 0.0, 0.0), who = { jobs = { police = 0 } } } }
    end)
    W.open(1, "wardrobe_1")
    eq(W.said[#W.said].key, "not_for_you")
    eq({ W.call(W.out.openWardrobe, 1) }, { true })
    eq({ W.click(1, "save", "Script") }, { true })
    eq({ W.buy(1, { torso_1 = 5 }) }, { false, "refused", "error" })
end)

test("slots are sold at a wardrobe although there are no shops", function()
    local anna = start(function(config)
        config.Features.shops = false
        config.Wardrobe.places = { { points = vector3(0.0, 0.0, 0.0) } }
        config.Wardrobe.price = 0
    end)
    anna.money.money = 9000
    eq(SkinStock.book.byName.wardrobe_1.pay, { cash = true, bank = true })
    W.open(1, "wardrobe_1")
    eq({ W.click(1, "slot", 1) }, { true })
end)

test("a database that fails in the wardrobe loses and doubles nothing", function()
    for _, how in ipairs({ "before", "after" }) do
        start()
        W.open(1, "clothes")
        W.failAt, W.failHow = W.steps + 1, how
        eq({ W.click(1, "save", "Work") }, { false, "database", "error" })
        W.failAt = nil
        W.quit(1)
        W.enter(1, ANNA)
        eq(#W.call(W.out.getOutfits, 1), #W.outfits)
    end
end)

test("scripts can do it too", function()
    local anna = start()
    local ok, id = W.call(W.out.giveOutfit, 1, "Prize", { torso_1 = 44, hair_1 = 9 })
    eq({ ok, W.outfits[1].clothes.torso_1, W.outfits[1].clothes.hair_1 }, { true, 44 })
    eq({ W.call(W.out.wearOutfit, 1, id) }, { true })
    eq(anna.skin.torso_1, 44)
    eq({ W.call(W.out.buy, 1, "far", { torso_1 = 3 }, "bank") }, { true })
    eq({ anna.skin.torso_1, anna.money.bank }, { 3, 19850 })
    eq(W.call(W.out.buy, 1, "clothes", { hair_1 = 3 }), false)
    eq(W.call(W.out.addSlots, 1, 3), true)
    eq(W.out.getSlots(1), 8)
    eq(W.out.getSlots(99), 0)
end)
