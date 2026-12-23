CraftWindow = {}

--@ The window of a table. It gets labels, pictures and what the player carries from here, and sends back numbers

local Window, Rules = CraftWindow, CraftRules
local L = Config.Locale

--@ { entry, aside, held, customs } while a table is open. aside = true hides it for the game of a recipe
local open = nil
--@ The recipe the player looked at last, for each table
local last = {}

--@ main.lua fills these in
Window.craft = function() end
Window.stop = function() end
Window.closed = function() end
Window.expired = function(why) end

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

local function focus(on)
    SetNuiFocus(on, on)
end

local function id(thing)
    return thing.kind .. ":" .. thing.name
end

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

function Window.enabled(entry)
    return entry.window.enable ~= false
end

--@ The table that is open, also while a game hides it
function Window.entry()
    return open and open.entry or nil
end

--@ Whether the player sees it right now
function Window.shown()
    return open ~= nil and not open.aside
end

--@ Texts that are shown in the window do not come as a message too, unless the config wants both
function Window.speaks()
    return Window.shown() and open.entry.window.messages ~= true
end

--@ The window closes by itself after this, so the result has to come another way
function Window.leaves(entry, made)
    return entry.window.closeWhenDone == true and made > 0
end

--@ The words of a verb, see verbs in config.locale.lua
---@return table
function Window.words(method)
    local verbs = L.verbs or {}
    return verbs[method.verb or "craft"] or { button = method.verb or "Craft" }
end

local function label(thing)
    return thing.label or Config.FrameworkLabel(thing.name)
end

--@ What a needed item becomes: nil keeps it, an empty list takes it
local function plain(list, names)
    if not list then
        return nil
    end
    local out = {}
    for i, thing in ipairs(list) do
        names[id(thing)] = names[id(thing)] or label(thing)
        out[i] = {
            id = id(thing), kind = thing.kind, name = thing.name, label = thing.label, count = thing.count,
            ammo = thing.ammo and thing.ammo > 0 and thing.ammo or nil, chance = thing.chance, most = thing.most, savesUses = thing.savesUses or nil,
        }
    end
    return out
end

local function readMethod(method, names)
    local out = {
        index = method.index,
        label = method.label,
        name = method.name,
        hint = method.hint,
        chance = not method.hideChance and method.chance or nil,
        duration = method.duration,
        most = method.most,
        game = method.game ~= nil,
        stops = method.game and method.game.lost == "stop" or nil,
        gives = plain(method.gives, names),
        uses = plain(method.uses, names),
        needs = plain(method.needs, names),
        boost = plain(method.boost, names),
        protect = plain(method.protect, names),
        onFail = plain(method.onFail, names),
        vaults = method.vaults,
        guarantee = method.guarantee and not method.guarantee.hide and { counter = method.guarantee.counter, after = method.guarantee.after } or nil,
        limits = {},
        button = Window.words(method).button,
    }
    for i, limit in ipairs(method.limits) do
        out.limits[i] = { counter = limit.counter, count = limit.count, per = limit.per }
    end
    for i, need in ipairs(method.needs) do
        out.needs[i].onSuccess = plain(need.onSuccess, names)
        out.needs[i].onFail = plain(need.onFail, names)
    end
    for i in ipairs(method.boost) do
        out.boost[i].most = Rules.boostMost(method, i)
    end
    return out
end

local function readTable(entry)
    local names, recipes = {}, {}
    for i, recipe in ipairs(entry.recipes) do
        local methods = {}
        for m, method in ipairs(recipe.methods) do
            methods[m] = readMethod(method, names)
        end
        recipes[i] = {
            index = i, name = recipe.name, label = recipe.label, description = recipe.description, image = recipe.image, methods = methods,
        }
    end
    local window = entry.window
    return {
        --@ Time that only counts while others wait is up to the server
        idle = entry.idle or nil, time = entry.time and not entry.time.waiting and entry.time.seconds or nil, name = entry.name, label = entry.label, theme = entry.theme, icon = entry.icon, hide = entry.hide, recipes = recipes, categories = entry.categories,
        layout = entry.layout or window.layout or "auto", position = entry.position or window.position or "right",
        side = window.side, stage = window.stage,
    }, names
end

--@ Only what the recipes of this table name
local function heldNow()
    local all, out = Config.FrameworkHeld(), {}
    for thing in pairs(open.names) do
        local count = all[thing] or open.customs[thing]
        out[thing] = count and count > 0 and count or nil
    end
    return out
end

local function same(a, b)
    for key, value in pairs(a) do
        if b[key] ~= value then
            return false
        end
    end
    for key in pairs(b) do
        if a[key] == nil then
            return false
        end
    end
    return true
end

--@ Items change in many ways, so the window looks at them itself while it is open
local function watch(mine)
    CreateThread(function()
        while open == mine do
            Wait(400)
            if open == mine then
                local held = heldNow()
                if not same(held, mine.held) then
                    mine.held = held
                    send("held", { held = held })
                end
            end
        end
    end)
end

--@ The counts of a vault come in the order of entry.things
local function readVault(entry, counts)
    local out = {}
    for i, thing in ipairs(entry.things) do
        out[id(thing)] = counts[i]
    end
    return out
end

--@ The counts of other scripts come in the order of entry.customs
local function readCustoms(entry, counts)
    local out = {}
    for i, name in ipairs(entry.customs) do
        out["custom:" .. name] = counts and counts[i]
    end
    return out
end

