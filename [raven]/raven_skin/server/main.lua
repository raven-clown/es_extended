--@ Starts everything, and listens to the framework

local Desk, Closet, Wardrobe, Stock = SkinDesk, SkinCloset, SkinWardrobe, SkinStock
local book <const> = Stock.book
local events <const> = Config.EventRoute
--@ After a crash the first look of a new character can still be on its way, then nobody has to make it again
local making = {}

--@ The client gets its character first, what comes earlier would be lost
local JOIN_WAIT <const> = 1500

for _, name in ipairs({ events.moneyAdded, events.moneyRemoved, events.moneySet }) do
    AddEventHandler(name, function(playerId)
        Desk.money(tonumber(playerId))
    end)
end

for _, name in ipairs({ events.serverSetJob, events.serverSetDuty, events.rankChanged }) do
    AddEventHandler(name, function(playerId)
        Desk.job(tonumber(playerId))
    end)
end

RegisterNetEvent(events.playerDeath, function()
    Desk.dead(source)
end)

--@ They are still in memory when the framework says that they leave, so their identifier can be read here
AddEventHandler(events.playerDropped, function(playerId)
    playerId = tonumber(playerId)
    Desk.leave(playerId)
    making[playerId] = nil
    Wardrobe.leave(playerId, Config.FrameworkIdentifier(playerId))
end)

local function join(playerId)
    local player = Config.FrameworkPlayer(playerId)
    if not player or not player.note().wait then
        return
    end
    CreateThread(function()
        Wait(JOIN_WAIT)
        local ok, waited = pcall(Closet.join, player.identifier)
        if not ok then
            Console.error("clothes", "what %s paid for could not be put on: %s", player.identifier, tostring(waited))
        end
    end)
end

AddEventHandler(events.serverPlayerLoaded, function(playerId)
    playerId = tonumber(playerId)
    local player = Config.FrameworkPlayer(playerId)
    making[playerId] = player and player.note().wait ~= nil or nil
    join(playerId)
end)

if book.creation then
    AddEventHandler(events.newCharacter, function(playerId)
        CancelEvent()
        if making[playerId] then
            making[playerId] = nil
            return
        end
        CreateThread(function()
            local ok, done, why = pcall(Desk.create, playerId)
            if (not ok or not done) and Config.FrameworkPlayer(playerId) then
                Console.error("creation", "the panel did not open for %d, the sliders of raven_core do it: %s", playerId, tostring(ok and why or done))
                Config.FrameworkEditor(playerId)
            end
        end)
    end)
end

if book.features.locks and book.features.locks.guard then
    AddEventHandler(events.skinChanged, function(playerId, what, _, clothes)
        if what == "clientOutfit" then
            Desk.guard(playerId, clothes)
        end
    end)
end

if book.features.staff and type(Config.Staff.command) == "string" and Config.Staff.command ~= "" then
    RegisterCommand(Config.Staff.command, function(playerId, args)
        if playerId == 0 then
            return Console.reply("Only in the game")
        end
        local ok, done, why = pcall(Desk.staff, playerId, tonumber(args[1]))
        if not ok then
            Console.error("panels", "staff for %d: %s", playerId, tostring(done))
            done, why = false, "database"
        end
        if not done then
            Config.FrameworkNotify(playerId, why, "error")
        end
    end, false)
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        Desk.stop()
    end
end)

Config.DatabaseReady(function()
    local ok, err = pcall(function()
        Config.DatabaseCreate()
        Stock.load()
    end)
    if not ok then
        --@ Without the locks nothing opens, so nobody gets a piece that is not for them
        return Console.error("database", "the tables could not be read, every shop stays closed: %s", tostring(err))
    end
    Console.loaded(#book.shops, "shops and wardrobes")
    for _, playerId in ipairs(GetPlayers()) do
        join(tonumber(playerId))
    end
end)
