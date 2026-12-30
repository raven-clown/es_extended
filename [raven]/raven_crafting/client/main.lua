local Rules, Effects, Window = CraftRules, RavenEffects, CraftWindow
local L = Config.Locale
local book = CraftBook.new(Config)
local notice = RavenNotice.new(L, Config.FrameworkLabel)

local job = nil
local blocked = {}
--@ The table the server let the player use: { entry, point, counters, vaults, denied, customs, hours }
local here = nil
--@ The craft that runs: { entry, recipe, method, count, round, duration, act, spot, work, since, outcome }
local mine = nil
--@ Every point as raven_lib placed it: { [table index] = { [point index] = point } }
local placed = {}
--@ What goes on around players close by who craft, by their player id
local theirs = {}
--@ A craft close by may end without a word when its player leaves
local LATE_MS <const> = 3000

RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
RavenPoints.entered = Config.Hooks.EnteredPoint
RavenPoints.exited = Config.Hooks.ExitedPoint
--@ Points are shown to dead players when one table wants it, canSee hides the others
RavenPoints.whileDead = Config.UseWhileDead == true
for _, entry in ipairs(book.tables) do
    RavenPoints.whileDead = RavenPoints.whileDead or entry.whileDead == true
end
local drawingBlips = false
local STATE <const> = GetCurrentResourceName()
--@ The points of the tables that move or close: { [table index as a text] = { point, ... } }
local spots = {}

local function refreshBlips()
    drawingBlips = true
    RavenPoints.refreshBlips()
    drawingBlips = false
end

RavenPoints.spawned = function(...)
    RavenHooks.run("PropSpawned", ...)
end

RavenPoints.removed = function(...)
    RavenHooks.run("PropRemoved", ...)
end

local function say(text, kind, code)
    Window.tell(text, kind)
    if not Window.speaks() then
        Config.Hooks.Notify(text, kind, code)
    end
end

--@ why is a key of config.locale.lua or a text from a hook
local function tell(why, kind, ...)
    if L[why] then
        say(select("#", ...) > 0 and L[why]:format(...) or L[why], kind, why)
    elseif why then
        say(why, kind)
    end
end

RegisterNetEvent("raven_crafting:notify", function(...)
    say(notice.read(...))
end)

local function labelOf(recipe, method)
    local gives = method.gives[1]
    return recipe.label or gives.label or Config.FrameworkLabel(gives.name)
end

--@ A text in the words of the verb of the method
local function wordsOf(method, code)
    return Window.words(method)[code] or L[code]
end

local function craftOf(craft)
    return { table = craft.entry.name, recipe = craft.recipe.name, method = craft.method.name, count = craft.count, round = craft.round }
end

local function moves(entry)
    return entry.roam ~= nil or entry.open ~= nil and entry.hide.closed == true
end

--@ The server says where a table is that moves or closes. Every other one is always there
local function there(entry, index)
    if not moves(entry) then
        return true
    end
    for _, point in ipairs(spots[tostring(entry.index)] or {}) do
        if point == index then
            return true
        end
    end
    return false
end

local function canSee(entry)
    --@ IsEntityDead answers 1 or true
    if not drawingBlips and not Config.UseWhileDead and not entry.whileDead then
        local dead = IsEntityDead(PlayerPedId())
        if dead and dead ~= 0 then
            return false
        end
    end
    return Rules.jobOk(entry.jobs, job and job.name, job and job.grade)
end

--@ The heading of a point turns its prop and ped
local function turned(look, point)
    if not look or not look.model then
        return nil
    end
    local out = {}
    for key, value in pairs(look) do
        out[key] = value
    end
    out.heading = point.heading or look.heading
    return out
end

--@ The points that can come and go: { entry, point }
local roaming = {}

local function arrange()
    for _, row in ipairs(roaming) do
        row.point.hidden = not there(row.entry, row.point.index)
    end
end

