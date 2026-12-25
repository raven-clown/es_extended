--@ Starts everything, and listens to the framework and the gangs

local Desk, Orders, Stock = MarketDesk, MarketOrders, MarketStock
local book <const> = Stock.book
local tickets <const> = book.features.gangshop ~= false

for _, name in ipairs({ Config.EventRoute.moneyAdded, Config.EventRoute.moneyRemoved, Config.EventRoute.moneySet }) do
    AddEventHandler(name, function(playerId)
        Desk.money(tonumber(playerId))
    end)
end

for _, name in ipairs({ Config.EventRoute.serverSetJob, Config.EventRoute.serverSetDuty }) do
    AddEventHandler(name, function(playerId)
        Desk.job(tonumber(playerId))
    end)
end

--@ They are still in memory when the framework says that they leave, so their identifier can be read here
AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    playerId = tonumber(playerId)
    Desk.leave(playerId)
    if tickets then
        local identifier = Config.FrameworkIdentifier(playerId)
        if identifier then
            Orders.left(identifier)
        end
    end
end)

if book.gangs() then
    Config.GangWatch(Desk.gang)
    Config.GangReady(function()
        for _, part in ipairs(book.parts()) do
            Config.GangTakeOver(part)
        end
    end)
end

Config.FrameworkOnItems(Stock.look)
Console.loaded(#book.list, "places")

if tickets then
    AddEventHandler(Config.EventRoute.serverPlayerLoaded, function(playerId)
        local player = Config.FrameworkPlayer(tonumber(playerId))
        if player then
            Orders.join(player)
        end
    end)

    Config.DatabaseReady(function()
        Orders.start()
        for _, playerId in ipairs(GetPlayers()) do
            local player = Config.FrameworkPlayer(tonumber(playerId))
            if player then
                Orders.join(player)
            end
        end
    end)
end
