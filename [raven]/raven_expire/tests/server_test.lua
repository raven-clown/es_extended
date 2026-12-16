local function setup(before)
    local w = { coreReady = true, items = { card_vip = {} }, weapons = { WEAPON_BOTTLE_LV1 = true }, printed = {}, events = {}, threads = {} }

    Config, ExpireLedger, ExpireDB = nil, nil, { ready = function() return true end }
    Config = {}
    load_module("raven_expire/config/config.general.lua")
    load_module("raven_expire/config/config.locale.lua")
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
        GetWeapon = function(name) return w.weapons[name] and {} or nil end,
        GetExtendedPlayers = function() return {} end,
    }
    local core = {
        getSharedObject = function() return ESX end,
        clearItemRules = function() end,
        setItemRules = function() end,
        isReady = function() return w.coreReady end,
    }
    exports = setmetatable({ es_extended = core }, { __call = function() end })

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
            local name = line:match("item (%S+) is not in the items table") or line:match("weapon (%S+) is not in Config.Weapons")
            if name then
                out[#out + 1] = name
            end
        end
        table.sort(out)
        return out
    end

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