local function build()
    RavenPoints.clear()
    roaming, placed = {}, {}
    for _, entry in ipairs(book.tables) do
        placed[entry.index] = {}
        for _, point in ipairs(entry.points) do
            local added = RavenPoints.add({
                key = entry.name,
                index = point.index,
                coords = point.coords,
                radius = point.radius,
                marker = entry.marker,
                blip = entry.blip,
                title = entry.title,
                object = turned(entry.object, point),
                ped = turned(entry.ped, point),
                vehicle = false,
                text = entry.text or L.press_open:format(entry.label),
                canSee = function()
                    return canSee(entry)
                end,
                onExit = function()
                    here = nil
                    Window.close()
                end,
            })
            placed[entry.index][point.index] = added
            if moves(entry) then
                roaming[#roaming + 1] = { entry = entry, point = added }
            end
        end
    end
    arrange()
    refreshBlips()
end

local function readSpots(value)
    local before = spots
    spots = type(value) == "table" and value or {}
    arrange()
    refreshBlips()
    for _, entry in ipairs(book.tables) do
        local key = tostring(entry.index)
        local was, now = before[key], spots[key]
        if entry.roam and entry.roam.tell and was and now and #was > 0 and #now > 0 and table.concat(was, ",") ~= table.concat(now, ",")
            and Rules.jobOk(entry.jobs, job and job.name, job and job.grade) then
            tell("moved_on", "info", entry.label)
        end
    end
end

spots = GlobalState[STATE] or {}
AddStateBagChangeHandler(STATE, "global", function(_, _, value)
    readSpots(value)
end)

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    job = Config.FrameworkJob(data and data.job)
    build()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(newJob)
    job = Config.FrameworkJob(newJob)
    refreshBlips()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        job = Config.FrameworkJob()
        build()
    end
end)

--@ While the player crafts the key brings the window back, but not on top of a game
---@return boolean asked
local function ask(p)
    if next(blocked) or Window.entry() or mine and (not Window.enabled(mine.entry) or mine.entry.name ~= p.key or mine.method.game) then
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen", p.key)
    if not allowed then
        tell(why, "error")
        return false
    end
    TriggerServerEvent("raven_crafting:open", book.table(p.key).index, p.index)
    return true
end

RavenPoints.input(Config.Interact.command, L.open, Config.Interact.key, ask)

--@ A bar that is still there is late
local function closeBar(craft)
    if craft.bar then
        craft.bar = nil
        RavenHooks.run("ProgressOver")
    end
end

local function numbersOf(craft)
    return {
        recipe = craft.recipe.index, method = craft.method.index, count = craft.count, round = craft.round, duration = craft.duration,
        passed = craft.since and GetGameTimer() - craft.since or nil,
    }
end

--@ The player may have walked on before the server answered
local function openWindow()
    local point = RavenPoints.active()
    if next(blocked) or Window.entry() or not point or point.key ~= here.entry.name or point.index ~= here.point or mine and mine.method.game then
        if here.entry.people and not Window.entry() then
            TriggerServerEvent("raven_crafting:close")
        end
        return
    end
    local shown = mine and mine.entry == here.entry and mine or nil
    Window.open(here.entry, here, book.vaults, shown and numbersOf(shown))
    if shown then
        closeBar(shown)
    end
    RavenHooks.run("Opened", here.entry.name)
end

RegisterNetEvent("raven_crafting:opened", function(tableIndex, pointIndex, counters, vaults, denied, customs, hours)
    local entry = book.tables[tableIndex]
    if not entry then
        return
    end
    here = { entry = entry, point = pointIndex, counters = counters, vaults = vaults, denied = denied, customs = customs, hours = hours }
    if Window.enabled(entry) then
        return openWindow()
    end
    RavenHooks.run("Opened", entry.name)
    if not Config.Command then
        return
    end
    local names = {}
    for i, recipe in ipairs(entry.recipes) do
        names[i] = recipe.name
    end
    tell("list", "info", entry.label, table.concat(names, ", "))
    tell("usage", "info", Config.Command)
    local places = {}
    for i, row in ipairs(vaults) do
        places[i] = ("%d %s"):format(i, row[2] or book.vaults[row[1]].label or book.vaults[row[1]].source)
    end
    if #places > 0 then
        tell("vaults", "info", table.concat(places, ", "))
    end
end)

