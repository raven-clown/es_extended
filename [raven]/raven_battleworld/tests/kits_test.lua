load_module("raven_battleworld/tests/world.lua")
local W = _G.W

local NOTE <const> = "raven_battleworld_kit"

local function fresh(change)
    W.fresh()
    W.boot(function(config)
        config.Kits = {
            { name = "guns", armour = 50, weapons = { { name = "WEAPON_PISTOL", ammo = 60, components = { "clip" } }, { name = "WEAPON_KNIFE" } } },
            { name = "bats", weapons = { { name = "WEAPON_BAT" } } },
        }
        if change then
            change(config)
        end
    end)
end

local function calm()
    eq(W.errors, {}, "mistakes in threads")
end

local function own()
    return { { name = "WEAPON_PISTOL", ammo = 7, tintIndex = 3, components = { "scope" } }, { name = "WEAPON_WRENCH", ammo = 0, tintIndex = 0, components = {} } }
end

local function names(id)
    local out = {}
    for i, weapon in ipairs(W.players[id].arms) do
        out[i] = weapon.name
    end
    table.sort(out)
    return out
end

--@ A match with a kit in its first base. 1 has weapons of their own, 101 has none
local function begin(options)
    local terms = { weapons = 3, kit = 1 }
    for key, value in pairs(options or {}) do
        terms[key] = value
    end
    local code = W.room(1, terms)
    W.enter(1, "char1", { arms = own() })
    W.enter(101, "char101")
    W.act(1, "join", code, 1)
    W.act(101, "join", code, 2)
    W.till(code, BattleFlow.PHASE.base)
    return code
end

local function mine()
    eq(W.players[1].arms, own())
    eq(W.players[1].meta, {})
end

test("everybody gets the same, and has their own again when it is over", function()
    fresh()
    local code = begin()
    W.arm(1, "WEAPON_WRENCH")
    W.run(200)
    W.seconds(2)
    eq(names(1), { "WEAPON_KNIFE", "WEAPON_PISTOL", "WEAPON_WRENCH" })
    eq(names(101), { "WEAPON_KNIFE", "WEAPON_PISTOL" })
    local pistol = W.weapon(1, "WEAPON_PISTOL")
    eq({ pistol.ammo, pistol.tintIndex, pistol.components }, { 60, 0, { "clip" } })
    eq(W.players[1].shots[joaat("WEAPON_PISTOL")], 60)
    W.till(code, BattleFlow.PHASE.fight)
    W.run(200)
    eq({ W.players[1].armour, W.players[101].armour }, { 50, 50 })
    for _ = 1, 2 do
        W.till(code, BattleFlow.PHASE.fight)
        W.kill(1, 101, "WEAPON_KNIFE")
        W.kill(1, 101, "WEAPON_KNIFE")
    end
    W.seconds(60)
    eq(BattleState.rooms[code], nil)
    mine()
    eq(names(101), {})
    eq(W.players[1].shots[joaat("WEAPON_PISTOL")], 7)
    eq(W.matches[1].arms, 3)
    calm()
end)

test("only what the room handed out can be raised", function()
    fresh()
    local code = begin()
    W.till(code, BattleFlow.PHASE.fight)
    W.arm(1, "WEAPON_WRENCH")
    W.run(300)
    eq(W.players[1].hand, joaat("WEAPON_UNARMED"))
    eq(W.last("hand", 1)[2], BattleWire.HAND.banned)
    W.arm(1, "WEAPON_PISTOL")
    W.run(300)
    eq(W.players[1].hand, joaat("WEAPON_PISTOL"))
    calm()
end)

test("a kit is filled up before each round, and only a hand with something to fill is emptied", function()
    fresh()
    local code = begin({ need = 3 })
    W.till(code, BattleFlow.PHASE.fight)
    W.weapon(1, "WEAPON_PISTOL").ammo = 12
    local before = { W.count("empty", 1), W.count("empty", 101) }
    W.kill(1, 101)
    W.kill(1, 101)
    W.till(code, BattleFlow.PHASE.intro)
    W.seconds(2)
    eq(W.weapon(1, "WEAPON_PISTOL").ammo, 60)
    eq({ W.count("empty", 1), W.count("empty", 101) }, { before[1] + 1, before[2] })
    calm()
end)