--@ state = { counters, vaults, denied, customs, hours } of the server
local function readState(entry, state, sources)
    local counters, vaults, denied, hours = {}, {}, {}, {}
    for i, row in ipairs(state.counters) do
        counters[i] = { counter = row[1], points = row[2], left = row[3] }
    end
    for i, row in ipairs(state.vaults) do
        local source = sources[row[1]]
        vaults[i] = {
            place = i, index = row[1], label = row[2] or source.label or source.source, group = source.group or row[2] and source.label or nil,
            key = row[4], held = readVault(entry, row[3]),
        }
    end
    for i, row in ipairs(state.denied or {}) do
        denied[i] = { recipe = row[1], method = row[2], why = row[3] == 2 and "unavailable" or "no_access" }
    end
    for i, row in ipairs(state.hours or {}) do
        hours[i] = { recipe = row[1], method = row[2], open = row[3], left = row[4] }
    end
    return { counters = counters, vaults = vaults, denied = denied, hours = hours }
end

--@ The size and colours of a table on top of the ones of Config.Look
local function lookOf(entry)
    local own, base = entry.look, Config.Look or {}
    if type(own) ~= "table" then
        return base
    end
    local colors = {}
    for _, list in ipairs({ base.colors or {}, own.colors or {} }) do
        for name, value in pairs(list) do
            colors[name] = value
        end
    end
    return { scale = own.scale or base.scale, colors = colors }
end

---@param craft table|nil What runs right now, see Window.started
function Window.open(entry, state, sources, craft)
    local mine = { entry = entry, sources = sources, customs = readCustoms(entry, state.customs) }
    local data, names = readTable(entry)
    mine.names = names
    local again = open ~= nil
    open = mine
    mine.held = heldNow()
    send("open", {
        table = data,
        names = names,
        held = mine.held,
        state = readState(entry, state, sources),
        craft = craft,
        pick = entry.window.remember ~= false and last[entry.name] or nil,
        locale = L.ui,
        look = lookOf(entry),
        images = Config.ImagePath,
        icons = Config.AccountIcons,
        customs = Config.Customs,
        search = entry.window.search,
    })
    focus(true)
    watch(mine)
    return not again
end

---@return boolean closed
function Window.close()
    if not open then
        return false
    end
    local entry, shown = open.entry, not open.aside
    open = nil
    send("close")
    if shown then
        focus(false)
        holdPause()
    end
    Window.closed(entry)
    return true
end

--@ A game needs the screen and the keys
local function aside(on)
    if open and (open.aside == true) ~= on then
        open.aside = on
        send("aside", { on = on })
        focus(not on)
    end
end

--@ A script can start a craft of another table while this one is open
local function shows(entry)
    return open ~= nil and open.entry == entry
end
Window.shows = shows

--@ craft = { recipe, method, count, round, duration, passed }: numbers, passed is the ms that went by in this round
function Window.started(entry, craft, hasGame)
    if not shows(entry) then
        return hasGame and Window.close()
    end
    send("started", { craft = craft })
    if entry.window.stay == false then
        Window.close()
    elseif hasGame then
        aside(true)
    end
end

function Window.round(entry, round)
    if shows(entry) then
        send("round", { round = round })
    end
end

--@ limits = { { counter, used, seconds left }, ... }
function Window.made(entry, outcome, points, limits)
    if shows(entry) then
        local counters = {}
        for i, row in ipairs(limits or {}) do
            counters[i] = { counter = row[1], points = row[2], left = row[3] }
        end
        send("made", { outcome = outcome, points = points, counters = counters })
    end
end

function Window.customs(entry, counts)
    if shows(entry) then
        open.customs = readCustoms(entry, counts)
        open.held = heldNow()
        send("held", { held = open.held })
    end
end

function Window.ended(entry, made, failed)
    if not shows(entry) then
        return
    end
    send("ended", { made = made, failed = failed })
    if Window.leaves(entry, made) then
        Window.close()
    else
        aside(false)
    end
end

function Window.stored(place, counts)
    if open then
        send("stored", { place = place, held = readVault(open.entry, counts) })
    end
end

--@ A message about the craft. The page also takes it as the answer to a start that was refused
function Window.tell(text, kind)
    if open then
        send("text", { text = text, kind = kind })
    end
end

--@ why = "idle" when nobody touched it for too long, "time" when the time of the table is over
RegisterNUICallback("close", function(data, cb)
    cb({ ok = true })
    if Window.close() and type(data) == "table" and (data.why == "idle" or data.why == "time") then
        Window.expired(data.why)
    end
end)

RegisterNUICallback("pick", function(data, cb)
    cb({ ok = true })
    if open and type(data) == "table" then
        last[open.entry.name] = math.tointeger(tonumber(data.recipe))
    end
end)

--@ The keys of a JSON object are texts
local function numbers(raw)
    local out = {}
    for key, value in pairs(type(raw) == "table" and raw or {}) do
        out[math.tointeger(tonumber(key)) or key] = math.tointeger(tonumber(value))
    end
    return next(out) and out or nil
end

RegisterNUICallback("craft", function(data, cb)
    if not Window.shown() or type(data) ~= "table" then
        return cb({ ok = false })
    end
    cb({ ok = Window.craft(math.tointeger(tonumber(data.recipe)), {
        method = math.tointeger(tonumber(data.method)),
        count = data.count,
        boost = numbers(data.boost),
        protect = math.tointeger(tonumber(data.protect)),
        vault = math.tointeger(tonumber(data.vault)),
    }) == true })
end)

RegisterNUICallback("stop", function(_, cb)
    cb({ ok = Window.stop() == true })
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and Window.shown() then
        focus(false)
    end
end)