--@ options = { method = name, count = 1, boost = { [1] = 2 }, protect = 1, vault = 1 }
---@return boolean sent The server answers with a craft or a message
local function start(recipeName, options)
    options = type(options) == "table" and options or {}
    local point = RavenPoints.active()
    local entry = point and book.table(point.key)
    if mine or next(blocked) then
        return false
    end
    if not entry then
        tell("no_table", "error")
        return false
    end
    local recipe = book.recipe(entry, recipeName)
    local method = recipe and book.method(recipe, options.method)
    if not method then
        tell("no_recipe", "error")
        return false
    end
    local count = math.min(method.most, math.max(1, math.tointeger(tonumber(options.count or 1)) or 1))
    local allowed, why = RavenHooks.allow("CanCraft", { table = entry.name, recipe = recipe.name, method = method.name, count = count, round = 1 })
    if not allowed then
        tell(why, "error")
        return false
    end
    TriggerServerEvent("raven_crafting:start", entry.index, point.index, recipe.index, method.index, count, options.boost, options.protect, options.vault)
    return true
end

local function stop()
    if not mine then
        return false
    end
    TriggerServerEvent("raven_crafting:stop")
    return true
end

--@ The player looks at the prop or ped of the table while they work on it
local function lookAt(point)
    local entity = point and (point.object_entity or point.ped_entity)
    if entity and DoesEntityExist(entity) then
        local me = PlayerPedId()
        local gap = GetEntityCoords(entity) - GetEntityCoords(me)
        SetEntityHeading(me, GetHeadingFromVector_2d(gap.x, gap.y))
    end
end

RegisterNetEvent("raven_crafting:started", function(tableIndex, recipeIndex, methodIndex, count, duration)
    local entry = book.tables[tableIndex]
    local recipe = entry and entry.recipes[recipeIndex]
    local method = recipe and recipe.methods[methodIndex]
    if not method then
        return
    end
    if mine then
        mine.act.stop()
        mine.work.stop()
    end
    local point = RavenPoints.active()
    point = point and point.key == entry.name and point or nil
    if method.act and method.act.face ~= false then
        lookAt(point)
    end
    mine = {
        entry = entry, recipe = recipe, method = method, count = count, round = 1, duration = duration or method.duration, made = 0, failed = 0,
        act = RavenAct.start(method.act or {}, -1),
        spot = { ped = PlayerPedId(), point = point, own = true },
        work = Effects.play(nil),
    }
    Window.started(entry, numbersOf(mine), method.game ~= nil)
    RavenHooks.run("Started", craftOf(mine))
end)

--@ The bar of raven_notify for what is left of this round. The window has a bar of its own
local function showBar(craft)
    if craft.entry.progress == false or craft.entry.progress == nil and not Config.Progress or Window.shown() and Window.shows(craft.entry) or craft.bar or not craft.since or craft.over == craft.round then
        return
    end
    local left = craft.duration - (GetGameTimer() - craft.since)
    if left <= 0 then
        return
    end
    CreateThread(function()
        --@ The end or the window may have come before this thread
        if mine ~= craft or craft.over == craft.round or craft.bar or Window.shown() and Window.shows(craft.entry) then
            return
        end
        local bar = {}
        craft.bar = bar
        local text = wordsOf(craft.method, "crafting"):format(labelOf(craft.recipe, craft.method), craft.round, craft.count)
        local done = RavenHooks.ask("Progress", true, text, left)
        if craft.bar ~= bar then
            return
        end
        craft.bar = nil
        if done == false and mine == craft then
            stop()
        end
    end)
