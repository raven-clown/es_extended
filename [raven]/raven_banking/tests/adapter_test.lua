--@ config.framework.server.lua on the real player of raven_core, over copies like the ones an export makes

local fired, sent, events, core, saves

local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for k, v in pairs(value) do
        out[k] = copy(v)
    end
    return out
end

local function boot(accounts)
    fired, sent, events, core, saves = {}, {}, {}, {}, {}
    Config = { Functions = {}, Accounts = accounts or { { name = "bank" }, { name = "money" } }, RateLimits = {}, MaxWeight = 24 }
    load_module("raven_core/config/functions.lua")
    Core = { PlayerFunctionOverrides = {}, FlushInventory = function() end }
    ESX = {
        Players = {}, AccountsIndex = { bank = 1, money = 2 }, Trace = function() end, Math = { Round = function(v) return math.floor(v + 0.5) end },
        IsFunctionReference = function(v) return type(v) == "function" end,
    }
    exports = setmetatable({}, { __call = function() end })
    GetGameTimer = function() return 0 end
    SetTimeout = function() end
    AddEventHandler = function() end
    RegisterNetEvent = function(name, fn) events[name] = fn end
    TriggerEvent = function(...) fired[#fired + 1] = { ... } end
    TriggerClientEvent = function(...) sent[#sent + 1] = { ... } end
    ExecuteCommand = function() end
    Player = function() return { state = { set = function() end } } end
    CreateThread = function(fn) fn() end
    Console = setmetatable({}, { __index = function() return function() end end })
    load_module("raven_core/server/modules/guard.lua")
    Core.MarkPlayerDirty = function() end
    Core.Ledger = function() end
    Core.LoadFunctionFolder = function(_, onLoad)
        for _, name in ipairs({ "getAccount", "getName", "addAccountMoney", "removeAccountMoney" }) do
            onLoad(name, load_module("raven_core/server/classes/player/functions/" .. name .. ".lua"))
        end
    end
    load_module("raven_core/server/classes/player/players.lua")

    local real, players = CreateExtendedPlayer, ESX.Players
    local function filtered(xPlayer, fields)
        local out = {}
        for _, key in ipairs(fields) do
            local value = xPlayer[key]
            out[key] = type(value) == "function" and function(...)
                local result = table.pack(value(...))
                for i = 1, result.n do
                    result[i] = copy(result[i])
                end
                return table.unpack(result, 1, result.n)
            end or copy(value)
        end
        return out
    end
    exports = { raven_core = {
        getSharedObject = function()
            return {
                GetPlayerFromId = function(id, fields) return players[id] and filtered(players[id], fields) end,
                GetPlayerIdFromIdentifier = function(identifier)
                    for id, xPlayer in pairs(players) do
                        if xPlayer.identifier == identifier then
                            return id
                        end
                    end
                end,
            }
        end,
        secureEvent = function(_, name, options, run)
            core[name] = { options = options, run = run }
            return true
        end,
        getMoney = function(_, id, account)
            return players[id] and players[id].getAccount(account).money
        end,
    } }
    load_module("raven_lib/shared/domain/notice.lua")
    Config = { Money = { cash = "money", main = "bank" }, Locale = { received = "x" }, RateLimit = { burst = 8, refill = 350 } }
    load_module("raven_banking/shared/domain/move.lua")
    load_module("raven_banking/config/functions/config.framework.server.lua")
    Config.Accounts = accounts or { { name = "bank" }, { name = "money" } }
    players[7] = real({
        playerId = 7, identifier = "char1:a", license = "steam:a", group = "user", name = "Ada Berg", job = { name = "police", grade = 2 },
        accounts = { { name = "bank", money = 1500, index = 1, round = true }, { name = "money", money = 200, index = 2, round = true } },
        inventory = {}, loadout = {}, metadata = { health = 200 },
    })
    return players[7]
end

test("who the player is", function()
    boot()
    local player = Config.FrameworkPlayer(7)
    eq({ player.source, player.identifier, player.job, player.grade, player.name() }, { 7, "char1:a", "police", 2, "Ada Berg" })
    eq(Config.FrameworkPlayerOf("char1:a").source, 7)
    eq(Config.FrameworkPlayerOf("char1:b"), nil)
    eq(Config.FrameworkPlayer(8), nil)
end)

test("somebody who is leaving is not here any more", function()
    local xPlayer = boot()
    xPlayer.dropping = true
    eq(Config.FrameworkPlayer(7), nil)
    eq(Config.FrameworkPlayerOf("char1:a"), nil)
end)

test("a player who left counts as leaving until the core is done with them", function()
    local xPlayer = boot()
    eq(Config.FrameworkLeaving("char1:a"), false)
    xPlayer.dropping = true
    eq(Config.FrameworkLeaving("char1:a"), true)
    ESX.Players[7] = nil
    eq(Config.FrameworkLeaving("char1:a"), false)
end)

test("money goes in and out, and says whether it did", function()
    local xPlayer = boot()
    local player = Config.FrameworkPlayer(7)
    eq({ player.money(true), player.money(false), Config.FrameworkMain(7) }, { 200, 1500, 1500 })
    eq(player.take(true, 150, "x"), true)
    eq(player.give(false, 150, "x"), true)
    eq({ player.money(true), player.money(false) }, { 50, 1650 }, "the same reader sees what changed")
    eq(math.type(player.money(false)), "integer")
    eq(xPlayer.accounts[1].money, 1650)
    eq(fired[#fired], { "esx:addAccountMoney", 7, "bank", 150, "x" })
    eq(fired[2], { "esx:removeAccountMoney", 7, "money", 150, "x" })
end)

test("the marks are saved with the player and gone when there are none", function()
    local xPlayer = boot()
    local player = Config.FrameworkPlayer(7)
    eq(player.marks(), {})
    player.mark({ 12, -13 })
    eq(player.marks(), { 12, -13 })
    eq(xPlayer.metadata.raven_banking, { 12, -13 })
    player.mark({})
    eq(xPlayer.metadata.raven_banking, nil)
    eq(xPlayer.metadata.health, 200)
    player.mark({})
end)

test("salaries: what the core answers, and a core that does not know them", function()
    boot()
    local run, got = function() end, nil
    eq({ Config.FrameworkPaychecks(run, {}) }, { false, "it needs raven_core 3.9.0 or newer" })
    local answer = { true }
    exports.raven_core.setPaycheckPayer = function(_, fn, options)
        got = { fn, options.gone, options.finish }
        return table.unpack(answer)
    end
    eq({ Config.FrameworkPaychecks(run, { skip = true }) }, { true })
    eq(got, { run, "skip", false })
    Config.FrameworkPaychecks(run, { finish = true })
    eq(got, { run, "pay", true })
    answer = { false, "off" }
    eq({ Config.FrameworkPaychecks(run, {}) }, { false, "Config.Paycheck of raven_core does not allow it" })
    exports.raven_core.finishPaycheck = function(_, ...) got = { ... } end
    Config.FrameworkPaid(7, 3, 500)
    eq(got, { 7, 3, 500 })
end)

test("events run with the player and what was sent, holes too", function()
    boot()
    local got
    Config.FrameworkEvent("raven_banking:x", function(...)
        got = table.pack(...)
    end)
    core["raven_banking:x"].run(7, 1, nil, "a", nil)
    eq({ got.n, got[1], got[2], got[4] }, { 5, 7, 1, "a" })
end)
