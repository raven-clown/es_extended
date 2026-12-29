--@ What config.framework.server.lua makes of a player of the core

local xPlayer, meta
local ITEMS <const> = { bread = { weight = 1, limit = 10 }, brick = { weight = 5, limit = -1 }, pass = { weight = 0 } }

local function boot(bag, change)
    local weight = 0
    for name, count in pairs(bag) do
        weight = weight + ITEMS[name].weight * count
    end
    meta = { other = 1 }
    xPlayer = {
        source = 1, identifier = "char1:anna", owner = "anna",
        getName = function() return "Anna" end,
        getGroup = function() return "vip" end,
        getWeight = function() return weight end,
        getMaxWeight = function() return 30 end,
        getInventoryItem = function(name)
            return ITEMS[name] and { name = name, count = bag[name] or 0, weight = ITEMS[name].weight, limit = ITEMS[name].limit } or nil
        end,
        hasWeapon = function(name) return name == "WEAPON_BAT" end,
        getAccount = function(name) return name == "money" and { money = 10.7 } or nil end,
        getMeta = function() return meta end,
        setMeta = function(key, value) meta[key] = value end,
        clearMeta = function(key) meta[key] = nil end,
    }
    Config = { Locale = {}, Owner = "account", RateLimit = {}, Premium = {} }
    if change then
        change(Config)
    end
    RavenNotice = { new = function() return {} end }
    load_module("raven_lib/shared/domain/marks.lua")
    exports = { raven_core = { getSharedObject = function()
        return {
            GetPlayerFromId = function() return xPlayer end, GetPlayerIdFromIdentifier = function(id) return id == "char1:anna" and 1 or nil end,
            GetIdentifier = function() return "license" end, GetItems = function() return ITEMS end, GetConfig = function() return { { name = "money" }, { name = "bank" } } end,
            GetWeaponFromHash = function(name) return name == "WEAPON_BAT" and {} or nil end,
        }
    end } }
    load_module("raven_rewards/config/functions/config.framework.server.lua")
    return Config.FrameworkPlayer(1)
end

local function item(name, count)
    return { kind = "item", name = name, count = count }
end

test("rewards belong to the account, or to the character", function()
    eq(boot({}).owner, "anna")
    xPlayer.owner = nil
    eq(Config.FrameworkPlayer(1).owner, "license")
    eq(boot({}, function(config) config.Owner = "character" end).owner, "char1:anna")
    eq({ Config.FrameworkPlayerOf("char1:anna").source, Config.FrameworkPlayerOf("char1:ben") }, { 1, nil })
    xPlayer.dropping = true
    eq(Config.FrameworkPlayer(1), nil)
end)

test("a reward fits by its whole weight and by the limit of each item", function()
    local player = boot({ brick = 2, bread = 4 })
    eq(player.fits({ item("bread", 6), item("brick", 2) }), nil)
    eq(player.fits({ item("bread", 6), item("brick", 3) }), "no_space")
    eq(player.fits({ item("bread", 3), item("bread", 4) }), "no_space")
    eq(player.fits({ item("nothing", 1) }), "gone")
    eq(player.fits({ { kind = "weapon", name = "WEAPON_BAT", count = 1 } }), "have_weapon")
    eq(player.fits({ { kind = "account", name = "gold", count = 5 } }), "gone")
    eq({ player.fits({ { kind = "account", name = "money", count = 5 } }), player.count({ kind = "account", name = "money" }) }, { nil, 10 })
end)

test("marks are kept next to what else is there, and leave nothing behind", function()
    local player = boot({})
    player.mark({ 5, 6 })
    eq({ meta.raven_rewards, meta.other, player.marks() }, { { 5, 6 }, 1, { 5, 6 } })
    player.mark({})
    eq(meta, { other = 1 })
end)

test("premium comes from an item or a group", function()
    eq(Config.FrameworkPremium(boot({ pass = 1 })), false)
    eq(Config.FrameworkPremium(boot({ pass = 1 }, function(config) config.Premium = { item = "pass" } end)), true)
    eq(Config.FrameworkPremium(boot({}, function(config) config.Premium = { item = "pass" } end)), false)
    eq(Config.FrameworkPremium(boot({}, function(config) config.Premium = { item = false, groups = { "vip" } } end)), true)
end)

test("things the server does not have are found", function()
    boot({})
    local list = { item("bread", 1), item("gold", 1), { kind = "account", name = "bank" }, { kind = "account", name = "coins" }, { kind = "weapon", name = "WEAPON_BAT" }, { kind = "weapon", name = "WEAPON_X" } }
    local unknown = Config.FrameworkUnknown(list)
    eq({ unknown[list[1]], unknown[list[2]], unknown[list[3]], unknown[list[4]], unknown[list[5]], unknown[list[6]] }, { nil, true, nil, true, nil, true })
end)
