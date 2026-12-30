ProcessHearth = {}

--@ The window of the furnaces. It shows what the server sent and asks for the rest

local Hearth, View = ProcessHearth, ProcessView

--@ { place, point, recipes } while the window is open
local open = nil

--@ client/main.lua fills these in
Hearth.recipes = function(place)
    return place.recipes
end
Hearth.chosen = function(place)
    return place.recipes[1]
end
Hearth.choose = function(place, recipe) end

--@ The key that closed the window would open the pause menu
local function holdPause()
    CreateThread(function()
        local stop = GetGameTimer() + 350
        while GetGameTimer() < stop do
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            Wait(0)
        end
    end)
end

local function bag()
    local out = {}
    for i, recipe in ipairs(open.recipes) do
        out[i] = { takes = View.counts(recipe.takes), gives = View.counts(recipe.outs), can = View.afford(recipe), time = View.timeOf(open.place, recipe) }
        out[i].fuel = recipe.fuel and View.count("item", recipe.fuel.name) or nil
    end
    return out
end

View.bagChanged = function()
    if open then
        View.send("ovenBag", { bag = bag() })
    end
end

local function describe(recipe)
    return {
        index = recipe.index, product = recipe.product, rate = View.rateLabel(recipe), label = View.recipeLabel(recipe), takes = View.things(recipe.takes),
        gives = View.things(recipe.outs), most = recipe.most,
        fuel = recipe.fuel and { name = recipe.fuel.name, count = recipe.fuel.count, label = View.label(recipe.fuel) } or nil,
    }
end

function Hearth.place()
    return open and open.place or nil
end

function Hearth.close()
    if not open then
        return false
    end
    local place = open.place
    open = nil
    SetNuiFocus(false, false)
    holdPause()
    View.send("ovenClose")
    RavenHooks.run("Closed", place.name)
    return true
end

--@ rows = { { slot, recipe, rounds, taken, duration, seconds since it was filled }, ... }
function Hearth.show(place, point, rows, may)
    if open and open.place == place then
        return View.send("ovenRows", { rows = rows })
    end
    if not may then
        return
    end
    open = { place = place, point = point, recipes = Hearth.recipes(place) }
    --@ A furnace may hold a recipe this player can not choose any more, so all of them are described
    local all, own, chosen = {}, {}, Hearth.chosen(place)
    for i, recipe in ipairs(place.recipes) do
        all[i] = describe(recipe)
    end
    for i, recipe in ipairs(open.recipes) do
        own[i] = recipe.index
    end
    SetNuiFocus(true, true)
    View.send("oven", {
        label = place.label, slots = place.furnaces, recipes = all, own = own, chosen = chosen and chosen.index or 0, rows = rows, bag = bag(),
    })
    RavenHooks.run("Opened", place.name)
end

local function on(name, act)
    RegisterNUICallback(name, function(data, reply)
        reply({ ok = open ~= nil })
        if open and type(data) == "table" then
            act(data)
        end
    end)
end

on("fill", function(data)
    local recipe = open.place.recipes[data.recipe]
    if recipe then
        TriggerServerEvent("raven_process:fill", open.place.index, open.point, data.slot, recipe.index, recipe.most)
    end
end)

on("take", function(data)
    TriggerServerEvent("raven_process:take", open.place.index, open.point, data.slot)
end)

on("empty", function(data)
    TriggerServerEvent("raven_process:empty", open.place.index, open.point, data.slot)
end)

on("choose", function(data)
    Hearth.choose(open.place, open.place.recipes[data.recipe])
end)

on("close", Hearth.close)

return Hearth
