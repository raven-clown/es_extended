local Rules, Counters, Vaults, Nearby = CraftRules, CraftCounters, CraftVaults, CraftNearby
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

local function limited(playerId)
    local slow
    buckets[playerId], slow = RavenStorageRules.spend(buckets[playerId], GetGameTimer(), BURST, REFILL)
    return slow
end

local function notify(playerId, why, ...)
    Config.FrameworkNotify(playerId, why, "error", ...)
end

local function craftOf(mine)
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

local function told(playerId, entry, point)
    local gap = gapTo(playerId, point)
    if gap and gap > point.radius + SLACK + FAR then
        Console.cheat("tables", "%s (id %s) asked for the table %s from %d metres away", GetPlayerName(playerId), playerId, entry.name, math.floor(gap))
    end
end

local function none()
    return 0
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
    local counted
    if method.guarantee or method.limit then
        counted = Counters.of(mine.identifier)
        if not counted then
            return "unavailable"
        end
    end

    local player = Config.FrameworkPlayer(mine.playerId)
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
    if running[mine.playerId] ~= mine or not player or player.identifier ~= mine.identifier then
        return "refused"
    end
    mine.points = 0
    if method.guarantee then
        mine.points = Counters.get(counted, method.guarantee.name)
    end
    if method.limit then
        local used, since = Counters.get(counted, method.limit.name)
        local left
        mine.used, mine.since, left = Rules.limit(method.limit, used, since, os.time())
        if left > 0 then
            return "limit", math.ceil(left / 60)
        end
    end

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

local function lost(mine, thing)
    Console.error("trade", "%s x%d could not go back to %s (id %s)", thing.name, thing.count, mine.identifier, mine.playerId)
end

--@ Takes and gives in one go. When any of it is refused everything goes back
---@return boolean
local function trade(mine, own, gives)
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
    for i = 1, ok and #gives or 0 do
        if not try(player.give, gives[i], reason) then
            ok = false
            break
        end
        given[i] = gives[i]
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
    return false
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

local function count(mine, outcome)
    local method = mine.method
    local limit = method.limit
    mine.usedNow, mine.left = nil, nil
    if not method.guarantee and not limit then
        return
    end
    local counted = Counters.of(mine.identifier)
    if not counted then
        return
    end
    if method.guarantee then
        mine.points = Rules.points(method, mine.points, outcome)
        Counters.set(counted, method.guarantee.name, mine.points)
    end
    if limit and (limit.tries or Rules.WON[outcome]) then
        Counters.set(counted, limit.name, mine.used + 1, mine.since)
        local used, _, left = Rules.limit(limit, mine.used + 1, mine.since, os.time())
        mine.usedNow, mine.left = used, left > 0 and left or nil
    end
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

    if #vault > 0 then
        local who = ("%s (id %s)"):format(mine.identifier, mine.playerId)
        mine.choice.logged = isLogged(mine.entry) == true
        if not Vaults.take(mine.choice, vault, who) then
            return nil, "vault_gone"
        end
        --@ The vault may have waited: the player may be gone, or have dropped what they had
        local player = running[mine.playerId] == mine and Config.FrameworkPlayer(mine.playerId) or nil
        local still = player ~= nil and player.identifier == mine.identifier
        for i = 1, still and #own or 0 do
            still = still and player.count(own[i].kind, own[i].name) >= own[i].count
        end
        if still then
            local weight, most = player.weight()
            mine.room.weight, mine.room.max = weight, most
            still = Rules.fits(own, gives, player.count, mine.room) == nil
        end
        if not still then
            Vaults.back(mine.choice, vault, who)
            return nil, "refused"
        end
        mine.player = player
    end

    if not trade(mine, own, gives) then
        if #vault > 0 then
            Vaults.back(mine.choice, vault, mine.identifier)
        end
        return nil, "refused"
    end
    if #vault > 0 then
        Vaults.done(mine.choice)
    end
    count(mine, outcome)
    for i = 1, #vault do
        vault[i].vault = true
        mine.stored[vault[i].name] = (mine.stored[vault[i].name] or 0) + vault[i].count
        own[#own + 1] = vault[i]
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
        mine.playerId)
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

