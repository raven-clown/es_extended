--@ Starts everything, and listens to the framework and to the players

local Officers, Cuffs, Actions, Cases, Board = PoliceOfficers, PoliceCuffs, PoliceActions, PoliceCases, PoliceBoard
local Jail, Fees, Wanted, Charge, Pages, Numbers = PoliceJail, PoliceFees, PoliceWanted, PoliceCharge, PolicePages, PoliceNumbers
local features <const>, settings <const> = Officers.book.features, Officers.book.settings
local RETRY <const>, SWEEP <const> = 5000, 600000
--@ The longest text a page sends: a reason of 100 letters, or every charge that was chosen
local BYTES <const> = 420
local ready = false

local function answer(playerId, ok, why)
    if not ok and why and Config.FrameworkPlayer(playerId) then
        Config.FrameworkNotify(playerId, why, "error")
    end
end

local function join(playerId)
    playerId = tonumber(playerId)
    local player = playerId and Config.FrameworkPlayer(playerId)
    if player then
        Officers.look(playerId)
        Cuffs.join(playerId, player)
        if ready then
            Jail.join(playerId, player)
            Fees.join(player.identifier)
        end
    end
end

AddEventHandler(Config.EventRoute.serverPlayerLoaded, function(playerId)
    join(playerId)
end)

for _, name in ipairs({ Config.EventRoute.serverSetJob, Config.EventRoute.serverSetDuty }) do
    AddEventHandler(name, function(playerId)
        Officers.look(tonumber(playerId))
    end)
end

--@ They are still in memory when the framework says that they leave
AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    playerId = tonumber(playerId)
    Actions.leave(playerId)
    Jail.leave(playerId)
    Cuffs.leave(playerId)
    Officers.leave(playerId)
    Board.close(playerId)
end)

--@ The one of the game: the framework also says it for somebody who only changes the character, and they are still in the event
AddEventHandler("playerDropped", function()
    PoliceBans.leave(tonumber(source))
end)

AddEventHandler(Config.EventRoute.revived, function(playerId, how)
    Cuffs.revived(tonumber(playerId), how)
end)

--@ The client is ready. Nothing in it is believed, it only gets what it should see
Config.FrameworkEvent("raven_police:hello", function(playerId)
    Cuffs.hello(playerId)
    Cases.hello(playerId)
    Jail.hello(playerId)
    PoliceCurfew.hello(playerId)
end, { down = true })

if features.curfew then
    --@ code is a number of PoliceWire.CURFEW, a is the size or the curfew, b a name
    Config.FrameworkEvent("raven_police:ring", function(playerId, code, a, b)
        answer(playerId, PoliceCurfew.run(playerId, code, a, b))
    end, { down = true, bytes = 160 })
end

--@ code is a number of PoliceWire.DO, target a player id, netId a vehicle
Config.FrameworkEvent("raven_police:do", function(playerId, code, target, netId)
    answer(playerId, Actions.run(playerId, code, target, netId))
end)

Config.FrameworkEvent("raven_police:stop", function(playerId)
    Actions.stop(playerId)
end, { down = true })

if features.board or features.charge or features.jail or features.records then
    Config.FrameworkEvent("raven_police:op", function(playerId, code, id, result)
        answer(playerId, Board.run(playerId, code, id, result))
    end, { down = true })

    --@ token comes back with the answer, false when there is none
    Config.FrameworkEvent("raven_police:page", function(playerId, token, code, options)
        local ok, page, why = pcall(Pages.run, playerId, code, options)
        if not ok then
            Console.warning("window", "a page could not be read: %s", tostring(page))
            page, why = nil, "no_data"
        end
        answer(playerId, page ~= nil, why)
        TriggerClientEvent("raven_police:paged", playerId, math.tointeger(token) or 0, page or false)
    end, { bytes = BYTES })
end

for route, stands in pairs({ billPaid = true, billChanged = true, billCancelled = false }) do
    AddEventHandler(Config.EventRoute[route], function(bill)
        if type(bill) == "table" and bill.agency == settings.charge.agency then
            Fees.billed(bill, stands)
        end
    end)
end

if features.board then

    AddEventHandler(Config.EventRoute.serviceCalled, function(playerId, service, call)
        --@ The phone keeps a request for it and opens the case itself, so a message about the same thing is the same case. Where it does
        --@ not tell the place of a caller, there is none
        if type(call) == "table" and (call.request or call.located == false) then
            return
        end
        playerId = tonumber(playerId)
        local player, ped = Config.FrameworkPlayer(playerId), PolicePeople.ped(playerId)
        if not player or not ped then
            return
        end
        for _, kind in ipairs(settings.kinds) do
            if kind.service and kind.service == service then
                local hidden = type(call) == "table" and call.hidden == true
                local at, bucket = GetEntityCoords(ped), GetPlayerRoutingBucket(playerId)
                local phone = not hidden and Config.Phone.number(player.identifier) or nil
                Cases.add(kind.id, at, { by = playerId, name = hidden and "" or nil, phone = phone, bucket = bucket })
                return
            end
        end
    end)
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        Cuffs.stop()
        Jail.stop()
    else
        PoliceGuard.stopped(name)
    end
end)

for _, playerId in ipairs(GetPlayers()) do
    Officers.look(tonumber(playerId))
end

Config.DatabaseReady(function()
    while true do
        local ok, why = pcall(function()
            Config.DatabaseCreate()
            Numbers.start(Config.DatabaseLast())
            local rows, here = Config.DatabaseCuffs(), {}
            Jail.start()
            Wanted.start()
            Cases.start()
            for _, playerId in ipairs(GetPlayers()) do
                local player = Config.FrameworkPlayer(tonumber(playerId))
                if player then
                    here[player.identifier] = true
                end
            end
            Cuffs.start(rows, here)
            Fees.start()
        end)
        if ok then
            break
        end
        Console.error("database", "the tables could not be read, it is tried again: %s", tostring(why))
        Wait(RETRY)
    end
    ready = true
    for _, playerId in ipairs(GetPlayers()) do
        join(playerId)
    end
    TriggerEvent("raven_police:ready")
    while true do
        Wait(SWEEP)
        Cuffs.sweep()
        Charge.sweep()
        Wanted.sweep()
    end
end)

local jobs = 0
for _ in pairs(settings.jobs) do
    jobs = jobs + 1
end
Console.loaded(jobs, "jobs")
