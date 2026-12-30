local Rules, Effects, View, Hearth = ProcessRules, RavenEffects, ProcessView, ProcessHearth
local L = Config.Locale
local book = ProcessBook.new(Config)
local notice = RavenNotice.new(L, Config.FrameworkLabel)

--@ ms the panel stays after the work is over, and after the last piece that was made by hand
local STAY <const> = 1400
local STAY_HAND <const> = 9000
--@ ms a press waits for its answer
local PATIENCE <const> = 1500
--@ Metres past the point until the work of somebody else is not shown any more
local SIGHT <const> = 6.0
local START <const>, ROUND <const>, LUCKY <const>, STOP <const> = 1, 2, 3, 4

local job = nil
local blocked = {}
--@ The work that runs: { place, point, recipe, station, rounds, done, before, duration, made, act, spot, run, waiting }
local mine = nil
--@ What was made by hand while the player stays: { place, recipe, done, made }
local stay = nil
local asking = 0
--@ { [place index] = { [station or 0] = { [point index] = point } } }
local placed = {}
--@ The recipe the player chose at every place
local chosen = {}
--@ Work of players close by: { [player id] = { run, point } }
local theirs, watching = {}, false

RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
RavenPoints.entered = Config.Hooks.EnteredPoint
RavenPoints.exited = Config.Hooks.ExitedPoint
RavenPoints.spawned = function(...)
    RavenHooks.run("PropSpawned", ...)
end
RavenPoints.removed = function(...)
    RavenHooks.run("PropRemoved", ...)
end

--@ why is a key of config.locale.lua or a text from a hook
local function tell(why, kind, ...)
    if L[why] then
        Config.Hooks.Notify(select("#", ...) > 0 and L[why]:format(...) or L[why], kind, why)
    elseif why then
        Config.Hooks.Notify(why, kind)
    end
end

