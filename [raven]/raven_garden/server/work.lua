GardenWork = {}

--@ What a player asks for. Everything is checked when they ask and again when the work is over, with the position, the bag and the plant
--@ the server knows itself

local Work, Store, Moves, Near, Setup = GardenWork, GardenStore, GardenMoves, GardenNear, GardenSetup
local Wire, Can, Zones, Check, Growth = GardenWire, GardenCan, GardenZones, GardenCheck, GardenGrowth
local settings <const>, features <const> = Setup.settings, Setup.features
local limits <const>, can <const> = settings.limits, settings.can
--@ How long a work may stay open after its time, for the game at its end and a slow connection
local SLACK <const> = 90000
local NEVER <const> = math.huge

--@ { [player] = { token, action, ... } }
local jobs = {}
local token = 0
Work.ready = false

local function tell(playerId, key, kind, ...)
    Config.FrameworkNotify(playerId, key, kind or "error", ...)
end

---@return integer|nil level nil when nobody counts levels
local function levelOf(playerId)
    return settings.levels and RavenHooks.ask("Level", nil, playerId, settings.levels.track) or nil
end

local function isVip(player)
    return settings.vip ~= nil and player.count(settings.vip.item) > 0
end

---@return integer
function Work.most(playerId, player)
    local more = GardenSettings.step(settings, levelOf(playerId))
    local most = limits.person // 1 + (isVip(player) and settings.vip.plants or 0) + more
    return tonumber(RavenHooks.ask("Most", most, playerId, most)) or most
end

--@ What holds a player back whatever they want to do
---@return string|nil why
local function person(playerId)
    if RavenHooks.blocks("IsDead", playerId) then
        return "dead"
    elseif RavenHooks.blocks("ItemGuarded", playerId) then
        return "hands"
    elseif GetPlayerRoutingBucket(playerId) ~= 0 or RavenHooks.blocks("InEvent", playerId) then
        return "elsewhere"
    end
    local ped = GetPlayerPed(playerId)
    if ped == 0 or GetVehiclePedIsIn(ped, false) ~= 0 then
        return "vehicle"
    end
end

--@ Too far is told, much too far is nothing the game would ever ask for
local function reach(playerId, spot, most)
    local coords = Setup.where(playerId)
    local gap = coords and Setup.gap(coords, spot) or NEVER
    if gap > most then
        if limits.report > 0 and gap > limits.report and gap < NEVER then
            Config.FrameworkFlag(playerId, ("asked for something %.0f m away"):format(gap))
        end
        return "too_far"
    end
end

local function forged(playerId, what)
    Config.FrameworkFlag(playerId, "sent " .. what .. " the game never sends")
    return "failed"
end

--@ Planting

local function mayPlant(playerId, player, job, coming)
    local kind, spot = job.kind, job.spot
    local why = reach(playerId, spot, limits.reach + limits.room)
    if why then
        return why
    end
    local coords = Setup.where(playerId)
    if math.abs(coords.z - 1.0 - spot.z) > limits.height then
        return "slope"
    elseif player.count(kind.seed) < 1 then
        return "no_seed"
    end
    local field, forbidden = Zones.at(settings.zones, spot.x, spot.y, spot.z)
    if forbidden or not field and not features.open then
        return "zone"
    elseif field and field.kinds and not field.kinds[kind.name] or kind.zones and not (field and kind.zones[field.name]) then
        return "zone_kind"
    elseif not (field and field.anyGround) and not settings.ground[job.ground] then
        return "ground"
    end
    if kind.level > 0 then
        local level = levelOf(playerId)
        if level and level < kind.level then
            return "level", kind.level
        end
    end
    --@ A hook may wait in here. Everything that others can change meanwhile is looked at after it
    local most = Work.most(playerId, player)
    if Store.countOf(player.identifier) >= most then
        return "person_full", math.floor(most)
    elseif field and field.most and Store.countIn(field) >= field.most then
        return "zone_full"
    end
    local spacing, close = field and field.spacing or limits.spacing, false
    Store.grid.near(spot.x, spot.y, spot.z, spacing, function(_, gap)
        close = gap < spacing
        return close
    end)
    if close then
        return "too_close"
    elseif Store.grid.count(spot.x, spot.y, limits.areaRadius) >= limits.areaMost then
        return "area_full"
    end
    if coming then
        local allowed, reason = RavenHooks.allow("WillPlant", playerId, {
            kind = kind.name, label = kind.label, coords = vector3(spot.x, spot.y, spot.z), field = field and field.name or nil,
        })
        if not allowed then
            return reason or "failed"
        end
    end
end

local actions = {}

