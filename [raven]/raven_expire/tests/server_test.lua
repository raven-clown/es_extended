local function setup(before)
    local w = { coreReady = true, items = { card_vip = {} }, weapons = { WEAPON_BOTTLE_LV1 = true }, printed = {}, events = {}, threads = {} }

    Config, ExpireLedger, ExpireDB = nil, nil, { ready = function() return true end }
    Config = {}
    load_module("raven_expire/config/config.general.lua")
    load_module("raven_expire/config/config.locale.lua")
    load_module("raven_expire/config/config.events.lua")
    load_module("raven_lib/shared/domain/notice.lua")
    load_module("raven_lib/adapters/hooks.lua")
    Config.Items = { card_vip = { mode = "pass", vault = true }, card_x2 = { mode = "pass" } }
    Config.Weapons = { WEAPON_BOTTLE_LV1 = {}, WEAPON_POOLCUE_LV1 = {} }
    Config.Hooks = Config.Hooks or {}
    load_module("raven_expire/server/ledger.lua")

    CreateThread = function(fn) w.threads[#w.threads + 1] = fn end
    Wait = function() error("stop") end
    GetGameTimer = function() return 0 end
    GetResourceState = function() return "started" end
    AddEventHandler = function(name, fn)
        w.events[name] = w.events[name] or {}
        table.insert(w.events[name], fn)
    end
    RegisterNetEvent = function() end

    local ESX = {
        GetItems = function() return w.items end,
        GetWeaponFromHash = function(name) return w.weapons[name] and {} or nil end,
        GetExtendedPlayers = function() return {} end,
    }
    local core = {
        getSharedObject = function() return ESX end,
        clearItemRules = function() end,
        setItemRules = function() end,
        isReady = function() return w.coreReady end,
    }
    exports = setmetatable({ raven_core = core }, { __call = function() end })
    w.esx = ESX

    if before then
        before(w)
    end

    local print0 = print
    function w.quiet(fn, ...)
        print = function(line) w.printed[#w.printed + 1] = line end
        local ok, err = pcall(fn, ...)
        print = print0
        assert(ok, err)
    end

    function w.fire(name, ...)
        for _, fn in ipairs(w.events[name] or {}) do
            fn(...)
        end
    end

    function w.missing()
        local out = {}
        for _, line in ipairs(w.printed) do
            local name = line:match("item (%S+) is not in the items table") or line:match("weapon (%S+) is not in config/weapons.lua")
            if name then
                out[#out + 1] = name
            end
        end
        table.sort(out)
        return out
    end

    load_module("raven_expire/config/functions/config.framework.server.lua")
    w.quiet(load_module, "raven_expire/server/main.lua")
    return w
end

local function startThread(w)
    w.quiet(function()
        pcall(w.threads[#w.threads])
    end)
end

test("names_wait_for_the_core_on_a_cold_start", function()
    local w = setup(function(w)
        w.coreReady = false
        w.items = {}
    end)
    startThread(w)
    eq(w.missing(), {}, "nothing is reported while the core is still loading items")
    w.coreReady = true
    w.items = { card_vip = {} }
    w.quiet(w.fire, "esx:ready")
    eq(w.missing(), { "WEAPON_POOLCUE_LV1", "card_x2" })
end)

test("names_are_checked_once_when_the_core_is_already_up", function()
    local w = setup()
    eq(w.missing(), { "WEAPON_POOLCUE_LV1", "card_x2" }, "checked while the resource loads")
    startThread(w)
    eq(w.missing(), { "WEAPON_POOLCUE_LV1", "card_x2" }, "the start thread does not check again")
end)

local function giving(opts)
    load_module("raven_expire/shared/time.lua")
    local w = setup()
    local seen, synced, inv = {}, {}, {}
    local xp = { source = 1, identifier = "char1:a" }
    xp.getName = function() return "A" end
    xp.getInventoryItem = function(name) return { name = name, count = inv[name] or 0 } end
    xp.canCarryItem = function() return opts.carry ~= false end
    xp.addInventoryItem = function(name, n, _, force)
        seen[#seen + 1] = { "add", name, n, force }
        if opts.limit and not force then
            return false, "limit"
        end
        inv[name] = (inv[name] or 0) + n
        return true
    end
    xp.flushInventory = function() seen[#seen + 1] = { "flush" } end
    w.esx.GetPlayerFromId = function(id) return id == 1 and xp or nil end
    ExpireDB.load = function() return { item = {}, weapon = {} } end
    ExpireDB.sync = function(_, kind, name, _, after) synced[#synced + 1] = { kind, name, #after } end
    TriggerClientEvent = function(name, _, ...)
        if name == "raven_expire:notify" then
            w.said = { RavenNotice.new(Config.Locale).read(...) }
        else
            seen[#seen + 1] = { name }
        end
    end
    w.quiet(w.fire, "esx:playerLoaded", 1, xp)
    for i = #seen, 1, -1 do
        seen[i] = nil
    end
    return w, seen, synced, inv
end

test("a_gift_the_core_refuses_is_not_recorded", function()
    local _, seen, synced, inv = giving({ limit = true })
    eq(Expire.giveItem(1, "card_x2", 1, "1d"), false)
    eq(synced[#synced], { "item", "card_x2", 0 })
    eq(Expire.player(1).item.card_x2, nil)
    eq(inv.card_x2, nil)
    eq(seen, { { "add", "card_x2", 1, false } })
end)

test("a_thing_with_uses_keeps_its_date_in_a_vault_and_is_taken_out_of_it", function()
    local w, _, synced, inv = giving({})
    local vault, time, asked = {}, os.time, 0
    exports.raven_core.describeItem = function(_, name)
        asked = asked + (name == "bread" and 1 or 0)
        return name:find("card_vip__", 1, true) and { base = "card_vip" } or nil
    end
    exports.raven_vault = {
        personalIds = function() return { "home" } end,
        getVault = function() return { items = vault } end,
        removeItem = function(_, _, _, name, n)
            if not vault[name] or vault[name] < n then
                return false
            end
            vault[name] = vault[name] > n and vault[name] - n or nil
            return true
        end,
    }
    eq(Expire.giveItem(1, "card_vip", 1, "1d"), true)
    inv.card_vip, vault.card_vip__1_3, vault.bread = nil, 1, 4
    Expire.sweep(1, true)
    eq(#Expire.player(1).item.card_vip, 1, "the date stays while it lies in the vault")
    Expire.sweep(1, true)
    eq(asked, 1, "the core is asked once for each name")
    w.events["esx:itemsRefreshed"][1]()
    Expire.sweep(1, true)
    eq(asked, 2, "and again when the items have changed")
    os.time = function() return time() + 90000 end
    local ok, err = pcall(w.quiet, Expire.sweep, 1, true)
    os.time = time
    assert(ok, err)
    eq({ vault, Expire.player(1).item.card_vip }, { { bread = 4 } })
    eq(synced[#synced], { "item", "card_vip", 0 })
end)

test("a_forced_gift_skips_the_carry_check_and_flushes_before_the_expiry_list", function()
    local w, seen, synced, inv = giving({ limit = true, carry = false })
    eq(Expire.giveItem(1, "card_x2", 1, "1d", true), true)
    eq(inv.card_x2, 1)
    eq(synced, { { "item", "card_x2", 1 } })
    eq(seen, { { "add", "card_x2", 1, true }, { "flush" }, { "raven_inventory:expiry" } })
    eq({ w.said[1]:sub(1, 26), w.said[2] }, { "Received card_x2, expires ", "success" })
end)
