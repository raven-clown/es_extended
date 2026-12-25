local Rules, Cooldowns, Police, Nearby, Spots = StealRules, StealCooldowns, StealPolice, RavenNearby, RavenSpots
local book = StealBook.new(Config)

local SLACK <const> = tonumber(Config.DistanceSlack) or 1.5
local FAR <const> = tonumber(Config.CheatDistance) or 15.0
local CHECK <const> = math.max(100, tonumber(Config.CheckEvery) or 500)
local BURST <const> = Config.RateLimit and tonumber(Config.RateLimit.burst) or 4
local REFILL <const> = Config.RateLimit and tonumber(Config.RateLimit.refill) or 700
local FREE <const> = Config.GameFailures and tonumber(Config.GameFailures.free) or 2
local FREE_MS <const> = Config.GameFailures and tonumber(Config.GameFailures.refill) or 600000
local START <const>, SUCCESS <const>, FAILED <const>, STOP <const> = 0, 1, 2, 3

--@ The theft of a player who steals
local running = {}
--@ How many thefts of a job run
local amounts = {}
--@ How many thefts of a group run whose cooldown is for the whole server
local groups = {}
--@ When a player who gave up may start again
local rests = {}
local buckets = {}
--@ Games that did not open: { [identifier] = { bucket, at } }. Joining again does not start it over
local failures = {}
local items = {}
--@ Jobs that name something the server does not know, and jobs another script turned off
local off, disabled = {}, {}

local function limited(playerId, what)
    local mine = buckets[playerId] or {}
    buckets[playerId] = mine
    local slow
    mine[what], slow = RavenStorageRules.spend(mine[what], GetGameTimer(), BURST, REFILL)
    return slow
end

--@ An answer that took time came from the player, who can say that nothing opened to get out of losing
local function dodges(identifier, asked)
    if GetGameTimer() == asked or GetResourceState(Config.GameResource) ~= "started" then
        return false
    end
    if FREE < 1 then
        return true
    end
    local now = GetGameTimer()
    for who, row in pairs(failures) do
        if now - row.at > FREE * FREE_MS then
            failures[who] = nil
        end
    end
    local bucket, slow = RavenStorageRules.spend(failures[identifier] and failures[identifier].bucket, now, FREE, FREE_MS)
    failures[identifier] = { bucket = bucket, at = now }
    return slow
end

local function theftOf(mine)
    return { job = mine.job.name, label = mine.job.label, coords = mine.place.coords, point = mine.place.index }
end

--@ sent is the number of a point, or the coords of a prop of the map
---@return table|nil place { coords, index, radius, name }
local function placeOf(job, sent)
    if #job.models == 0 then
        local point = math.type(sent) == "integer" and job.points[sent]
        return point and { coords = vector3(point.coords.x, point.coords.y, point.coords.z), index = sent, point = point, radius = point.radius, name = Cooldowns.place(job.cooldown.group, point.coords) } or nil
    end
    if type(sent) ~= "vector3" and type(sent) ~= "table" or not Rules.finite(sent) then
        return nil
    end
    local coords = vector3(sent.x, sent.y, sent.z)
    if not Rules.inside(job, coords) then
        return nil
    end
    return { coords = coords, radius = job.radius, name = Cooldowns.place(job.cooldown.group, coords) }
end

local function gapTo(playerId, job, place)
    local ped = GetPlayerPed(playerId)
    local at = place.coords
    return ped ~= 0 and #(GetEntityCoords(ped) - vector3(at.x, at.y, at.z + job.height)) or nil
end

--@ Why the player can not be at this place right now
local function barred(playerId, player, job, place)
    if RavenHooks.blocks("IsDead", playerId) then
        return "dead"
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return "guarded"
    end
    if not Rules.mayJob(job, player.job, player.grade) or job.require and not Config.FrameworkAllowed(playerId, job.require)
        or job.bucket and GetPlayerRoutingBucket(playerId) ~= job.bucket then
        return "no_access"
    end
    local gap = gapTo(playerId, job, place)
    if not gap or gap > place.radius + SLACK then
        return "too_far"
    end
    if GetVehiclePedIsIn(GetPlayerPed(playerId), false) ~= 0 then
        return "in_vehicle"
    end
    return nil