local function finish(mine, why, ...)
    if running[mine.playerId] ~= mine then
        return
    end
    running[mine.playerId] = nil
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

local function show(mine, moment)
    if mine.point and type(mine.method.effects[moment]) == "table" and mine.method.effects[moment].nearby ~= false then
        Nearby.send("raven_crafting:nearby", mine.playerId, mine.entry.name .. ":" .. mine.point.index, mine.point.coords,
            mine.entry.index, mine.recipe.index, mine.method.index, moment == "start" and 0 or OUTCOME[moment])
    end
end

local function rounds(mine)
    local method = mine.method
    for round = 1, mine.count do
        mine.round = round
        if round > 1 then
            local why, a, b = check(mine)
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
        TriggerClientEvent("raven_crafting:made", mine.playerId, OUTCOME[outcome], method.guarantee and mine.points or nil, mine.usedNow, mine.left)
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
        local why = barred(playerId, player, mine.entry, mine.point)
        if why then
            return why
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
        return check(mine)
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
        return false, why or "refused", a, b
    end

    mine.started = true
    TriggerClientEvent("raven_crafting:started", playerId, mine.entry.index, mine.recipe.index, method.index, mine.count,
        mine.duration ~= method.duration and mine.duration or nil)
    CreateThread(function()
        local fine, err = pcall(rounds, mine)
        if not fine then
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

--@ What only the server knows of a table: { counter, points, seconds left } of everything that is counted for this player,
--@ { vault, label, { [thing] = count } } of every vault they can use, and { recipe, method, why } of what they can not craft.
--@ method 0 is all of them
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
    local counted = #entry.counters > 0 and Counters.of(player.identifier) or nil
    if counted then
        for _, rule in ipairs(entry.counters) do
            local points, since = Counters.get(counted, rule.name)
            local left
            if rule.seconds then
                points, since, left = Rules.limit(rule, points, since, os.time())
            end
            if points > 0 then
                counters[#counters + 1] = { rule.counter, points, left and left > 0 and left or nil }
            end
        end
    end
    for _, index in ipairs(entry.vaults) do
        for _, choice in ipairs(Vaults.list(book.vaults[index], playerId, player)) do
            local counts = countsIn(choice, entry)
            if counts then
                list[#list + 1] = choice
                vaults[#vaults + 1] = { index, choice.label or false, counts }
            end
        end
    end
    --@ Reading all of it may have waited, and the player may be gone
    if GetPlayerName(playerId) then
        seen[playerId] = { entry = entry, list = list }
    end
    return counters, vaults, #denied > 0 and denied or nil
end

local opening = {}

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
    local why = barred(playerId, player, entry, point)
    if why == "too_far" then
        told(playerId, entry, point)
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
        local counters, vaults, denied = stateOf(playerId, player, entry)
        TriggerClientEvent("raven_crafting:opened", playerId, entry.index, pointIndex, counters, vaults, denied)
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
    local started, why, a, b = begin(playerId, {
        entry = entry, point = point, recipe = recipe, method = method, count = times, boost = boost, protect = protect, choice = vault,
        place = vault and choice or nil,
    })
    if why == "too_far" then
        told(playerId, entry, point)
    end
    if not started then
        notify(playerId, why, a, b)
    end
end)

RegisterNetEvent("raven_crafting:stop", function()
    stop(source, true)
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    local mine = running[playerId]
    running[playerId], seen[playerId], buckets[playerId], opening[playerId], rests[playerId] = nil, nil, nil, nil, nil
    if mine then
        log(mine)
        if mine.started then
            RavenHooks.run("Stopped", playerId, craftOf(mine), mine.made, mine.failed, "refused")
        end
    end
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
--@ While the server boots the items come later, with one of the events above
if Config.FrameworkReady() then
    lookUp()
end
Console.loaded(#book.tables, "tables")
Console.loaded(book.count, "recipes")

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        for _, mine in pairs(running) do
            if mine.choice then
                Vaults.undo(mine.choice, mine.identifier or "?")
            end
            log(mine)
        end
        return Counters.flush(true)
    end
    if resource == Config.GameResource then
        for _, mine in pairs(running) do
            if mine.playing then
                mine.playing = false
                finish(mine, "game_failed")
            end
        end
    end
end)
