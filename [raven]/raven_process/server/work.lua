ProcessWork = {}

--@ Everybody who works right now: by hand, one round after the other, all at once and in a chain. The player says where, what and how
--@ many. Time, dice, amounts and the way there are only known here, and what is not finished is only in memory: goods leave the bag in the
--@ same moment the product comes in

local Work, Rules, Gate, Trade, Ledger, Clock, Nearby = ProcessWork, ProcessRules, ProcessGate, ProcessTrade, ProcessLedger, ProcessClock, RavenNearby
local FASTER <const> = tonumber(Config.FasterMost) or 60
local XP_EVERY <const> = math.max(1, tonumber(Config.XpEvery) or 10)
local CHAIN <const> = type(Config.Chain) == "table" and Config.Chain or {}
local WAIT <const> = math.max(5, tonumber(CHAIN.wait) or 60) * 1000
local QUICK <const> = math.max(1, tonumber(CHAIN.quick) or 8) * 1000
--@ ms a small game may go on after the round could be over
local GAME_MOST <const> = 120000
--@ ms a hook may take. After that the player can start something new
local HELD_MOST <const> = 30000
--@ What the round before gets no reward for: they can not hold anything
local EMPTY <const> = { dead = true, guarded = true, refused = true, no_access = true }

--@ Moments as numbers for players close by
Work.MOMENTS = { start = 1, round = 2, lucky = 3, stop = 4 }

local jobs = {}
local crowds = {}
Work.gameResource = "raven_minigames"

local function describe(job)
    return { place = job.place.name, recipe = job.recipe.name, way = job.place.way, rounds = job.rounds, done = job.done }
end

--@ The point somebody works at right now
local function spotOf(job)
    return job.station and job.stationPoint or job.point
end

local function enter(job)
    job.spot, job.inside = ("%d:%d:%d"):format(job.place.index, job.station or 0, spotOf(job).index), true
    crowds[job.spot] = (crowds[job.spot] or 0) + 1
end

local function leave(job)
    if job.inside then
        local count = crowds[job.spot] - 1
        crowds[job.spot], job.inside = count > 0 and count or nil, nil
    end
end

local function seen(job)
    local station = job.station and job.place.stations[job.station]
    return station and station.effects or job.recipe.effects
end

local function show(job, moment)
    local effects = seen(job)
    if RavenThings.seen(effects[moment]) or moment == "start" and RavenThings.seen(effects.work) or moment == "stop" and RavenThings.seen(effects.work) then
        Nearby.send("raven_process:nearby", job.playerId, job.spot, spotOf(job).coords, job.place.index, spotOf(job).index, job.recipe.index, job.station or 0, Work.MOMENTS[moment])
    end
end

local function payXp(job)
    if job.xp and job.xp > 0 then
        Config.FrameworkXp(job.playerId, job.recipe.skill.name, job.xp)
        job.xp = 0
    end
end

local function stopGame(job)
    if job.playing then
        job.playing, job.game = false, nil
        RavenHooks.run("StopGame", job.playerId)
    end
end

local function dice()
    return math.random() * 100
end