end

--@ The longest cooldown that keeps this player from this place
---@return integer seconds
local function coolingOf(job, place, identifier)
    local rule, left = job.cooldown, 0
    if rule.point then
        left = Cooldowns.left(place.name)
    end
    if rule.player then
        left = math.max(left, Cooldowns.left(Cooldowns.player(rule.group, identifier)))
    end
    if rule.server then
        left = math.max(left, Cooldowns.left(Cooldowns.server(rule.group)))
    end
    return left
end

--@ What only counts at the start: a theft that runs goes on when an officer leaves
---@return string|nil why, any
local function shut(job, place)
    if off[job] or disabled[job.name] then
        return "unavailable"
    end
    if place.point and not Spots.at(job, place.point) then
        return "moved"
    end
    if job.open then
        local open, seconds = RavenThings.open(job.open, os.time())
        if not open then
            return seconds and "closed" or "closed_over", seconds and math.ceil(seconds / 60)
        end
    end
    if job.police and Police.count(job.police.jobs) < job.police.count then
        return "need_police", job.police.count
    end
    if job.atOnce and (amounts[job] or 0) >= job.atOnce then
        return "too_many"
    end
    return nil
end

--@ Whether the player has what is needed and room for what comes out
---@return string|nil why, any, any
local function fits(mine, player)
    local need, count = Rules.missing(mine.job, player.count, mine.began)
    if need then
        if need.kind == "account" then
            return "missing_money", count, need.name
        end
        if need.kind == "weapon" then
            return "missing_weapon", need.name
        end
        return "missing_item", count, need.name
    end
    local weight, most = player.weight()
    mine.room = { weight = weight, max = most, item = function(name)
        return items[name]
    end }
    return Rules.room(mine.job, player.count, mine.room)
end

--@ A framework function that fails counts as refused
local function try(fn, ...)
    local ok, answer, extra = pcall(fn, ...)
    if not ok then
        Console.error("trade", "%s", tostring(answer))
        return false
    end
    return answer, extra
end

local function lost(mine, thing)
    Console.error("trade", "%s x%d could not go back to %s (id %s)", thing.name, thing.count, mine.identifier, mine.playerId)
end

--@ Takes all of it or nothing
---@return table|nil taken
local function takeAll(mine, player, list, reason)
    local taken = {}
    for i = 1, #list do
        local done, held = try(player.take, list[i], reason)
        if not done then
            for _, row in ipairs(taken) do
                if not try(player.give, row.thing, reason .. " undone", row.held, true) then
                    lost(mine, row.thing)
                end
            end
            return nil
        end
        taken[i] = { thing = list[i], held = held }
    end
    return taken
end

