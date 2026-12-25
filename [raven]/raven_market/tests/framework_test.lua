--@ What config.framework.server.lua makes of a player of the core

local xPlayer
local ITEMS <const> = { bread = { weight = 1, limit = 10 }, brick = { weight = 5, limit = -1 }, note = { weight = 0 } }

local function boot(bag, max)
    local weight = 0
    for name, count in pairs(bag) do
        weight = weight + ITEMS[name].weight * count
    end
    xPlayer = {
        source = 1, identifier = "anna",
        getWeight = function() return weight end,
        getMaxWeight = function() return max or 30 end,
        getInventoryItem = function(name)
            return ITEMS[name] and { name = name, count = bag[name] or 0, weight = ITEMS[name].weight, limit = ITEMS[name].limit } or nil
        end,
        hasWeapon = function(name) return name == "WEAPON_BAT" end,
        getAccount = function(name) return name == "money" and { money = 10.7 } or nil end,
    }
    Config = { Locale = {} }
    MarketCart = { MOST = 20 }
    RavenNotice = { new = function() return {} end }
    RavenMarks = {}
    exports = { raven_core = { getSharedObject = function() return { GetPlayerFromId = function() return xPlayer end } end } }
    load_module("raven_market/config/functions/config.framework.server.lua")
    return Config.FrameworkPlayer(1)
end

local function item(name, count)
    return { kind = 1, name = name, count = count }
end

test("a cart fits by its whole weight", function()
    local player = boot({ brick = 2 })
    eq(player.fits({ item("bread", 10), item("brick", 2) }), nil)
    eq(player.fits({ item("bread", 10), item("brick", 3) }), "no_space")
    eq(player.fits({ item("brick", 4) }), nil)
    eq(player.fits({ item("brick", 4), item("bread", 1) }), "no_space")
end)

test("the limit of an item counts over all lines and what is there", function()
    local player = boot({ bread = 4 })
    eq(player.fits({ item("bread", 6) }), nil)
    eq(player.fits({ item("bread", 3), item("brick", 1), item("bread", 4) }), "no_space")
    eq(player.fits({ item("note", 5000) }), nil)
    eq(player.fits({ item("nothing", 1) }), "failed")
end)

test("a popup can be closed by somebody who is down", function()
    boot({})
    local asked = {}
    exports.raven_core.secureEvent = function(_, name, opts)
        asked[name] = { opts.alive, opts.notFrozen }
        return true
    end
    Config.FrameworkEvent("raven_market:do", function() end)
    Config.FrameworkEvent("raven_market:close", function() end, true)
    eq(asked, { ["raven_market:do"] = { true, true }, ["raven_market:close"] = { false, false } })
end)

test("a weapon is there once, an account has to exist", function()
    local player = boot({})
    eq(player.fits({ { kind = 3, name = "WEAPON_BAT", count = 1 } }), "have_weapon")
    eq(player.fits({ { kind = 3, name = "WEAPON_KNIFE", count = 1 } }), nil)
    eq(player.fits({ { kind = 3, name = "WEAPON_KNIFE", count = 1 }, { kind = 3, name = "WEAPON_KNIFE", count = 1 } }), "have_weapon")
    eq({ player.fits({ { kind = 2, name = "money", count = 5 } }), player.fits({ { kind = 2, name = "gold", count = 5 } }) }, { nil, "failed" })
    eq(player.money("money"), 10)
end)
