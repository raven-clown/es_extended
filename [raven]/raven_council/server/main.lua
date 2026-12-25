--@ Starts everything, and listens to the framework and to the players

local Services, Work, Desk, Writer = CouncilServices, CouncilWork, CouncilDesk, CouncilWriter

local settings <const> = Council.book.settings
local RETRY <const> = 5000

local function join(playerId)
    playerId = tonumber(playerId)
    local player = Services.ready() and Config.FrameworkPlayer(playerId)
    local service = player and Services.of(player.identifier)
    if not service then
        return
    end
    Work.begin(playerId, service, settings.watch.join)
    if service.done == 0 then
        Config.FrameworkNotify(playerId, "you_got", "info", service.total, service.reason)
    else
        Config.FrameworkNotify(playerId, "you_go_on", "info", Services.left(service))
    end
end

AddEventHandler(Config.EventRoute.serverPlayerLoaded, join)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    playerId = tonumber(playerId)
    Work.leave(playerId)
    Council.forget(playerId)
end)

--@ What a log says about somebody, and who did it
local function fields(service, order)
    return {
        { name = "Player", value = ("%s (%s)"):format(service.name, service.identifier), inline = true },
        { name = "Ordered by", value = order.by and ("%s (%s)"):format(order.byName, order.by) or "Script", inline = true },
        { name = "Reason", value = service.reason, inline = false },
    }
end

local function write(title, text, service, order, actor)
    Config.FrameworkLog(title, text, actor or order.by, fields(service, order), { target = service.identifier, service = service.id, count = order.count, left = Services.left(service) })
end

Services.on("given", function(service, order)
    if service.playerId then
        Work.begin(service.playerId, service, 0)
        Config.FrameworkNotify(service.playerId, "you_got", "info", service.total, service.reason)
    end
    write("Service given", ("%s got %d tasks of community service"):format(service.name, order.count), service, order)
    TriggerEvent("raven_council:given", Services.public(service), order)
    RavenHooks.run("Given", Services.public(service), order)
end)

Services.on("changed", function(service, order)
    if service.playerId then
        Work.show(service.playerId)
        Config.FrameworkNotify(service.playerId, order.count > 0 and "you_added" or "you_removed", "info", math.abs(order.count), Services.left(service))
    end
    write("Service changed", ("%s got %d tasks %s, %d left"):format(service.name, math.abs(order.count), order.count > 0 and "more" or "off", Services.left(service)), service, order)
    TriggerEvent("raven_council:changed", Services.public(service), order)
    RavenHooks.run("Changed", Services.public(service), order)
end)

Services.on("task", function(service)
    TriggerEvent("raven_council:taskDone", Services.public(service))
end)

Services.on("ended", function(service, order, how)
    local playerId, public = service.playerId, Services.public(service)
    if playerId then
        Work.over(playerId)
        Config.FrameworkNotify(playerId, how == "done" and "you_done" or "you_cancelled", "success")
    end
    if how == "done" then
        write("Service done", ("%s finished %d tasks of community service"):format(service.name, service.total), service,
            { by = service.by, byName = service.byName, count = service.total }, service.identifier)
    else
        write("Service cancelled", ("The community service of %s was ended with %d tasks left"):format(service.name, order.count), service, order)
    end
    TriggerEvent("raven_council:ended", public, order, how)
    RavenHooks.run("Done", public, order, how)
end)

--@ token comes back with the answer, false when there is none
Config.FrameworkEvent("raven_council:ask", function(playerId, token, code, options)
    local ok, answer, why, value, other = pcall(Desk.ask, playerId, code, options)
    if not ok then
        Console.error("menu", "what a player asked for failed: %s", tostring(answer))
        answer, why, value, other = nil, "not_now", nil, nil
    end
    if answer == nil and Config.FrameworkPlayer(playerId) then
        Config.FrameworkNotify(playerId, why or "not_now", "error", value, other)
    end
    if answer == nil then
        answer = false
    end
    TriggerClientEvent("raven_council:answer", playerId, math.tointeger(token) or 0, answer)
end, true, settings.service.reason.most * 4)

Config.FrameworkEvent("raven_council:work", function(playerId)
    Work.start(playerId)
end)

Config.FrameworkEvent("raven_council:stop", function(playerId)
    Work.cancel(playerId)
end, true)

--@ The client of raven_council started again and does not know what is on the screen
Config.FrameworkEvent("raven_council:hello", function(playerId)
    Work.show(playerId)
end, true)

AddEventHandler("onServerResourceStart", function(name)
    if name == Config.Carry.resource and Work.count() > 0 then
        --@ Its exports are there a moment later
        SetTimeout(1000, Work.forbid)
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        Writer.flush()
    end
end)

AddEventHandler("txAdmin:events:serverShuttingDown", Writer.flush)

--@ Until it works: without the tables nobody knows who has community service
local function prepare()
    local failed = false
    while true do
        local ok, rows, service, line = pcall(function()
            Config.DatabaseCreate()
            local service, line = Config.DatabaseLast()
            return Config.DatabaseOpen(), service, line
        end)
        if ok then
            return rows, service, line
        end
        if not failed then
            failed = true
            Console.error("database", "the services could not be read, it is tried again until it works: %s", tostring(rows))
        end
        Wait(RETRY)
    end
end

local function clean()
    local days = settings.history.days
    while days do
        local ok, more = pcall(Config.DatabaseClean, os.time() - days * 86400)
        Wait(ok and more and 500 or 6 * 3600 * 1000)
    end
end

Config.DatabaseReady(function()
    CreateThread(function()
        local rows, service, line = prepare()
        Services.start(rows, service, line)
        for _, playerId in ipairs(GetPlayers()) do
            join(playerId)
        end
        TriggerEvent("raven_council:ready")
        Console.loaded(#rows, "community services")
        CreateThread(clean)
    end)
end)

CreateThread(function()
    while true do
        Wait(600000)
        if Writer.waiting() > 1000 then
            Console.warning("database", "%d lines wait to be written", Writer.waiting())
        end
    end
end)
