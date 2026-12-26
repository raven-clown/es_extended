--@ Starts everything, and listens to the framework and to the players

local People, Shifts, History, Writer = AgencyPeople, AgencyShifts, AgencyHistory, AgencyWriter
local Gear, Idle, Duty, Invites, Payroll, Board = AgencyGear, AgencyIdle, AgencyDuty, AgencyInvites, AgencyPayroll, AgencyBoard

local features <const>, settings <const> = People.book.features, People.book.settings
local RETRY <const> = 5000

local function answer(playerId, ok, why, value)
    if not ok and why and Config.FrameworkPlayer(playerId) then
        Config.FrameworkNotify(playerId, why, "error", value)
    end
end

--@ The jobs of the framework are known
local ready = false
--@ The pay was read out of its tables
local paying = false

local function join(playerId)
    playerId = tonumber(playerId)
    if ready and playerId then
        People.look(playerId)
        Gear.join(playerId)
    end
end

AddEventHandler(Config.EventRoute.serverPlayerLoaded, join)

for _, name in ipairs({ Config.EventRoute.serverSetJob, Config.EventRoute.serverSetDuty }) do
    AddEventHandler(name, function(playerId)
        if ready then
            People.look(tonumber(playerId))
        end
    end)
end

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    playerId = tonumber(playerId)
    Invites.leave(playerId)
    Board.close(playerId)
    People.leave(playerId)
end)

for _, name in ipairs(Config.EventRoute.jobsChanged) do
    --@ With the name of a job only that one changed
    AddEventHandler(name, function(job)
        if ready and (type(job) ~= "string" or People.needs(job)) then
            People.load()
            Duty.publish()
            Board.closeAll()
            for playerId in pairs(People.all()) do
                People.look(playerId)
            end
            if paying then
                CreateThread(function()
                    pcall(Payroll.start)
                end)
            end
        end
    end)
end

if features.pay then
    AddEventHandler(Config.EventRoute.serverPaycheck, function(_, money, job)
        Payroll.twice(job, money)
    end)
end

--@ token comes back with the answer, false when there is none
Config.FrameworkEvent("raven_agency:ask", function(playerId, token, code, options)
    local ok, page, why, value = pcall(Board.ask, playerId, code, options)
    if not ok then
        Console.error("window", "what a player asked for failed: %s", tostring(page))
        page, why, value = nil, "not_now", nil
    end
    answer(playerId, page ~= nil, why or "not_now", value)
    TriggerClientEvent("raven_agency:answer", playerId, math.tointeger(token) or 0, page or false)
end, false, 1000)

Config.FrameworkEvent("raven_agency:close", function(playerId)
    Board.close(playerId)
end, true)

--@ The key at a point and the export of the client
if features.duty then
    Config.FrameworkEvent("raven_agency:duty", function(playerId, on)
        answer(playerId, Duty.set(playerId, on == true))
    end)
end

--@ The keys of an invitation, a script can ask somebody also while the feature is off
Config.FrameworkEvent("raven_agency:reply", function(playerId, yes)
    answer(playerId, Invites.answer(playerId, yes == true))
end, true)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        Shifts.halt()
    end
end)

--@ Until it works: without the tables nobody knows which numbers are free
local function prepare()
    local failed = false
    while true do
        local ok, shift, line = pcall(function()
            Config.DatabaseCreate()
            Config.DatabaseShiftsClose()
            Payroll.start()
            return Config.DatabaseLast()
        end)
        if ok then
            return shift, line
        end
        if not failed then
            failed = true
            Console.error("database", "the tables could not be prepared, it is tried again until it works: %s", tostring(shift))
        end
        Wait(RETRY)
    end
end

CreateThread(function()
    Config.FrameworkReady()
    Gear.check()
    People.load()
    Duty.publish()
    ready = true
    for _, playerId in ipairs(GetPlayers()) do
        People.look(tonumber(playerId))
    end
    Config.DatabaseReady(function()
        local shift, line = prepare()
        History.start(line)
        CreateThread(function()
            Shifts.begin(shift)
        end)
        CreateThread(History.clean)
        for playerId in pairs(People.all()) do
            Gear.join(playerId)
        end
        if features.idle then
            CreateThread(Idle.start)
        end
        if features.pay then
            paying = true
            CreateThread(Payroll.loop)
        end
        TriggerEvent("raven_agency:ready")
    end)
end)

CreateThread(function()
    while true do
        Wait(600000)
        Duty.clean()
        Invites.clean()
        if Writer.waiting() > 1000 then
            Console.warning("database", "%d lines wait to be written", Writer.waiting())
        end
    end
end)

Console.loaded(#settings.order, "agencies")
