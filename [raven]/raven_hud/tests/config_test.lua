load_module("raven_hud/shared/domain/check.lua")
load_module("raven_hud/shared/domain/features.lua")
load_module("raven_hud/shared/domain/settings.lua")

local function reader()
    local said = {}
    return said, function(text, ...)
        said[#said + 1] = text:format(...)
    end
end

test("the files as they are delivered have no mistake", function()
    Config = nil
    for _, name in ipairs({ "general", "features", "look", "vehicles" }) do
        load_module(("raven_hud/config/config.%s.lua"):format(name))
    end
    local said, say = reader()
    local features = HudFeatures.read(Config.Features, say)
    HudSettings.read(Config, say)
    eq(said, {})
    eq(features.belt.keep, false)
end)

test("a feature is false, or a table with every option", function()
    local said, say = reader()
    local features = HudFeatures.read({ status = true, needs = { air = false }, belt = false }, say)
    eq(features.status.health, true)
    eq({ features.needs.food, features.needs.air }, { true, false })
    eq(features.belt, false)
    eq(features.panel.seats, true)
    eq(said, {})
end)

test("mistakes in the features are told and turn nothing on by accident", function()
    local said, say = reader()
    local features = HudFeatures.read({ statsu = true, panel = "yes", map = { show = "sometimes" }, dials = { tyres = 3 } }, say)
    eq(features.panel, false)
    eq(features.map.show, "vehicle")
    eq(features.dials.tyres, true)
    eq(#said, 4)
end)

test("a list that does not fit is told without the address of a table", function()
    local said, say = reader()
    HudSettings.read({ Duty = { police = "police" }, Keys = { belt = 5 } }, say)
    table.sort(said)
    eq(said, {
        "Duty.police has to be a list of names, the default is used",
        "Keys.belt has to be false or { command, key }, the default is used",
    })
end)

test("every reason of the rules has a text", function()
    Config = nil
    load_module("raven_hud/config/config.general.lua")
    load_module("raven_hud/config/config.locale.lua")
    for why in __read("raven_hud/shared/domain/rights.lua"):gmatch('return false, "([%w_]+)"') do
        eq({ why, type(Config.Locale[why]) }, { why, "string" })
    end
end)

test("a number that does not fit is told and the default counts", function()
    local said, say = reader()
    local set = HudSettings.read({ Update = { foot = 1, vehicle = "fast" }, Belt = { speed = 60 }, Mode = { default = "left" } }, say)
    eq({ set.update.foot, set.update.vehicle }, { 250, 100 })
    eq(set.belt.speed, 60)
    eq(set.mode.default, "corner")
    eq(#said, 3)
end)

test("nothing at all in the config still works", function()
    local said, say = reader()
    local set = HudSettings.read({}, say)
    eq({ set.units, set.fuel }, { "kmh", "percent" })
    eq(set.look.scale, 1.0)
    eq(set.look.limits.health, 25)
    eq(set.tops.car, 280)
    eq(set.duty.police, { "police" })
    eq(said, {})
end)
