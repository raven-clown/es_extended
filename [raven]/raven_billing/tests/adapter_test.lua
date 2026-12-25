--@ config.framework.server.lua on the real player of raven_core, over copies like the ones an export makes

local fired, sent, core, flags, saves, items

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

local function boot(job)
    fired, sent, core, flags, saves, items = {}, {}, {}, {}, {}, {}
    Config = { Functions = {}, Accounts = { { name = "bank" }, { name = "money" } }, RateLimits = {}, MaxWeight = 24 }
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
    RegisterNetEvent = function() end
    TriggerEvent = function(...) fired[#fired + 1] = { ... } end
    TriggerClientEvent = function(...) sent[#sent + 1] = { ... } end
    ExecuteCommand = function() end
    Player = function() return { state = { set = function() end } } end
    CreateThread = function(fn) fn() end
    promise = { new = function() return { resolve = function(self, value) self.value = value end } end }
    Citizen = { Await = function(p) return p.value end }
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
    --@ What goes through an export is a copy, and only the fields somebody asked for
    local function filtered(xPlayer, fields)
        if not fields then
            return xPlayer
        end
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
                RegisterUsableItem = function(name, run) items[name] = run end,
            }
        end,
        secureEvent = function(_, name, options, run)
            core[name] = { options = options, run = run }
            return true
        end,
        SavePlayer = function(_, id, cb)
            saves[#saves + 1] = id
            cb()
            cb()
        end,
        flag = function(_, ...) flags[#flags + 1] = { ... } end,
    } }
    load_module("raven_lib/shared/domain/notice.lua")
    load_module("raven_lib/shared/domain/marks.lua")
    Config = { Locale = { no_money = "x" }, RateLimit = { burst = 8, refill = 350 } }
    load_module("raven_billing/config/functions/config.framework.server.lua")
    players[7] = real({
        playerId = 7, identifier = "char1:a", license = "steam:a", group = "user", name = "Ada Berg", job = job or { name = "police", grade = 2 },
        accounts = { { name = "bank", money = 1500, index = 1, round = true }, { name = "money", money = 200, index = 2, round = true } },
        inventory = {}, loadout = {}, metadata = { health = 200 },
    })
    return players[7]
end

test("who the player is", function()
    boot()
    local player = Config.FrameworkPlayer(7)
    eq({ player.source, player.identifier, player.job, player.grade, player.duty, player.name() }, { 7, "char1:a", "police", 2, true, "Ada Berg" })
    eq(Config.FrameworkPlayerOf("char1:a").source, 7)
    eq({ Config.FrameworkPlayerOf("char1:b") == nil, Config.FrameworkPlayer(8) == nil }, { true, true })
    boot({ name = "police", grade = 2, onDuty = false })
    eq(Config.FrameworkPlayer(7).duty, false)
end)

test("a player who left counts as leaving until the core is done with them", function()
    local xPlayer = boot()
    eq(Config.FrameworkLeaving("char1:a"), false)
    xPlayer.dropping = true
    eq({ Config.FrameworkLeaving("char1:a"), Config.FrameworkPlayer(7) == nil, Config.FrameworkPlayerOf("char1:a") == nil }, { true, true, true })
    ESX.Players[7] = nil
    eq(Config.FrameworkLeaving("char1:a"), false)
end)

test("money goes in and out, and says whether it did", function()
    local xPlayer = boot()
    local player = Config.FrameworkPlayer(7)
    eq({ player.money("money"), player.money("bank"), player.money("nothing") }, { 200, 1500, 0 })
    eq({ player.take("money", 150, "bill"), player.give("bank", 150, "bill refund") }, { true, true })
    eq({ player.money("money"), player.money("bank") }, { 50, 1650 }, "the same reader sees what changed")
    eq(math.type(player.money("bank")), "integer")
    eq(xPlayer.accounts[1].money, 1650)
    local told = {}
    for _, event in ipairs(fired) do
        told[event[1]] = event
    end
    eq(told["esx:removeAccountMoney"], { "esx:removeAccountMoney", 7, "money", 150, "bill" })
    eq(told["esx:addAccountMoney"], { "esx:addAccountMoney", 7, "bank", 150, "bill refund" })
end)

test("the marks are saved with the player and gone when there are none", function()
    local xPlayer = boot()
    local player = Config.FrameworkPlayer(7)
    eq(player.marks(), {})
    player.mark({ 12, -13 })
    eq({ player.marks(), xPlayer.metadata.raven_billing }, { { 12, -13 }, { 12, -13 } })
    player.mark({})
    eq({ xPlayer.metadata.raven_billing == nil, xPlayer.metadata.health }, { true, 200 })
    player.mark({})
end)

test("saving waits, and twice is fine", function()
    boot()
    Config.FrameworkSave(7)
    eq(saves, { 7 })
end)

test("events run with the player and what was sent, holes too", function()
    boot()
    local got
    Config.FrameworkEvent("raven_billing:x", function(...)
        got = table.pack(...)
    end, 40)
    core["raven_billing:x"].run(7, 1, nil, "a", nil)
    eq({ got.n, got[1], got[2], got[4] }, { 5, 7, 1, "a" })
    eq({ core["raven_billing:x"].options.payload.entries, core["raven_billing:x"].options.alive }, { 40, true })
end)

test("messages are numbers, flags name this resource", function()
    boot()
    Config.FrameworkNotify(7, "no_money", "error")
    eq({ sent[1][1], sent[1][2], RavenNotice.new(Config.Locale).read(table.unpack(sent[1], 3)) }, { "raven_billing:notify", 7, "x", "error", "no_money" })
    local printed, answer = {}, true
    GetPlayerName = function() return "Sara" end
    Console = { cheat = function(part, text, ...) printed[#printed + 1] = part .. ": " .. text:format(...) end }
    exports.raven_core.report = function(_, ...)
        flags[#flags + 1] = { ... }
        return answer
    end
    Config.FrameworkFlag(7, "pay: x")
    eq({ flags, printed }, { { { 7, "billing", "pay: x" } }, {} })
    answer = false
    Config.FrameworkFlag(7, "pay: y")
    eq(printed, {}, "the core holds repeats back on purpose")
end)

test("the core is asked to ask, again when it starts anew, and an old one is left alone", function()
    boot()
    local asked, handlers = {}, {}
    AddEventHandler = function(name, run) handlers[name] = run end
    exports.raven_core.setMoneyGuard = function(_, export)
        asked[#asked + 1] = export
        return true
    end
    Config.FrameworkGuard("keepsDebt")
    eq(asked, { "keepsDebt" })
    handlers.onResourceStart("raven_garage")
    eq(#asked, 1)
    handlers.onResourceStart("raven_core")
    eq(asked, { "keepsDebt", "keepsDebt" })
    exports.raven_core.setMoneyGuard = nil
    Config.FrameworkGuard("keepsDebt")
    eq(#asked, 2)
end)

test("a core without report gets a line in the console, not one for every event", function()
    boot()
    local printed, now = {}, 100000
    GetPlayerName = function() return "Sara" end
    GetGameTimer = function() return now end
    Console = { cheat = function(part, text, ...) printed[#printed + 1] = part .. ": " .. text:format(...) end }
    exports.raven_core.report = nil
    for _ = 1, 50 do
        Config.FrameworkFlag(7, "pay: x")
    end
    eq(printed, { "bills: Sara (id 7) pay: x" })
    Config.FrameworkFlag(8, "pay: y")
    eq(#printed, 2, "everybody counts for themselves")
    now = now + 10000
    Config.FrameworkFlag(7, "pay: z")
    eq(printed[3], "bills: Sara (id 7) pay: z")
end)