actions[Wire.PLANT] = {
    read = function(playerId, index, x, y, z, ground)
        local kind = settings.kinds[index]
        local whole = math.type(x) == "integer" and math.type(y) == "integer" and math.type(z) == "integer" and math.type(ground) == "integer"
        if not kind or not whole or x < -2000000 or x > 2000000 or y < -2000000 or y > 2000000 or z < -300000 or z > 300000 then
            return nil, forged(playerId, "a spot")
        end
        return { kind = kind, spot = { x = x / 100, y = y / 100, z = z / 100 }, ground = Check.ground(ground) }
    end,
    refuses = mayPlant,
    finish = function(playerId, player, job)
        local id = Store.nextId()
        --@ Taking a number can have waited, and somebody else may stand on the spot by now. From here to Store.add nothing waits
        player = Config.FrameworkPlayer(playerId)
        if not player then
            return "failed"
        end
        local why, value = mayPlant(playerId, player, job)
        if why then
            return why, value
        end
        local now = GardenClock.now()
        local plant = Store.dress({
            id = id, kind = job.kind.index, food = 0, owner = player.identifier, name = player.name, x = job.spot.x, y = job.spot.y, z = job.spot.z,
            heading = math.random(0, 255), born = now, at = now, grown = 0, water = 0,
        })
        local planted
        planted, why = Moves.plant(playerId, player, plant, job.kind.seed)
        if not planted then
            return why
        end
        local view = Store.view(plant)
        Config.FrameworkLog("Planted", ("%s at %.1f, %.1f, %.1f"):format(view.label, plant.x, plant.y, plant.z), playerId, nil, { plant = id, kind = view.kind })
        tell(playerId, "planted", "success")
        TriggerEvent("raven_garden:planted", playerId, view)
        RavenHooks.run("Planted", playerId, view)
    end,
}

--@ Everything that is done to a plant

local function plantOf(playerId, id)
    if math.type(id) ~= "integer" or id < 1 or id > 0xFFFFFFFF then
        return nil, forged(playerId, "a plant")
    end
    local plant = Store.plants[id]
    if not plant or plant.hidden then
        return nil, "gone"
    end
    return plant
end

local function mayTouch(playerId, plant)
    if Store.plants[plant.id] ~= plant then
        return "gone"
    end
    return reach(playerId, plant, limits.reach + limits.room)
end

local function stolen(player, plant)
    return plant.owner ~= player.identifier
end

local function cansOf(player)
    --@ A config.framework.server.lua from before 1.1.0 knows only the old cans
    local counted = can.item and player.pieces and player.level
    return Can.bag(can, player.count, counted and player.pieces(can.item))
end

--@ Another number of uses in one can. What the core counts it changes in one step itself
---@param one table { name, max } from Can.bag
---@return boolean changed
local function level(player, one, uses, reason)
    if one.max then
        return player.level(one.name, uses, reason)
    end
    return Work.swap(player, one.name, can.items[uses], reason)
end

actions[Wire.WATER] = {
    read = function(playerId, id, want)
        local plant, why = plantOf(playerId, id)
        return plant and { plant = plant, spot = plant, want = math.type(want) == "integer" and want or nil }, why
    end,
    refuses = function(playerId, player, job, coming)
        local plant = job.plant
        local why = mayTouch(playerId, plant)
        if why then
            return why
        elseif stolen(player, plant) and not features.help then
            return "not_yours"
        end
        local bag = cansOf(player)
        if not Can.pour(bag, job.want) then
            return select(2, Can.fill(bag, 0)) and "empty" or "no_can"
        end
        local grown, water = Store.look(plant)
        local kind = settings.kinds[plant.kind]
        if grown >= kind.need then
            return "is_grown"
        elseif water > kind.full * settings.water.again then
            return "wet"
        end
        if coming then
            local allowed, reason = RavenHooks.allow("WillWater", playerId, Store.view(plant))
            if not allowed then
                return reason or "failed"
            end
        end
    end,
    finish = function(playerId, player, job)
        local plant = job.plant
        local bag = cansOf(player)
        local uses = Can.pour(bag, job.want)
        if not level(player, bag[uses], uses - 1, "Garden: watered") then
            return "failed"
        end
        Store.settle(plant)
        plant.water = settings.kinds[plant.kind].full
        Store.changed(plant)
        Near.tell(plant)
        local view = Store.view(plant)
        tell(playerId, "watered", "success")
        TriggerEvent("raven_garden:watered", playerId, view)
        RavenHooks.run("Watered", playerId, view)
    end,
}

