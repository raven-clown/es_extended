local Rules, Counters, Answers, Vaults, Nearby, Spots, Places = CraftRules, RavenCounters, CraftAnswers, CraftVaults, RavenNearby, RavenSpots, RavenPlaces
local book = CraftBook.new(Config)

local SLACK <const> = tonumber(Config.DistanceSlack) or 1.5
local FAR <const> = tonumber(Config.CheatDistance) or 15.0
local CHECK <const> = math.max(250, tonumber(Config.CheckEvery) or 1000)
local BURST <const> = Config.RateLimit and tonumber(Config.RateLimit.burst) or 4
local REFILL <const> = Config.RateLimit and tonumber(Config.RateLimit.refill) or 500

--@ The craft of a player who is crafting
local running = {}
--@ When a player who lost a game may craft again
local rests = {}
--@ The vaults a player saw at the last table they opened: { entry, list }
local seen = {}
local buckets = {}
local items = {}
--@ Recipes that name an item, account, weapon or vault the server does not know
local off = {}

local OUTCOME <const> = {}
for i = 1, #Rules.OUTCOMES do
    OUTCOME[Rules.OUTCOMES[i]] = i
end

--@ The outcomes as numbers, and when a craft starts or ends before it was made
local MOMENT <const> = { start = 0, stop = #Rules.OUTCOMES + 1 }
for name, place in pairs(OUTCOME) do
    MOMENT[name] = place
end

local craftOf

local function limited(playerId)
    local slow
    buckets[playerId], slow = RavenStorageRules.spend(buckets[playerId], GetGameTimer(), BURST, REFILL)
    return slow
end

local function notify(playerId, why, ...)
    Config.FrameworkNotify(playerId, why, "error", ...)
end

function craftOf(mine)
    return {
        table = mine.entry.name,
        recipe = mine.recipe.name,
        method = mine.method.name,
        count = mine.count,
        round = mine.round,
        remote = mine.point == nil,
    }
end

local function gapTo(playerId, point)
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and #(GetEntityCoords(ped) - point.coords) or nil
end

--@ Why the player can not be at this table right now
local function barred(playerId, player, entry, point)
    if not (entry.whileDead or Config.UseWhileDead) and RavenHooks.blocks("IsDead", playerId) then
        return "dead"
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return "guarded"
    end
    if not Rules.jobOk(entry.jobs, player.job, player.grade) or entry.require and not Config.FrameworkAllowed(playerId, entry.require)
        or entry.bucket and GetPlayerRoutingBucket(playerId) ~= entry.bucket then
        return "no_access"
    end
    if point then
        local gap = gapTo(playerId, point)
        if not gap or gap > point.radius + SLACK then
            return "too_far"
        end
    end
    return nil
end

local function mayCraft(playerId, player, method)
    return Rules.jobOk(method.jobs, player.job, player.grade) and (not method.require or Config.FrameworkAllowed(playerId, method.require))
end

--@ A config from before has no FrameworkFlag
local function suspect(playerId, text)
    if not Config.FrameworkFlag or not Config.FrameworkFlag(playerId, text) then
        Console.cheat("tables", "%s (id %s) %s", GetPlayerName(playerId), playerId, text)
    end
end

local function faraway(playerId, entry, point)
    local gap = gapTo(playerId, point)
    if gap and gap > point.radius + SLACK + FAR then
        local text = ("asked for the table %s from %d metres away"):format(entry.name, math.floor(gap))
        suspect(playerId, text)
        Config.FrameworkLog("Suspicious", text, playerId)
    end
end

local function none()
    return 0
end

local function ownerOf(limit, player)
    return RavenLimits.owner(limit, player.identifier, player.job)
end

--@ What is counted for a limit. owned = true forgets what the player does not have any more
local function pointsOf(limit, entry, player)
    local points, since = Counters.get(entry, limit.name)
    if limit.owned and points > 0 then
        points = math.min(points, math.ceil(player.count(limit.thing.kind, limit.thing.name) / limit.thing.count))
    end
    return points, since
end

--@ Why a craft can not begin at this time. One that began goes on until it is made
---@return string|nil why, integer|nil minutes
local function shut(entry, method, point)
    local now = os.time()
    for _, slots in ipairs({ entry.open or false, method and method.open or false }) do
        if slots then
            local open, seconds = Rules.open(slots, now)
            if not open then
                return seconds and "closed" or "closed_over", seconds and math.ceil(seconds / 60)
            end
        end
    end
    return point and not Spots.at(entry, point) and "moved" or nil
end

local COUNTED <const> = { missing_item = true, missing_money = true }

--@ The values in the order the texts of config.locale.lua use them
local function because(code, name, count)
    if COUNTED[code] then
        return code, count, name
    end
    return code, name
end

--@ Everything that has to be true for the next craft. The last part of it waits for nothing, so what it says still holds
--@ when the items are taken right after it.
--@ lost = true settles a lost game: walking away or filling the bag first does not make it free
---@return string|nil why, any, any
local function check(mine, lost)
    local method, picks = mine.method, mine.picks
    local player = Config.FrameworkPlayer(mine.playerId, true)
    if not player or player.identifier ~= mine.identifier then
        return "refused"
    end
    local job = player.job
    local counted = method.guarantee and Counters.of(mine.identifier) or nil
    if method.guarantee and not counted then
        return "unavailable"
    end
    local owners = {}
    for i, limit in ipairs(method.limits) do
        owners[i] = ownerOf(limit, player)
        if not Counters.of(owners[i]) then
            return "unavailable"
        end
    end

    player = Config.FrameworkPlayer(mine.playerId)
    if not player or player.identifier ~= mine.identifier then
        return "refused"
    end
    local why = barred(mine.playerId, player, mine.entry, mine.point)
    if why and (why == "guarded" or not lost) then
        return why
    end
    if not lost and not mayCraft(mine.playerId, player, method) then
        return "no_access"
    end

    local stored = none
    if mine.choice then
        stored = Vaults.open(mine.choice, mine.playerId, player) and Vaults.read(mine.choice) or nil
        if not stored then
            return "vault_gone"
        end
    end

    player = Config.FrameworkPlayer(mine.playerId)
    if running[mine.playerId] ~= mine or not player or player.identifier ~= mine.identifier or player.job ~= job then
        return "refused"
    end
    mine.points = 0
    if method.guarantee then
        mine.points = Counters.get(counted, method.guarantee.name)
    end
    for i, limit in ipairs(method.limits) do
        local entry = Counters.of(owners[i])
        if not entry then
            return "unavailable"
        end
        local used, since = pointsOf(limit, entry, player)
        local _, _, left = Rules.limit(limit, used, since, os.time())
        if left ~= 0 then
            local over = limit.per == "player" and "limit" or "limit_all"
            return left < 0 and over .. "_over" or over, left > 0 and math.ceil(left / 60) or nil
        end
    end
    mine.owners = owners

    local code, name, count = Rules.missing(method, picks, player.count, stored)
    if code then
        return because(code, name, count)
    end
    local weight, most = player.weight()
    mine.room = { weight = weight, max = most, item = function(item)
        return items[item]
    end }
    for _, outcome in ipairs(lost and {} or Rules.outcomes(method, picks, mine.chance, mine.points)) do
        local own = Rules.split(Rules.takes(method, picks, outcome), player.count)
        code, name = Rules.fits(own, Rules.gives(method, picks, outcome), player.count, mine.room)
        if code then
            return code, name
        end
    end
    mine.player = player
    return nil
end

--@ A framework function that fails counts as refused, what was taken before it still goes back
local function try(fn, ...)
    local ok, answer, extra = pcall(fn, ...)
    if not ok then
        Console.error("trade", "%s", tostring(answer))
        return false
    end
    return answer, extra
end

--@ Takes back what a player made in a job they are not in any more. What is not there stays owed, so leaving and coming back
--@ does not give a new one
---@param job string The job they left
local function takeBack(playerId, identifier, back, job)
    local entry = Counters.of(identifier)
    local owed, since = 0, 0
    if entry then
        owed, since = Counters.get(entry, back.name)
    end
    --@ Loading the counters may have waited
    local player = owed > 0 and Config.FrameworkPlayer(playerId) or nil
    if not player or player.identifier ~= identifier or player.job and back.jobs[player.job] then
        return
    end
    local count = math.min(owed, player.count(back.kind, back.thing))
    if count < 1 or not try(player.take, { kind = back.kind, name = back.thing, count = count }, "Left the job " .. job) then
        return
    end
    Counters.set(entry, back.name, owed - count, since)
    Config.FrameworkLog("Taken back", ("%s left the job %s and gave back %s x%d"):format(player.name(), job, back.thing, count), playerId)
    notify(playerId, "taken_back", back.thing)
end

--@ How much of a limit is still owed once things were taken back, nil for a limit that takes nothing back
local function owedOf(entry, limit)
    local owed
    for _, back in ipairs(book.backs) do
        if back.limits[limit.name] then
            owed = (owed or 0) + math.ceil(Counters.get(entry, back.name) / back.limits[limit.name])
        end
    end
    return owed
end

--@ A count that belongs to a job when the player leaves it, and when they come back: they may have been fired while they were
--@ offline. What was not taken back still counts
local function changeJob(playerId, identifier, now, before)
    local affected = false
    for _, limit in ipairs(book.jobLimits) do
        affected = affected or limit.whileJob[now] ~= limit.whileJob[before]
    end
    for _, back in ipairs(book.backs) do
        affected = affected or back.jobs[before] and not back.jobs[now]
    end
    local entry = affected and Counters.of(identifier) or nil
    if not entry then
        return
    end
    for _, back in ipairs(book.backs) do
        if back.jobs[before] and not back.jobs[now] then
            takeBack(playerId, identifier, back, before)
        end
    end
    for _, limit in ipairs(book.jobLimits) do
        if limit.whileJob[now] ~= limit.whileJob[before] then
            local owed = owedOf(entry, limit)
            local used, since = Counters.get(entry, limit.name)
            if not owed then
                Counters.set(entry, limit.name, 0, 0)
            elseif limit.whileJob[before] and owed < used then
                Counters.set(entry, limit.name, owed, owed > 0 and since or 0)
            end
        end
    end
end

local function lost(mine, thing)
    Console.error("trade", "%s x%d could not go back to %s (id %s)", thing.name, thing.count, mine.identifier, mine.playerId)
end

--@ Tells another script. The player comes first, then what the config says, then the craft
local function sendTo(mine, send, outcome)
    local args = { mine.playerId, table.unpack(send.args) }
    args[#args + 1] = craftOf(mine)
    args[#args + 1] = outcome
    if send.export then
        return exports[send.resource][send.export](exports[send.resource], table.unpack(args))
    elseif send.event then
        TriggerEvent(send.event, table.unpack(args))
    else
        TriggerClientEvent(send.clientEvent, mine.playerId, table.unpack(args, 2))
    end
end

local function wants(send, outcome)
    return send.on == "always" or (send.on == "success") == (Rules.WON[outcome] == true)
end

local function told(mine, send, outcome)
    local ok, answer
    if send.export then
        ok, answer = Answers.from(send.resource, sendTo, mine, send, outcome)
    else
        ok, answer = pcall(sendTo, mine, send, outcome)
    end
    if not ok then
        Console.error("send", "%s of %s failed: %s", send.export and send.resource .. ":" .. send.export or send.event or send.clientEvent,
            mine.recipe.name, tostring(answer))
    end
    return ok and answer ~= false
end

--@ The export that may refuse the craft, see must in the README
local function asked(method, outcome)
    for _, send in ipairs(method.send) do
        if send.must and wants(send, outcome) then
            return send
        end
    end
end

--@ Crafts that are counted while a vault or another script still thinks about its answer
local halfway = {}

--@ The resource stops: everything of such a craft goes back
local function release(mine)
    local pending = mine.pending
    halfway[mine], mine.pending = nil, nil
    if pending then
        local player = Config.FrameworkPlayer(mine.playerId)
        local here = player and player.identifier == mine.identifier
        for _, row in ipairs(pending.taken) do
            if not here or not try(player.give, row.thing, pending.reason .. " undone", row.held, true) then
                lost(mine, row.thing)
            end
        end
    end
    mine.undo()
    if mine.choice then
        Vaults.undo(mine.choice, mine.identifier)
    end
end

--@ Takes and gives in one go. When any of it is refused everything goes back.
--@ An export with must = true is asked in between: nothing it could refuse is given yet, and its yes can not be taken back,
--@ so what comes after it always goes through
---@return boolean traded, string|nil why
local function trade(mine, own, gives, outcome)
    local player, reason = mine.player, "Crafting " .. mine.recipe.name
    local taken, given = {}, {}
    local ok = true
    for i = 1, #own do
        local done, held = try(player.take, own[i], reason)
        if not done then
            ok = false
            break
        end
        taken[i] = { thing = own[i], held = held }
    end
    local why
    local send = ok and asked(mine.method, outcome) or nil
    if send then
        mine.pending = { taken = taken, reason = reason }
        ok = told(mine, send, outcome)
        mine.pending = nil
        why = not ok and "send_refused" or nil
        --@ The export may have waited
        local now = Config.FrameworkPlayer(mine.playerId)
        if not now or now.identifier ~= mine.identifier then
            for _, thing in ipairs(ok and gives or {}) do
                lost(mine, thing)
            end
            for _, row in ipairs(ok and {} or taken) do
                lost(mine, row.thing)
            end
            return ok, why
        end
        player = now
    end
    for i = 1, ok and #gives or 0 do
        if try(player.give, gives[i], reason, nil, send ~= nil) then
            given[#given + 1] = gives[i]
        elseif send then
            lost(mine, gives[i])
        else
            ok = false
            break
        end
    end
    if ok then
        return true
    end
    for i = 1, #given do
        if not try(player.take, given[i], reason .. " undone") then
            lost(mine, given[i])
        end
    end
    for i = 1, #taken do
        if not try(player.give, taken[i].thing, reason .. " undone", taken[i].held, true) then
            lost(mine, taken[i].thing)
        end
    end
    return false, why
end

--@ What fits of what a lost game gives. A full bag costs the player that part, it does not save the ingredients
local function fitting(mine, own, gives)
    local out = {}
    for i = 1, #gives do
        out[#out + 1] = gives[i]
        if Rules.fits(own, out, mine.player.count, mine.room) then
            out[#out] = nil
        end
    end
    return out
end

local function isLogged(entry)
    return entry.log and (not Config.Logs or Config.Logs["Crafted"] ~= false) and Config.LogCategory ~= ""
end

local function roll()
    return math.random() * 100
end

--@ Counts the craft in every limit before anything can wait, so two players never share the last one
---@return function undo
local function reserve(mine, outcome)
    local counted = {}
    mine.limits = nil
    local back, made = mine.method.back, 0
    local own = back and Rules.WON[outcome] and Counters.of(mine.identifier) or nil
    if own then
        made = mine.method.gives[1].count
        local owed, since = Counters.get(own, back.name)
        Counters.set(own, back.name, owed + made, since)
    end
    for i, limit in ipairs(mine.method.limits) do
        local entry = (limit.tries or Rules.WON[outcome]) and Counters.of(mine.owners[i])
        if entry then
            local used, since = pointsOf(limit, entry, mine.player)
            used, since = Rules.limit(limit, used, since, os.time())
            Counters.set(entry, limit.name, used + 1, since)
            counted[#counted + 1] = { entry = entry, name = limit.name, since = since }
        end
    end
    return function()
        for _, row in ipairs(counted) do
            local used, since = Counters.get(row.entry, row.name)
            if since == row.since then
                Counters.set(row.entry, row.name, used - 1, since)
            end
        end
        if own then
            local owed, since = Counters.get(own, back.name)
            Counters.set(own, back.name, owed - made, since)
        end
    end
end

--@ Recipes can share a counter with another count, so the time is told whether this one is full or not
---@return integer used, integer|nil left
local function usedOf(limit, points, since)
    local used, _, left = Rules.limit(setmetatable({ count = 0 }, { __index = limit }), points, since, os.time())
    return used, used > 0 and left or nil
end

local function count(mine, outcome)
    local method = mine.method
    local counted = method.guarantee and Counters.of(mine.identifier)
    if counted then
        mine.points = Rules.points(method, mine.points, outcome)
        Counters.set(counted, method.guarantee.name, mine.points)
    end
    local player
    for i, limit in ipairs(method.limits) do
        local entry = Counters.of(mine.owners[i])
        if entry then
            --@ The bag changed since the check
            player = player or limit.owned and Config.FrameworkPlayer(mine.playerId) or nil
            mine.limits = mine.limits or {}
            mine.limits[#mine.limits + 1] = { limit.counter, usedOf(limit, pointsOf(limit, entry, player or mine.player)) }
        end
    end
end

--@ Whether everything still holds after a vault answered. The player may be gone, in another job, or have dropped what they had
---@return table|nil player
local function stillFine(mine, own, gives)
    local player = running[mine.playerId] == mine and Config.FrameworkPlayer(mine.playerId) or nil
    if not player or player.identifier ~= mine.identifier or player.job ~= mine.player.job then
        return nil
    end
    for i = 1, #own do
        if player.count(own[i].kind, own[i].name) < own[i].count then
            return nil
        end
    end
    mine.room.weight, mine.room.max = player.weight()
    return Rules.fits(own, gives, player.count, mine.room) == nil and player or nil
end

--@ One craft: rolls, takes and gives
---@return string|nil outcome, any why, any, any
local function craft(mine, lostGame)
    local why, a, b = check(mine, lostGame)
    if why then
        return nil, why, a, b
    end
    local method, picks = mine.method, mine.picks
    local outcome = Rules.outcome(method, picks, mine.chance, mine.points, roll(), lostGame)
    local own, vault = Rules.split(Rules.takes(method, picks, outcome), mine.player.count)
    local gives = Rules.gives(method, picks, outcome, roll)
    if lostGame then
        gives = fitting(mine, own, gives)
    end

    mine.undo = reserve(mine, outcome)
    halfway[mine] = true
    local function undo()
        halfway[mine] = nil
        mine.undo()
    end
    if #vault > 0 then
        local who = ("%s (id %s)"):format(mine.identifier, mine.playerId)
        mine.choice.logged = isLogged(mine.entry) == true
        if not Vaults.take(mine.choice, vault, who) then
            undo()
            return nil, "vault_gone"
        end
        local player = try(stillFine, mine, own, gives)
        if not player then
            undo()
            Vaults.back(mine.choice, vault, who)
            return nil, "refused"
        end
        mine.player = player
    end

    local traded, refusal = trade(mine, own, gives, outcome)
    if not traded then
        undo()
        if #vault > 0 then
            Vaults.back(mine.choice, vault, mine.identifier)
        end
        return nil, refusal or "refused"
    end
    halfway[mine] = nil
    if #vault > 0 then
        Vaults.done(mine.choice)
    end
    count(mine, outcome)
    --@ Another script agreed after the player left the job
    if method.back and Rules.WON[outcome] then
        local player = Config.FrameworkPlayer(mine.playerId, true)
        if player and player.identifier == mine.identifier and not method.back.jobs[player.job] then
            changeJob(mine.playerId, mine.identifier, player.job, mine.player.job)
        end
    end
    for i = 1, #vault do
        vault[i].vault = true
        mine.stored[vault[i].name] = (mine.stored[vault[i].name] or 0) + vault[i].count
        own[#own + 1] = vault[i]
    end
    for _, send in ipairs(method.send) do
        if not send.must and wants(send, outcome) then
            Citizen.CreateThreadNow(function()
                told(mine, send, outcome)
            end)
        end
    end
    return outcome, gives, own
end

local function log(mine)
    if not isLogged(mine.entry) or mine.made + mine.failed == 0 then
        return
    end
    local stored = {}
    for name, amount in pairs(mine.stored) do
        stored[#stored + 1] = ("%s x%d"):format(name, amount)
    end
    table.sort(stored)
    Config.FrameworkLog("Crafted", ("%s [%d] made %s x%d at %s%s%s%s"):format(mine.who, mine.playerId, mine.recipe.name, mine.made, mine.entry.name,
        #mine.recipe.methods > 1 and " (" .. mine.method.name .. ")" or "", mine.failed > 0 and (", %d failed"):format(mine.failed) or "",
        #stored > 0 and (", from the vault %s of %s: %s"):format(tostring(mine.choice.id), mine.choice.vault.source, table.concat(stored, ", ")) or ""),
        mine.playerId, #stored > 0 and { ("%s:%s"):format(mine.choice.vault.source, tostring(mine.choice.id)) } or nil)
end

--@ How much of every ingredient of a table is in a vault, in the order of entry.things
local function countsIn(choice, entry)
    local stored = Vaults.read(choice)
    if not stored then
        return nil
    end
    local counts = {}
    for i, thing in ipairs(entry.things) do
        local have = stored(thing.kind, thing.name)
        counts[i] = have > 0 and have or nil
    end
    return counts
end

--@ Reading a vault may wait, and the player may be at another table by then
local function sendStored(mine)
    CreateThread(function()
        local counts = countsIn(mine.choice, mine.entry)
        local now = seen[mine.playerId]
        local place = now and now.entry == mine.entry and now.list[mine.place]
        if counts and place and place.vault == mine.choice.vault and place.id == mine.choice.id then
            TriggerClientEvent("raven_crafting:stored", mine.playerId, mine.place, counts)
        end
    end)
end

--@ What other scripts keep, in the order of entry.customs
local function customsOf(player, entry)
    local out = {}
    for i, name in ipairs(entry.customs) do
        local ok, have = pcall(player.count, "custom", name)
        out[i] = ok and have or 0
    end
    return #out > 0 and out or nil
end

local function sendCustoms(mine)
    local player = #mine.entry.customs > 0 and Config.FrameworkPlayer(mine.playerId) or nil
    if player then
        TriggerClientEvent("raven_crafting:customs", mine.playerId, mine.entry.index, customsOf(player, mine.entry))
    end
end

--@ What players close by see of a craft. moment is "start", an outcome or "stop"
local function show(mine, moment)
    local effects = mine.method.effects
    if not mine.point or not mine.entry.nearby then
        return
    end
    local works = Rules.seen(effects.work)
    mine.working = moment == "start"
    if works or Rules.seen(effects[moment]) then
        Nearby.send("raven_crafting:nearby", mine.playerId, mine.entry.name .. ":" .. mine.point.index, mine.point.coords,
            mine.entry.index, mine.point.index, mine.recipe.index, mine.method.index, MOMENT[moment],
            moment == "start" and works and mine.duration ~= mine.method.duration and mine.duration or nil)
    end
end

local function finish(mine, why, ...)
    if running[mine.playerId] ~= mine then
        return
    end
    running[mine.playerId] = nil
    if mine.choice then
        Vaults.release(mine.choice)
    end
    if mine.made + mine.failed > 0 then
        Places.touch(mine.playerId, mine.entry, mine.point)
    end
    if mine.working then
        show(mine, "stop")
    end
    if mine.playing then
        RavenHooks.run("StopGame", mine.playerId)
    end
    if mine.started then
        TriggerClientEvent("raven_crafting:ended", mine.playerId, mine.made, mine.failed)
        if mine.place and next(mine.stored) then
            sendStored(mine)
        end
    end
    if why then
        notify(mine.playerId, why, ...)
    end
    log(mine)
    if mine.started then
        RavenHooks.run("Stopped", mine.playerId, craftOf(mine), mine.made, mine.failed, why)
    end
end

--@ Until the time of the craft is over. false when the craft ended meanwhile
local function waitOut(mine)
    local ends = GetGameTimer() + mine.duration
    while true do
        local left = ends - GetGameTimer()
        if left <= 0 then
            return true
        end
        Wait(math.min(left, CHECK))
        if running[mine.playerId] ~= mine then
            return false
        end
        if GetGameTimer() < ends then
            local player = Config.FrameworkPlayer(mine.playerId, true)
            local why = not player and "refused" or barred(mine.playerId, player, mine.entry, mine.point)
            if why then
                finish(mine, why)
                return false
            end
        end
    end
end

local function rounds(mine)
    local method = mine.method
    for round = 1, mine.count do
        mine.round = round
        if round > 1 then
            local why, a, b = shut(mine.entry, method, mine.point)
            if not why then
                why, a, b = check(mine)
            end
            if why then
                return finish(mine, why, a, b)
            end
        end
        local lostGame = false
        if method.game and not Rules.due(method, mine.points) then
            mine.playing = true
            local won = RavenHooks.ask("PlayGame", nil, mine.playerId, method.game.name, method.game.options)
            mine.playing = false
            if running[mine.playerId] ~= mine then
                return
            end
            if won == nil then
                return finish(mine, "game_failed")
            end
            lostGame = not won
            if lostGame and method.game.lost == "stop" then
                return finish(mine, "game_lost")
            end
            if lostGame then
                rests[mine.playerId] = GetGameTimer() + mine.duration
            end
            if won and mine.stopped then
                return finish(mine)
            end
        end

        --@ A lost game is paid at once. The player knows about it and would stop during the time of the craft
        if not lostGame then
            TriggerClientEvent("raven_crafting:round", mine.playerId, round)
            show(mine, "start")
            if not waitOut(mine) then
                return
            end
        end

        mine.trading = true
        local outcome, a, b, c = craft(mine, lostGame)
        mine.trading = false
        if not outcome then
            return finish(mine, a, b, c)
        end
        local won = Rules.WON[outcome]
        mine.made, mine.failed = mine.made + (won and 1 or 0), mine.failed + (won and 0 or 1)
        TriggerClientEvent("raven_crafting:made", mine.playerId, OUTCOME[outcome], method.guarantee and mine.points or nil, mine.limits)
        sendCustoms(mine)
        show(mine, outcome)
        RavenHooks.run("Crafted", mine.playerId, craftOf(mine), outcome, a, b)
        --@ The next game would begin before the player can leave, so a lost one ends the row. It still takes the time of the craft
        if lostGame then
            break
        end
        if mine.stopped or running[mine.playerId] ~= mine then
            break
        end
    end
    finish(mine)
end

--@ Returns true once the craft runs. The rest of it goes on by itself
---@return boolean started, string|nil why, any, any
local function begin(playerId, order)
    if running[playerId] then
        return false, "busy"
    end
    local rest = (rests[playerId] or 0) - GetGameTimer()
    if rest > 0 then
        return false, "rest", math.ceil(rest / 1000)
    end
    rests[playerId] = nil
    local method = order.method
    local picks = Rules.picks(method, order.boost, order.protect)
    if not picks then
        return false, "refused"
    end
    local mine = {
        playerId = playerId, entry = order.entry, point = order.point, recipe = order.recipe, method = method, picks = picks,
        count = order.count, choice = order.choice, place = order.place, round = 1, made = 0, failed = 0, points = 0, stored = {},
    }
    running[playerId] = mine

    local function prepare()
        local player = Config.FrameworkPlayer(playerId)
        if not player then
            return "refused"
        end
        mine.identifier, mine.who = player.identifier, player.name()
        if off[mine.recipe] then
            return "unavailable"
        end
        local why, minutes = barred(playerId, player, mine.entry, mine.point)
        if not why then
            why, minutes = shut(mine.entry, method, mine.point)
        end
        if why then
            return why, minutes
        end
        local allowed, refusal = RavenHooks.allow("CanUse", playerId, mine.entry.name)
        if allowed then
            allowed, refusal = RavenHooks.allow("WillCraft", playerId, craftOf(mine))
        end
        if not allowed then
            return refusal or "no_access"
        end
        local chance = Rules.chance(method, picks)
        mine.chance = math.min(100, math.max(0, tonumber(RavenHooks.ask("Chance", chance, playerId, craftOf(mine), chance)) or chance))
        mine.duration = math.max(300, math.floor(tonumber(RavenHooks.ask("Duration", method.duration, playerId, craftOf(mine), method.duration)) or method.duration))
        local problem, x, y = check(mine)
        if not problem and mine.choice and not Vaults.hold(mine.choice) then
            --@ A config.locale.lua from before 1.2.0 has no text for it
            problem = Config.Locale.vault_busy and "vault_busy" or "vault_gone"
        end
        return problem, x, y
    end

    local ok, why, a, b = pcall(prepare)
    if not ok then
        Console.error("tables", "%s could not be crafted by %s (id %s): %s", mine.recipe.name, GetPlayerName(playerId), playerId, tostring(why))
        why = "refused"
    end
    if why or mine.stopped or running[playerId] ~= mine then
        if running[playerId] == mine then
            running[playerId] = nil
        end
        if mine.choice then
            Vaults.release(mine.choice)
        end
        return false, why or "refused", a, b
    end

    mine.started = true
    TriggerClientEvent("raven_crafting:started", playerId, mine.entry.index, mine.recipe.index, method.index, mine.count,
        mine.duration ~= method.duration and mine.duration or nil)
    CreateThread(function()
        local fine, err = pcall(rounds, mine)
        if not fine then
            halfway[mine] = nil
            Console.error("tables", "crafting %s for %s (id %s) stopped: %s", mine.recipe.name, mine.who, playerId, tostring(err))
            finish(mine, "refused")
        end
    end)
    return true
end

--@ While items change hands the craft ends right after it. A player who stops during the game has lost it
---@param byPlayer boolean|nil
local function stop(playerId, byPlayer)
    local mine = running[playerId]
    if not mine then
        return false
    end
    if mine.trading or not mine.started then
        mine.stopped = true
    elseif mine.playing and byPlayer then
        if not mine.stopped then
            mine.stopped = true
            RavenHooks.run("StopGame", playerId)
        end
    else
        finish(mine)
    end
    return true
end

local NO_ACCESS <const>, UNAVAILABLE <const> = 1, 2

--@ When a recipe opens or closes: { recipe, method, open, seconds until that changes }. 0, 0 is the table
local function hoursOf(entry)
    local out, now = {}, os.time()
    local function add(slots, recipe, method)
        if slots then
            local open, seconds = Rules.open(slots, now)
            out[#out + 1] = { recipe, method, open, seconds }
        end
    end
    add(entry.open, 0, 0)
    for _, recipe in ipairs(entry.recipes) do
        for _, method in ipairs(recipe.methods) do
            add(method.open, recipe.index, method.index)
        end
    end
    return #out > 0 and out or nil
end

--@ What only the server knows of a table: { counter, points, seconds left } of everything that is counted for this player,
--@ { vault, label, { [thing] = count }, key } of every vault they can use, and { recipe, method, why } of what they can not
--@ craft. method 0 is all of them. key tells two vaults of one source apart
local function stateOf(playerId, player, entry)
    local counters, vaults, list, denied = {}, {}, {}, {}
    for _, recipe in ipairs(entry.recipes) do
        if off[recipe] then
            denied[#denied + 1] = { recipe.index, 0, UNAVAILABLE }
        else
            for _, method in ipairs(recipe.methods) do
                if not mayCraft(playerId, player, method) then
                    denied[#denied + 1] = { recipe.index, method.index, NO_ACCESS }
                end
            end
        end
    end
    local whole = entry.needsPlayer and Config.FrameworkPlayer(playerId) or nil
    for _, rule in ipairs(entry.counters) do
        local counted = Counters.of(rule.per and ownerOf(rule, player) or player.identifier)
        local points, left = 0, nil
        if counted and rule.per then
            points, left = usedOf(rule, pointsOf(rule, counted, whole))
        elseif counted then
            points = Counters.get(counted, rule.name)
        end
        if points > 0 then
            counters[#counters + 1] = { rule.counter, points, left }
        end
    end
    for _, index in ipairs(entry.vaults) do
        for _, choice in ipairs(Vaults.list(book.vaults[index], playerId, player)) do
            local counts = countsIn(choice, entry)
            if counts then
                list[#list + 1] = choice
                vaults[#vaults + 1] = { index, choice.label or false, counts, joaat(tostring(choice.id)) }
            end
        end
    end
    --@ Reading all of it may have waited, and the player may be gone
    if GetPlayerName(playerId) then
        seen[playerId] = { entry = entry, list = list }
    end
    whole = #entry.customs > 0 and Config.FrameworkPlayer(playerId) or nil
    return counters, vaults, #denied > 0 and denied or nil, whole and customsOf(whole, entry), hoursOf(entry)
end

local opening = {}

Places.busy = function(playerId, entry, point)
    local mine = running[playerId]
    return mine ~= nil and mine.entry == entry and mine.point == point
end

Places.near = function(playerId, spot)
    if not Spots.at(spot.entry, spot.point) then
        return false, "moved"
    end
    local gap = GetPlayerName(playerId) and gapTo(playerId, spot.point)
    return gap and gap <= spot.point.radius + SLACK and (spot.entry.whileDead or Config.UseWhileDead or not RavenHooks.blocks("IsDead", playerId))
end

Places.tell = function(playerId, _, place)
    Config.FrameworkNotify(playerId, "in_line", "info", place)
end

Places.turn = function(playerId, spot)
    TriggerClientEvent("raven_crafting:turn", playerId, spot.entry.index, spot.point.index)
end

Places.gone = function(playerId, _, why)
    notify(playerId, why)
end

Places.late = function(playerId, spot, over)
    TriggerClientEvent("raven_crafting:late", playerId, spot.entry.index, over or nil)
end

RegisterNetEvent("raven_crafting:open", function(tableIndex, pointIndex)
    local playerId = source
    if opening[playerId] or limited(playerId) then
        return
    end
    local entry = math.type(tableIndex) == "integer" and book.tables[tableIndex]
    local point = entry and entry.points[pointIndex]
    local player = point and Config.FrameworkPlayer(playerId, true)
    if not player then
        return
    end
    local why = barred(playerId, player, entry, point) or not Spots.at(entry, point) and "moved"
    if why == "too_far" then
        faraway(playerId, entry, point)
    end
    if why then
        return notify(playerId, why)
    end
    opening[playerId] = true
    local ok, err = pcall(function()
        local allowed, refusal = RavenHooks.allow("CanUse", playerId, entry.name)
        if not allowed then
            return notify(playerId, refusal or "no_access")
        end
        --@ Without the window nobody holds a table, only a craft does
        if entry.window.enable ~= false then
            local free, place = Places.enter(playerId, entry, point, true)
            if not free then
                return Config.FrameworkNotify(playerId, place and "in_line" or "in_use", "info", place)
            end
        end
        TriggerClientEvent("raven_crafting:opened", playerId, entry.index, pointIndex, stateOf(playerId, player, entry))
    end)
    opening[playerId] = nil
    if not ok then
        Console.error("tables", "opening %s for %s (id %s) failed: %s", entry.name, GetPlayerName(playerId), playerId, tostring(err))
    end
end)

--@ choice is the place of a vault in what open sent, nil or 0 uses only what the player carries
RegisterNetEvent("raven_crafting:start", function(tableIndex, pointIndex, recipeIndex, methodIndex, times, boost, protect, choice)
    local playerId = source
    if limited(playerId) then
        return
    end
    local entry = math.type(tableIndex) == "integer" and book.tables[tableIndex]
    local point = entry and entry.points[pointIndex]
    local recipe = point and entry.recipes[recipeIndex]
    local method = recipe and recipe.methods[methodIndex]
    if not method or math.type(times) ~= "integer" or times < 1 or times > method.most then
        return
    end
    local vault
    if choice ~= nil and choice ~= 0 then
        local mine = seen[playerId]
        vault = mine and mine.entry == entry and mine.list[choice] or nil
        local allowed = false
        for i = 1, vault and #method.vaults or 0 do
            allowed = allowed or method.vaults[i] == vault.vault.index
        end
        if not allowed then
            return notify(playerId, "vault_gone")
        end
    end
    if not running[playerId] and not Places.enter(playerId, entry, point, false) then
        return notify(playerId, "in_use")
    end
    local started, why, a, b = begin(playerId, {
        entry = entry, point = point, recipe = recipe, method = method, count = times, boost = boost, protect = protect, choice = vault,
        place = vault and choice or nil,
    })
    if why == "too_far" then
        faraway(playerId, entry, point)
    end
    if not started then
        notify(playerId, why, a, b)
    end
end)

RegisterNetEvent("raven_crafting:stop", function()
    stop(source, true)
end)

--@ Only tables for a few people at once tell that their window closed
RegisterNetEvent("raven_crafting:close", function()
    Places.leave(source)
end)

local function left(playerId)
    local mine = running[playerId]
    running[playerId], seen[playerId] = nil, nil
    Places.leave(playerId)
    if mine then
        if mine.choice then
            Vaults.release(mine.choice)
        end
        if mine.working then
            show(mine, "stop")
        end
        if mine.playing then
            RavenHooks.run("StopGame", playerId)
        end
        log(mine)
        if mine.started then
            RavenHooks.run("Stopped", playerId, craftOf(mine), mine.made, mine.failed, "refused")
        end
    end
end

--@ Before the core saves the character, so no round ends on one that is already written down
AddEventHandler(Config.EventRoute.playerDropped or "esx:playerDropped", left)

AddEventHandler("playerDropped", function()
    local playerId = source
    left(playerId)
    buckets[playerId], opening[playerId], rests[playerId] = nil, nil, nil
end)

--@ Starts a craft for a player wherever they are. Everything but the distance is checked as always.
--@ options = { method = name, count = 1, boost = { [1] = 2 }, protect = 1 }
---@return boolean started, string|nil why A key of config.locale.lua
exports("craft", function(playerId, tableName, recipeName, options)
    playerId = math.tointeger(tonumber(playerId))
    options = type(options) == "table" and options or {}
    local entry = book.table(tableName)
    local recipe = entry and book.recipe(entry, recipeName)
    local method = recipe and book.method(recipe, options.method)
    local times = math.tointeger(tonumber(options.count or 1))
    if not playerId or not GetPlayerName(playerId) or not method or not times or times < 1 then
        return false, "no_recipe"
    end
    local started, why = begin(playerId, {
        entry = entry, recipe = recipe, method = method, count = math.min(times, method.most), boost = options.boost, protect = options.protect,
    })
    return started, why
end)

exports("stop", function(playerId)
    return stop(math.tointeger(tonumber(playerId)) or 0)
end)

--@ { table, recipe, method, count, round, remote } while the player crafts, nil otherwise
exports("getCraft", function(playerId)
    local mine = running[math.tointeger(tonumber(playerId)) or 0]
    return mine and craftOf(mine) or nil
end)

--@ who is a player id, or the identifier of a player who can be offline
local function countersOf(who, name)
    if not Counters.valid(name) then
        return nil
    end
    if type(who) == "number" then
        local player = Config.FrameworkPlayer(who, true)
        who = player and player.identifier
    end
    return who and Counters.of(who) or nil, who
end

local function change(who, name, points, how)
    points = tonumber(points)
    local counted, identifier = countersOf(who, name)
    if not counted or not points or points ~= points then
        return false
    end
    local before, since = Counters.get(counted, name)
    Counters.set(counted, name, how == "add" and before + points or points, since)
    local now = Counters.get(counted, name)
    if now ~= before then
        Config.FrameworkLog("Counter changed", ("%s of %s went from %d to %d by %s"):format(name, identifier, before, now, GetInvokingResource() or "?"),
            type(who) == "number" and who or nil)
    end
    return true, now
end

--@ The failures counted for a guarantee, nil when they can not be read
exports("getPoints", function(who, name)
    local counted = countersOf(who, name)
    return counted and (Counters.get(counted, name)) or nil
end)

exports("setPoints", function(who, name, points)
    return change(who, name, points)
end)

--@ A number below 0 takes some away
exports("addPoints", function(who, name, points)
    return change(who, name, points, "add")
end)

--@ The recipe names of an export as numbers. nil for a recipe is every recipe of the table
local function recipesOf(tableName, recipeName)
    local entry = book.table(tableName)
    if not entry then
        return nil
    end
    if recipeName == nil then
        return entry.recipes, entry
    end
    local recipe = book.recipe(entry, recipeName)
    return recipe and { recipe } or nil, entry
end

--@ Every limit of a table or recipe as { method, name, per, count, used, left }. left is the seconds until it starts over,
--@ 0 while it can be used and -1 when it never does. nil when they can not be read
exports("getLimits", function(playerId, tableName, recipeName)
    local recipes = recipesOf(tableName, recipeName)
    local player = recipes and Config.FrameworkPlayer(tonumber(playerId))
    if not player then
        return nil
    end
    local out = {}
    for _, recipe in ipairs(recipes) do
        for _, method in ipairs(recipe.methods) do
            for _, limit in ipairs(method.limits) do
                local entry = Counters.of(ownerOf(limit, player))
                if not entry then
                    return nil
                end
                local points, since = pointsOf(limit, entry, player)
                local used, _, left = Rules.limit(limit, points, since, os.time())
                out[#out + 1] = { recipe = recipe.name, method = method.name, name = limit.name, per = limit.per, count = limit.count, used = used, left = left }
            end
        end
    end
    return out
end)

--@ Starts the limits of a table or recipe over. who is a player id or identifier for their own limits, nil is everybody
---@return integer reset
local function resetLimits(who, tableName, recipeName)
    local recipes, entry = recipesOf(tableName, recipeName)
    if type(who) == "number" then
        local player = Config.FrameworkPlayer(who, true)
        who = player and player.identifier
        if not who then
            return 0
        end
    end
    local done, count = {}, 0
    for _, recipe in ipairs(recipes or {}) do
        for _, method in ipairs(recipe.methods) do
            for _, limit in ipairs(method.limits) do
                if not done[limit.counter] and (not who or limit.per == "player") then
                    done[limit.counter] = true
                    count = count + (Counters.forget(limit.name, who) and 1 or 0)
                    for _, back in ipairs(book.backs) do
                        if back.limits[limit.name] then
                            Counters.forget(back.name, who)
                        end
                    end
                end
            end
        end
    end
    if count > 0 then
        Config.FrameworkLog("Limits reset", ("%d limits of %s at %s for %s"):format(count, recipeName or "everything", entry.name, who or "everybody"))
    end
    return count
end

exports("resetLimits", resetLimits)

AddEventHandler(Config.EventRoute.setJob, function(playerId, job, lastJob)
    local now, before = type(job) == "table" and job.name, type(lastJob) == "table" and lastJob.name
    if not now or not before or now == before then
        return
    end
    local player = Config.FrameworkPlayer(playerId, true)
    if player then
        changeJob(playerId, player.identifier, now, before)
    end
end)

--@ A new character can get the identifier of one that was deleted
AddEventHandler(Config.EventRoute.playerLoaded, function(playerId, _, isNew)
    local player = isNew and Config.FrameworkPlayer(playerId, true)
    if player then
        Counters.forget(nil, player.identifier)
    end
end)

--@ Whether a table or recipe can be used at this time, and the seconds until that changes
---@return boolean|nil open, integer|nil seconds
exports("isOpen", function(tableName, recipeName, methodName)
    local entry = book.table(tableName)
    local recipe = entry and recipeName and book.recipe(entry, recipeName)
    local method = recipe and book.method(recipe, methodName)
    if not entry or recipeName and not method then
        return nil
    end
    local open, seconds = Rules.open(entry.open, os.time())
    if open and method and method.open then
        local still, less = Rules.open(method.open, os.time())
        return still, still and seconds and less and math.min(seconds, less) or less or still and seconds or nil
    end
    return open, seconds
end)

--@ Who uses a table with people right now and who waits: { users = { id, ... }, line = { id, ... } }. point is its number in the
--@ config, the first one when left out
exports("getQueue", function(tableName, point)
    local entry = book.table(tableName)
    local spot = entry and entry.points[math.tointeger(tonumber(point or 1))]
    return spot and entry.people and Places.list(entry, spot) or nil
end)

--@ The points of a table that are there now, as numbers of its config
exports("getSpots", function(tableName)
    local entry = book.table(tableName)
    return entry and Spots.list(entry) or nil
end)

--@ Moves a table with roam before its time
exports("moveSpots", function(tableName)
    local entry = book.table(tableName)
    return entry ~= nil and Spots.move(entry)
end)

if Config.ResetCommand then
    RegisterCommand(Config.ResetCommand, function(playerId, args)
        local who = args[1] ~= "all" and (tonumber(args[1]) or args[1]) or nil
        local count = args[1] and args[2] and resetLimits(who, args[2], args[3]) or nil
        local text = count and ("%d limits reset"):format(count) or ("/%s all | id | identifier, table, recipe"):format(Config.ResetCommand)
        if playerId == 0 then
            print(text)
        else
            Config.FrameworkNotify(playerId, count and "limits_reset" or "limits_usage", count and "success" or "info", count or Config.ResetCommand)
        end
    end, true)
end

local function eachThing(recipe, run)
    for _, method in ipairs(recipe.methods) do
        for _, role in ipairs({ "gives", "uses", "needs", "boost", "protect", "onFail" }) do
            for _, thing in ipairs(method[role]) do
                run(thing)
                for _, after in ipairs({ thing.onSuccess or {}, thing.onFail or {} }) do
                    for i = 1, #after do
                        run(after[i])
                    end
                end
            end
        end
    end
end

local toldUnknown = {}

--@ Recipes with something the server does not have can not be crafted. One line for each table, again only when it changes
local function lookUp()
    items = Config.FrameworkItems() or {}
    off = {}
    for _, entry in ipairs(book.tables) do
        local unknown, names, count = {}, {}, 0
        for _, recipe in ipairs(entry.recipes) do
            eachThing(recipe, function(thing)
                local known
                if thing.kind == "item" then
                    known = items[thing.name] ~= nil
                else
                    known = Config.FrameworkKnows(thing.kind, thing.name)
                end
                if not known then
                    count = count + (off[recipe] and 0 or 1)
                    off[recipe] = true
                    if not unknown[thing.name] then
                        unknown[thing.name] = true
                        names[#names + 1] = thing.name
                    end
                end
            end)
        end
        table.sort(names)
        local line = table.concat(names, ", ")
        if line ~= "" and toldUnknown[entry.name] ~= line then
            Console.warning("config", "table %s: %d of %d recipes can not be crafted, these do not exist: %s", entry.name, count, #entry.recipes, line)
        end
        toldUnknown[entry.name] = line
    end
end

for _, event in ipairs(Config.EventRoute.itemsChanged or {}) do
    AddEventHandler(event, lookUp)
end

for _, vault in ipairs(book.vaults) do
    local problem = Vaults.problem(vault)
    vault.broken = problem ~= nil
    if problem then
        Console.warning("config", "%s", problem)
    end
end
for i = 1, #book.problems do
    Console.warning("config", "%s", book.problems[i])
end

Counters.start()
Spots.start(book.tables)
--@ While the server boots the items come later, with one of the events above
if Config.FrameworkReady() then
    lookUp()
end
Console.loaded(#book.tables, "tables")
Console.loaded(book.count, "recipes")

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        for mine in pairs(halfway) do
            release(mine)
        end
        for _, mine in pairs(running) do
            log(mine)
        end
        return Counters.flush(true)
    end
    Answers.stopped(resource)
    if resource == Config.GameResource then
        for _, mine in pairs(running) do
            if mine.playing then
                mine.playing = false
                finish(mine, "game_failed")
            end
        end
    end
end)