--@ Gives what has room, one after the other. The main things were checked, a bonus that does not fit stays where it is
---@return table given
local function giveAll(mine, player, list, reason)
    local given = {}
    for i = 1, #list do
        local weight, most = player.weight()
        mine.room.weight, mine.room.max = weight, most
        if not RavenThings.fits({}, { list[i] }, player.count, mine.room) and try(player.give, list[i], reason) then
            given[#given + 1] = list[i]
        end
    end
    return given
end

--@ What players close by see. seconds is the cooldown of the place that begins
local function show(mine, moment, seconds)
    local effects = mine.job.effects
    local name = moment == START and "start" or Rules.ENDS[moment]
    if RavenThings.seen(effects.work) or RavenThings.seen(effects[name]) or seconds then
        Nearby.send("raven_stealjobs:nearby", mine.playerId, mine.place.name, mine.place.coords, mine.job.index, mine.place.index or mine.place.coords, moment,
            moment == START and mine.duration or seconds)
    end
end

local function describe(list)
    local out = {}
    for i = 1, #list do
        out[i] = ("%s x%d"):format(list[i].name, list[i].count)
    end
    return #out > 0 and table.concat(out, ", ") or "nothing"
end

local function log(mine, ending, given, taken)
    local title = ending == SUCCESS and "Stolen" or "Theft failed"
    if not mine.job.log or ending == STOP then
        return
    end
    local at = mine.place.coords
    Config.FrameworkLog(title, ("%s [%d] at %s (%.1f, %.1f, %.1f): got %s%s"):format(mine.who, mine.playerId, mine.job.name, at.x, at.y, at.z,
        describe(given), #taken > 0 and ", used " .. describe(taken) or ""), mine.playerId)
end

--@ The place and the counts are free again
local function release(mine)
    if mine.held then
        mine.held = false
        Cooldowns.free(mine.place.name)
        amounts[mine.job] = amounts[mine.job] - 1
        local group = mine.job.cooldown.group
        groups[group] = groups[group] - 1
    end
end

local function cool(mine, ending)
    local rule = mine.job.cooldown
    local begins = Rules.cools(mine.job, Rules.ENDS[ending], math.random)
    if begins.point then
        Cooldowns.set(mine.place.name, begins.point)
        if mine.place.point then
            Spots.away(mine.job, mine.place.point, begins.point)
        end
    end
    if begins.player then
        Cooldowns.set(Cooldowns.player(rule.group, mine.identifier), begins.player)
    end
    if begins.server then
        Cooldowns.set(Cooldowns.server(rule.group), begins.server)
    end
    local all = math.max(begins.point or 0, begins.server or 0)
    return all > 0 and all or nil
end

--@ What was used at the start goes back when the game never came
local function giveBack(mine)
    local taken = mine.first or {}
    mine.first, mine.taken = nil, {}
    local player = #taken > 0 and Config.FrameworkPlayer(mine.playerId) or nil
    local theirs = player and player.identifier == mine.identifier
    for _, row in ipairs(taken) do
        if not theirs or not try(player.give, row.thing, "Stealing " .. mine.job.name .. " undone", row.held, true) then
            lost(mine, row.thing)
        end
    end
end

--@ The theft is over. why is told to the player when it ended without a result
local function finish(mine, ending, why, ...)
    if mine.over then
        return
    end
    mine.over = true
    if mine.playing then
        RavenHooks.run("StopGame", mine.playerId)
    end
    if why == "game_failed" then
        giveBack(mine)
    end
    local seconds = cool(mine, ending)
    release(mine)
    if ending == STOP then
        rests[mine.playerId] = GetGameTimer() + (tonumber(Config.Rest) or 3000)
    end
    show(mine, ending, seconds)
    Police.alert(mine.playerId, mine.job, mine.place.coords, Rules.ENDS[ending], theftOf(mine))
    if not mine.gone then
        TriggerClientEvent("raven_stealjobs:ended", mine.playerId, ending, coolingOf(mine.job, mine.place, mine.identifier), mine.given and #mine.given or 0)
        if why then
            Config.FrameworkNotify(mine.playerId, why, ending == STOP and "error" or "info", ...)
        end
    end
    RavenHooks.run(ending == STOP and "Stopped" or ending == SUCCESS and "Stolen" or "Failed", mine.playerId, theftOf(mine), mine.given or {}, mine.taken or {}, why)
    local after = mine.job.after[Rules.ENDS[ending]]
    if after and not mine.gone then
        CreateThread(function()
            Wait(after.duration)
            if running[mine.playerId] == mine then
                running[mine.playerId] = nil
            end
        end)
    elseif running[mine.playerId] == mine then
        running[mine.playerId] = nil
    end
end

--@ Until the time is over. false when the theft ended meanwhile
local function waitOut(mine)
    local over = GetGameTimer() + mine.duration
    while true do
        local left = over - GetGameTimer()
        if left <= 0 then
            return true
        end
        Wait(math.min(left, CHECK))
        if mine.over then
            return false
        end
        local player = Config.FrameworkPlayer(mine.playerId, true)
        local why = not player and "refused" or barred(mine.playerId, player, mine.job, mine.place)
        --@ A hook may have waited
        if mine.over then
            return false
        end
        if why then
            finish(mine, STOP, why)
            return false
        end
    end
end

--@ true when the game was won, false when it was lost, nil when the theft is over
local function play(mine)
    mine.playing = true
    local asked = GetGameTimer()
    local won = RavenHooks.ask("PlayGame", nil, mine.playerId, mine.job.game.name, mine.job.game.options)
    mine.playing = false
    if mine.over then
        return nil
    end
    if mine.forfeit then
        return false
    end
    if won == nil and dodges(mine.identifier, asked) then
        Console.warning("games", "the game %s did not open for %s (id %s) again and counts as lost", mine.job.game.name, mine.who, mine.playerId)
        won = false
    end
    if won == nil then
        finish(mine, STOP, "game_failed")
        return nil
    end
    if not won and mine.job.game.lost == "stop" then
        finish(mine, STOP, "game_lost")
        return nil
    end
    return won == true
end

--@ Takes and gives. Everything is checked once more before it
local function settle(mine, won)
    local player = Config.FrameworkPlayer(mine.playerId)
    --@ Walking away or filling the bag does not save who lost already
    if won and player then
        local why, a, b = barred(mine.playerId, player, mine.job, mine.place), nil, nil
        --@ A hook may have waited. Nothing does from here on
        if mine.over then
            return
        end
        player = Config.FrameworkPlayer(mine.playerId)
        if player and not why then
            why, a, b = fits(mine, player)
        end
        if why then
            return finish(mine, STOP, why, a, b)
        end
    end
    if not player or player.identifier ~= mine.identifier then
        return finish(mine, won and STOP or FAILED, "refused")
    end
    won = won and math.random() * 100 < mine.chance
    local ending, name = won and SUCCESS or FAILED, won and "success" or "failed"
    local reason = "Stealing " .. mine.job.name
    mine.room = mine.room or { item = function(item)
        return items[item]
    end }
    local takes = Rules.takes(mine.job, name, math.random)
    if not won then
        --@ What is not there any more can not be taken, the rest still is
        for i = #takes, 1, -1 do
            if player.count(takes[i].kind, takes[i].name) < takes[i].count then
                table.remove(takes, i)
            end
        end
    end
    local taken = takeAll(mine, player, takes, reason)
    if not taken then
        return finish(mine, won and STOP or FAILED, "refused")
    end
    for i = 1, #takes do
        mine.taken[#mine.taken + 1] = takes[i]
    end
    local main, bonus = Rules.loot(mine.job, name, math.random)
    mine.given = giveAll(mine, player, main, reason)
    if #mine.given < #main and won then
        Console.warning("trade", "%s (id %s) did not get everything from %s, %d of %d", mine.who, mine.playerId, mine.job.name, #mine.given, #main)
    end
    for _, thing in ipairs(giveAll(mine, player, bonus, reason)) do
        mine.given[#mine.given + 1] = thing
    end
    finish(mine, ending)
    log(mine, ending, mine.given, mine.taken)
end

local function steal(mine)
    local job = mine.job
    local won = true
    if job.game and not job.game.last then
        won = play(mine)
        if won == nil then
            return
        end
    end
    --@ A lost game is over at once. The player knows about it and would walk away during the time that is left
    if won then
        TriggerClientEvent("raven_stealjobs:working", mine.playerId, mine.duration)
        show(mine, START)
        if not waitOut(mine) then
            return
        end
        if job.game and job.game.last then
            won = play(mine)
            if won == nil then
                return
            end
        end
    end
    settle(mine, won)
end

--@ Everything that has to be true for a start. Hooks may wait, so what can change is looked at after them
---@return string|nil why, any, any
local function prepare(mine)
    local playerId, job, place = mine.playerId, mine.job, mine.place
    local player = Config.FrameworkPlayer(playerId, true)
    if not player then
        return "refused"
    end
    mine.identifier = player.identifier
    local why = barred(playerId, player, job, place)
    if why then
        return why
    end
    local allowed, refusal = RavenHooks.allow("WillSteal", playerId, theftOf(mine))
    if not allowed then
        return refusal or "no_access"
    end
    mine.chance = math.min(100, math.max(0, tonumber(RavenHooks.ask("Chance", job.chance, playerId, theftOf(mine), job.chance)) or job.chance))
    local usual = Rules.between(job.duration, math.random)
    mine.duration = math.max(300, math.floor(tonumber(RavenHooks.ask("Duration", usual, playerId, theftOf(mine), usual)) or usual))
    local a, b
    why = barred(playerId, player, job, place)
    if not why then
        why, a = shut(job, place)
    end
    if why then
        return why, a
    end

    --@ Nothing waits from here on
    player = Config.FrameworkPlayer(playerId)
    if mine.stopped or running[playerId] ~= mine or not player or player.identifier ~= mine.identifier then
        return "refused"
    end
    mine.who = player.name()
    if not Rules.mayJob(job, player.job, player.grade) then
        return "no_access"
    end
    if job.atOnce and (amounts[job] or 0) >= job.atOnce then
        return "too_many"
    end
    --@ Another theft may have made this place known by another name
    place.name = Cooldowns.place(job.cooldown.group, place.coords)
    mine.cooling = coolingOf(job, place, mine.identifier)
    if mine.cooling > 0 then
        return "cooling"
    end
    local group = job.cooldown.group
    if Cooldowns.busy(place.name) or job.cooldown.server and (groups[group] or 0) > 0 then
        return "in_use"
    end
    why, a, b = fits(mine, player)
    if why then
        return why, a, b
    end
    local first = Rules.takes(job, "start", math.random)
    mine.first = takeAll(mine, player, first, "Stealing " .. job.name)
    if not mine.first then
        return "refused"
    end
    mine.taken, mine.began = first, true
    Cooldowns.take(place.name)
    mine.held = true
    amounts[job] = (amounts[job] or 0) + 1
    groups[group] = (groups[group] or 0) + 1
    return nil
end

---@return boolean started, string|nil why, any, any
local function begin(playerId, job, place)
    if running[playerId] then
        return false, "busy"
    end
    local rest = (rests[playerId] or 0) - GetGameTimer()
    if rest > 0 then
        return false, "rest", math.ceil(rest / 1000)
    end
    rests[playerId] = nil
    local mine = { playerId = playerId, job = job, place = place, taken = {} }
    running[playerId] = mine
    local ok, why, a, b = pcall(prepare, mine)
    if not ok then
        Console.error("jobs", "%s could not be started by %s (id %s): %s", job.name, GetPlayerName(playerId), playerId, tostring(why))
        why = "refused"
    end
    if why then
        release(mine)
        if running[playerId] == mine then
            running[playerId] = nil
        end
        return false, why, why == "cooling" and mine.cooling or a, b
    end
    TriggerClientEvent("raven_stealjobs:started", playerId, job.index)
    Police.alert(playerId, job, place.coords, "start", theftOf(mine))
    RavenHooks.run("Started", playerId, theftOf(mine))
    CreateThread(function()
        local fine, err = pcall(steal, mine)
        if not fine then
            Console.error("jobs", "the theft %s of %s (id %s) stopped: %s", job.name, mine.who, playerId, tostring(err))
            finish(mine, STOP, "refused")
            release(mine)
            if running[playerId] == mine then
                running[playerId] = nil
            end
        end
    end)
    return true
end

--@ why is what the player reads
---@return boolean stopped
local function stop(playerId, why)
    local mine = running[playerId]
    if not mine or mine.over then
        return false
    end
    if not mine.began then
        mine.stopped = true
        return true
    end
    finish(mine, STOP, why)
    return true
end

--@ Whether giving up now is the same as losing
local function risks(mine)
    return mine.playing and not mine.over and mine.job.game.lost == "fail"
end

local function jobAt(index)
    return math.type(index) == "integer" and book.jobs[index] or nil
end

--@ How long the place has to rest, asked when a player steps up to it. No player hears about places they are not at
RegisterNetEvent("raven_stealjobs:look", function(jobIndex, sent)
    local playerId, job = source, jobAt(jobIndex)
    if not job or limited(playerId, "look") then
        return
    end
    local place, player = placeOf(job, sent), Config.FrameworkPlayer(playerId, true)
    if not place or not player then
        return
    end
    local gap = gapTo(playerId, job, place)
    if gap and gap <= place.radius + SLACK then
        TriggerClientEvent("raven_stealjobs:cool", playerId, jobIndex, place.index or place.coords, coolingOf(job, place, player.identifier))
    end
end)

--@ A config from before has no FrameworkFlag
local function suspect(playerId, text)
    if not Config.FrameworkFlag or not Config.FrameworkFlag(playerId, text) then
        Console.cheat("jobs", "%s (id %s) %s", GetPlayerName(playerId), playerId, text)
    end
end

RegisterNetEvent("raven_stealjobs:start", function(jobIndex, sent)
    local playerId, job = source, jobAt(jobIndex)
    if not job or limited(playerId, "start") then
        return TriggerClientEvent("raven_stealjobs:refused", playerId)
    end
    local place = placeOf(job, sent)
    if not place then
        TriggerClientEvent("raven_stealjobs:refused", playerId)
        return Config.FrameworkNotify(playerId, "no_place", "error")
    end
    local gap = gapTo(playerId, job, place)
    if gap and gap > place.radius + SLACK + FAR then
        local text = ("wanted to do %s from %d metres away"):format(job.name, math.floor(gap))
        suspect(playerId, text)
        Config.FrameworkLog("Suspicious", text, playerId)
    end
    local started, why, a, b = begin(playerId, job, place)
    if started then
        return
    end
    TriggerClientEvent("raven_stealjobs:refused", playerId)
    if why == "cooling" then
        TriggerClientEvent("raven_stealjobs:cool", playerId, jobIndex, place.index or place.coords, a, true)
    else
        Config.FrameworkNotify(playerId, why, "error", a, b)
    end
end)

--@ letGo is true when the key was let go in a job with holding
RegisterNetEvent("raven_stealjobs:stop", function(letGo)
    local mine = running[source]
    if mine and (mine.job.cancel or letGo == true and mine.job.holding) then
        if risks(mine) then
            mine.forfeit = true
            return RavenHooks.run("StopGame", source)
        end
        stop(source, letGo == true and "let_go" or "stopped")
    end
end)

local function leave(playerId, gone)
    local mine = running[playerId]
    if not mine then
        return
    end
    mine.gone, mine.stopped = gone, true
    if mine.began and risks(mine) then
        settle(mine, false)
    elseif mine.began then
        finish(mine, STOP)
    end
end

--@ The framework tells before it saves the player, so a lost game still costs what it has to
AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    leave(playerId, false)
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    leave(playerId, true)
    running[playerId], rests[playerId], buckets[playerId] = nil, nil, nil
end)

--@ Starts a theft for a player who stands at the place, with every check. place is the number of a point or the coords of a prop
---@return boolean started, string|nil why A key of config.locale.lua
exports("steal", function(playerId, jobName, sent)
    playerId = math.tointeger(tonumber(playerId))
    local job = book.job(jobName)
    local place = job and placeOf(job, sent == nil and 1 or sent)
    if not playerId or not GetPlayerName(playerId) or not place then
        return false, "no_place"
    end
    local started, why = begin(playerId, job, place)
    return started, why
end)

exports("stop", function(playerId)
    return stop(math.tointeger(tonumber(playerId)) or 0, "stopped")
end)

--@ { job, label, coords, point } while the player steals, nil otherwise
exports("getTheft", function(playerId)
    local mine = running[math.tointeger(tonumber(playerId)) or 0]
    return mine and mine.began and not mine.over and theftOf(mine) or nil
end)

--@ The seconds until this player can use a place, 0 when they can. nil when there is no such place
exports("getCooldown", function(playerId, jobName, sent)
    local job = book.job(jobName)
    local place = job and placeOf(job, sent == nil and 1 or sent)
    local player = place and Config.FrameworkPlayer(math.tointeger(tonumber(playerId)) or 0, true)
    return player and coolingOf(job, place, player.identifier) or nil
end)

--@ who is a player id for their own cooldown, nil is everybody and every place. jobName nil is every job
---@return integer count
local function reset(who, jobName)
    local job = jobName and book.job(jobName) or nil
    local player = who and Config.FrameworkPlayer(who, true) or nil
    if jobName and not job or who and not player then
        return 0
    end
    local count = Cooldowns.reset(job and job.cooldown.group, player and player.identifier)
    if not player then
        for _, other in ipairs(book.jobs) do
            if not job or other.cooldown.group == job.cooldown.group then
                Spots.back(other)
            end
        end
    end
    if count > 0 then
        TriggerClientEvent("raven_stealjobs:reset", player and who or -1, job and job.index)
        Config.FrameworkLog("Cooldowns reset", ("%d of %s for %s"):format(count, jobName or "every job", player and player.identifier or "everybody"))
    end
    return count
end

exports("resetCooldown", function(who, jobName)
    return reset(who ~= nil and (math.tointeger(tonumber(who)) or 0) or nil, jobName)
end)

--@ The number of officers for every job, nil counts the players again
exports("setPolice", function(count)
    Police.set(count ~= nil and math.max(0, math.floor(tonumber(count) or 0)) or nil)
end)

exports("getPolice", function()
    return Police.count(Config.Police and Config.Police.jobs or { "police" })
end)

--@ Turns a job off and on until the resource restarts. A theft that runs goes on
---@return boolean changed false when there is no such job
exports("setEnabled", function(jobName, on)
    if not book.job(jobName) then
        return false
    end
    disabled[jobName] = on == false or nil
    return true
end)

--@ Moves a job with roam before its time
exports("moveSpots", function(jobName)
    local job = book.job(jobName)
    return job ~= nil and Spots.move(job)
end)

if Config.ResetCommand then
    RegisterCommand(Config.ResetCommand, function(playerId, args)
        local who = args[1] ~= "all" and math.tointeger(tonumber(args[1])) or nil
        local count = args[1] and (who or args[1] == "all") and reset(who, args[2]) or nil
        if playerId == 0 then
            print(count and ("%d cooldowns started over"):format(count) or ("/%s all | id, job"):format(Config.ResetCommand))
        else
            Config.FrameworkNotify(playerId, count and "reset" or "reset_usage", count and "success" or "info", count or Config.ResetCommand)
        end
    end, true)
end

local toldUnknown = {}

--@ A job with something the server does not have can not be done. One line for each job, again only when it changes
local function lookUp()
    items = Config.FrameworkItems() or {}
    off = {}
    for _, job in ipairs(book.jobs) do
        local unknown, names = {}, {}
        for _, list in ipairs({ job.needs, job.gives, job.bonus, job.onFail }) do
            for _, thing in ipairs(list) do
                local known
                if thing.kind == "item" then
                    known = items[thing.name] ~= nil
                else
                    known = Config.FrameworkKnows(thing.kind, thing.name)
                end
                if not known and not unknown[thing.name] then
                    unknown[thing.name] = true
                    names[#names + 1] = thing.name
                    off[job] = true
                end
            end
        end
        table.sort(names)
        local line = table.concat(names, ", ")
        if line ~= "" and toldUnknown[job.name] ~= line then
            Console.warning("config", "job %s is turned off, these do not exist: %s", job.name, line)
        end
        toldUnknown[job.name] = line
    end
end

for _, event in ipairs(Config.EventRoute.itemsChanged or {}) do
    AddEventHandler(event, lookUp)
end

for i = 1, #book.problems do
    Console.warning("config", "%s", book.problems[i])
end

Spots.start(book.jobs)
--@ A prop that was gone before the restart stays gone
Cooldowns.start(function(name, seconds)
    for _, job in ipairs(book.jobs) do
        for _, point in ipairs(job.gone and job.points or {}) do
            if Cooldowns.place(job.cooldown.group, point.coords) == name then
                Spots.away(job, point, seconds)
            end
        end
    end
end)
--@ While the server boots the items come later, with one of the events above
if Config.FrameworkReady() then
    lookUp()
end
Console.loaded(#book.jobs, "jobs")
Console.loaded(book.places, "points")

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        return Cooldowns.flush(true)
    end
    if resource == Config.GameResource then
        for _, mine in pairs(running) do
            if mine.playing then
                mine.playing = false
                finish(mine, STOP, "game_failed")
            end
        end
    end
end)