test("a crash at any moment never doubles or loses a weapon", function()
    --@ Every 250 ms from joining to the way home, with a row that was saved just then
    local steps = 0
    for at = 0, 9 do
        fresh()
        local code = begin()
        W.run(at * 250)
        W.save(1)
        local noted = W.rows.char1.meta[NOTE] ~= nil
        steps = steps + (noted and 1 or 0)
        W.crash()
        W.enter(1, "char1")
        W.seconds(3)
        mine()
        eq(BattleState.rooms[code], nil)
        calm()
    end
    eq(steps > 0 and steps < 10, true)
    for at = 0, 9 do
        fresh()
        begin()
        W.seconds(2)
        W.act(1, "leave")
        W.run(at * 250)
        W.save(1)
        W.crash()
        W.enter(1, "char1")
        W.seconds(3)
        mine()
        calm()
    end
end)

test("whoever loses the connection has their own things in the bag when they are back, or the kit in the match", function()
    fresh()
    local code = begin()
    W.till(code, BattleFlow.PHASE.fight)
    W.quit(1)
    eq(W.rows.char1.meta[NOTE] ~= nil, true)
    W.seconds(1)
    W.enter(1, "char1", { login = 1500 })
    W.seconds(40)
    if BattleState.rooms[code] and BattleState.inside(1) then
        eq(W.weapon(1, "WEAPON_PISTOL").ammo, 60)
        W.act(1, "leave")
        W.seconds(3)
    end
    mine()
    --@ The match is over long before they come back
    fresh()
    code = begin()
    W.till(code, BattleFlow.PHASE.fight)
    W.quit(1)
    W.seconds(400)
    eq(BattleState.rooms[code], nil)
    W.enter(1, "char1", { login = 1500 })
    W.seconds(5)
    mine()
    calm()
end)