actions[Wire.FEED] = {
    read = function(playerId, id, index)
        if not features.fertiliser then
            return nil, "off"
        end
        local plant, why = plantOf(playerId, id)
        local food = settings.foods[index]
        if plant and not food then
            return nil, forged(playerId, "a fertiliser")
        end
        return plant and { plant = plant, spot = plant, food = food }, why
    end,
    refuses = function(playerId, player, job, coming)
        local plant = job.plant
        local why = mayTouch(playerId, plant)
        if why then
            return why
        elseif stolen(player, plant) and not features.help then
            return "not_yours"
        elseif player.count(job.food.item) < 1 then
            return "no_food"
        elseif plant.food > 0 then
            return "food_there"
        elseif Store.isGrown(plant) then
            return "is_grown"
        end
        if coming then
            local allowed, reason = RavenHooks.allow("WillFertilise", playerId, Store.view(plant), job.food.item)
            if not allowed then
                return reason or "failed"
            end
        end
    end,
    finish = function(playerId, player, job)
        local done, why = Moves.feed(playerId, player, job.plant, job.food)
        if not done then
            return why
        end
        local view = Store.view(job.plant)
        Config.FrameworkLog("Fertilised", ("%s with %s"):format(view.label, job.food.label), playerId, stolen(player, job.plant) and view.owner or nil, { plant = view.id, item = job.food.item })
        tell(playerId, "fed", "success")
        TriggerEvent("raven_garden:fertilised", playerId, view, job.food.item)
        RavenHooks.run("Fertilised", playerId, view, job.food.item)
    end,
}

local function thingsOf(playerId, player, plant)
    local kind = settings.kinds[plant.kind]
    plant.luck = plant.luck or GardenYield.luck(kind.harvest, math.random)
    local _, step = GardenSettings.step(settings, levelOf(playerId))
    local times = step * (settings.foods[plant.food] and settings.foods[plant.food].yield or 1.0) * (stolen(player, plant) and features.theft.share or 1.0)
    times = tonumber(RavenHooks.ask("Yield", times, playerId, Store.view(plant), times)) or times
    return GardenYield.of(kind.harvest, plant.luck, math.max(0, times))
end

actions[Wire.HARVEST] = {
    read = function(playerId, id)
        local plant, why = plantOf(playerId, id)
        return plant and { plant = plant, spot = plant }, why
    end,
    refuses = function(playerId, player, job, coming)
        local plant = job.plant
        local why = mayTouch(playerId, plant)
        if why then
            return why
        elseif stolen(player, plant) and not features.theft then
            return "not_yours"
        elseif not Store.isGrown(plant) then
            return "not_grown"
        elseif not player.fits(thingsOf(playerId, player, plant)) then
            return "no_space"
        end
        if coming then
            local allowed, reason = RavenHooks.allow("WillHarvest", playerId, Store.view(plant), stolen(player, plant))
            if not allowed then
                return reason or "failed"
            end
        end
    end,
    finish = function(playerId, player, job)
        local plant, thief = job.plant, stolen(player, job.plant)
        local things, view = thingsOf(playerId, player, plant), Store.view(plant)
        local done, why = Moves.harvest(playerId, player, plant, things)
        if not done then
            return why
        end
        local names = {}
        for i, thing in ipairs(things) do
            names[i] = ("%d %s"):format(thing.count, thing.item)
        end
        local text = table.concat(names, ", ")
        Config.FrameworkLog(thief and "Stolen" or "Harvested", ("%s: %s"):format(view.label, text ~= "" and text or "nothing"), playerId, thief and view.owner or nil, { plant = view.id, kind = view.kind })
        tell(playerId, "harvested", "success", view.label)
        local xp = settings.kinds[plant.kind].xp
        if settings.levels and xp > 0 and (not thief or features.theft.xp) then
            RavenHooks.run("AddXp", playerId, settings.levels.track, xp)
        end
        TriggerEvent("raven_garden:harvested", playerId, view, things, thief)
        RavenHooks.run("Harvested", playerId, view, things, thief)
    end,
}

--@ Filling the can

local function fullOf(player)
    return isVip(player) and math.max(can.uses, can.vip) or can.uses
end

actions[Wire.REFILL] = {
    read = function(playerId, index, want)
        local place = settings.places[index]
        want = math.type(want) == "integer" and want or nil
        if place then
            return { spot = place, place = place, want = want }
        elseif index ~= 0 then
            return nil, forged(playerId, "a place with water")
        elseif not features.natural then
            return nil, "no_water"
        end
        return { want = want }
    end,
    refuses = function(playerId, player, job)
        if job.place then
            local why = reach(playerId, job.place, job.place.radius + limits.room)
            if why then
                return why
            end
        end
        local uses, any = Can.fill(cansOf(player), fullOf(player), job.want)
        if not uses then
            return any and "can_full" or "no_can"
        end
    end,
    finish = function(playerId, player, job)
        local bag = cansOf(player)
        local uses, _, full = Can.fill(bag, fullOf(player), job.want)
        if not level(player, bag[uses], full, "Garden: filled") then
            return "failed"
        end
        tell(playerId, "refilled", "success", full)
        RavenHooks.run("Refilled", playerId, full, job.place and job.place.index or nil)
    end,
}

