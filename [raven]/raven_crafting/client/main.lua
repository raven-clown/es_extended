local Rules, Effects = CraftRules, CraftEffects
local L = Config.Locale
local book = CraftBook.new(Config)
local notice = RavenNotice.new(L, Config.FrameworkLabel)

local job = nil
local blocked = {}
--@ The table the server let the player use: { entry, point, counters, vaults }
local here = nil
--@ The craft that runs: { entry, recipe, method, count, round, duration, act }
local mine = nil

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

--@ why is a key of config.locale.lua or a text from a hook
local function tell(why, kind, ...)
    if L[why] then
        Config.Hooks.Notify(select("#", ...) > 0 and L[why]:format(...) or L[why], kind, why)
    elseif why then
        Config.Hooks.Notify(why, kind)
    end
end

RegisterNetEvent("raven_crafting:notify", function(...)
    local text, kind, code = notice.read(...)
    Config.Hooks.Notify(text, kind, code)
end)

local function labelOf(recipe, method)
    return recipe.label or method.gives[1].label or Config.FrameworkLabel(method.gives[1].name)
end

local function craftOf(craft)
    return { table = craft.entry.name, recipe = craft.recipe.name, method = craft.method.name, count = craft.count, round = craft.round }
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

local function build()
    RavenPoints.clear()
    for _, entry in ipairs(book.tables) do
        for _, point in ipairs(entry.points) do
            RavenPoints.add({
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
                text = L.press_open:format(entry.label),
                canSee = function()
                    return canSee(entry)
                end,
                onExit = function()
                    here = nil
                end,
            })
        end
    end
    refreshBlips()
end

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

RavenPoints.input(Config.Interact.command, L.open, Config.Interact.key, function(p)
    if mine or next(blocked) then
        return
    end
    local allowed, why = RavenHooks.allow("CanOpen", p.key)
    if not allowed then
        return tell(why, "error")
    end
    TriggerServerEvent("raven_crafting:open", book.table(p.key).index, p.index)
end)

RegisterNetEvent("raven_crafting:opened", function(tableIndex, pointIndex, counters, vaults)
    local entry = book.tables[tableIndex]
    if not entry then
        return
    end
    here = { entry = entry, point = pointIndex, counters = counters, vaults = vaults }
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

RegisterNetEvent("raven_crafting:started", function(tableIndex, recipeIndex, methodIndex, count, duration)
    local entry = book.tables[tableIndex]
    local recipe = entry and entry.recipes[recipeIndex]
    local method = recipe and recipe.methods[methodIndex]
    if not method then
        return
    end
    if mine then
        mine.act.stop()
    end
    mine = {
        entry = entry, recipe = recipe, method = method, count = count, round = 1, duration = duration or method.duration,
        act = RavenAct.start(method.act or {}, -1),
    }
    RavenHooks.run("Started", craftOf(mine))
end)

--@ The server is done with this craft, a bar that is still there is late
local function closeBar(craft)
    if craft.bar then
        craft.bar = nil
        RavenHooks.run("ProgressOver")
    end
end

RegisterNetEvent("raven_crafting:round", function(round)
    local craft = mine
    if not craft then
        return
    end
    craft.round = round
    --@ A game has a pose of its own and ends ours
    if craft.method.game then
        craft.act.stop()
        craft.act = RavenAct.start(craft.method.act or {}, -1)
    end
    Effects.play(craft.method.effects.start, PlayerPedId())
    if not Config.Progress then
        return
    end
    CreateThread(function()
        --@ The end may have come before this thread
        if mine ~= craft or craft.round ~= round or craft.over == round then
            return
        end
        craft.bar = round
        local text = L.crafting:format(labelOf(craft.recipe, craft.method), round, craft.count)
        local done = RavenHooks.ask("Progress", true, text, craft.duration)
        if craft.bar ~= round then
            return
        end
        craft.bar = nil
        if done == false and mine == craft then
            stop()
        end
    end)
end)

RegisterNetEvent("raven_crafting:made", function(place, points)
    local craft, outcome = mine, Rules.OUTCOMES[place]
    if not craft or not outcome then
        return
    end
    craft.over = craft.round
    closeBar(craft)
    Effects.play(craft.method.effects[outcome], PlayerPedId())
    local guarantee = craft.method.guarantee
    if here and guarantee and points then
        local found = false
        for _, row in ipairs(here.counters) do
            if row[1] == guarantee.counter then
                row[2], found = points, true
            end
        end
        if not found then
            here.counters[#here.counters + 1] = { guarantee.counter, points }
        end
    end
    tell(outcome == "success" and "crafted" or outcome, Rules.WON[outcome] and "success" or "error", labelOf(craft.recipe, craft.method))
    RavenHooks.run("Crafted", craftOf(craft), outcome)
end)

RegisterNetEvent("raven_crafting:ended", function(made, failed)
    local craft = mine
    if not craft then
        return
    end
    mine = nil
    craft.act.stop()
    closeBar(craft)
    if made + failed < craft.count then
        Effects.play(craft.method.effects.stop, PlayerPedId())
    end
    if made + failed > 1 then
        tell("done", made > 0 and "success" or "error", made, made + failed)
    end
    RavenHooks.run("Stopped", craftOf(craft), made, failed)
end)

--@ Somebody close by crafts. moment is 0 when a craft starts, the number of the outcome when it is over
RegisterNetEvent("raven_crafting:nearby", function(playerId, tableIndex, recipeIndex, methodIndex, moment)
    local entry = book.tables[tableIndex]
    local recipe = entry and entry.recipes[recipeIndex]
    local method = recipe and recipe.methods[methodIndex]
    local player = GetPlayerFromServerId(playerId)
    if method and player ~= -1 then
        Effects.play(method.effects[moment == 0 and "start" or Rules.OUTCOMES[moment]], GetPlayerPed(player))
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
            TriggerServerEvent("raven_crafting:open", book.table(point.key).index, point.index)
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

--@ true takes the key of the tables away while the player is handcuffed or in a game of yours. It comes back when every
--@ script that took it gave it back or stopped
exports("block", function(value)
    blocked[GetInvokingResource() or GetCurrentResourceName()] = value == true or nil
end)

--@ This event also comes for the resource itself, the one for clients comes too late to give the player back
AddEventHandler("onResourceStop", function(name)
    blocked[name] = nil
    if name == GetCurrentResourceName() and mine then
        mine.act.stop()
        mine = nil
    end
end)
