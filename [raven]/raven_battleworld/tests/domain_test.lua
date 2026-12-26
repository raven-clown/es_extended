local BASE <const> = "raven_battleworld/"

local function hashOf(name)
    local hash = 5381
    for i = 1, #name do
        hash = (hash * 33 + name:byte(i)) & 0xFFFFFFFF
    end
    return hash
end

function vec3(x, y, z)
    return { x = x, y = y, z = z }
end

function vec4(x, y, z, w)
    return { x = x, y = y, z = z, w = w }
end

local said = {}
local function say(text, ...)
    said[#said + 1] = select("#", ...) > 0 and text:format(...) or text
end

local function load_config()
    Config = {}
    for _, name in ipairs({ "general", "features", "room", "match", "history", "weapons", "arenas", "kits", "schedule", "challenge", "spectate", "prizes", "screen" }) do
        load_module(BASE .. "config/config." .. name .. ".lua")
    end
end

for _, name in ipairs({ "read", "features", "arena", "weapons", "kits", "calendar", "boards", "prizes", "settings", "rules", "code", "flow", "limits", "tally" }) do
    load_module(BASE .. "shared/domain/" .. name .. ".lua")
end

local function world(change)
    load_config()
    if change then
        change(Config)
    end
    said = {}
    local features = BattleFeatures.read(Config.Features, say)
    return BattleSettings.read(Config, features, hashOf, say), features
end

test("the config that comes with it says nothing", function()
    local settings = world()
    eq(said, {})
    eq(#settings.arenas, 5)
    eq(settings.breaks.field, 60)
    eq(settings.story, 1)
end)

test("a wrong config is said and replaced", function()
    local settings, features = world(function(config)
        config.Features.bar = "yes"
        config.Features.sound = true
        config.Room.size = { usual = 5, least = 1, most = 99 }
        config.Arenas[2].bases = {}
        config.Break.field = "long"
        config.Look = "neon"
        config.Buffs.speed = { icon = "speed", seconds = -4 }
    end)
    eq(#said, 7)
    eq(features.bar, false)
    eq(settings.room.size.most, 30)
    eq(#settings.arenas, 4)
    eq(settings.breaks.field, 60)
    eq(settings.look, 1)
    eq(settings.buffs[settings.buffOf.speed].seconds, 20)
end)

test("features read true, false and tables", function()
    local features = BattleFeatures.read({ call = { citizens = false }, bar = false }, say)
    eq(features.call.citizens, false)
    eq(features.bar, false)
    eq(features.lock.sets, true)
    eq(features.shrink, false)
    eq(BattleFeatures.read("all", function() end).table, false)
end)

test("a code has five signs nobody mixes up", function()
    local seed = 7
    local function random(least, most)
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        return least + seed % (most - least + 1)
    end
    for _ = 1, 200 do
        local code = BattleCode.new(random, function() return false end)
        eq(BattleCode.read(code), code)
    end
    eq(BattleCode.new(random, function() return true end), nil)
    eq(BattleCode.read(" k7m-2q "), "K7M2Q")
    eq(BattleCode.read("K7M20"), nil)
    eq(BattleCode.read("K7M2"), nil)
    eq(BattleCode.read({}), nil)
    eq(BattleCode.read(("A"):rep(5000)), nil)
end)

test("a room takes the usual values and refuses made up ones", function()
    local settings, features = world()
    local terms = BattleRules.read({ mode = 1, a = 4, b = 9, arena = 1 }, settings, features)
    eq({ terms.size, terms.need, terms.time, terms.field, terms.base, terms.final, terms.revives }, { 5, 3, 300, 60, 60, 60, 1 })
    eq({ terms.win, terms.draw, terms.lose, terms.rank, terms.story }, { 3, 1, 0, true, true })
    local function why(change)
        local raw = { mode = 1, a = 4, b = 9, arena = 1 }
        for key, value in pairs(change) do
            raw[key] = value
        end
        return select(2, BattleRules.read(raw, settings, features))
    end
    eq(why({ mode = 4 }), "no_mode")
    eq(why({ a = "x" }), "pick_gang")
    eq(why({ b = 4 }), "same_gang")
    eq(why({ arena = 77 }), "no_arena")
    eq(why({ size = 31 }), "bad_room")
    eq(why({ size = 0 }), "bad_room")
    eq(why({ size = 2.5 }), "bad_room")
    eq(why({ time = 0 / 0 }), "bad_room")
    eq(why({ win = 21 }), "bad_room")
    eq(why({ limits = { "many" } }), "bad_room")
    eq(why({ limits = { 31 } }), "bad_room")
    eq(why({ field = 999 }), "bad_room")
    eq(BattleRules.read("room", settings, features), nil)
end)

test("open rooms have a password, no gang locker and no rank points", function()
    local settings, features = world()
    local terms = BattleRules.read({ mode = 3, arena = 2, locker = 4, rank = true, story = true, password = "abc" }, settings, features)
    eq({ terms.locker, terms.rank, terms.story, terms.password }, { 2, false, false, "abc" })
    eq(BattleRules.read({ mode = 1, a = 1, b = 2, arena = 2, password = "abc" }, settings, features).password, nil)
    eq(select(2, BattleRules.read({ mode = 3, arena = 2, password = ("x"):rep(400) }, settings, features)), "bad_password")
end)

test("what is off can not be asked for", function()
    local settings, features = world(function(config)
        config.Features.revive, config.Features.lock, config.Features.friendly, config.Features.points, config.Features.gangs = false, false, false, false, false
    end)
    eq(select(2, BattleRules.read({ mode = 1, a = 1, b = 2, arena = 1 }, settings, features)), "no_mode")
    local terms = BattleRules.read({ mode = 2, a = 1, arena = 1, revives = 3, friendly = true, rank = true, limits = { 1 } }, settings, features)
    eq({ terms.revives, terms.friendly, terms.rank, terms.limits[1] }, { 0, false, false, -1 })
end)

test("who belongs to which side", function()
    local side = BattleRules.side
    local gangs, citizens, open = { mode = 1, a = 1, b = 2 }, { mode = 2, a = 1 }, { mode = 3 }
    eq(side(gangs, { gangs = { [1] = true } }, 2), 1)
    eq(side(gangs, { gangs = { [2] = true } }, 1), 2)
    eq(side(gangs, { gangs = { [1] = true, [2] = true } }, 2), 2)
    eq({ side(gangs, { gangs = { [3] = true } }, 1) }, { nil, "only_gangs" })
    eq({ side(gangs, { gangs = {}, citizen = true }) }, { nil, "only_gangs" })
    eq(side(citizens, { gangs = {}, citizen = true }, 1), 2)
    eq({ side(citizens, { gangs = { [3] = true } }, 2) }, { nil, "no_gang_only" })
    eq({ side(open, { gangs = {} }) }, { nil, "pick_side" })
    eq(side(open, { gangs = { [3] = true } }, 2), 2)
end)

test("enough people", function()
    eq(BattleRules.enough({ size = 5 }, 0.6), 3)
    eq(BattleRules.enough({ size = 1 }, 0.6), 1)
    eq(BattleRules.enough({ size = 30 }, 0.6), 18)
    eq(BattleRules.enough({ size = 5 }, 0), 1)
end)

local function weapon(settings, name)
    return settings.weapons.code(hashOf(name))
end

test("weapons count as their place, skins as their weapon", function()
    local settings = world()
    local cue, skin = weapon(settings, "WEAPON_POOLCUE"), weapon(settings, "WEAPON_POOLCUE_LV3")
    eq(cue, 2)
    eq(settings.weapons.main(skin), 2)
    eq(settings.weapons.code(hashOf("WEAPON_UNARMED")), nil)
    eq(settings.weapons.code(hashOf("WEAPON_RAILGUN")), hashOf("WEAPON_RAILGUN"))
    eq(settings.weapons.code(hashOf("WEAPON_BAT") - 0x100000000), 3)
    local apart = world(function(config) config.Lock.merge = false end)
    skin = weapon(apart, "WEAPON_POOLCUE_LV3")
    eq(apart.weapons.main(skin), skin)
end)

local function book(change, more)
    local settings, features = world(change)
    local raw = { mode = 3, arena = 1 }
    for key, value in pairs(more or {}) do
        raw[key] = value
    end
    local terms = assert(BattleRules.read(raw, settings, features))
    return BattleLimits.new(terms, settings.weapons, function(code)
        return BattleRules.allowed(terms, settings, code)
    end), settings, terms
end

test("the last one to raise too many is refused, the ones before keep theirs", function()
    local limits, settings = book()
    local machete = weapon(settings, "WEAPON_MACHETE")
    eq({ limits.raise("a", 1, machete) }, { true, 1 })
    eq({ limits.raise("b", 1, weapon(settings, "WEAPON_MACHETE_LV3")) }, { true, 2 })
    eq({ limits.raise("c", 1, machete) }, { false, 3 })
    eq(limits.holds("c"), nil)
    eq({ limits.raise("d", 2, machete) }, { true, 1 })
    limits.lower("a")
    eq({ limits.raise("c", 1, machete) }, { true, 2 })
    eq(limits.count(1, machete), 2)
    limits.leave("c")
    eq(limits.count(1, machete), 1)
end)

test("a refused weapon does not free the one somebody held before by keeping both", function()
    local limits, settings = book()
    local bat, axe = weapon(settings, "WEAPON_BAT"), weapon(settings, "WEAPON_HATCHET")
    limits.raise("a", 1, axe)
    limits.raise("b", 1, bat)
    eq({ limits.raise("b", 1, axe) }, { false, 2 })
    eq(limits.count(1, bat), 0)
    eq(limits.count(1, axe), 1)
end)

test("places stay taken until the next round without free", function()
    local limits, settings = book(function(config) config.Lock.free = false end)
    local axe = weapon(settings, "WEAPON_HATCHET")
    limits.raise("a", 1, axe)
    limits.lower("a")
    eq({ limits.raise("b", 1, axe) }, { false, 2 })
    eq({ limits.raise("a", 1, axe) }, { true, 1 })
    limits.clear()
    eq({ limits.raise("b", 1, axe) }, { true, 1 })
end)

test("weapons nobody may use", function()
    local limits, settings = book()
    eq({ limits.raise("a", 1, weapon(settings, "WEAPON_GOLFCLUB")) }, { false, 0 })
    eq({ limits.raise("a", 1, weapon(settings, "WEAPON_PISTOL")) }, { false, 0 })
    eq({ limits.raise("a", 1, hashOf("WEAPON_RAILGUN")) }, { false, 0 })
    limits, settings = book(nil, { weapons = 2 })
    eq({ limits.raise("a", 1, weapon(settings, "WEAPON_PISTOL")) }, { true, 1 })
    eq({ limits.raise("a", 1, hashOf("WEAPON_RAILGUN")) }, { true, 1 })
end)

local PHASE <const> = BattleFlow.PHASE

local function flow(more, change)
    local settings, features = world(change)
    local raw = { mode = 3, arena = 1, need = 2 }
    for key, value in pairs(more or {}) do
        raw[key] = value
    end
    local out = BattleFlow.new(assert(BattleRules.read(raw, settings, features)), settings)
    out.begin(0)
    return out
end

test("a match goes base, intro, fight, result, field, base until somebody has enough", function()
    local clock = flow()
    eq(clock.phase, PHASE.base)
    eq(clock.step(59999), nil)
    eq(clock.step(60000), PHASE.intro)
    eq(clock.round, 1)
    eq(clock.fighting(), false)
    eq(clock.step(64000), PHASE.fight)
    eq(clock.fighting(), true)
    eq(clock.finish(1, BattleFlow.HOW.out, 94000), true)
    eq(clock.finish(2, BattleFlow.HOW.out, 94000), false, "only once")
    eq(clock.score, { 1, 0 })
    eq(clock.rounds[1], { winner = 1, how = 1, seconds = 30 })
    eq(clock.step(97000), PHASE.field)
    eq(clock.step(157000), PHASE.base)
    eq(clock.step(217000), PHASE.intro)
    clock.step(221000)
    clock.finish(1, BattleFlow.HOW.out, 222000)
    eq(clock.winner, 1)
    eq(clock.step(225000), PHASE.final)
    eq(clock.step(285000), PHASE.over)
    eq(clock.step(999999), nil)
end)

test("time over has to be decided, a draw is played again and ends some time", function()
    local clock = flow({ field = 0, base = 0 })
    clock.step(0)
    clock.step(4000)
    eq(clock.step(304000), "time")
    local now = 304000
    for i = 1, 3 do
        clock.finish(0, BattleFlow.HOW.draw, now)
        eq(clock.winner, i == 3 and 0 or nil)
        eq(clock.step(now + 3000), i == 3 and PHASE.final or PHASE.base)
        clock.step(now + 3000)
        clock.step(now + 7000)
        now = now + 7000
    end
    eq(clock.round, 3)
end)

test("a pause keeps the time and goes on after three seconds", function()
    local clock = flow()
    clock.step(60000)
    clock.step(64000)
    eq(clock.pause(100000), true)
    eq(clock.pause(100000), false)
    eq(clock.fighting(), false)
    eq(clock.step(900000), nil)
    eq(clock.left(900000), 264000)
    eq(clock.resume(900000), true)
    eq(clock.resume(900000), false)
    eq(clock.step(902000), nil)
    eq(clock.pause(902500), true, "again while it counts down")
    eq(clock.step(904000), nil)
    clock.resume(910000)
    eq(clock.step(913000), "resumed")
    eq(clock.left(913000), 264000)
end)

test("both sides ready skip a break but no round", function()
    local clock = flow()
    eq(clock.skip(1000), true)
    eq(clock.step(1000), PHASE.intro)
    eq(clock.skip(1000), false)
end)

test("a side that is gone loses the match", function()
    local clock = flow()
    clock.step(60000)
    eq(clock.walk(2, 61000), true)
    eq(clock.walk(1, 61000), false)
    eq(clock.walkover, true)
    eq(clock.step(64000), PHASE.final)
    eq(clock.winner, 2)
end)

local function tally(sides, change)
    local settings = world(change)
    return BattleTally.new(settings, function(who) return sides[who] end), settings
end

local SIDES <const> = { a = 1, b = 1, c = 2, d = 2 }

test("the last one who hit gets the kill, others an assist for enough damage", function()
    local book2 = tally(SIDES)
    book2.start(1, { "a", "b", "c", "d" })
    book2.damage("a", "c", 2, 60, 1000)
    book2.damage("b", "c", 3, 40, 2000, { head = true, far = 12.5 })
    local kill = book2.death("c", 2100)
    eq({ kill.killer, kill.weapon, kill.assists, kill.first, kill.head, kill.far }, { "b", 3, { "a" }, true, true, 12.5 })
    eq(book2.death("c", 2200), nil, "dead once")
    local a, b, c = book2.total("a"), book2.total("b"), book2.total("c")
    eq({ a.damage, a.assists, a.kills }, { 60, 1, 0 })
    eq({ b.damage, b.kills, b.first, b.heads, b.best }, { 40, 1, 1, 1, 1 })
    eq({ c.deaths, c.weapons[3].deaths }, { 1, 1 })
end)

test("old hits, small ones and the own side do not count", function()
    local book2 = tally(SIDES)
    book2.start(1, { "a", "b", "c", "d" })
    eq(book2.damage("a", "b", 2, 60, 1000), false)
    eq(book2.damage("x", "b", 2, 60, 1000), false)
    book2.damage("c", "a", 2, 24, 1000)
    book2.damage("d", "a", 2, 30, 2000)
    local kill = book2.death("a", 12001)
    eq({ kill.killer, #kill.assists }, { nil, 0 })
    eq(book2.total("a").deaths, 1)
end)

test("two who hit each other at once both get their kill, later ones not", function()
    local book2 = tally(SIDES)
    book2.start(1, { "a", "b", "c", "d" })
    book2.damage("a", "c", 2, 100, 1000)
    book2.damage("c", "a", 2, 100, 1000)
    eq(book2.death("a", 1100).killer, "c")
    eq(book2.death("c", 2500).killer, "a")
    eq(book2.damage("a", "d", 2, 100, 4000), false)
end)

test("the last one standing, the kill that ended it and the best player", function()
    local book2, settings = tally(SIDES)
    book2.start(1, { "a", "b", "c", "d" })
    book2.damage("c", "b", 2, 100, 100)
    book2.death("b", 100)
    book2.damage("a", "c", 2, 100, 200)
    book2.death("c", 200)
    book2.damage("a", "d", 2, 100, 300)
    book2.death("d", 300)
    book2.finish(1, { "a" }, 2, true)
    eq({ book2.total("a").clutch, book2.total("a").closer, book2.total("a").best }, { 1, 1, 2 })
    eq(book2.worth("a"), 8)
    eq(book2.best({ "a", "b", "c", "d" }, 1), "a")
    eq(book2.awards({ "a", "b", "c", "d" }), { { award = 2, who = "a", value = 200 } })
    eq(settings.awards[2].name, "damage")
end)

test("reviving counts for the own side only", function()
    local book2 = tally(SIDES)
    book2.start(1, { "a", "b", "c", "d" })
    book2.damage("c", "a", 2, 100, 100)
    book2.death("a", 100)
    book2.revive("a", "b")
    eq(book2.total("b").revives, 1)
    book2.damage("c", "a", 2, 100, 100)
    eq(book2.death("a", 200) ~= nil, true, "down again")
    book2.revive("a", "c")
    eq(book2.total("c").revives, 0)
end)

test("a round that is taken back leaves nothing", function()
    local book2 = tally(SIDES)
    for round = 1, 2 do
        book2.start(round, { "a", "b", "c", "d" })
        book2.carried("a", 2)
        book2.damage("a", "c", 2, 70, 100)
        book2.death("c", 100)
    end
    eq({ book2.total("a").kills, book2.total("a").weapons[2].rounds, #book2.kills }, { 2, 2, 2 })
    book2.takeBack(2)
    eq({ book2.total("a").kills, book2.total("a").damage, book2.total("a").rounds, #book2.kills }, { 1, 70, 1, 1 })
end)

test("the ring gets smaller only at the end, height counts", function()
    local settings = world(function(config) config.Features.shrink = true end)
    local arena, shrink = settings.arenas[1], settings.ring.shrink
    eq(BattleArena.radius(arena, 300, shrink), 45.0)
    eq(BattleArena.radius(arena, 0, shrink), 18.0)
    eq(BattleArena.radius(arena, 10, nil), 45.0)
    eq({ BattleArena.inside(arena, { x = arena.x, y = arena.y, z = arena.z }) }, { true, 0 })
    eq({ BattleArena.inside(arena, { x = arena.x + 50, y = arena.y, z = arena.z }) }, { false, 5.0 })
    eq(BattleArena.inside(arena, { x = arena.x, y = arena.y, z = arena.z + 90 }), false)
end)

test("thirty people have a place of their own in a base", function()
    local settings = world()
    for _, arena in ipairs(settings.arenas) do
        for side = 1, 2 do
            local seen = {}
            for i = 1, 30 do
                local x, y, z = BattleArena.spot(arena, side, i)
                eq(BattleArena.inBase(arena, side, { x = x, y = y, z = z }, 0.5), true, ("%s %d %d"):format(arena.name, side, i))
                for _, other in ipairs(seen) do
                    eq(BattleArena.flat(other, { x = x, y = y }) > 0.9, true)
                end
                seen[i] = { x = x, y = y }
            end
        end
    end
end)
