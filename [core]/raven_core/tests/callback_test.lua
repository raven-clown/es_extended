local net, told, sent, on

local function boot()
    net, told, sent, on = {}, {}, {}, {}
    ESX = {}
    GetInvokingResource = function() return "shop" end
    GetCurrentResourceName = function() return "raven_core" end
    TriggerClientEvent = function(...) sent[#sent + 1] = { ... } end
    RegisterNetEvent = function(name, fn) net[name] = fn end
    AddEventHandler = function(name, fn) on[name] = fn end
    Console.error = function(part, text, ...) told[#told + 1] = part .. ": " .. text:format(...) end
    load_module("raven_core/server/modules/callback.lua")
end

local function ask(name)
    source = 7
    net["esx:triggerServerCallback"](name, 1, "shop")
end

test("an_error_names_the_callback_that_failed_and_not_the_last_one", function()
    boot()
    local slow
    ESX.RegisterServerCallback("bank:pay", function()
        coroutine.yield()
        error("no money", 0)
    end)
    ESX.RegisterServerCallback("shop:open", function(_, cb) cb(true) end)

    slow = coroutine.create(function() ask("bank:pay") end)
    coroutine.resume(slow)
    ask("shop:open")
    coroutine.resume(slow)

    eq(told, { "callbacks: callback bank:pay failed: no money" })
    eq(sent, { { "esx:serverCallback", 7, 1, "shop", true } })
end)

test("a_failing_answer_of_a_client_names_its_callback", function()
    boot()
    ESX.TriggerClientCallback(7, "ped:model", function() error("odd", 0) end)
    source = 7
    net["esx:clientCallback"](0, "shop")
    eq(told, { "callbacks: callback ped:model failed: odd" })
end)

test("what_a_player_did_not_answer_goes_when_they_leave", function()
    boot()
    ESX.TriggerClientCallback(7, "ped:model", function() end)
    ESX.TriggerClientCallback(8, "ped:model", function() end)
    source = 7
    on.playerDropped()
    eq({ Callbacks.requests[0] == nil, Callbacks.requests[1] ~= nil }, { true, true })
end)

test("a_question_somebody_waits_for_stays_until_its_time_is_over", function()
    boot()
    promise = { new = function() return {} end }
    Callbacks:Trigger(7, "ped:model", false, "shop")
    source = 7
    on.playerDropped()
    eq(Callbacks.requests[0] ~= nil, true)
end)
