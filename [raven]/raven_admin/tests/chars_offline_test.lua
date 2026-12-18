Config = { Limits = { Items = 1000, Money = 10000000, Ammo = 250 } }
local now = 1000
GetGameTimer = function() return now end
Wait = function(ms) now = now + ms end

Core = { playersByIdentifier = {} }
local hold = {}
exports = function(name, fn) hold[name] = fn end
load_module("raven_core/server/modules/charhold.lua")

local released = {}
exports = {
    raven_core = {
        holdCharacter = function(_, id, ms) return hold.holdCharacter(id, ms) end,
        renewCharacter = function(_, id, token, ms) return hold.renewCharacter(id, token, ms) end,
        releaseCharacter = function(_, id, token)
            released[#released + 1] = token
            return hold.releaseCharacter(id, token)
        end,
        ledgerHolder = function() end,
    },
}
json = { encode = function(v) return v end, decode = function(v) return v end }

local rows, writes, readHook = {}, 0, nil
AdminStore = {
    single = function(_, params)
        if readHook then readHook() end
        local r = rows[params[1]]
        return r and { accounts = r.accounts, inventory = r.inventory, loadout = r.loadout } or nil
    end,
    update = function(sql, params)
        writes = writes + 1
        if sql:find("`job`") then
            return 1
        end
        local r = rows[params[4]]
        if not r then return 0 end
        r.accounts, r.inventory, r.loadout = params[1], params[2], params[3]
        return 1
    end,
}
AdminCore = { ESX = { GetConfig = function() return 9999 end } }
AdminPlayers = {}
AdminInput = {}
load_module("raven_admin/server/lib/char.lua")
local Chars = load_module("raven_admin/server/chars.lua") or AdminChars

local function fresh(id)
    rows[id] = { accounts = "", inventory = "", loadout = "" }
end

test("an_offline_gift_is_written_under_a_hold_that_is_then_released", function()
    fresh("char1:a")
    writes = 0
    eq(Chars.giveOffline("char1:a", { items = { { name = "bread", count = 2 } }, weapons = {}, money = {} }, "test"), true)
    eq(writes, 1)
    eq(rows["char1:a"].inventory, { bread = 2 })
    eq(type(hold.holdCharacter("char1:a")), "number")
end)

test("nothing_is_written_when_the_hold_ran_out_before_the_write", function()
    fresh("char2:a")
    writes = 0
    readHook = function()
        now = now + 61000
        readHook = nil
    end
    local ok, err = Chars.giveOffline("char2:a", { items = { { name = "bread", count = 2 } }, weapons = {}, money = {} }, "test")
    eq(ok, nil)
    eq(err, "held")
    eq(writes, 0)
end)

test("a_late_release_does_not_free_a_newer_hold", function()
    fresh("char3:a")
    readHook = function()
        now = now + 61000
        readHook = nil
        eq(type(hold.holdCharacter("char3:a", 30000)), "number")
    end
    eq(select(2, Chars.giveOffline("char3:a", { items = { { name = "bread", count = 1 } }, weapons = {}, money = {} }, "test")), "held")
    eq(hold.holdCharacter("char3:a"), "busy")
end)

test("a_character_in_game_is_never_written_offline", function()
    fresh("char4:a")
    Core.playersByIdentifier["char4:a"] = {}
    writes = 0
    eq(select(2, Chars.setPosition("char4:a", nil)), "held")
    eq(writes, 0)
    Core.playersByIdentifier["char4:a"] = nil
end)

test("a_player_who_is_leaving_is_not_edited_live", function()
    local plan, err = Chars.edit({ identifier = "char5:a", xPlayer = { dropping = true } }, function() return {} end, "test")
    eq(plan, nil)
    eq(err, "held")
end)

local function livePlayer()
    local p = { calls = {} }
    p.getInventory = function() return {} end
    p.getAccounts = function() return {} end
    p.getLoadout = function() return {} end
    p.addInventoryItem = function(name, count, reason, force)
        p.calls[#p.calls + 1] = { name, count, reason, force }
        if not force then
            return false, "limit"
        end
        return true
    end
    return p
end

test("staff_setting_a_count_on_a_live_player_skips_the_item_limit", function()
    local p = livePlayer()
    local plan = { kind = "item", name = "aed", before = 0, after = 60 }
    local got, err = Chars.edit({ identifier = "char6:a", xPlayer = p }, function() return plan end, "admin: test")
    eq(err, nil)
    eq(got, plan)
    eq(p.calls, { { "aed", 60, "admin: test", true } })
end)