test("the resource stops in the middle of a match and everybody has their own again at once", function()
    fresh()
    begin()
    W.seconds(2)
    eq(#W.players[1].arms, 3)
    W.fire("onResourceStop", "raven_battleworld")
    mine()
    eq(W.players[101].arms, {})
end)

test("nothing of a kit leaves the match", function()
    fresh()
    local code = begin()
    W.seconds(2)
    W.enter(500, "friend")
    --@ What the core does when somebody gives a weapon away
    local function give(name)
        for i, weapon in ipairs(W.players[1].arms) do
            if weapon.name == name then
                table.insert(W.players[500].arms, table.remove(W.players[1].arms, i))
                break
            end
        end
        W.fire("esx:onGiveInventoryItem", 1, 500, "item_weapon", name, 0)
    end
    give("WEAPON_KNIFE")
    give("WEAPON_PISTOL")
    eq(W.players[500].arms, {})
    eq(names(1), { "WEAPON_KNIFE", "WEAPON_PISTOL", "WEAPON_WRENCH" })
    eq(W.said(1), "kit_stays")
    --@ Bullets for a weapon the other one has
    W.players[500].arms = { { name = "WEAPON_PISTOL", ammo = 30 + 5, tintIndex = 0, components = {} } }
    W.weapon(1, "WEAPON_PISTOL").ammo = 25
    W.fire("esx:onGiveInventoryItem", 1, 500, "item_ammo", "WEAPON_PISTOL", 30)
    eq({ W.weapon(500, "WEAPON_PISTOL").ammo, W.weapon(1, "WEAPON_PISTOL").ammo }, { 5, 25 })
    --@ Something of their own goes where they want
    give("WEAPON_WRENCH")
    eq(#W.players[500].arms, 2)
    table.insert(W.players[1].arms, table.remove(W.players[500].arms, 2))
    --@ The bin
    for i, weapon in ipairs(W.players[1].arms) do
        if weapon.name == "WEAPON_PISTOL" then
            table.remove(W.players[1].arms, i)
            break
        end
    end
    W.fire("esx:onDiscardInventoryItem", 1, "item_weapon", "WEAPON_PISTOL", 25)
    eq(names(1), { "WEAPON_KNIFE", "WEAPON_PISTOL", "WEAPON_WRENCH" })
    W.act(1, "leave")
    W.seconds(3)
    eq(names(1), { "WEAPON_PISTOL", "WEAPON_WRENCH" })
    eq(W.weapon(1, "WEAPON_PISTOL").ammo, 7)
    eq(BattleState.rooms[code] == nil or BattleState.of(1) == nil, true)
    calm()
end)

test("an own weapon that went somewhere unseen is not given back twice, and it is written down", function()
    fresh()
    local code = begin({ need = 3 })
    W.till(code, BattleFlow.PHASE.fight)
    for i, weapon in ipairs(W.players[1].arms) do
        if weapon.name == "WEAPON_PISTOL" then
            table.remove(W.players[1].arms, i)
            break
        end
    end
    W.kill(1, 101)
    W.kill(1, 101)
    W.till(code, BattleFlow.PHASE.intro)
    W.seconds(2)
    eq(W.weapon(1, "WEAPON_PISTOL").ammo, 60)
    eq(W.console[#W.console]:find("WEAPON_PISTOL", 1, true) ~= nil, true)
    W.act(1, "leave")
    W.seconds(3)
    eq(names(1), { "WEAPON_WRENCH" })
    calm()
end)

--@ What the core does when somebody gives a weapon away
local function give(name)
    for i, weapon in ipairs(W.players[1].arms) do
        if weapon.name == name then
            table.insert(W.players[500].arms, table.remove(W.players[1].arms, i))
            W.fire("esx:onGiveInventoryItem", 1, 500, "item_weapon", name, 0)
            return true
        end
    end
    return false
end

test("nothing of a kit goes to a friend on the way out", function()
    fresh()
    begin()
    W.seconds(2)
    W.enter(500, "friend")
    W.act(1, "leave")
    --@ What was lent is gone at once, what is theirs comes back to them as it was
    eq(W.weapon(1, "WEAPON_KNIFE"), nil)
    eq(give("WEAPON_KNIFE"), false)
    eq(give("WEAPON_PISTOL"), true)
    eq(W.players[500].arms, {})
    W.seconds(3)
    eq(names(1), { "WEAPON_PISTOL", "WEAPON_WRENCH" })
    local pistol = W.weapon(1, "WEAPON_PISTOL")
    eq({ pistol.ammo, pistol.tintIndex, pistol.components, W.players[1].meta }, { 7, 3, { "scope" }, {} })
    --@ From then on it is theirs to give
    eq(give("WEAPON_PISTOL"), true)
    eq(#W.players[500].arms, 1)
    calm()
end)

test("whoever comes back never has the kit, however long their game takes to land", function()
    fresh()
    local code = begin()
    W.till(code, BattleFlow.PHASE.fight)
    W.quit(1)
    W.enter(500, "friend")
    W.enter(1, "char1", { login = 50000 })
    mine()
    eq(give("WEAPON_KNIFE"), false)
    eq(give("WEAPON_PISTOL"), true)
    eq({ #W.players[500].arms, names(1) }, { 1, { "WEAPON_WRENCH" } })
    calm()
end)

test("the note stays as long as a weapon of the kit could not be taken", function()
    fresh()
    local code = begin()
    W.till(code, BattleFlow.PHASE.fight)
    W.stuck = "WEAPON_KNIFE"
    W.act(1, "leave")
    W.seconds(3)
    eq({ W.weapon(1, "WEAPON_KNIFE") ~= nil, W.players[1].meta[NOTE] ~= nil }, { true, true })
    W.stuck = nil
    W.save(1)
    W.quit(1)
    W.enter(1, "char1")
    W.seconds(3)
    mine()
    calm()
end)

test("a weapon given away does not bring back another one that is gone", function()
    fresh()
    local code = begin()
    W.till(code, BattleFlow.PHASE.fight)
    W.enter(500, "friend")
    W.players[1].arms = { W.weapon(1, "WEAPON_KNIFE"), W.weapon(1, "WEAPON_WRENCH") }
    eq(give("WEAPON_KNIFE"), true)
    eq(names(1), { "WEAPON_KNIFE", "WEAPON_PISTOL", "WEAPON_WRENCH" })
    W.act(1, "leave")
    W.seconds(3)
    eq(names(1), { "WEAPON_WRENCH" })
    calm()
end)

test("a kit from before is taken back when the feature is off now", function()
    fresh()
    begin()
    W.seconds(2)
    W.save(1)
    W.change = function(config)
        config.Features.kits = false
    end
    W.crash()
    W.enter(1, "char1")
    mine()
    calm()
end)

test("things to throw that were used up come back as they were", function()
    fresh(function(config)
        config.Weapons[#config.Weapons + 1] = { name = "WEAPON_GRENADE", kind = "gun" }
        config.Kits[1].weapons = { { name = "WEAPON_GRENADE", ammo = 3 } }
    end)
    local code = W.room(1, { weapons = 3, kit = 1 })
    W.enter(1, "char1", { arms = { { name = "WEAPON_GRENADE", ammo = 9, tintIndex = 0, components = {} } } })
    W.enter(101, "char101")
    W.act(1, "join", code, 1)
    W.act(101, "join", code, 2)
    W.till(code, BattleFlow.PHASE.base)
    W.seconds(2)
    eq(W.weapon(1, "WEAPON_GRENADE").ammo, 3)
    W.players[1].arms, W.players[101].arms = {}, {}
    W.act(1, "leave")
    W.seconds(3)
    eq(W.weapon(1, "WEAPON_GRENADE").ammo, 9)
    eq(#W.console, 0)
    calm()
end)

test("the council gives a kit weapon back that is gone, and it is still taken away in the end", function()
    fresh()
    local code = begin()
    W.till(code, BattleFlow.PHASE.fight)
    local place = BattleState.rooms[code].byWho.char101.place
    W.players[101].arms = {}
    W.fix(900, code, "arm", place)
    W.seconds(2)
    eq(names(101), { "WEAPON_KNIFE", "WEAPON_PISTOL" })
    W.act(101, "leave")
    W.seconds(3)
    eq(W.players[101].arms, {})
    calm()
end)

test("from one kit into the next room", function()
    fresh()
    begin()
    W.seconds(2)
    W.act(1, "leave")
    local code = W.room(1, { weapons = 3, kit = 2 })
    W.act(1, "join", code, 1)
    W.enter(102, "char102")
    W.act(102, "join", code, 2)
    W.till(code, BattleFlow.PHASE.fight)
    eq(names(1), { "WEAPON_BAT", "WEAPON_PISTOL", "WEAPON_WRENCH" })
    eq(W.weapon(1, "WEAPON_PISTOL").ammo, 7)
    W.act(1, "leave")
    W.seconds(3)
    mine()
    calm()
end)

test("terms with a kit", function()
    fresh()
    local settings, features = BattleBook.settings, BattleBook.features
    local function read(change)
        local raw = { mode = 3, arena = 1, weapons = 3 }
        for key, value in pairs(change or {}) do
            raw[key] = value
        end
        return BattleRules.read(raw, settings, features)
    end
    local terms = read({ kit = 2, locker = 4, limits = { 1, 1, 1 } })
    eq({ terms.kit, terms.locker, terms.limits[1] }, { 2, 1, -1 })
    eq(read().kit, 1)
    eq({ read({ kit = 3 }) }, { nil, "bad_room" })
    eq({ read({ kit = "x" }) }, { nil, "bad_room" })
    eq(read({ weapons = 1, kit = 2 }).kit, nil)
    fresh(function(config)
        config.Features.kits = false
        config.Room.weapons = "kit"
    end)
    eq(#W.console, 1)
    settings, features = BattleBook.settings, BattleBook.features
    eq({ read() }, { nil, "bad_room" })
    eq(read({ weapons = 1 }).weapons, 1)
end)

test("a room of another script takes the names", function()
    fresh()
    local code = W.call(W.out.createRoom, { mode = "open", arena = "airport", weapons = "kit", kit = "bats" }, "script")
    eq({ BattleState.rooms[code].terms.weapons, BattleState.rooms[code].terms.kit }, { 3, 2 })
end)

test("what is wrong in the kits is said", function()
    fresh(function(config)
        config.Kits = { { name = "a", weapons = { { name = "WEAPON_NOTHING" }, { name = "WEAPON_BAT" }, "WEAPON_BAT" } }, { name = "a", weapons = { "WEAPON_BAT" } }, { weapons = {} }, 4 }
    end)
    eq(#BattleBook.settings.kits, 1)
    eq(#BattleBook.settings.kits[1].weapons, 1)
    eq(#W.console, 4)
end)