--@ Pays for so many rounds and hands out what they give. The dice are thrown in here, once everything is known to be there and to fit,
--@ so nobody ever sees a result they did not pay for. Never waits
---@param broken table[] tools that broke
---@param extra number chance for one more
---@param worked boolean|nil a batch: its tools were looked at round by round
---@return integer rounds, table gives, string|nil why there are not more, string|nil name, integer|nil count, boolean|nil lucky
local function settle(job, rounds, broken, extra, worked)
    local player = Config.FrameworkPlayer(job.playerId)
    if not player or player.identifier ~= job.identifier then
        return 0, {}, "refused"
    end
    local recipe, room = job.recipe, Trade.room(player)
    rounds = Rules.afford(recipe, player.count, rounds, worked)
    if rounds < 1 then
        return 0, {}, Rules.missing(recipe, 1, player.count, worked)
    end
    local fit, why, name = Rules.room(recipe, rounds, player.count, room)
    if fit < 1 then
        return 0, {}, why, name
    end
    local takes = Rules.takes(recipe, fit)
    local main, bonus, lucky = Rules.yields(recipe, fit, dice, extra)
    local gives, lost = Rules.top(takes, main, bonus, player.count, room)
    local own = Rules.merge(takes)
    for i = #broken, 1, -1 do
        --@ Something for more speed may have left the bag since the round began
        local with = Rules.merge(own, { broken[i] })
        if #Rules.lacking(with, player.count) == 0 then
            own = with
        else
            table.remove(broken, i)
        end
    end
    if not Trade.run(player, own, gives, "Processing " .. recipe.name) then
        return 0, {}, "refused"
    end
    Ledger.add(job.playerId, job.identifier, job.place, recipe, fit, takes, gives)
    if recipe.skill and recipe.skill.xp and job.level then
        job.xp = (job.xp or 0) + recipe.skill.xp * fit
        job.paid = (job.paid or 0) + fit
        if job.paid >= XP_EVERY then
            job.paid = 0
            payXp(job)
        end
    end
    job.made = Rules.merge(job.made, gives)
    for i = 1, #broken do
        Config.FrameworkNotify(job.playerId, "broke", "info", broken[i].name)
    end
    if lost and not job.told then
        job.told = true
        Config.FrameworkNotify(job.playerId, "bonus_lost", "info", lost)
    end
    job.done = worked and fit or job.done + fit
    --@ Who stops it in there still gets this round told first
    job.held = GetGameTimer()
    TriggerEvent("raven_process:made", job.playerId, describe(job), gives)
    RavenHooks.run("Made", job.playerId, describe(job), gives)
    job.held = nil
    return fit, gives, why, name, nil, lucky
end

--@ The values in the order the texts of config.locale.lua use them
local function because(code, name, count)
    if code == "missing" then
        return code, count, name
    end
    return code, name
end

--@ The chance for one more of this round
local function extraOf(job)
    local recipe = job.recipe
    local _, skill = Rules.skill(recipe.skill, job.level)
    return Rules.extra(job.won == true and recipe.extra or 0, skill)
end

--@ Hands out what a batch has gathered
---@return integer rounds, string|nil why, any, any
local function pay(job)
    local ok, rounds, _, why, name, count = pcall(settle, job, job.done, {}, extraOf(job), true)
    if not ok then
        Console.error("work", "%s of %s could not be handed out: %s", job.recipe.name, job.identifier, tostring(rounds))
        return 0, "refused"
    end
    return rounds, why, name, count
end

local function finish(job, why, ...)
    if jobs[job.playerId] ~= job then
        return
    end
    if job.held then
        --@ A hook still thinks about this round. It ends right after it
        job.stopped, job.why = true, why
        return
    end
    jobs[job.playerId] = nil
    Clock.remove(job)
    if job.dueAt or job.started then
        Config.FrameworkRoundCancel(job.playerId, job.name)
    end
    leave(job)
    stopGame(job)
    if why then
        Config.FrameworkNotify(job.playerId, why, "error", ...)
    end
    if job.place.way == "batch" then
        local problem, name, count
        if job.done > 0 and not EMPTY[why or ""] and not Gate.body(job.playerId, job.place, job.bucket) then
            job.done, problem, name, count = pay(job)
        else
            job.done = 0
        end
        if problem and not why then
            why = problem
            local code, a, b = because(problem, name, count)
            Config.FrameworkNotify(job.playerId, code, "error", a, b)
        end
    end
    payXp(job)
    if job.started then
        show(job, "stop")
        TriggerClientEvent("raven_process:ended", job.playerId, job.done, Trade.counts(job.recipe, job.made))
        TriggerEvent("raven_process:stopped", job.playerId, describe(job), why)
        RavenHooks.run("Stopped", job.playerId, describe(job), why)
    end
end

--@ How long the round that starts now takes for this player
local function timeOf(job, player)
    local recipe, station = job.recipe, job.station and job.place.stations[job.station]
    local faster = Rules.helpers(job.place.helpers, (crowds[job.spot] or 1) - 1)
    job.boost = #recipe.boosts > 0 and Rules.boost(recipe, player.count) or nil
    if job.boost then
        faster = faster + recipe.boosts[job.boost].faster
    end
    faster = faster + (Rules.skill(recipe.skill, job.level))
    faster = tonumber(Gate.hook("Faster", { faster }, RavenHooks.ask, "Faster", faster, job.playerId, describe(job), faster)) or 0
    return Rules.duration(station and station.duration or recipe.duration, faster, FASTER)
end

