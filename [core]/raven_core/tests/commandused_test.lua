local commands, told, ran

local function setup(suggestion, group)
    commands, told, ran = {}, {}, nil
    Config = { Commands = {} }
    Core = { RegisteredCommands = {}, CommandSuggestions = {} }
    Console = { config = { Secret = { "setpass" } }, staff = function() end, reply = function() end, warning = function() end }
    TranslateCap = function(key) return key end
    local staff = { name = "Boss", group = "admin", source = 1, showNotification = function() end }
    local other = { name = "Som", source = 7, showNotification = function() end }
    ESX = {
        Players = { [1] = staff, [7] = other },
        IsFunctionReference = function(value) return type(value) == "function" end,
        GetPlayerFromId = function(id) return ({ [1] = staff, [7] = other })[tonumber(id)] end,
    }
    RegisterCommand = function(name, fn) commands[name] = fn end
    ExecuteCommand = function() end
    TriggerClientEvent = function() end
    TriggerEvent = function(...) told[#told + 1] = { ... } end
    local register = load_module("raven_core/server/functions/RegisterCommand.lua")
    ESX.RegisterCommand = register
    register("bring", group or "admin", function(_, args) ran = args end, true, suggestion)
end

local ONE <const> = { help = "x", validate = true, arguments = { { name = "playerId", help = "x", type = "player" } } }

test("a_staff_command_is_told_with_who_it_was_for", function()
    setup(ONE)
    commands.bring(1, { "7" }, "bring 7")
    eq(ran ~= nil, true)
    eq({ told[1][1], told[1][2], told[1][3], told[1][5] }, { "esx:commandUsed", 1, "bring", 7 })
end)

test("a_command_for_everyone_is_not_told", function()
    setup(ONE, "user")
    commands.bring(1, { "7" }, "bring 7")
    eq(ran ~= nil, true)
    eq(told, {})
end)
