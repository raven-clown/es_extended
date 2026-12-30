--@ Starts everything, and listens to the framework

local Trips, Desk = TravelTrips, TravelDesk
local book <const> = Trips.book
local SWEEP <const> = 600000

AddEventHandler(Config.EventRoute.serverPlayerLoaded, function(playerId)
    Trips.join(tonumber(playerId))
end)

--@ The framework says it before it saves and forgets the character, the game itself for whoever had none
for _, name in ipairs({ Config.EventRoute.playerDropped, "playerDropped" }) do
    AddEventHandler(name, function(playerId)
        playerId = tonumber(name == "playerDropped" and source or playerId)
        Trips.leave(playerId)
        Desk.leave(playerId)
    end)
end

if book.features.fight or book.features.countdown and book.features.countdown.hit then
    Config.FrameworkHits(Trips.hurt)
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        Trips.finish()
    else
        Trips.release(name)
    end
end)

--@ What the config names and the server does not have
local function check()
    local things, seen, general = {}, {}, false
    local function add(kind, name, by, room)
        local key = name ~= nil and ("%s:%s:%s"):format(kind, name, room)
        if key and not seen[key] then
            seen[key] = true
            things[#things + 1] = { kind = kind, name = name, by = by, room = room }
        end
    end
    for _, place in ipairs(book.list) do
        add("item", place.item and place.item.name ~= "" and place.item.name or nil, place.name)
        add("account", place.price > 0 and place.account or nil, place.name)
        add("dimension", place.dimension, place.name, place.room ~= nil)
        general = general or place.price > 0 and not place.account
    end
    for thing, wrong in pairs(Config.FrameworkUnknown(things)) do
        if wrong == "room" then
            Console.warning("config", "%s: the dimension %s has rooms, write room = \"own\" or a name", thing.by, thing.name)
        else
            Console.warning("config", "%s: the server has no %s %s, nobody can go there", thing.by, thing.kind, thing.name)
        end
    end
    local accounts = {}
    for i, name in ipairs(general and book.accounts or {}) do
        accounts[i] = { kind = "account", name = name }
    end
    for thing in pairs(Config.FrameworkUnknown(accounts)) do
        Console.warning("config", "Config.Pay: the server has no account %s, nobody can pay with it", thing.name)
    end
end

Console.loaded(#book.list, "destinations")

for _, playerId in ipairs(GetPlayers()) do
    Trips.join(tonumber(playerId))
end

Config.FrameworkOnReady(check)

CreateThread(function()
    while true do
        Wait(SWEEP)
        Trips.sweep()
    end
end)
