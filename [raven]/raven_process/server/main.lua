local Rules, Gate, Work, Oven, Trade, Ledger = ProcessRules, ProcessGate, ProcessWork, ProcessOven, ProcessTrade, ProcessLedger
local book = ProcessBook.new(Config)
local RESOURCE <const> = GetCurrentResourceName()
local INDEX_MOST <const> = 100000

--@ Recipes that name something the server does not have
local off = {}

Ledger.on = book.on.output

local function warn(text)
    Console.warning("config", "%s", text)
end

--@ Every item and account of the config has to be there. Runs again when the items change
local function verify()
    local items = Config.FrameworkItems() or {}
    Trade.items(items)
    local told = {}
    off = {}
    for _, place in ipairs(book.places) do
        for _, recipe in ipairs(place.recipes) do
            local names = {}
            for _, list in ipairs({ recipe.takes, recipe.outs }) do
                for _, thing in ipairs(list) do
                    names[#names + 1] = thing
                end
            end
            for _, list in ipairs({ recipe.tools, recipe.boosts, { recipe.fuel } }) do
                for _, thing in ipairs(list) do
                    names[#names + 1] = { kind = "item", name = thing.name }
                end
            end
            for _, thing in ipairs(names) do
                local known = thing.kind == "account" and Config.FrameworkAccount(thing.name) or thing.kind == "item" and items[thing.name] ~= nil
                if not known then
                    off[recipe] = true
                    local key = place.name .. thing.name
                    if not told[key] then
                        told[key] = true
                        warn(("%s: there is no %s %s, %s is off"):format(ProcessBook.title(place), thing.kind, thing.name, recipe.name))
                    end
                end
            end
        end
    end
end

local function placeOf(place, point)
    place = book.places[Rules.number(place, 1, INDEX_MOST)]
    point = place and place.points[Rules.number(point, 1, INDEX_MOST)]
    return point and place or nil, point
end

--@ The game of a player can only send numbers that are in the config. Everything else was made by hand
local function odd(playerId, name)
    Config.FrameworkFlag(playerId, ("sent %s with values the game never sends"):format(name))
end

--@ A job can change on the way here, so a recipe that is not theirs to choose is refused and nothing more
local function mayChoose(playerId, place, recipe)
    if book.on.arrows then
        return true
    end
    local player = Config.FrameworkPlayer(playerId)
    for _, other in ipairs(player and ProcessBook.choices(book.on, place, player.job, player.grade) or {}) do
        if other == recipe then
            return true
        end
    end
    return false
end

local function answer(playerId, ok, why, ...)
    if not ok and why and why ~= "busy" then
        Config.FrameworkNotify(playerId, why, "error", ...)
    end
    return ok
end

local function start(playerId, place, point, recipe, rounds)
    if off[recipe] then
        return false, "unavailable"
    end
    return Work.start(playerId, place, point, recipe, rounds)
end

local function fill(playerId, place, point, slot, recipe, rounds)
    if off[recipe] then
        return false, "unavailable"
    end
    return Oven.fill(playerId, place, point, slot, recipe, rounds)
end

Config.FrameworkEvent("raven_process:start", function(playerId, placeIndex, pointIndex, recipeIndex, rounds)
    local place, point = placeOf(placeIndex, pointIndex)
    local recipe = place and place.recipes[Rules.number(recipeIndex, 1, INDEX_MOST)]
    rounds = recipe and Rules.number(rounds, 1, recipe.most)
    if not rounds or place.way == "furnace" then
        return odd(playerId, "start")
    end
    Gate.faraway(playerId, place, point)
    local ok, why, a, b = false, "no_access", nil, nil
    if mayChoose(playerId, place, recipe) then
        ok, why, a, b = start(playerId, place, point, recipe, rounds)
    end
    if not ok then
        TriggerClientEvent("raven_process:refused", playerId)
    end
    answer(playerId, ok, why, a, b)
end)

Config.FrameworkEvent("raven_process:stop", function(playerId)
    if book.on.stop then
        Work.stop(playerId)
    end
end)

Config.FrameworkEvent("raven_process:next", function(playerId)
    local ok, why, place, points = Work.next(playerId)
    if points then
        Gate.faraway(playerId, place, table.unpack(points))
    end
    answer(playerId, ok, why)
end)

Config.FrameworkEvent("raven_process:open", function(playerId, placeIndex, pointIndex)
    local place, point = placeOf(placeIndex, pointIndex)
    if not place or place.way ~= "furnace" then
        return odd(playerId, "open")
    end
    Gate.faraway(playerId, place, point)
    answer(playerId, Oven.open(playerId, place, point))
end)

--@ An answer always comes, the button of the window waits for it
local function done(playerId, slot, ok, ...)
    TriggerClientEvent("raven_process:answered", playerId, slot)
    answer(playerId, ok, ...)
end

Config.FrameworkEvent("raven_process:fill", function(playerId, placeIndex, pointIndex, slot, recipeIndex, rounds)
    local place, point = placeOf(placeIndex, pointIndex)
    local recipe = place and place.recipes[Rules.number(recipeIndex, 1, INDEX_MOST)]
    slot = place and place.furnaces and Rules.number(slot, 1, place.furnaces)
    rounds = recipe and Rules.number(rounds, 1, recipe.most)
    if not slot or not rounds then
        return odd(playerId, "fill")
    end
    Gate.faraway(playerId, place, point)
    if not mayChoose(playerId, place, recipe) then
        return done(playerId, slot, false, "no_access")
    end
    done(playerId, slot, fill(playerId, place, point, slot, recipe, rounds))
end)

local function take(name, stop)
    Config.FrameworkEvent("raven_process:" .. name, function(playerId, placeIndex, pointIndex, slot)
        local place, point = placeOf(placeIndex, pointIndex)
        --@ A furnace the config has not any more can still be emptied
        slot = place and place.way == "furnace" and Rules.number(slot, 1, ProcessBook.FURNACES_MOST)
        if not slot or stop and not book.on.stop then
            return odd(playerId, name)
        end
        Gate.faraway(playerId, place, point)
        done(playerId, slot, Oven.empty(playerId, place, point, slot, stop))
    end)
end

take("take", false)
take("empty", true)

local function gone(playerId)
    Work.drop(playerId)
    Ledger.flush(playerId)
end

AddEventHandler(Config.EventRoute.playerDropped, gone)
AddEventHandler("playerDropped", function()
    gone(source)
end)

AddEventHandler("onResourceStop", function(name)
    if name == Work.gameResource then
        Work.gamesGone()
    elseif name == RESOURCE then
        Work.stopAll()
        Ledger.flushAll()
    end
end)

for _, event in ipairs(Config.EventRoute.itemsChanged) do
    AddEventHandler(event, function()
        SetTimeout(500, verify)
    end)
end

CreateThread(function()
    for _, problem in ipairs(book.problems) do
        warn(problem)
    end
    while not Config.FrameworkReady() do
        Wait(500)
    end
    verify()
    Console.loaded(#book.places, "places")
end)

local function hasFurnaces()
    for _, place in ipairs(book.places) do
        if place.way == "furnace" then
            return true
        end
    end
    return false
end

--@ Goods in a furnace nobody can open any more stay in the table until the place is back
local function forgotten()
    for _, row in ipairs(Config.DatabasePlaces()) do
        local place = book.place(row.place)
        if not place or place.way ~= "furnace" then
            Console.warning("furnaces", "%s filled furnaces are at %s, which is no furnace in the config any more. They wait until it is one again", tostring(row.count), row.place)
        end
    end
end

Config.DatabaseReady(function()
    local used = hasFurnaces()
    local ok, problem = pcall(function()
        if used then
            Config.DatabaseCreate()
            local from = Config.DatabaseLast()
            forgotten()
            Oven.start(from)
        elseif Config.DatabaseThere() then
            forgotten()
        end
    end)
    if not ok and used then
        Console.error("furnaces", "the furnaces stay closed, the table can not be read: %s", tostring(problem))
    end
end)

--@ For other scripts. The player still has to stand there, and everything is checked as if they had pressed the key

local function find(playerId, placeName, recipeName)
    playerId = math.tointeger(tonumber(playerId))
    local place = book.place(placeName)
    if not playerId or not place then
        return nil
    end
    local best, near
    for _, point in ipairs(place.points) do
        local gap = ProcessGate.gap(playerId, point)
        if gap and (not near or gap < near) then
            best, near = point, gap
        end
    end
    return best and playerId, place, best, recipeName == nil and place.recipes[1] or place.byName[recipeName]
end

---@param rounds integer|nil as many as possible without it
---@return boolean started, string|nil why a key of config.locale.lua
exports("start", function(playerId, placeName, recipeName, rounds)
    local id, place, point, recipe = find(playerId, placeName, recipeName)
    if not id or not recipe or place.way == "furnace" then
        return false, "refused"
    end
    local ok, why = start(id, place, point, recipe, RavenThings.whole(rounds or recipe.most, 1, recipe.most) or recipe.most)
    return ok, why
end)

---@return boolean started
exports("next", function(playerId)
    local ok, why = Work.next(math.tointeger(tonumber(playerId)))
    return ok, why
end)

---@return boolean stopped false when they did not work
exports("stop", function(playerId)
    return Work.stop(math.tointeger(tonumber(playerId)))
end)

---@return table|nil { place, recipe, way, rounds, done, station }
exports("getWork", function(playerId)
    return Work.of(math.tointeger(tonumber(playerId)))
end)

---@return table|nil { { slot, recipe, rounds, taken, ready, seconds }, ... }, waits for the database
exports("getFurnaces", function(playerId, placeName)
    local place = book.place(placeName)
    return place and place.way == "furnace" and Oven.list(math.tointeger(tonumber(playerId)), place) or nil
end)

---@return boolean filled, string|nil why
exports("fill", function(playerId, placeName, slot, recipeName, rounds)
    local id, place, point, recipe = find(playerId, placeName, recipeName)
    slot = place and place.furnaces and Rules.number(slot, 1, place.furnaces)
    if not id or not recipe or not slot then
        return false, "refused"
    end
    local ok, why = fill(id, place, point, slot, recipe, RavenThings.whole(rounds or recipe.most, 1, recipe.most) or recipe.most)
    return ok, why
end)

---@param stop boolean|nil true also takes out what is not done yet
---@return boolean taken, string|nil why
exports("take", function(playerId, placeName, slot, stop)
    local id, place, point = find(playerId, placeName)
    slot = place and place.way == "furnace" and Rules.number(slot, 1, ProcessBook.FURNACES_MOST)
    if not id or not slot then
        return false, "refused"
    end
    local ok, why = Oven.empty(id, place, point, slot, stop == true)
    return ok, why
end)

--@ How many things somebody made in the last hour
---@param player integer|string a server id or an identifier
---@return integer
exports("getOutput", function(player)
    local known = type(player) == "number" and Config.FrameworkPlayer(player)
    return Ledger.made(known and known.identifier or tostring(player))
end)

---@return table[] { { name, label, way, recipes = { name, ... }, working }, ... }
exports("getPlaces", function()
    local out = {}
    for i, place in ipairs(book.places) do
        local names = {}
        for j, recipe in ipairs(place.recipes) do
            names[j] = recipe.name
        end
        out[i] = { name = place.name, label = place.label, way = place.way, recipes = names, working = Work.at(place) }
    end
    return out
end)