end

Window.craft = function(recipe, options)
    return start(recipe, options)
end
Window.stop = stop
Window.closed = function(entry)
    if mine then
        showBar(mine)
    end
    if entry.people then
        TriggerServerEvent("raven_crafting:close")
    end
    RavenHooks.run("Closed", entry.name)
end
Window.expired = function(why)
    tell(why == "time" and "time_closed" or "idle_closed", "info")
end

--@ The player waited in line for a table with people, and a place is free now
RegisterNetEvent("raven_crafting:turn", function(tableIndex, pointIndex)
    local entry = book.tables[tableIndex]
    local point = RavenPoints.active()
    if not entry then
        return
    end
    tell("your_turn", "success", entry.label)
    if entry.queue.open and point and point.key == entry.name and point.index == pointIndex then
        ask(point)
    end
end)

--@ Others wait and nothing happened here for too long, or the time of the table is over
RegisterNetEvent("raven_crafting:late", function(tableIndex, over)
    if Window.entry() == book.tables[tableIndex] and Window.close() then
        tell(over and "time_closed" or "others_wait", "info")
    end
end)

RegisterNetEvent("raven_crafting:round", function(round)
    local craft = mine
    if not craft then
        return
    end
    craft.round = round
    craft.since = GetGameTimer()
    closeBar(craft)
    --@ A game has a pose of its own and ends ours
    if craft.method.game then
        craft.act.stop()
        craft.act = RavenAct.start(craft.method.act or {}, -1)
    end
    craft.spot.ped = PlayerPedId()
    craft.work.stop()
    Effects.play(craft.method.effects.start, craft.spot)
    craft.work = Effects.play(craft.method.effects.work, craft.spot, true)
    Window.round(craft.entry, round)
    showBar(craft)
end)

local function speaks(craft)
    return Window.speaks() and Window.shows(craft.entry)
end

local function report(craft, outcome)
    local code = outcome == "success" and "crafted" or outcome
    local text = wordsOf(craft.method, code):format(labelOf(craft.recipe, craft.method))
    --@ Without an item in the bag nothing else tells the player that it worked
    local gives = craft.method.gives[1]
    Config.Hooks.Notify(text, Rules.WON[outcome] and "success" or "error", code == "crafted" and (not gives or gives.kind == "custom") and "sent" or code)
end

--@ points of the guarantee, limits = { { counter, used, seconds left }, ... }
RegisterNetEvent("raven_crafting:made", function(place, points, limits)
    local craft, outcome = mine, Rules.OUTCOMES[place]
    if not craft or not outcome then
        return
    end
    craft.over, craft.outcome = craft.round, outcome
    local count = Rules.WON[outcome] and "made" or "failed"
    craft[count] = craft[count] + 1
    closeBar(craft)
    craft.work.stop()
    Effects.play(craft.method.effects[outcome], craft.spot)
    Window.made(craft.entry, outcome, points, limits)
    if not speaks(craft) then
        report(craft, outcome)
    end
    RavenHooks.run("Crafted", craftOf(craft), outcome)
end)

RegisterNetEvent("raven_crafting:ended", function(made, failed)
    local craft = mine
    if not craft then
        return
    end
    mine = nil
    craft.act.stop()
    craft.work.stop()
    closeBar(craft)
    if made + failed < craft.count then
        Effects.play(craft.method.effects.stop, craft.spot)
    end
    local spoke = speaks(craft)
    if not spoke or Window.leaves(craft.entry, made) then
        if made + failed > 1 then
            Config.Hooks.Notify(L.done:format(made, made + failed), made > 0 and "success" or "error", "done")
        elseif spoke and craft.outcome then
            report(craft, craft.outcome)
        end
    end
    Window.ended(craft.entry, made, failed)
    RavenHooks.run("Stopped", craftOf(craft), made, failed)
end)