--@ One item for another in the same moment
---@return boolean swapped
function Work.swap(player, from, to, reason)
    local had, has = player.count(from), player.count(to)
    if had < 1 then
        return false
    end
    pcall(player.take, from, 1, reason)
    if player.count(from) ~= had - 1 then
        return false
    end
    pcall(player.give, to, 1, reason, true)
    if player.count(to) == has + 1 then
        return true
    end
    pcall(player.give, from, 1, reason .. " undone", true)
    return false
end

local function radiusOf(job)
    return (job.place and job.place.radius or limits.reach) + limits.room
end

local function refused(playerId, why, value)
    TriggerClientEvent("raven_garden:work", playerId, 0)
    tell(playerId, why, "error", value)
end

function Work.begin(playerId, action, ...)
    local rule = actions[action]
    if not Work.ready then
        return refused(playerId, "starting")
    elseif not rule then
        return refused(playerId, forged(playerId, "an action"))
    end
    local now = GetGameTimer()
    if jobs[playerId] and now < jobs[playerId].till then
        return refused(playerId, "busy")
    end
    --@ The rest of this can wait, and nobody begins twice meanwhile
    local mine = { token = 0, till = now + SLACK }
    jobs[playerId] = mine
    local player = Config.FrameworkPlayer(playerId)
    local why, value = not player and "failed" or person(playerId), nil
    local job
    if not why then
        job, why = rule.read(playerId, ...)
    end
    if job then
        why, value = rule.refuses(playerId, player, job, true)
    end
    if jobs[playerId] ~= mine then
        return
    end
    local name = Wire.NAMES[action]
    if not why then
        local spot, duration = job.spot or Setup.where(playerId), settings.work[name].time
        if not spot or not Config.FrameworkWorkStart(playerId, name, duration, vector3(spot.x, spot.y, spot.z), radiusOf(job)) then
            why = "failed"
        else
            token = token + 1
            job.token, job.action, job.name, job.till = token, action, name, GetGameTimer() + duration + SLACK
            jobs[playerId] = job
            TriggerClientEvent("raven_garden:work", playerId, token, action, duration)
            if job.plant and job.plant.pending then
                Moves.free(job.plant)
            end
            return
        end
    end
    jobs[playerId] = nil
    refused(playerId, why, value)
end

local function complete(playerId, job)
    local ok, why = Config.FrameworkWorkDone(playerId, job.name)
    if not ok then
        return why == "far" and "too_far" or "failed"
    end
    local game = features.games and features.games[job.name]
    if game then
        job.playing = true
        local won = RavenHooks.ask("PlayGame", nil, playerId, game.game, game.options)
        job.playing = nil
        if jobs[playerId] ~= job then
            return nil
        elseif won == nil then
            return "game_failed"
        elseif won ~= true then
            return "lost"
        end
    end
    why = person(playerId)
    if why then
        return why
    end
    if job.plant and not Moves.free(job.plant) then
        return Store.plants[job.plant.id] == job.plant and "wait" or "gone"
    end
    local player = Config.FrameworkPlayer(playerId)
    if not player or jobs[playerId] ~= job then
        return "failed"
    end
    local rule, value = actions[job.action], nil
    why, value = rule.refuses(playerId, player, job)
    if why then
        return why, value
    end
    return rule.finish(playerId, player, job)
end

function Work.done(playerId, given)
    local job = jobs[playerId]
    if not job or job.token ~= given or job.token == 0 or job.closing then
        return
    end
    job.closing = true
    local ok, why, value = pcall(complete, playerId, job)
    if not ok then
        Console.error("work", "%s of %s: %s", job.name, GetPlayerName(playerId), tostring(why))
        why, value = "failed", nil
    end
    if jobs[playerId] == job then
        jobs[playerId] = nil
        TriggerClientEvent("raven_garden:over", playerId, job.token)
    end
    if why then
        tell(playerId, why, "error", value)
    end
end

--@ The player gave up, died or left
function Work.stop(playerId, gone)
    local job = jobs[playerId]
    --@ What is being written right now is finished either way
    if not job or job.closing and not job.playing then
        return
    end
    jobs[playerId] = nil
    if job.name then
        Config.FrameworkWorkStop(playerId, job.name)
    end
    if job.playing then
        RavenHooks.run("StopGame", playerId)
    end
    if not gone then
        TriggerClientEvent("raven_garden:over", playerId, job.token)
    end
end

---@return string|nil action what the player does right now
function Work.of(playerId)
    return jobs[playerId] and jobs[playerId].name
end

return Work
