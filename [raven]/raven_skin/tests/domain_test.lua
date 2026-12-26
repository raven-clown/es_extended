load_module("raven_skin/tests/world.lua")

local function shipped(change)
    Config = nil
    load_module("raven_lib/shared/domain/row.lua")
    for _, name in ipairs(W.CONFIG) do
        load_module(("raven_skin/config/config.%s.lua"):format(name))
    end
    if change then
        change(Config)
    end
    for _, name in ipairs(W.DOMAIN) do
        load_module(("raven_skin/shared/domain/%s.lua"):format(name))
    end
    local said = {}
    local book = SkinBook.new(Config, function(text)
        said[#said + 1] = text
    end)
    return book, said
end

local function person(over)
    local out = { job = "none", grade = 0, duty = true, gangs = function()
        return {}
    end, rank = function()
        return 0
    end, item = function()
        return 0
    end }
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

test("the config that is shipped has no mistakes, and every shop has a name", function()
    local book, said = shipped()
    eq(said, {})
    eq(#book.shops, 7)
    for _, shop in ipairs(book.shops) do
        eq({ type(Config.Locale.ui[shop.name]), #shop.points > 0 }, { "string", true }, shop.name)
    end
    eq(#book.creation.parts, #SkinParts.list)
end)

test("the examples in the config work", function()
    local text = __read("raven_skin/config/config.shops.lua") .. __read("raven_skin/config/config.wardrobe.lua") .. __read("raven_skin/config/config.locks.lua")
    text = text:gsub("(\n%s+)%-%- ( *[%w_{}])", "%1%2")
    local book, said = shipped(function()
        assert(load(text))()
    end)
    eq(said, {})
    eq({ book.byName.clothes_vip.label, book.byName.clothes_vip.prices.torso, book.byName.clothes_vip.prices.arms, book.byName.clothes_vip.pay }, { "Tailor", 900, 0, { cash = false, bank = true } })
    eq({ #book.byName.clothes_vip.points, #book.byName.clothes_vip.parts }, { 1, 9 })
    eq({ #book.locks, book.byName.wardrobe_1 ~= nil }, { 4, true })
end)

test("every part and every key has a text", function()
    shipped()
    for _, part in ipairs(SkinParts.list) do
        eq(type(Config.Locale.ui.parts[part.name]), "string", part.name)
        for _, row in ipairs(part.rows) do
            if row.how ~= "piece" and row.how ~= "colour" and row.key ~= part.piece then
                eq(type(Config.Locale.ui.rows[row.key]), "string", row.key)
            end
        end
    end
end)

test("mistakes in the config are said and do not open a hole", function()
    local book, said = shipped(function(config)
        config.Features = { shops = { cash = "yes" }, colour = true, view = 5 }
        config.Shops = {
            one = { parts = { "torso", "wings" }, points = vector3(0, 0, 0), prices = { torso = -5, wings = 1 }, who = { job = { police = 0 } }, sells = 1 },
            two = { parts = {} },
            three = { like = "nobody", parts = { "hat" } },
            ["fo ur"] = { parts = { "hat" } },
            five = { parts = { "hat" }, pay = "cash" },
            off = { enable = false },
        }
        config.Wardrobe.slots, config.Wardrobe.most = 20, 10
        config.Locks.list = { { part = "nose", pieces = 1 }, { part = "torso", pieces = 4 }, { part = "torso", pieces = { { 1, 5000 } }, who = { nobody = true } }, { part = "hat", pieces = 1, sex = "man", who = { nobody = true } } }
    end)
    local all = table.concat(said, "\n")
    for _, needle in ipairs({
        "shops.cash has to be", "does not know colour", "view has to be", "one: there is no part wings", "the price of torso", "one: prices does not know the part wings", "who does not know job", "one: does not know sells",
        "two: sells nothing", "three: like has to name", "fo ur: a name has only", "five: nobody could pay", "most is less than slots", "lock 1: part nose", "lock 2: needs who", "lock 3: pieces", "lock 4: sex",
    }) do
        eq(all:find(needle, 1, true) ~= nil, true, needle)
    end
    eq({ #book.shops, book.shops[1].prices.torso, SkinWho.passes(book.shops[1].who, person()) }, { 1, 150, false })
    eq({ #book.locks, SkinWho.passes(book.locks[1].who, person({ job = "police" })) }, { 1, false })
end)

test("a part of the config that is no table is said and left out", function()
    local book, said = shipped(function(config)
        for _, name in ipairs({ "Shops", "View", "Look", "Staff", "Interact", "Prices", "Wardrobe", "Locks", "Creation" }) do
            config[name] = false
        end
        config.Pay = nil
    end)
    eq(#said, 9)
    eq({ #book.shops, Config.Interact, Config.View, Config.Pay }, { 0, { command = "raven_skin", key = "E" }, {}, { cash = "money", bank = "bank" } })
    book, said = shipped(function(config)
        config.Interact.key = 5
    end)
    eq({ #said, #book.shops, book.shops[1].key }, { 1, 7, "E" })
end)

test("who may do something", function()
    shipped()
    local say = function(text)
        error(text)
    end
    local function may(raw, over)
        return SkinWho.passes(SkinWho.config(raw, say), person(over))
    end
    eq(may(nil), true)
    eq({ may({ jobs = { police = 2 } }, { job = "police", grade = 1 }), may({ jobs = { police = 2 } }, { job = "police", grade = 2 }) }, { false, true })
    eq({ may({ jobs = { police = { 2, 4 } } }, { job = "police", grade = 3 }), may({ jobs = { police = { 2, 4 } } }, { job = "police", grade = 4 }) }, { false, true })
    eq({ may({ jobs = "police" }, { job = "police" }), may({ jobs = { "police", "ems" } }, { job = "ems" }) }, { true, true })
    local gang = { gangs = function()
        return { { id = 12, tag = "HWK" } }
    end }
    eq({ may({ gangs = { "HWK" } }, gang), may({ gangs = 12 }, gang), may({ gangs = { "LSV", 13 } }, gang) }, { true, true, false })
    local vip = { rank = function(name)
        return name == "vip" and 2 or 0
    end, item = function(name)
        return name == "card" and 1 or 0
    end }
    eq({ may({ ranks = { vip = 2 } }, vip), may({ ranks = { vip = 3 } }, vip), may({ items = { "card" } }, vip), may({ items = { card = 2 } }, vip) }, { true, false, true, false })
    eq({ may({ ranks = { vip = 3 }, items = { "card" } }, vip), may({ ranks = { vip = 3 }, items = { "card" }, all = true }, vip), may({ ranks = { vip = 1 }, items = { "card" }, all = true }, vip) }, { true, false, true })
    eq({ may({ nobody = true }, vip), may({ duty = true }, { duty = false }), may({ duty = true }) }, { false, false, true })
end)

test("locks look at body, piece and colour", function()
    shipped()
    local book = SkinLocks.new()
    book:fix(SkinLocks.config({
        { part = "torso", pieces = { 5, { 10, 12 } }, sex = "male", who = { jobs = { police = 0 } } },
        { part = "mask", pieces = 3, colours = { 1, 2 }, who = { nobody = true } },
    }, error))
    local me = person()
    eq({ book:shuts(me, 0, "torso", 11, 0) ~= nil, book:shuts(me, 1, "torso", 11, 0), book:shuts(me, 0, "torso", 13, 0) }, { true })
    eq({ book:shuts(me, 1, "mask", 3, 1) ~= nil, book:shuts(me, 1, "mask", 3, 0) }, { true })
    eq(book:refuses(me, 0, { torso_1 = 4, mask_1 = 3, mask_2 = 2 }).part.name, "mask")
    eq(book:refuses(me, 0, { torso_1 = 4, mask_1 = 3, mask_2 = 2 }, { SkinParts.byName.torso }), nil)
    book:set({ id = 9, sex = 0, part = "torso", piece = 40, colour = -1, who = { { kind = "nobody" } } })
    book:set({ id = 9, sex = 0, part = "torso", piece = 41, colour = -1, who = { { kind = "nobody" } } })
    eq({ book:shuts(me, 0, "torso", 40, 0), book:shuts(me, 0, "torso", 41, 7) ~= nil }, { nil, true })
    eq({ (book:shut(me, 0)) }, { { 1, 2 } })
    eq({ (book:shut(me, 1)) }, { { 2 } })
    eq(#select(2, book:shut(person({ job = "police" }), 0)), 1)
    book:drop(9)
    eq(book:shuts(me, 0, "torso", 41, 7), nil)
end)

test("what the panel sends is read strictly", function()
    shipped()
    local keys = SkinParts.keysOf({ "torso" })
    local raw = SkinParts.pack({ torso_1 = 5, torso_2 = 1 })
    eq(SkinParts.read(raw, keys), { torso_1 = 5, torso_2 = 1 })
    eq(SkinParts.read({ raw[1], 5, raw[1], 6 }, keys), nil)
    eq(SkinParts.read({ raw[1], 5.5 }, keys), nil)
    eq(SkinParts.read({ raw[1], -1 }, keys), nil)
    eq(SkinParts.read({ raw[1], 70000 }, keys), nil)
    eq(SkinParts.read({ raw[1] }, keys), nil)
    eq(SkinParts.read(SkinParts.pack({ hair_1 = 2 }), keys), nil)
    eq(SkinParts.read(SkinParts.pack({ helmet_1 = -1, sex = 1 })), { helmet_1 = -1, sex = 1 })
    eq(SkinParts.read(SkinParts.pack({ sex = 2 })), nil)
end)

test("the keys are the ones raven_core knows", function()
    shipped()
    local core = __read("raven_core/shared/modules/skin.lua")
    for _, key in ipairs(SkinParts.keys) do
        eq(core:find('"' .. key .. '"', 1, true) ~= nil, true, key)
    end
end)

test("a locked piece an old script puts on comes off again, a free one stays", function()
    W.fresh()
    W.character("char1:anna", 100)
    W.boot(function(config)
        config.Locks.list = { { part = "torso", pieces = 5, colours = 2, who = { jobs = { police = 0 } } } }
    end)
    local anna = W.enter(1, "char1:anna")
    W.fire("esx:skin:changed", 1, "clientOutfit", nil, { torso_1 = 5, torso_2 = 1 })
    W.fire("esx:skin:changed", 1, "skin")
    eq(W.tookOff, {})
    W.fire("esx:skin:changed", 1, "clientOutfit", nil, { torso_1 = 5, torso_2 = 2 })
    eq({ W.tookOff, W.said[#W.said].args }, { { 1 }, { "torso" } })
    --@ Only the colour changes, on a piece the client put on before
    anna.top = { torso_1 = 5, torso_2 = 2 }
    W.fire("esx:skin:changed", 1, "clientOutfit", nil, { torso_2 = 2 })
    eq(#W.tookOff, 2)
    --@ A colour on a piece they own, while a uniform hides it
    anna.skin.torso_1, anna.top = 5, { torso_1 = 9, torso_2 = 0 }
    W.fire("esx:skin:changed", 1, "clientOutfit", nil, { torso_2 = 2 })
    eq(#W.tookOff, 3)
    anna.job = "police"
    W.fire("esx:skin:changed", 1, "clientOutfit", nil, { torso_1 = 5, torso_2 = 2 })
    eq(#W.tookOff, 3)
end)

test("another body has its pieces looked at again", function()
    W.fresh()
    W.character("char1:anna", 100000, 0, { sex = 0, torso_1 = 7 })
    W.boot(function(config)
        config.Locks.list = { { part = "torso", pieces = 7, sex = "female", who = { nobody = true } } }
    end)
    W.enter(1, "char1:anna")
    W.open(1, "body")
    eq({ W.buy(1, { sex = 1 }) }, { false, "piece_locked", "error", "torso" })
    eq({ W.buy(1, { sex = 1, torso_1 = 8 }) }, { true })
end)
