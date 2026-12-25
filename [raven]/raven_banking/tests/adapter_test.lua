--@ config.framework.server.lua on the real player of raven_core, over copies like the ones an export makes

local fired, sent, events, core, saves, shared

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
            shared = {
                GetPlayerFromId = function(id, fields) return players[id] and filtered(players[id], fields) end,
                GetPlayerIdFromIdentifier = function(identifier)
                    for id, xPlayer in pairs(players) do
                        if xPlayer.identifier == identifier then
                            return id
                        end
                    end
                end,
            }
            return shared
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

test("items: how many, one more when it fits, and what happens when it is used", function()
    boot()
    local held, room, given, uses = 2, true, {}, {}
    shared.GetPlayerFromId = function(id)
        return id == 7 and {
            getInventoryItem = function(name) return name == "bank_slip" and { count = held } or nil end,
            canCarryItem = function() return room end,
            addInventoryItem = function(name, count, reason)
                given[#given + 1] = { name, count, reason }
                return true
            end,
        } or nil
    end
    shared.GetItems = function() return { bank_slip = { label = "Receipt" } } end
    shared.RegisterUsableItem = function(name, run) uses[name] = run end
    eq({ Config.FrameworkCount(7, "bank_slip"), Config.FrameworkCount(7, "nothing"), Config.FrameworkCount(8, "bank_slip") }, { 2, 0, 0 })
    held = 3.0
    eq(math.type(Config.FrameworkCount(7, "bank_slip")), "integer")
    eq(Config.FrameworkGiveItem(7, "bank_slip", "x"), true)
    eq(given, { { "bank_slip", 1, "x" } })
    room = false
    eq({ Config.FrameworkGiveItem(7, "bank_slip", "x"), Config.FrameworkGiveItem(8, "bank_slip", "x") }, { false, false })
    eq(#given, 1, "nothing is given when it does not fit")
    local run = function() end
    eq({ Config.FrameworkUsable("bank_slip", run), Config.FrameworkUsable("nothing", run) }, { true, false })
    eq(uses, { bank_slip = run })
    shared.GetItems = function() end
    eq(Config.FrameworkUsable("bank_slip", run), false, "a framework that is still loading its items")
end)

test("a cheater is told to the core, and to the console while the core is not there", function()
    boot()
    local told, lines, state = {}, {}, "started"
    GetPlayerName = function() return "Ada" end
    GetResourceState = function() return state end
    Console = setmetatable({ cheat = function(part, text, ...) lines[#lines + 1] = part .. ": " .. text:format(...) end }, { __index = Console })
    exports.raven_core.flag = function(_, ...) told[#told + 1] = { ... } end
    Config.FrameworkFlag(7, "used atm")
    eq({ told, lines }, { { { 7, "banking", "used atm" } }, {} }, "the core prints its own line")
    state = "stopped"
    Config.FrameworkFlag(7, "used atm")
    eq({ #told, lines }, { 1, { "guard: Ada (id 7) used atm" } })
    state, exports.raven_core.flag = "started", function() error("no such export") end
    Config.FrameworkFlag(7, "used atm")
    eq(#lines, 2)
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