--@ The answer of the server about a craft that ran comes when nobody waits for it any more
RegisterNetEvent(Config.EventRoute.playerLogout or "esx:onPlayerLogout", function()
    local craft = mine
    job, mine, here = nil, nil, nil
    if craft then
        craft.act.stop()
        craft.work.stop()
        closeBar(craft)
        RavenHooks.run("Stopped", craftOf(craft), craft.made, craft.failed)
    end
    Window.close()
    RavenPoints.clear()
    roaming, placed = {}, {}
end)

RegisterNetEvent("raven_crafting:customs", function(tableIndex, counts)
    local entry = book.tables[tableIndex]
    if entry then
        Window.customs(entry, counts)
    end
end)

--@ What is left in the vault of the last craft
RegisterNetEvent("raven_crafting:stored", function(place, counts)
    Window.stored(place, counts)
end)

local function endTheirs(playerId, run)
    if theirs[playerId] and (not run or theirs[playerId] == run) then
        theirs[playerId].stop()
        theirs[playerId] = nil
    end
end

--@ Somebody close by crafts. moment is 0 when a craft starts, the number of the outcome when it is over, one more when it was
--@ stopped. duration only comes when it is not the one of the config
RegisterNetEvent("raven_crafting:nearby", function(playerId, tableIndex, pointIndex, recipeIndex, methodIndex, moment, duration)
    local entry = book.tables[tableIndex]
    local recipe = entry and entry.recipes[recipeIndex]
    local method = recipe and recipe.methods[methodIndex]
    local player = GetPlayerFromServerId(playerId)
    endTheirs(playerId)
    if not method or player == -1 then
        return
    end
    local spot = { ped = GetPlayerPed(player), point = placed[tableIndex] and placed[tableIndex][pointIndex] }
    if moment ~= 0 then
        Effects.play(method.effects[Rules.OUTCOMES[moment] or "stop"], spot)
        return
    end
    Effects.play(method.effects.start, spot)
    if Rules.seen(method.effects.work) then
        local run = Effects.play(method.effects.work, spot, true)
        theirs[playerId] = run
        CreateThread(function()
            Wait((duration or method.duration) + LATE_MS)
            endTheirs(playerId, run)
        end)
    end
end)

if Config.Command then
    RegisterCommand(Config.Command, function(_, args)
        if mine then
            return stop()
        end
        local point = RavenPoints.active()
        if args[1] then
            start(args[1], { count = args[2], vault = math.tointeger(tonumber(args[3])) })
        elseif point then
            ask(point)
        else
            tell("no_table", "error")
        end
    end, false)
end

--@ Crafts at the table the player stands at
exports("craft", start)
exports("stop", stop)

--@ { table, recipe, method, count, round } while the player crafts, nil otherwise
exports("getCraft", function()
    return mine and craftOf(mine) or nil
end)

--@ Opens the table the player stands at, like the key does
---@return boolean asked The server has to say yes as well
exports("open", function()
    local point = RavenPoints.active()
    return point ~= nil and ask(point)
end)

--@ Closes the window, a craft that runs goes on
---@return boolean closed
exports("close", function()
    return Window.close()
end)

--@ The name of the table whose window is open, nil otherwise
exports("getOpen", function()
    local entry = Window.entry()
    return entry and entry.name or nil
end)

--@ true takes the key of the tables away while the player is handcuffed or in a game of yours. It comes back when every
--@ script that took it gave it back or stopped
exports("block", function(value)
    blocked[GetInvokingResource() or GetCurrentResourceName()] = value == true or nil
    if next(blocked) then
        Window.close()
    end
end)

--@ This event also comes for the resource itself, the one for clients comes too late to give the player back
AddEventHandler("onResourceStop", function(name)
    blocked[name] = nil
    if name ~= GetCurrentResourceName() then
        return
    end
    if mine then
        mine.act.stop()
        mine.work.stop()
        mine = nil
    end
    for playerId in pairs(theirs) do
        endTheirs(playerId)
    end
    Effects.clear()
end)
