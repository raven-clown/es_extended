local Store, Moves, Near, Clock, Work, Staff, Wire = GardenStore, GardenMoves, GardenNear, GardenClock, GardenWork, GardenStaff, GardenWire
local settings <const>, features <const> = GardenSetup.settings, GardenSetup.features
local OWN <const>, PAGE <const>, AGAIN <const>, CLEAN_EVERY <const> = GetCurrentResourceName(), 5000, 10000, 3600000

local function guarded(name, run)
    return function(...)
        local ok, err = pcall(run, ...)
        if not ok then
            Console.each("error", name, "%s", tostring(err))
        end
    end
end

Config.FrameworkEvent("raven_garden:look", function(playerId, cx, cy)
    if Work.ready then
        Near.look(playerId, cx, cy)
    end
end, true)

Config.FrameworkEvent("raven_garden:begin", Work.begin)
Config.FrameworkEvent("raven_garden:done", Work.done)
Config.FrameworkEvent("raven_garden:stop", function(playerId)
    Work.stop(playerId)
end, true)

AddEventHandler(Config.EventRoute.dimensionChanged, function(playerId)
    if Work.ready then
        Near.look(tonumber(playerId))
    end
end)

--@ Who comes back can still carry the mark of a step that was closed while they were away
AddEventHandler(Config.EventRoute.serverPlayerLoaded, function(playerId)
    local player = Work.ready and Config.FrameworkPlayer(tonumber(playerId))
    if player then
        Moves.clean(player)
    end
end)

AddEventHandler(Config.EventRoute.serverPlayerLogout, function(playerId)
    playerId = tonumber(playerId)
    Work.stop(playerId, true)
    Near.leave(playerId)
end)

AddEventHandler("playerDropped", function()
    local playerId = tonumber(source)
    Work.stop(playerId, true)
    Near.leave(playerId)
end)

--@ Items that are used from the bag. The game of the player finds the spot or the plant and asks like with the key
local function usable(item, action, value)
    if item then
        Config.FrameworkUsable(item, function(playerId)
            TriggerClientEvent("raven_garden:use", playerId, action, value)
        end)
    end
end

for _, kind in ipairs(settings.kinds) do
    usable(kind.seed, Wire.PLANT, kind.index)
end
for _, food in ipairs(settings.foods) do
    usable(food.item, Wire.FEED, food.index)
end
for uses = 0, settings.can.most do
    usable(settings.can.items[uses], uses == 0 and Wire.REFILL or Wire.WATER, uses)
end
if settings.can.item and Config.FrameworkUses then
    Config.FrameworkUsable(settings.can.item, function(playerId, piece)
        local uses = piece and Config.FrameworkUses(piece)
        if uses then
            TriggerClientEvent("raven_garden:use", playerId, uses == 0 and Wire.REFILL or Wire.WATER, uses)
        end
    end)
end

Config.FrameworkMissing(GardenSetup.items(), function(missing)
    --@ With a can the core counts nobody needs the old names
    if settings.can.item and Config.FrameworkUses and Config.FrameworkUses(settings.can.item) then
        for i = #missing, 1, -1 do
            if settings.can.levels[missing[i]] then
                table.remove(missing, i)
            end
        end
    end
    if #missing > 0 then
        Console.warning("config", "these items are not on the server, see sql/items.sql: %s", table.concat(missing, ", "))
    end
end)

local function load()
    Config.DatabaseCreate()
    local state = Config.DatabaseState()
    Clock.start(state, features.rain and Config.DatabaseRains() or {})
    local after, unknown, oldest = 0, 0, Clock.now()
    while true do
        local rows = Config.DatabasePlants(after, PAGE)
        for _, row in ipairs(rows) do
            after = row.id
            local plant = Staff.fromRow(row)
            if not plant then
                unknown, oldest = unknown + 1, math.min(oldest, row.at)
                --@ Its kind is not in the config, but the item of an open step belongs to somebody
                if row.op ~= 0 then
                    Moves.found({ id = row.id, unknown = true }, row)
                end
            else
                if plant.grown < settings.kinds[plant.kind].need then
                    oldest = math.min(oldest, plant.at)
                end
                if row.op ~= Moves.HARVEST then
                    Store.add(plant)
                end
                if row.op ~= 0 then
                    Moves.found(plant, row)
                end
            end
        end
        if #rows < PAGE then
            break
        end
        Wait(0)
    end
    Store.startIds(state, after)
    Moves.recover()
    if features.rain then
        Config.DatabaseRainClean(oldest)
    end
    return unknown
end

local function saving()
    local settle, clean = GetGameTimer(), GetGameTimer() - CLEAN_EVERY
    local flush, beat = guarded("save", Store.flush), guarded("clock", Clock.beat)
    while true do
        beat()
        flush()
        if GetGameTimer() - settle >= settings.save.settle * 1000 then
            settle = GetGameTimer()
            Moves.all()
        end
        if GetGameTimer() - clean >= CLEAN_EVERY then
            clean = GetGameTimer()
            guarded("clean", Staff.clean)()
        end
        Wait(settings.save.every // 1 * 1000)
    end
end

local function weather()
    while true do
        local rain = Clock.rain(RavenHooks.ask("IsRaining", false) == true)
        if rain then
            Store.weather()
            Near.rain(rain)
        end
        Wait(features.rain.every // 1 * 1000)
    end
end

Config.DatabaseReady(function()
    CreateThread(function()
        while true do
            local ok, answer = pcall(load)
            if ok then
                if answer > 0 then
                    Console.warning("config", "%d plants are of a kind that is not in config.plants.lua any more. They come back with it", answer)
                end
                break
            end
            Console.error("database", "the plants could not be read, it is tried again: %s", tostring(answer))
            Store.empty()
            Moves.empty()
            Wait(AGAIN)
        end
        Console.loaded(Store.count(), "plants")
        Work.ready = true
        CreateThread(saving)
        if features.rain then
            CreateThread(weather)
        end
        --@ Everybody who asked before the garden was there
        TriggerClientEvent("raven_garden:ready", -1)
        TriggerEvent("raven_garden:ready")
    end)
end)

AddEventHandler("onResourceStop", function(name)
    if name == OWN and Work.ready then
        Work.ready = false
        Store.stop()
        Clock.stop()
    end
end)