--@ The small game runs beside the round and can only make it better
local function play(job, game)
    job.won = nil
    if not game then
        return
    end
    local run = {}
    job.playing, job.game = true, run
    CreateThread(function()
        local won = RavenHooks.ask("PlayGame", nil, job.playerId, game.name, game.options)
        if job.game == run then
            job.playing, job.game, job.won = false, nil, won
        end
    end)
end

--@ Starts the clock for one round or one station
---@return string|nil why
local function begin(job, player)
    local point = spotOf(job)
    job.duration = timeOf(job, player)
    if jobs[job.playerId] ~= job then
        return "refused"
    end
    local started = Config.FrameworkRoundStart(job.playerId, job.name, {
        duration = job.duration, coords = point.coords, radius = point.radius + Gate.SLACK + Gate.FAR, maxAge = job.duration + GAME_MOST + 60000, bucket = job.bucket,
    })
    if not started then
        return "refused"
    end
    job.dueAt = GetGameTimer() + job.duration
end

--@ Everything that has to be true for a round that is over. The player is read last, so what follows is about them as they are now
---@return table|nil player, string|nil why, any
local function ready(job)
    local allowed, refusal = RavenHooks.allow("WillMake", job.playerId, describe(job))
    if not allowed then
        return nil, refusal or "unavailable"
    end
    local why = Gate.body(job.playerId, job.place, job.bucket) or Gate.at(job.playerId, spotOf(job))
    if why then
        return nil, why
    end
    if not Config.FrameworkRoundEnd(job.playerId, job.name) then
        return nil, "refused"
    end
    local player = Config.FrameworkPlayer(job.playerId)
    if not player or player.identifier ~= job.identifier then
        return nil, "refused"
    end
    local value
    why, value = Gate.rights(job.playerId, player, job.place, job.recipe)
    if why then
        return nil, why, value
    end
    return player
end

