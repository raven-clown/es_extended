ProcessView = {}

--@ What the page draws. It gets labels, pictures and numbers from here and sends back which button was pressed

local View, Rules = ProcessView, ProcessRules
local L = Config.Locale
local on = ProcessBook.features(Config.Features)
local HELD_MS <const> = 120
local FASTER <const> = tonumber(Config.FasterMost) or 60

local ready, waiting = false, {}
local held, asked = nil, false
--@ The recipe the panel shows right now, and what it was offered with while nobody works
local shown, offered = nil, nil

--@ client/furnace.lua fills this in
View.bagChanged = function() end

local function send(action, data)
    data = data or {}
    data.action = action
    if ready then
        SendNUIMessage(data)
    else
        waiting[#waiting + 1] = data
    end
end

View.send = send

--@ What stands on the key the player really uses
---@param name string a key of Config.Keys
---@return string
function View.key(name)
    local key = Config.Keys[name]
    local text = GetControlInstructionalButton(0, joaat(key.command) | 0x80000000, true)
    return type(text) == "string" and text:match("^t_(.+)$") or key.key
end

RegisterNUICallback("ready", function(_, reply)
    reply({ ok = true })
    ready = true
    SendNUIMessage({ action = "setup", texts = L, images = Config.ImagePath, scale = Config.Scale, stop = on.stop })
    for _, data in ipairs(waiting) do
        SendNUIMessage(data)
    end
    waiting = {}
end)

---@return integer
function View.count(kind, name)
    held = held or Config.FrameworkHeld()
    return math.floor(held[kind .. ":" .. name] or 0)
end

function View.label(thing)
    return thing.label or Config.FrameworkLabel(thing.name)
end

function View.recipeLabel(recipe)
    return recipe.label or View.label(recipe.outs[1])
end

local function range(thing)
    return thing.least == thing.most and ("%d"):format(thing.least) or ("%d-%d"):format(thing.least, thing.most)
end

--@ 3 to 1, or the label of the config
function View.rateLabel(recipe)
    if recipe.rateLabel then
        return recipe.rateLabel
    end
    local counts = {}
    for i, thing in ipairs(recipe.takes) do
        counts[i] = ("%d"):format(thing.count)
    end
    return L.rate:format(table.concat(counts, " + "), range(recipe.outs[1]))
end

--@ One entry for the page. Accounts have no picture, they show their first letter. What comes out also has most when it is not always
--@ the same, open = true when nobody knows whether it comes and chance out of 100 when that may be shown
---@return table[]
function View.things(list)
    local out = {}
    for i, thing in ipairs(list) do
        out[i] = { name = thing.kind == "item" and thing.name or nil, label = View.label(thing), count = thing.count or thing.least }
        if thing.least then
            out[i].most = thing.most ~= thing.least and thing.most or nil
            out[i].maybe = thing.chance < 100 or nil
            out[i].open = (thing.chance < 100 or thing.most ~= thing.least or thing.bonus) and true or nil
            out[i].chance = on.chances and thing.chance < 100 and math.max(0.1, math.floor(thing.chance * 10 + 0.5) / 10) or nil
        end
    end
    return out
end

function View.counts(list)
    local out = {}
    for i, thing in ipairs(list) do
        out[i] = View.count(thing.kind, thing.name)
    end
    return out
end

--@ How many rounds the bag still pays for
function View.afford(recipe, most)
    return Rules.afford(recipe, View.count, most or recipe.most)
end

--@ What is not there for one round, for the page
local function lacks(recipe)
    local out = {}
    for _, thing in ipairs(Rules.lacking(recipe.takes, View.count)) do
        out[#out + 1] = { label = View.label(thing), count = thing.count }
    end
    for _, tool in ipairs(recipe.tools) do
        if #out == 0 and Rules.missing(recipe, 1, View.count) == "missing_tool" and View.count("item", tool.name) < 1 then
            out[1] = { label = View.label(tool), count = 1 }
        end
    end
    return #out > 0 and out or nil
end

--@ A round for this bag. What helpers and levels add is only known once the work begins
function View.timeOf(place, recipe)
    local boost = Rules.boost(recipe, View.count)
    local faster, sum = boost and recipe.boosts[boost].faster or 0, 0
    for _, station in ipairs(place.stations or { {} }) do
        sum = sum + Rules.duration(station.duration or recipe.duration, faster, FASTER)
    end
    return sum
end

--@ The panel before the work: the recipe the player chose, its rates and how many others there are
---@param rates table[] the recipes that are the same with another rate, this one among them
---@param others boolean whether there is something else to make here
function View.offer(place, recipe, rates, others)
    shown, offered = recipe, { place, recipe, rates, others }
    local labels, at = {}, 0
    for i, rate in ipairs(rates) do
        labels[i] = View.rateLabel(rate)
        at = rate == recipe and i or at
    end
    local stations
    for i, station in ipairs(place.stations or {}) do
        stations = stations or {}
        stations[i] = { label = station.label, icon = station.icon }
    end
    send("offer", {
        way = place.way, label = not others and place.text or View.recipeLabel(recipe), takes = View.things(recipe.takes), gives = View.things(recipe.outs), stations = stations, duration = View.timeOf(place, recipe),
        held = View.counts(recipe.takes), can = View.afford(recipe), lacks = lacks(recipe), rates = #labels > 1 and labels or nil, rate = at, others = others or nil,
        keys = { use = View.key("use"), stop = View.key("stop"), before = View.key("before"), after = View.key("after"), less = View.key("less"), more = View.key("more") },
    })
end

local function tellBag()
    if offered then
        View.offer(table.unpack(offered))
    elseif shown then
        send("bag", { held = View.counts(shown.takes), can = View.afford(shown) })
    end
    View.bagChanged()
end

--@ Many changes in a moment are read once
function View.bag()
    held = nil
    if asked then
        return
    end
    asked = true
    SetTimeout(HELD_MS, function()
        asked, held = false, nil
        tellBag()
    end)
end

for _, name in ipairs({ "itemAdded", "itemRemoved", "accountChanged" }) do
    RegisterNetEvent(Config.EventRoute[name], View.bag)
end

--@ The panel while somebody works
---@param job table { place, recipe, rounds, done, duration, made }
function View.work(job)
    held, shown, offered = nil, job.recipe, nil
    local stations
    for i, station in ipairs(job.place.stations or {}) do
        stations = stations or {}
        stations[i] = { label = station.label, icon = station.icon }
    end
    send("work", {
        way = job.place.way, takes = View.things(job.recipe.takes), gives = View.things(job.recipe.outs), stations = stations, rounds = job.rounds, done = job.done,
        duration = job.duration, made = job.made, held = View.counts(job.recipe.takes), can = View.afford(job.recipe), keys = { use = View.key("use"), stop = View.key("stop") },
    })
end

function View.hide()
    if shown then
        shown, offered = nil, nil
        send("hide")
    end
end

--@ Another character has another bag
function View.reset()
    held = nil
    View.hide()
end

return View
