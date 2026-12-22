local fired, exported, sentToClient

local function boot(compat, disabled)
    fired, exported, sentToClient = {}, {}, {}
    Config = { Functions = {}, Accounts = { { name = "bank" }, { name = "money" } }, RateLimits = {}, MaxWeight = 24 }
    load_module("raven_core/config/functions.lua")
    load_module("raven_core/config/compat.lua")

    for key, value in pairs(compat or {}) do
        Config.Compat[key] = value
    end

    for name in pairs(disabled or {}) do
        Config.Functions.Player[name] = false
    end

    Core = { PlayerFunctionOverrides = {} }
    ESX = {
        Players = {},
        AccountsIndex = { bank = 1, money = 2 },
        Trace = function() end,
        Math = { Round = function(v) return math.floor(v + 0.5) end },
        IsFunctionReference = function(v) return type(v) == "function" end,
    }
    exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })
    GetGameTimer = function() return 0 end
    SetTimeout = function() end
    AddEventHandler = function() end
    RegisterNetEvent = function() end
    TriggerEvent = function(...) fired[#fired + 1] = { ... } end
    TriggerClientEvent = function(...) sentToClient[#sentToClient + 1] = { ... } end
    ExecuteCommand = function() end
    Player = function() return { state = { set = function() end } } end
    load_module("raven_core/server/modules/guard.lua")
    Core.MarkPlayerDirty = function() end
    Core.Ledger = function() end

    Core.LoadFunctionFolder = function(_, onLoad)
        for _, name in ipairs({ "getAccount", "getMoney", "addAccountMoney", "removeAccountMoney" }) do
            onLoad(name, load_module("raven_core/server/classes/player/functions/" .. name .. ".lua"))
        end
    end

    load_module("raven_core/server/classes/player/players.lua")
    load_module("raven_core/server/modules/compat.lua")
end

local function player(bank, money)
    local xPlayer = CreateExtendedPlayer({
        playerId = 7,
        identifier = "char1:a",
        license = "steam:a",
        group = "user",
        name = "A",
        job = { name = "unemployed", grade = 0 },
        accounts = { { name = "bank", money = bank, index = 1 }, { name = "money", money = money or 0, index = 2 } },
        inventory = {},
        loadout = {},
        metadata = {},
    })
    ESX.Players[7] = xPlayer
    return xPlayer
end

test("config_defaults_turn_on_what_only_adds_an_api", function()
    boot()
    eq(Config.Compat.BankMethods, true)
    eq(Config.Compat.NameGroupEvents, true)
    eq(Config.Compat.LegacySkinSave, false)
    eq(Config.Compat.InventoryOwnsAmmo, false)
    eq(Config.Compat.ItemNetEvents, false)
    eq(Config.Compat.ClientOnAddItem, false)
    eq(Config.Compat.Notify, { export = "Notify", alias = true, items = true })
end)

test("bank_methods_are_listed_with_the_player_functions", function()
    boot()
    eq(Config.Functions.Player.getBank, true)
    eq(Config.Functions.Player.addBank, true)
    eq(Config.Functions.Player.removeBank, true)
end)

test("get_bank_returns_the_bank_balance", function()
    boot()
    local p = player(1500, 20)
    eq(p.getBank(), 1500)
end)

test("add_bank_goes_through_the_account_method", function()
    boot()
    local p = player(100)
    eq(p.addBank(50, "refund"), true)
    eq(p.getBank(), 150)
    eq(fired[#fired], { "esx:addAccountMoney", 7, "bank", 50, "refund" })
    eq(sentToClient[#sentToClient][1], "esx:setAccountMoney")
end)

test("remove_bank_goes_through_the_account_method", function()
    boot()
    local p = player(100)
    eq(p.removeBank(40, "fee"), true)
    eq(p.getBank(), 60)
    eq(fired[#fired], { "esx:removeAccountMoney", 7, "bank", 40, "fee" })
end)

test("bank_methods_keep_the_account_validation", function()
    boot()
    local p = player(100)
    eq(p.addBank(-5), nil)
    eq(p.addBank("abc"), nil)
    eq(p.removeBank(0), nil)
    eq(p.getBank(), 100)
    eq(#fired, 0)
end)

test("remove_bank_respects_accounts_that_may_not_go_negative", function()
    boot()
    Config.Accounts[1].negative = false
    load_module("raven_core/server/modules/guard.lua")
    Core.MarkPlayerDirty = function() end
    Core.Ledger = function() end
    local p = player(10)
    eq(p.removeBank(50), false)
    eq(p.getBank(), 10)
end)

test("bank_methods_work_through_run_static_player_method", function()
    boot()
    player(300)
    local run = exported.RunStaticPlayerMethod
    eq(run(7, "getBank"), 300)
    eq(run(7, "addBank", 25, "x"), true)
    eq(run(7, "removeBank", 5, "y"), true)
    eq(run(7, "getBank"), 320)
end)

test("bank_methods_are_absent_when_the_switch_is_off", function()
    boot({ BankMethods = false })
    local p = player(300)
    eq(p.getBank, nil)
    eq(p.addBank, nil)
    eq(p.removeBank, nil)
end)

test("one_bank_method_can_be_turned_off_in_the_functions_config", function()
    boot(nil, { removeBank = true })
    local p = player(300)
    eq(type(p.getBank), "function")
    eq(p.removeBank, nil)
end)