local function brokenOf(job)
    local recipe = job.recipe
    local tools = {}
    for i = 1, #recipe.tools do
        tools[i] = recipe.tools[i]
    end
    tools[#tools + 1] = job.boost and recipe.boosts[job.boost] or nil
    return Rules.broken(tools, dice)
end

--@ By hand and one round after the other
local function round(job)
    local fit, gives, why, name, count, lucky = settle(job, 1, brokenOf(job), extraOf(job))
    if fit < 1 then
        return finish(job, because(why, name, count))
    end
    show(job, lucky and "lucky" or "round")
    local player = job.done < job.rounds and not job.stopped and Config.FrameworkPlayer(job.playerId) or nil
    if not player then
        TriggerClientEvent("raven_process:round", job.playerId, job.done, 0, Trade.counts(job.recipe, gives), lucky or nil)
        return finish(job, job.why)
    end
    local code, what, need = Rules.missing(job.recipe, 1, player.count)
    local problem = not code and begin(job, player) or nil
    TriggerClientEvent("raven_process:round", job.playerId, job.done, (code or problem) and 0 or job.duration, Trade.counts(job.recipe, gives), lucky or nil)
    if code or problem then
        return finish(job, because(code or problem, what, need))
    end
end

--@ All at once: this round is only counted. What it gives is thrown and paid for at the end
local function gather(job, player)
    local recipe = job.recipe
    local count = job.done + 1
    local code, name, need = Rules.missing(recipe, count, player.count)
    if code then
        return finish(job, because(code, name, need))
    end
    code, name = Rules.safe(recipe, count, player.count, Trade.room(player))
    if code then
        return finish(job, code, name)
    end
    job.done = count
    local broken = brokenOf(job)
    if #broken > 0 and Trade.run(player, broken, {}, "Broken while processing " .. recipe.name) then
        for i = 1, #broken do
            Config.FrameworkNotify(job.playerId, "broke", "info", broken[i].name)
        end
    end
    show(job, "round")
    local over = job.done >= job.rounds or job.stopped
    local problem = not over and begin(job, player) or nil
    TriggerClientEvent("raven_process:round", job.playerId, job.done, (over or problem) and 0 or job.duration, {})
    if over or problem then
        return finish(job, problem or job.why)
    end
end

--@ A station of a chain is done. The last one pays for everything and hands it out
local function station(job, player)
    local recipe, stations = job.recipe, job.place.stations
    local code, name, need = Rules.missing(recipe, job.rounds, player.count)
    if code then
        return finish(job, because(code, name, need))
    end
    job.stars[job.station] = Rules.stars(job.won, job.late, QUICK)
    show(job, "round")
    if job.station < #stations and not job.stopped then
        leave(job)
        job.waiting, job.waitUntil, job.doneAt = true, GetGameTimer() + WAIT, GetGameTimer()
        TriggerClientEvent("raven_process:station", job.playerId, job.station, job.stars[job.station])
        return
    end
    if job.station < #stations then
        return finish(job, job.why)
    end
    local _, skill = Rules.skill(recipe.skill, job.level)
    local extra = Rules.extra(Rules.starred(job.stars, recipe.extra), skill)
    TriggerClientEvent("raven_process:station", job.playerId, job.station, job.stars[job.station])
    local _, _, why, what, count = settle(job, job.rounds, brokenOf(job), extra)
    if why then
        return finish(job, because(why, what, count))
    end
    finish(job, job.why)
end

Clock.due = function(job)
    job.held = GetGameTimer()
    local ok, player, why, value = pcall(ready, job)
    job.held = nil
    if jobs[job.playerId] ~= job then
        return
    end
    if not ok then
        Console.error("work", "%s of %s stopped: %s", job.recipe.name, job.identifier, tostring(player))
        return finish(job, "refused")
    end
    if not player then
        return finish(job, why, value)
    end
    local act = job.place.way == "batch" and gather or job.place.way == "chain" and station or round
    local fine, problem = pcall(act, job, player)
    if not fine then
        Console.error("work", "%s of %s stopped: %s", job.recipe.name, job.identifier, tostring(problem))
        job.held = nil
        finish(job, "refused")
    end
end

Clock.late = function(job, now)
    if now - job.held > HELD_MOST then
        Console.error("work", "Config.Hooks.WillMake did not answer for %s of %s, the work is over", job.recipe.name, job.identifier)
        Work.drop(job.playerId, "unavailable")
    end
end

local function look(job, now)
    local problem = Gate.body(job.playerId, job.place, job.bucket)
    if problem then
        return problem
    end
    if job.waiting then
        return now >= job.waitUntil and "too_late" or nil
    end
    if job.playing and job.dueAt and now - job.dueAt > GAME_MOST then
        return "refused"
    end
    return Gate.at(job.playerId, spotOf(job))
end

Clock.check = function(job, now)
    local ok, why = pcall(look, job, now)
    if not ok then
        Console.error("work", "%s of %s could not be checked: %s", job.recipe.name, job.identifier, tostring(why))
        why = "refused"
    end
    if why then
        finish(job, why)
    end
end

--@ The parts of a start that may wait for another script
---@return table|nil player, any why, any, any
local function prepare(job)
    local playerId, place, recipe = job.playerId, job.place, job.recipe
    local why, value = Gate.body(playerId, place), nil
    why = why or Gate.at(playerId, job.point)
    if why then
        return nil, why
    end
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return nil, "refused"
    end
    job.identifier, job.bucket = player.identifier, GetPlayerRoutingBucket(playerId)
    why, value = Gate.rights(playerId, player, place, recipe)
    if why then
        return nil, why, value
    end
    why = Gate.police(place)
    if why then
        return nil, why
    end
    job.level, why, value = Gate.level(playerId, recipe)
    if why then
        return nil, why, value
    end
    local allowed, refusal = RavenHooks.allow("WillWork", playerId, describe(job))
    if not allowed then
        return nil, refusal or "no_access"
    end
    player = Config.FrameworkPlayer(playerId)
    if not player or player.identifier ~= job.identifier then
        return nil, "refused"
    end
    local rounds = Rules.afford(recipe, player.count, job.rounds)
    if rounds < 1 then
        return nil, because(Rules.missing(recipe, 1, player.count))
    end
    job.rounds = rounds
    local code, name = Rules.safe(recipe, 1, player.count, Trade.room(player))
    if code then
        return nil, code, name
    end
    if place.way == "chain" then
        --@ The pieces go through all stations together, so there are never more than the bag can hold in the end
        job.rounds = Rules.room(recipe, rounds, player.count, Trade.room(player))
    end
    return player
end

--@ Everything was checked for its type and range by server/main.lua already
---@return boolean started, string|nil why, any, any
function Work.start(playerId, place, point, recipe, rounds)
    local before = jobs[playerId]
    if before and before.held and GetGameTimer() - before.held > HELD_MOST then
        Work.drop(playerId)
    elseif before then
        return false, "busy"
    end
    local job = {
        playerId = playerId, place = place, point = point, recipe = recipe, rounds = place.way == "hand" and 1 or rounds, done = 0, made = {},
        stars = {}, late = 0, station = place.way == "chain" and 1 or nil, stationPoint = point, name = "raven_process:" .. place.name, held = GetGameTimer(),
    }
    jobs[playerId] = job
    local ok, player, why, a, b = pcall(prepare, job)
    job.held = nil
    if not ok then
        Console.error("work", "%s could not start: %s", recipe.name, tostring(player))
        player, why, a, b = nil, "refused", nil, nil
    end
    if jobs[playerId] ~= job then
        return false, "refused"
    end
    if player and job.stopped then
        player, why = nil, job.why
    end
    if player then
        enter(job)
        if place.people and crowds[job.spot] > place.people then
            leave(job)
            player, why = nil, "full_place"
        else
            why = begin(job, player)
            if why then
                leave(job)
                player = nil
            end
        end
    end
    if not player then
        jobs[playerId] = jobs[playerId] ~= job and jobs[playerId] or nil
        return false, why, a, b
    end
    job.started = true
    Clock.add(job)
    TriggerClientEvent("raven_process:started", playerId, place.index, point.index, recipe.index, job.rounds, job.duration)
    show(job, "start")
    play(job, job.station and place.stations[1].game or place.way == "hand" and recipe.game or nil)
    TriggerEvent("raven_process:started", playerId, describe(job))
    RavenHooks.run("Started", playerId, describe(job))
    return true
end

--@ The player stands at a station and says that they are there. Which one is next is only known here
---@return boolean started, string|nil why, table|nil place, table|nil points where they should have been
function Work.next(playerId)
    local job = jobs[playerId]
    if not job or not job.waiting or job.held then
        return false, "refused"
    end
    local index = job.station + 1
    local target = job.place.stations[index]
    local near
    for _, point in ipairs(target.points) do
        if not near and not Gate.at(playerId, point) then
            near = point
        end
    end
    if not near then
        return false, "wrong_station", job.place, target.points
    end
    if Gate.body(playerId, job.place, job.bucket) then
        return false, "refused"
    end
    local player = Config.FrameworkPlayer(playerId)
    if not player or player.identifier ~= job.identifier then
        return false, "refused"
    end
    local code, name, need = Rules.missing(job.recipe, job.rounds, player.count)
    if code then
        finish(job, because(code, name, need))
        return false
    end
    local before = job.stationPoint
    job.station, job.stationPoint, job.waiting = index, near, nil
    job.late = GetGameTimer() - job.doneAt
    enter(job)
    if job.place.people and crowds[job.spot] > job.place.people then
        leave(job)
        job.station, job.stationPoint, job.waiting = index - 1, before, true
        return false, "full_place"
    end
    local why = begin(job, player)
    if why then
        finish(job, why)
        return false
    end
    TriggerClientEvent("raven_process:next", playerId, index, near.index, job.duration)
    show(job, "start")
    play(job, target.game)
    return true
end

---@return boolean stopped
function Work.stop(playerId, why)
    local job = jobs[playerId]
    if not job then
        return false
    end
    finish(job, why)
    return true
end

--@ The player is gone, or a hook did not answer for too long. Whatever still waits in there finds its job gone and does nothing
function Work.drop(playerId, why)
    local job = jobs[playerId]
    if job then
        job.held = nil
        finish(job, why or "refused")
    end
end

---@return table|nil { place, recipe, way, rounds, done, station }
function Work.of(playerId)
    local job = jobs[playerId]
    if not job then
        return nil
    end
    local out = describe(job)
    out.station = job.station
    return out
end

--@ The script with the games is gone. Rounds that wait for it go on without it
function Work.gamesGone()
    for _, job in pairs(jobs) do
        if job.playing then
            job.playing, job.game, job.won = false, nil, nil
        end
    end
end

function Work.stopAll()
    for _, job in pairs(jobs) do
        job.held = nil
        finish(job)
    end
end

---@return integer how many work at this place right now
function Work.at(place)
    local count = 0
    for _, job in pairs(jobs) do
        count = count + (job.place == place and 1 or 0)
    end
    return count
end

return ProcessWork
