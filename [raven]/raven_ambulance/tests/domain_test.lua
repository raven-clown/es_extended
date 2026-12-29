load_module("raven_lib/shared/domain/row.lua")
for _, name in ipairs({ "features", "zones", "queue", "settings", "wait", "mode", "wire", "book" }) do
    load_module(("raven_ambulance/shared/domain/%s.lua"):format(name))
end

function vec3(x, y, z)
    return { x = x, y = y, z = z }
end
function vec4(x, y, z, w)
    return { x = x, y = y, z = z, w = w }
end

local Wait_, Mode, Settings = MedicWait, MedicMode, MedicSettings
local RULE = { need = 3, few = 180, full = 2700, shorter = true, away = false, agencies = { police = 300 } }

local function readFeatures(raw)
    local said = {}
    return MedicFeatures.read(raw, function(text, ...)
        said[#said + 1] = text:format(...)
    end), said
end

test("features take true, false and tables, and say what they do not know", function()
    local out, said = readFeatures({ screen = { grade = false, shine = true }, call = false, revive = "yes", dance = true })
    eq({ out.screen.camera, out.screen.grade, out.call, out.revive }, { true, false, false, false })
    eq({ out.desk, next(out.heal) }, { false, nil })
    eq(#said, 3)
end)

test("a broken feature table turns everything off", function()
    local out, said = readFeatures("all")
    for _, value in pairs(out) do
        eq(value, false)
    end
    eq(#said, 1)
end)

test("the time depends on the job and on how many medics there are", function()
    eq({ Wait_.first(RULE, nil, 2) }, { 180, Wait_.FEW })
    eq({ Wait_.first(RULE, "none", 3) }, { 2700, Wait_.FULL })
    eq({ Wait_.first(RULE, "police", 9) }, { 300, Wait_.AGENCY })
end)

test("fewer medics make the time shorter and never longer", function()
    eq(Wait_.shorter(RULE, { kind = Wait_.FULL, till = 5000 }, 2, 1000), 1180)
    eq(Wait_.shorter(RULE, { kind = Wait_.FULL, till = 1100 }, 2, 1000), nil)
    eq(Wait_.shorter(RULE, { kind = Wait_.FULL, till = 5000 }, 3, 1000), nil)
    eq(Wait_.shorter(RULE, { kind = Wait_.AGENCY, till = 5000 }, 0, 1000), nil)
end)

test("somebody who comes back has what was left", function()
    eq(Wait_.again(RULE, { till = 1100, seen = 1000 }, 9000), 9100)
    eq(Wait_.again(RULE, { till = 900, seen = 1000 }, 9000), 9000)
    eq(Wait_.again({ away = true }, { till = 1100, seen = 1000 }, 9000), 1100)
end)

local function battle(change)
    local raw = {
        name = "battle", label = "Harbour", ends = 120, lives = 2, style = "battle", killer = true, watch = true, team = { 1, 2, 3 },
        actions = {
            { id = "back", kind = "respawn", wait = 5, at = vec4(1, 2, 3, 90), armour = 50 },
            { id = "help", kind = "help" },
            { id = "vote", kind = "custom", label = "Again", count = { 3, 8 } },
            { id = "go", kind = "leave", hold = 2 },
        },
    }
    if change then
        change(raw)
    end
    return raw
end

test("a mode is read and its keys are filled in", function()
    local mode = assert(Mode.read(battle()))
    eq({ mode.actions[1].key, mode.actions[2].key, mode.actions[3].key, mode.actions[4].key }, { "respawn", "call", "vote", "leave" })
    eq({ mode.treat, mode.save, mode.record, mode.expire, mode.call }, { true, true, true, false, false })
    eq(mode.actions[1].at, { x = 1.0, y = 2.0, z = 3.0, w = 90.0 })
end)

test("a mode that makes no sense is refused with a reason", function()
    local bad = {
        function(raw) raw.name = nil end,
        function(raw) raw.speed = 5 end,
        function(raw) raw.style = "round" end,
        function(raw) raw.lives = -1 end,
        function(raw) raw.ends = 0 / 0 end,
        function(raw) raw.team = { "x" } end,
        function(raw) raw.actions[1].kind = "fly" end,
        function(raw) raw.actions[1].at = { x = "a" } end,
        function(raw) raw.actions[1].wait = -1 end,
        function(raw) raw.actions[1].health = 500 end,
        function(raw) raw.actions[2].id = "back" end,
        function(raw) raw.actions[2].key = "respawn" end,
        function(raw) raw.actions[3].count = 5 end,
        function(raw) raw.actions[3].fee = 1.5 end,
    }
    for i, change in ipairs(bad) do
        local mode, why = Mode.read(battle(change))
        eq({ mode, type(why) }, { nil, "string" }, "number " .. i)
    end
    eq(Mode.read("battle"), nil)
end)

test("a button waits, and a respawn needs a life", function()
    local mode = Mode.read(battle())
    local back, vote = mode.byId.back, mode.byId.vote
    eq({ Mode.refuses(mode, back, 0, 3) }, { "too_early", 2.0 })
    eq(Mode.refuses(mode, back, 1, 5), nil)
    eq(Mode.refuses(mode, back, 2, 5), "no_lives")
    eq(Mode.refuses(mode, vote, 2, 0), nil)
    vote.on = false
    eq(Mode.refuses(mode, vote, 0, 0), "not_now")
end)

test("a mode travels to the client and back", function()
    local mode = Mode.read(battle())
    mode.till = 1120
    local out = Mode.unpack(Mode.pack(mode, 1, 1000))
    eq({ out.label, out.style, out.ends, out.lives, out.watch, out.team, #out.actions }, { "Harbour", "battle", 120, 1, true, true, 4 })
    eq(out.actions[3], { kind = "custom", key = "vote", wait = 0, hold = 0, label = "Again", count = { 3, 8 }, on = true, fee = 0, place = false })
    eq(out.actions[1].place, true)
end)

local function settings(change)
    Config = {}
    for _, name in ipairs({ "general", "features", "death", "treatments", "calls", "dispatch" }) do
        load_module(("raven_ambulance/config/config.%s.lua"):format(name))
    end
    if change then
        change(Config)
    end
    local said = {}
    local book = MedicBook.new(Config, function(what, text)
        said[#said + 1] = what .. " " .. text
    end)
    return book.settings, said, book.features
end

test("the config as it comes has nothing to complain about", function()
    local out, said = settings()
    eq(said, {})
    eq({ out.wait.need, out.wait.few, out.wait.full, out.wait.agencies.council }, { 3, 180, 2700, 300 })
    eq({ out.treatments.revive.item, out.treatments.group.price, out.treatments.saline.status.hunger, #out.prices, #out.hospitals }, { "med_kit", 1500, 30, 5, 3 })
end)

test("mistakes in the config are said and replaced", function()
    local out, said = settings(function(config)
        config.Wait.few = "soon"
        config.GiveUp.fee = -5
        config.Death.others = "maybe"
        config.Hospitals[1] = { name = "nowhere" }
        config.Treatments.heal.health = 900
        config.Calls = nil
        config.Prices = {}
    end)
    eq({ out.wait.few, out.giveup.fee, out.death.accept, #out.hospitals, out.treatments.heal.health, out.calls.medic.cooldown, #out.prices }, { 180, 3000, false, 2, 100, 180, 1 })
    eq(#said, 5)
end)

test("the cards and the picture of the map come from the config, a broken one is said", function()
    local out, said = settings(function(config)
        config.Dispatch.place = { side = "right", top = 12 }
        config.Dispatch.picture = { url = "https://example.com/map.webp", west = -10, east = 10, north = 20, south = -20 }
    end)
    eq({ out.dispatch.side, out.dispatch.top, out.dispatch.picture.url, out.dispatch.picture.north }, { "right", 12, "https://example.com/map.webp", 20 })
    eq(said, {})
    out, said = settings(function(config)
        config.Dispatch.place = { side = "middle", top = 300 }
        config.Dispatch.picture = { url = "https://example.com/map.webp", west = 10, east = -10, north = 20, south = -20 }
        config.Dispatch.pick = "random"
    end)
    eq({ out.dispatch.side, out.dispatch.top, out.dispatch.picture, out.dispatch.pick }, { "left", 34, nil, "turn" })
    eq(#said, 3)
end)

test("a medic needs the job, the grade and to be on duty", function()
    local out = settings(function(config)
        config.Medics.jobs.ambulance = 1
    end)
    eq({ Settings.isMedic(out, "ambulance", 1, true), Settings.isMedic(out, "ambulance", 0, true), Settings.isMedic(out, "ambulance", 3, false), Settings.isMedic(out, "police", 3, true),
        Settings.isMedic(out, nil, 3, true) }, { true, false, false, false, false })
end)

test("the nearest hospital is taken", function()
    local out = settings()
    eq(Settings.hospital(out, { x = 1800, y = 3600 }).name, "sandy")
    eq(Settings.hospital(out, { x = 0, y = 0 }).name, "pillbox")
end)

test("the number of an ending in the table never changes", function()
    eq(MedicWire.ENDS, { "medic", "group", "expired", "giveup", "respawn", "leave", "admin", "item", "script", "heal", "saline", "desk", "accepted", "helped", "nobody" })
end)
