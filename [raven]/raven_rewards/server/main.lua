--@ Starts everything, and listens to the framework

local People, Claims = RewardPeople, RewardClaims
local RETRY <const> = 15000
local ready = false

local function join(playerId)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return
    end
    People.join(player)
    if ready then
        CreateThread(function()
            Claims.join(playerId)
        end)
    end
end

AddEventHandler(Config.EventRoute.serverPlayerLoaded, function(playerId)
    join(tonumber(playerId))
end)

--@ The framework says it before it forgets the character, the game itself for whoever had none
for _, name in ipairs({ Config.EventRoute.playerDropped, "playerDropped" }) do
    AddEventHandler(name, function(playerId)
        playerId = name == "playerDropped" and source or playerId
        if People.at(tonumber(playerId)) then
            People.leave(tonumber(playerId))
            People.later()
        end
    end)
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        People.stop()
    end
end)

Console.loaded(#People.book.all(), "rewards")

for _, playerId in ipairs(GetPlayers()) do
    join(tonumber(playerId))
end

Config.DatabaseReady(function()
    local told = false
    while true do
        local ok, highest = pcall(function()
            Config.DatabaseCreate()
            return Config.DatabaseLast()
        end)
        if ok then
            Claims.start(highest)
            break
        end
        if not told then
            told = true
            Console.error("database", "the tables could not be prepared, it is tried again until it works: %s", tostring(highest))
        end
        Wait(RETRY)
    end
    ready = true
    People.start()
    for playerId in pairs(People.all()) do
        CreateThread(function()
            Claims.join(playerId)
        end)
    end
end)
