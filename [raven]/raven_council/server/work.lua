CouncilWork = {}

--@ Whoever has community service and is here: which spot is theirs, how long they work on it, and that they stay. The client only says that the
--@ key was pressed. One loop looks at them, and without them nothing runs

local Work, Rules, Services = CouncilWork, CouncilRules, CouncilServices

local settings <const>, features <const> = Council.book.settings, Council.book.features
local work <const>, look <const> = settings.work, settings.watch
local REACH <const> = work.reach + work.slack
--@ ms between two looks while somebody works
local STEP <const> = 500
--@ Meters from the spot at which it was no mistake any more
local FAR <const> = 25.0
--@ Early by so many ms is lag
local LAG <const> = 750
--@ ms inside until the times they were outside are forgotten
local STAY <const> = 60000
--@ ms after joining in which nobody is written down for not coming, loading can take long
local LOADING <const> = 180000

--@ { [playerId] = { service, place, spot, before, since, free, calm, loaded, fetch, outside, inside, working, looking } } all moments are GetGameTimer
--@   spot      { x, y, z, index } where they have to go, before the one that was theirs until now
--@   since     when they got it
--@   free      nobody can be there and begin before this
--@   calm      they are on their way to the place, so nothing is asked of them
--@   outside   how often they were outside without staying in between
--@   inside    since when they stay
local here, count = {}, 0
local watching = false
local handler = nil

--@ Somebody nearby could still be hit while the client does what it wants
local function guard(on)
    if on and not handler and features.peace and features.peace.fight then
        handler = AddEventHandler("weaponDamageEvent", function(sender)
            if here[tonumber(sender)] then
                CancelEvent()
            end
        end)
    elseif not on and handler then
        RemoveEventHandler(handler)
        handler = nil
    end
end

---@return vector3|nil at nil when they have no body
local function where(playerId)
    local ped = GetPlayerPed(playerId)
    if not ped or ped == 0 then
        return nil
    end
    return GetEntityCoords(ped), ped
end

local function send(playerId, mine)
    local service, spot = mine.service, mine.spot
    TriggerClientEvent("raven_council:service", playerId, Services.left(service), service.total, spot.x, spot.y, spot.z)
end

local function nextSpot(mine)
    mine.before, mine.spot = mine.spot, Rules.pick(mine.place, mine.spot, work.apart, math.random)
    mine.since = GetGameTimer()
end

--@ Takes them to the place. The anti-cheat is told before it, but not for ever when they never arrive
local function bring(playerId, mine)
    local at = mine.place.arrive
    if mine.outside <= look.strikes then
        Config.FrameworkExempt(playerId, look.settle)
    end
    Config.FrameworkWorld(playerId)
    local now = GetGameTimer()
    mine.calm, mine.free, mine.fetch = now + look.settle, now + Rules.walk(at, mine.spot, REACH, work.fastest), nil
    TriggerClientEvent("raven_council:bring", playerId, at.x, at.y, at.z, at.w)
end

local function stop(playerId, mine, why)
    if mine.working then
        mine.working = nil
        TriggerClientEvent("raven_council:work", playerId, false)
        if why then
            Config.FrameworkNotify(playerId, why, "error")
        end
    end
end

---@return boolean|nil nil when they have no body
local function outside(playerId, mine)
    local at = where(playerId)
    if at then
        return not Rules.inside(mine.place, at) or GetPlayerRoutingBucket(playerId) ~= 0
    end
end

--@ One look at one of them. Other resources and hooks are asked and can take a while, so everything is read again after them
local function check(playerId, mine, now)
    local player = Config.FrameworkPlayer(playerId)
    if not player or player.identifier ~= mine.service.identifier or now < mine.calm or not where(playerId) or Config.IsDown(playerId)
        or here[playerId] ~= mine then
        return
    end
    if (features.area or mine.fetch) and outside(playerId, mine) then
        if Config.IsHeld(playerId) or RavenHooks.blocks("IsAway", playerId) or here[playerId] ~= mine or not outside(playerId, mine) then
            return
        end
        stop(playerId, mine)
        mine.outside, mine.inside = mine.outside + 1, nil
        --@ Somebody who has just joined can still be loading, and hears nothing until then
        if mine.outside % look.strikes == 0 and (mine.arrived or now >= mine.loaded) then
            Config.FrameworkFlag(playerId, ("was outside of community service %d times without staying in between"):format(mine.outside))
        end
        if mine.outside > 1 or mine.arrived then
            Config.FrameworkNotify(playerId, "brought_back", "error")
        end
        bring(playerId, mine)
        return
    end
    local _, ped = where(playerId)
    if not ped then
        return
    end
    mine.inside, mine.fetch = mine.inside or now, nil
    if not mine.arrived or now - mine.inside >= STAY then
        mine.arrived, mine.outside = true, 0
    end
    if features.peace and features.peace.car and GetVehiclePedIsIn(ped, false) ~= 0 then
        stop(playerId, mine, "stopped")
        ClearPedTasksImmediately(ped)
    end
    if work.another and not mine.working and now - mine.since >= work.another then
        nextSpot(mine)
        send(playerId, mine)
    end
