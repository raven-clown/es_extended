ProcessView = {}

--@ What the page draws. It gets labels, pictures and numbers from here and sends back which button was pressed

local View, Rules = ProcessView, ProcessRules
local L = Config.Locale
local HELD_MS <const> = 120

local ready, waiting = false, {}
local held, asked = nil, false
--@ The recipe the panel shows right now
local shown = nil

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
    SendNUIMessage({ action = "setup", texts = L, images = Config.ImagePath, scale = Config.Scale, stop = ProcessBook.features(Config.Features).stop })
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
    return recipe.label or View.label(recipe.gives[1])
end

--@ One entry for the page. Accounts have no picture, they show their first letter. open = true when nobody knows how many it will be
---@return table[]
function View.things(list)
    local out = {}
    for i, thing in ipairs(list) do
        out[i] = {
            name = thing.kind == "item" and thing.name or nil, label = View.label(thing), count = thing.count or thing.least,
            open = thing.least ~= nil and (thing.least ~= thing.most or thing.chance < 100) or nil,
        }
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

local function tellBag()
    if shown then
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
    held, shown = nil, job.recipe
    local stations
    for i, station in ipairs(job.place.stations or {}) do
        stations = stations or {}
        stations[i] = { label = station.label, icon = station.icon }
    end
    send("work", {
        way = job.place.way, takes = View.things(job.recipe.takes), gives = View.things(job.recipe.gives), stations = stations, rounds = job.rounds, done = job.done,
        duration = job.duration, made = job.made, held = View.counts(job.recipe.takes), can = View.afford(job.recipe), keys = { use = View.key("use"), stop = View.key("stop") },
    })
end

function View.hide()
    if shown then
        shown = nil
        send("hide")
    end
end

return View