RegisterNetEvent("raven_process:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

local function describe(work)
    return { place = work.place.name, recipe = work.recipe.name, way = work.place.way, rounds = work.rounds, done = work.done, station = work.station }
end

local function fits(entry)
    return Rules.jobOk(entry.jobs, job and job.name, job and job.grade)
end

local function recipesOf(place)
    return ProcessBook.choices(book.on, place, job and job.name, job and job.grade)
end

---@return table|nil recipe, table[] rates everything that is the same with another rate, boolean others whether something else is made here
local function chosenOf(place)
    local list = recipesOf(place)
    local now = list[1]
    for _, recipe in ipairs(list) do
        now = recipe == chosen[place.name] and recipe or now
    end
    local rates = {}
    for _, recipe in ipairs(list) do
        if recipe.product == now.product then
            rates[#rates + 1] = recipe
        end
    end
    return now, rates, #rates < #list
end

--@ The panel takes the place of the text at the point
local function offers(place)
    return book.on.hud and book.on.offer and place.way ~= "furnace"
end

local function textOf(place, station)
    if station > 1 then
        local work = mine and mine.place == place and mine.waiting and mine.station + 1 == station and mine or nil
        return work and not book.on.hud and L.press_station:format(View.key("use"), place.stations[station].text or place.stations[station].label) or nil
    end
    if mine and mine.place == place or stay and stay.place == place and book.on.hud or offers(place) then
        return nil
    end
    if place.way == "furnace" then
        return L.press_furnace:format(View.key("use"), place.text or place.label)
    end
    local recipe, rates, others = chosenOf(place)
    if not recipe then
        return nil
    end
    local text = place.text or View.recipeLabel(recipe)
    if #rates > 1 then
        text = L.press_rate:format(text, View.rateLabel(recipe), View.key("less"), View.key("more"))
    end
    if others then
        return L.press_choose:format(View.key("use"), text, View.key("before"), View.key("after"))
    end
    return L.press_work:format(View.key("use"), text)
end

--@ Shows the panel to who could begin to work now, and takes it away from everybody else
local function propose()
    if mine or stay then
        return
    end
    local point = RavenPoints.active()
    local place = point and point.station < 2 and not next(blocked) and offers(point.place) and point.place
    local recipe, rates, others
    if place then
        recipe, rates, others = chosenOf(place)
    end
    if recipe then
        View.offer(place, recipe, rates, others)
    else
        View.hide()
    end
end

--@ The stations after the first one are only there for who has to go to them
local function refresh(place)
    for station, points in pairs(placed[place.index] or {}) do
        for _, point in ipairs(points) do
            point.hidden = station > 1 and not (mine and mine.place == place and (mine.station == station or mine.waiting and mine.station + 1 == station))
            local text = textOf(place, station)
            if point.text ~= text then
                RavenPoints.retext(point, text)
            end
        end
    end
end

local function leaveStay()
    if stay then
        local place = stay.place
        stay = nil
        refresh(place)
        propose()
    end
end

local function look(value)
    if type(value) ~= "table" then
        return nil
    end
    local out = {}
    for key, entry in pairs(value) do
        out[key] = entry
    end
    return out
end

--@ The heading of a point turns its prop and ped
local function standing(raw, point)
    local out = look(raw)
    if not out or not out.model then
        return nil
    end
    out.heading = point.heading or out.heading
    out.animation = out.animation or out.scenario and { scenario = out.scenario } or nil
    return out
end

local function add(place, station, entry, point)
    local marker = entry.marker
    if marker == nil then
        marker = place.marker
    end
    if marker == nil then
        marker = Config.Marker
    end
    local blip = station < 2 and look(place.blip) or nil
    if blip then
        blip.enable, blip.name = blip.enable ~= false, blip.name or blip.label or place.label
    end
    return RavenPoints.add({
        key = place.name, index = point.index, coords = point.coords, radius = point.radius, marker = look(marker), blip = blip,
        object = standing(entry.object, point), ped = standing(entry.ped, point), vehicle = false, place = place, station = station, hidden = station > 1,
        text = textOf(place, station),
        --@ Somebody who may not make anything here any more can still have goods in a furnace
        canSee = function()
            return fits(place) and (place.way == "furnace" or chosenOf(place) ~= nil)
        end,
        onEnter = propose,
        onExit = function()
            if stay and stay.place == place and not mine then
                leaveStay()
            end
            propose()
            if Hearth.place() == place then
                Hearth.close()
            end
        end,
    })
end

local function build()
    RavenPoints.clear()
    placed = {}
    for _, place in ipairs(book.places) do
        placed[place.index] = {}
        for station, entry in ipairs(place.stations or { place }) do
            local points = {}
            for i, point in ipairs(entry.points) do
                points[i] = add(place, station, entry, point)
            end
            placed[place.index][station] = points
        end
    end
    RavenPoints.refreshBlips()
end

local function pointOf(place, station, index)
    local list = placed[place.index]
    list = list and list[station or 1]
    return list and list[index]
end

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    job = Config.FrameworkJob(data and data.job)
    View.reset()
    build()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(new)
    job = Config.FrameworkJob(new)
    for _, place in ipairs(book.places) do
        refresh(place)
    end
    RavenPoints.refreshBlips()
    propose()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        job = Config.FrameworkJob()
        build()
    end
end)

Hearth.recipes = recipesOf
Hearth.chosen = chosenOf
Hearth.choose = function(place, recipe)
    if recipe and fits(recipe) then
        chosen[place.name] = recipe
    end
end

local function free()
    return not next(blocked) and not Hearth.place() and GetGameTimer() >= asking
end

---@param recipe table|nil only furnaces open without one
---@return boolean sent The server answers with the work or a message
local function start(place, point, recipe, rounds)
    if mine or not free() then
        return false
    end
    local allowed, why = RavenHooks.allow("CanWork", { place = place.name, recipe = recipe and recipe.name, way = place.way })
    if not allowed then
        tell(why, "error")
        return false
    end
    if place.way == "furnace" then
        asking = GetGameTimer() + PATIENCE
        TriggerServerEvent("raven_process:open", place.index, point.index)
        return true
    end
    local code, name, count = Rules.missing(recipe, 1, View.count)
    if code == "missing" then
        tell(code, "error", count, View.label({ name = name }))
        return false
    elseif code then
        tell(code, "error", View.label({ name = name }))
        return false
    end
    asking = GetGameTimer() + PATIENCE
    TriggerServerEvent("raven_process:start", place.index, point.index, recipe.index, math.max(1, View.afford(recipe, rounds)))
    return true
end

local function proceed()
    local point = RavenPoints.active()
    if not mine or not mine.waiting or not free() or not point or point.place ~= mine.place or point.station ~= mine.station + 1 then
        return false
    end
    asking = GetGameTimer() + PATIENCE
    TriggerServerEvent("raven_process:next")
    return true
end

local function use(point)
    if mine then
        return proceed()
    end
    local recipe = point.station < 2 and chosenOf(point.place) or nil
    return (recipe ~= nil or point.place.way == "furnace") and start(point.place, point, recipe)
end

local function stop()
    if not mine or not book.on.stop then
        return false
    end
    TriggerServerEvent("raven_process:stop")
    return true
end

local function step(list, now, way)
    for i, entry in ipairs(list) do
        if entry == now then
            return list[(i - 1 + way) % #list + 1]
        end
    end
end

local function mayTurn(point)
    return not mine and free() and point.station < 2 and point.place.way ~= "furnace"
end

local function choose(place, recipe)
    if not recipe or recipe == chosenOf(place) then
        return
    end
    chosen[place.name] = recipe
    if stay then
        return leaveStay()
    end
    refresh(place)
    propose()
end

--@ Another thing to make, with the same rate when it has it
local function turn(point, way)
    if not mayTurn(point) then
        return
    end
    local now = chosenOf(point.place)
    local products, by = {}, {}
    for _, recipe in ipairs(recipesOf(point.place)) do
        local list = by[recipe.product]
        if not list then
            list = {}
            by[recipe.product], products[#products + 1] = list, list
        end
        list[#list + 1] = recipe
    end
    local list = now and step(products, by[now.product], way)
    local best = list and list[1]
    for _, recipe in ipairs(list or {}) do
        best = recipe.rate == now.rate and recipe or best
    end
    choose(point.place, best)
end

local function rate(point, way)
    if mayTurn(point) then
        local now, rates = chosenOf(point.place)
        choose(point.place, now and step(rates, now, way))
    end
end

RavenPoints.input(Config.Keys.use.command, L.key_use, Config.Keys.use.key, use)
if book.on.stop then
    RegisterCommand(Config.Keys.stop.command, stop, false)
    RegisterKeyMapping(Config.Keys.stop.command, L.key_stop, "keyboard", Config.Keys.stop.key)
end
if book.on.arrows then
    RavenPoints.input(Config.Keys.before.command, L.key_before, Config.Keys.before.key, function(point)
        turn(point, -1)
    end)
    RavenPoints.input(Config.Keys.after.command, L.key_after, Config.Keys.after.key, function(point)
        turn(point, 1)
    end)
end
if book.on.rates then
    RavenPoints.input(Config.Keys.less.command, L.key_less, Config.Keys.less.key, function(point)
        rate(point, -1)
    end)
    RavenPoints.input(Config.Keys.more.command, L.key_more, Config.Keys.more.key, function(point)
        rate(point, 1)
    end)
end

--@ The player looks at the prop or ped of the place while they work on it
local function lookAt(point)
    local entity = point and (point.object_entity or point.ped_entity)
    if entity and DoesEntityExist(entity) then
        local me = PlayerPedId()
        local gap = GetEntityCoords(entity) - GetEntityCoords(me)
        SetEntityHeading(me, GetHeadingFromVector_2d(gap.x, gap.y))
    end
end

local function effectsOf(place, recipe, station)
    local entry = place.stations and place.stations[station]
    return entry and entry.effects or recipe.effects
end

--@ The pose and what goes on, for the point or station the player works at now
local function pose(work, point)
    local station = work.station and work.place.stations[work.station]
    local act = station and station.act or work.recipe.act or {}
    if act.face ~= false then
        lookAt(point)
    end
    local effects = effectsOf(work.place, work.recipe, work.station)
    work.act = RavenAct.start(act, -1)
    work.spot = { ped = PlayerPedId(), point = point, own = true }
    Effects.play(effects.start, work.spot)
    work.run = Effects.play(effects.work, work.spot, true)
end

local function rest(work)
    if work.act then
        work.act.stop()
        work.run.stop()
        work.act, work.run = nil, nil
    end
end

RegisterNetEvent("raven_process:refused", function()
    asking = 0
end)

RegisterNetEvent("raven_process:started", function(placeIndex, pointIndex, recipeIndex, rounds, duration)
    local place = book.places[placeIndex]
    local recipe = place and place.recipes[recipeIndex]
    if not recipe then
        return
    end
    asking = 0
    if mine then
        rest(mine)
    end
    local same = stay and stay.place == place and stay.recipe == recipe and stay or nil
    local made = same and same.made or {}
    for i = 1, #recipe.outs do
        made[i] = made[i] or 0
    end
    stay = nil
    mine = {
        place = place, recipe = recipe, rounds = rounds, done = 0, before = same and same.done or 0, duration = duration, made = made, station = place.way == "chain" and 1 or nil,
    }
    pose(mine, pointOf(place, mine.station, pointIndex))
    refresh(place)
    if book.on.hud then
        View.work({ place = place, recipe = recipe, rounds = rounds, done = mine.before, duration = duration, made = made })
    end
    RavenHooks.run("WorkStarted", describe(mine))
end)

RegisterNetEvent("raven_process:round", function(done, duration, counts, lucky)
    local work = mine
    if not work then
        return
    end
    work.done = done
    local things = {}
    for i, give in ipairs(work.recipe.outs) do
        local count = counts[i] or 0
        work.made[i] = work.made[i] + count
        if count > 0 then
            things[#things + 1] = { kind = give.kind, name = give.name, count = count }
        end
    end
    local effects = effectsOf(work.place, work.recipe)
    Effects.play(lucky and effects.lucky or effects.round, work.spot)
    if book.on.hud then
        View.send("round", { done = work.before + done, duration = duration, made = work.made, lucky = lucky == true })
    end
    RavenHooks.run("RoundDone", describe(work), things, lucky == true)
end)

--@ This station is done, the next one waits
RegisterNetEvent("raven_process:station", function(index, stars)
    local work = mine
    if not work then
        return
    end
    Effects.play(effectsOf(work.place, work.recipe, index).round, work.spot)
    if book.on.hud then
        View.send("station", { index = index, stars = stars })
    end
    if index < #work.place.stations then
        rest(work)
        work.waiting = true
        refresh(work.place)
    end
end)

RegisterNetEvent("raven_process:next", function(index, pointIndex, duration)
    local work = mine
    if not work then
        return
    end
    asking = 0
    work.station, work.waiting = index, nil
    pose(work, pointOf(work.place, index, pointIndex))
    refresh(work.place)
    if book.on.hud then
        View.send("next", { index = index, duration = duration })
    end
end)

RegisterNetEvent("raven_process:ended", function(done, counts)
    local work = mine
    if not work then
        return
    end
    mine = nil
    rest(work)
    Effects.play(effectsOf(work.place, work.recipe, work.station).stop, work.spot)
    work.done = done
    --@ Everything of a batch and a chain comes with this, the other ways told it round by round
    if work.place.way == "batch" or work.place.way == "chain" then
        work.made = counts
    end
    if book.on.hud then
        stay = { place = work.place, recipe = work.recipe, done = work.before + done, made = work.made }
        View.send("ended", { done = stay.done, made = work.made })
        local own = stay
        SetTimeout(work.place.way == "hand" and done > 0 and STAY_HAND or STAY, function()
            if stay == own then
                leaveStay()
            end
        end)
    end
    refresh(work.place)
    RavenHooks.run("WorkStopped", describe(work))
end)

RegisterNetEvent("raven_process:furnaces", function(placeIndex, pointIndex, rows)
    local place, point = book.places[placeIndex], RavenPoints.active()
    asking = 0
    if place and #rows == 0 and not chosenOf(place) then
        if Hearth.place() ~= place then
            return tell("no_access", "error")
        end
        Hearth.close()
    elseif place then
        --@ The player may have walked on before the server answered
        Hearth.show(place, pointIndex, rows, not next(blocked) and not mine and point ~= nil and point.place == place)
    end
end)

RegisterNetEvent("raven_process:answered", function(slot)
    View.send("ovenAnswered", { slot = slot })
end)

local function endTheirs(playerId)
    if theirs[playerId] then
        theirs[playerId].run.stop()
        theirs[playerId] = nil
    end
end

--@ The next character starts with nothing of this one
RegisterNetEvent(Config.EventRoute.playerLogout, function()
    if mine then
        rest(mine)
    end
    mine, stay, job, asking = nil, nil, nil, 0
    chosen, placed = {}, {}
    for playerId in pairs(theirs) do
        endTheirs(playerId)
    end
    Hearth.close()
    RavenPoints.clear()
    View.reset()
end)

--@ Only runs while somebody close by works. The end of their work does not reach who walked away in the meantime
local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        while next(theirs) do
            Wait(1000)
            for playerId, entry in pairs(theirs) do
                local player = GetPlayerFromServerId(playerId)
                if player == -1 or #(GetEntityCoords(GetPlayerPed(player)) - entry.point.coords) > entry.point.radius + SIGHT then
                    endTheirs(playerId)
                end
            end
        end
        watching = false
    end)
end

RegisterNetEvent("raven_process:nearby", function(playerId, placeIndex, pointIndex, recipeIndex, station, moment)
    local place = book.places[placeIndex]
    local recipe = place and place.recipes[recipeIndex]
    local point = recipe and pointOf(place, math.max(1, station), pointIndex)
    local player = GetPlayerFromServerId(playerId)
    if moment == START or moment == STOP or player == -1 then
        endTheirs(playerId)
    end
    if not point or player == -1 or not book.on.effects then
        return
    end
    local effects, spot = effectsOf(place, recipe, station), { ped = GetPlayerPed(player), point = point }
    if moment == START then
        Effects.play(effects.start, spot)
        if RavenThings.seen(effects.work) then
            theirs[playerId] = { run = Effects.play(effects.work, spot, true), point = point }
            watch()
        end
    else
        Effects.play(moment == ROUND and effects.round or moment == LUCKY and effects.lucky or effects.stop, spot)
    end
end)

--@ Works at the point the player stands at. Without a recipe it is the one they chose
---@return boolean asked The server has to say yes as well
exports("start", function(recipeName, rounds)
    local point = RavenPoints.active()
    local recipe = point and point.station < 2 and (recipeName == nil and chosenOf(point.place) or point.place.byName[recipeName])
    return recipe ~= nil and recipe ~= false and start(point.place, point, recipe, RavenThings.whole(rounds, 1, recipe.most)) or false
end)

exports("next", proceed)
exports("stop", stop)

---@return table|nil { place, recipe, way, rounds, done, station }
exports("getWork", function()
    return mine and describe(mine) or nil
end)

--@ Closes the window of the furnaces
exports("close", Hearth.close)

--@ The name of the place whose furnaces are open, nil otherwise
exports("getOpen", function()
    local place = Hearth.place()
    return place and place.name or nil
end)

--@ true takes the keys away, for a game or a scene of yours. They come back when every script that took them gave them back or stopped
exports("block", function(value)
    blocked[GetInvokingResource() or GetCurrentResourceName()] = value == true or nil
    if next(blocked) then
        Hearth.close()
    end
    propose()
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        if blocked[name] then
            blocked[name] = nil
            propose()
        end
        return
    end
    if mine then
        rest(mine)
        mine = nil
    end
    for playerId in pairs(theirs) do
        endTheirs(playerId)
    end
    Hearth.close()
    Effects.clear()
end)