end

local function watch()
    while count > 0 do
        Wait(look.every)
        local list, now = {}, GetGameTimer()
        for playerId, mine in pairs(here) do
            list[playerId] = mine
        end
        for playerId, mine in pairs(list) do
            if here[playerId] == mine and not mine.looking then
                mine.looking = true
                --@ Each in a thread, so a slow answer about one of them holds nobody else up
                CreateThread(function()
                    local ok, why = pcall(check, playerId, mine, now)
                    mine.looking = nil
                    if not ok then
                        Console.error("service", "looking at a player with community service failed: %s", tostring(why))
                    end
                end)
            end
        end
    end
    watching = false
end

--@ Somebody with community service is here: they joined, they just got it, or this resource started again
---@param wait integer ms until they are looked at
function Work.begin(playerId, service, wait)
    Work.leave(playerId)
    --@ A place that is not in the config any more
    local place = settings.places[service.place] or settings.places[settings.order[1]]
    if not place then
        return
    end
    service.playerId, service.place = playerId, place.name
    local now = GetGameTimer()
    local mine = {
        service = service, place = place, outside = 0, free = 0, calm = now + wait, loaded = wait > 0 and now + LOADING or 0,
        --@ With the area off they are taken there once
        fetch = wait == 0,
    }
    here[playerId], count = mine, count + 1
    nextSpot(mine)
    guard(true)
    Config.Carry.forbid(playerId, true)
    send(playerId, mine)
    if not watching then
        watching = true
        CreateThread(watch)
    end
end

--@ They leave the game or change the character
function Work.leave(playerId)
    local mine = here[playerId]
    if not mine then
        return
    end
    here[playerId], count = nil, count - 1
    mine.working, mine.service.playerId = nil, nil
    Config.Carry.forbid(playerId, false)
    if count == 0 then
        guard(false)
    end
end

--@ It is over
function Work.over(playerId)
    if here[playerId] then
        stop(playerId, here[playerId])
        Work.leave(playerId)
        TriggerClientEvent("raven_council:over", playerId)
    end
end

--@ Sends again what is on their screen
function Work.show(playerId)
    if here[playerId] then
        send(playerId, here[playerId])
    end
end

---@return integer how many are here
function Work.count()
    return count
end

--@ Carrying is forbidden again after raven_hold started again
function Work.forbid()
    for playerId in pairs(here) do
        Config.Carry.forbid(playerId, true)
    end
end

local function stays(playerId, mine, spot)
    local player = Config.FrameworkPlayer(playerId)
    local at, ped = where(playerId)
    return player ~= nil and player.identifier == mine.service.identifier and at ~= nil and Rules.at(spot, at, REACH) and GetVehiclePedIsIn(ped, false) == 0
        and not Config.IsDown(playerId)
end

--@ They pressed the key. The time runs here, and where they are is looked at all along
function Work.start(playerId)
    local mine, now = here[playerId], GetGameTimer()
    --@ Pressed again, or a moment after it was over
    if not mine or mine.working then
        return
    end
    local at, ped = where(playerId)
    if not at then
        return
    elseif GetVehiclePedIsIn(ped, false) ~= 0 then
        Config.FrameworkNotify(playerId, "on_foot", "error")
        return
    elseif GetPlayerRoutingBucket(playerId) ~= 0 or not Rules.at(mine.spot, at, REACH) then
        --@ The spot can have become another one a moment ago
        if Rules.flat(mine.spot, at) > FAR and (not mine.before or Rules.flat(mine.before, at) > FAR) then
            Config.FrameworkFlag(playerId, ("wanted to finish a task of community service %d m away from it"):format(math.floor(Rules.flat(mine.spot, at))))
        end
        Config.FrameworkNotify(playerId, "not_there", "error")
        return
    elseif now < mine.free - LAG then
        Config.FrameworkFlag(playerId, ("was at the next task of community service %d ms sooner than anybody can be"):format(mine.free - now))
        Config.FrameworkNotify(playerId, "too_fast", "error")
        nextSpot(mine)
        send(playerId, mine)
        return
    end
    local token, spot, ends = {}, mine.spot, now + work.ms
    mine.working = token
    TriggerClientEvent("raven_council:work", playerId, work.ms)
    while GetGameTimer() < ends do
        Wait(math.min(STEP, ends - GetGameTimer()))
        if mine.working ~= token or here[playerId] ~= mine then
            return
        elseif not stays(playerId, mine, spot) then
            stop(playerId, mine, "stopped")
            return
        end
    end
    mine.working = nil
    if Services.task(mine.service) or here[playerId] ~= mine then
        return
    end
    nextSpot(mine)
    mine.free = GetGameTimer() + Rules.walk(spot, mine.spot, REACH, work.fastest)
    send(playerId, mine)
end

--@ They stopped before the time was over
function Work.cancel(playerId)
    if here[playerId] then
        here[playerId].working = nil
    end
end

return Work
