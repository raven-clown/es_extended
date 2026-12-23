ItemsetWindow = {}

--@ The window. It gets labels, pictures, chances and what the player carries from here, and sends back numbers

local Window, Rules = ItemsetWindow, ItemsetRules
local L = Config.Locale

--@ { set, machine, options, numbers, held } while it is open
local open = nil

--@ main.lua fills these in
Window.start = function(count, picks, way) end
Window.seen = function() end
Window.lock = function(id) end
Window.take = function() end
Window.tab = function(index) end
Window.again = function() end
Window.closed = function() end
Window.expired = function(why) end
Window.purse = function(set, machine) return {} end
Window.ways = function(set, machine) return set.ways end

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

local function focus(on)
    SetNuiFocus(on, on)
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

function Window.shown()
    return open ~= nil
end

function Window.set()
    return open and open.set or nil
end

--@ Texts that are shown in the window do not come as a message too, unless the config wants both
function Window.speaks()
    return open ~= nil and open.options.messages ~= true
end

function Window.label(thing)
    if thing.label then
        return thing.label
    elseif thing.kind == "vehicle" then
        return Config.FrameworkVehicleLabel(thing.name)
    elseif thing.kind == "nothing" then
        return L.ui.nothing
    end
    return Config.FrameworkLabel(thing.name)
end

local function readCost(cost)
    local out = {}
    for i, thing in ipairs(cost) do
        out[i] = { id = thing.kind .. ":" .. thing.name, kind = thing.kind, name = thing.name, label = Window.label(thing), count = thing.count }
    end
    return out
end

local function readWays(ways)
    local out = {}
    for i, cost in ipairs(ways) do
        out[i] = readCost(cost)
    end
    return out
end

local function plain(prize)
    return {
        id = prize.id, kind = prize.kind, name = prize.name, label = Window.label(prize), description = prize.description, image = prize.image,
        count = prize.count, most = prize.most ~= prize.count and prize.most or nil, ammo = prize.ammo and prize.ammo > 0 and prize.ammo or nil,
        fixed = prize.fixed or nil, timed = prize.open ~= nil or nil,
        rarity = prize.rarity, stock = prize.stock, once = prize.once ~= nil or nil, ways = prize.ways and readWays(prize.ways) or nil,
    }
end

local function plainList(prizes)
    local out = {}
    for i, prize in ipairs(prizes) do
        out[i] = plain(prize)
    end
    return out
end

local function readSet(set, machine)
    local guarantee = set.guarantee
    local out = {
        name = set.name, label = set.label, description = set.description, kind = set.kind, style = set.style, icon = set.icon, image = set.image,
        theme = set.theme, hideChances = set.hideChances, hidePrizes = set.hidePrizes, pick = set.pick, rolls = set.rolls, most = set.most,
        skip = set.skip, pool = set.pool ~= nil, slot = set.slot, prizes = plainList(set.prizes), always = plainList(set.always), ways = readWays(Window.ways(set, machine)),
        last = set.pool and set.pool.last and plain(set.pool.last) or nil, limits = {},
    }
    if guarantee and not guarantee.hide then
        out.guarantee = { after = guarantee.after, choose = guarantee.choose, targets = {} }
        for i, prize in ipairs(guarantee.targets) do
            out.guarantee.targets[i] = prize.id
        end
    end
    for i, limit in ipairs(set.limits) do
        out.limits[i] = { count = limit.count, per = limit.per }
    end
    if set.rotate then
        out.rotate = { every = set.rotate.every, personal = set.rotate.personal }
    end
    --@ What the player collects here, to show how much they have
    for _, thing in ipairs(Window.purse(set, machine)) do
        if thing.kind == "custom" then
            out.purse = out.purse or {}
            out.purse[#out.purse + 1] = { id = "custom:" .. thing.name, kind = "custom", name = thing.name, label = Window.label(thing) }
        end
    end
    return out
end

--@ The numbers of the server with everything the page can not work out by itself
local function readState(set, numbers, held)
    local state = { left = {}, owned = {}, had = {}, points = numbers.points, lock = numbers.lock }
    local out = { left = {}, chances = {}, owned = {}, again = {}, limits = {}, points = numbers.points, lock = numbers.lock, waiting = numbers.waiting, free = numbers.free }
    for i, prize in ipairs(set.stocked) do
        state.left[prize.id] = numbers.left[i] or 0
        out.left[i] = { prize.id, state.left[prize.id] }
    end
    for _, place in ipairs(numbers.had or {}) do
        state.had[set.onced[place].once.name] = true
    end
    state.closed, state.uses = {}, {}
    for _, id in ipairs(numbers.closed or {}) do
        state.closed[id] = true
    end
    out.closed, out.over, out.term, out.uses, out.off, out.ends = numbers.closed, numbers.over, numbers.term, {}, {}, {}
    for i, prize in ipairs(set.capped) do
        state.uses[prize.id] = numbers.uses and numbers.uses[i]
        out.uses[i] = { prize.id, state.uses[prize.id] }
    end
    for _, key in ipairs({ "off", "ends" }) do
        local flat = numbers[key] or {}
        for i = 1, #flat, 2 do
            out[key][#out[key] + 1] = { flat[i], flat[i + 1] }
        end
    end
    local function look(prizes)
        for _, prize in ipairs(prizes) do
            if Rules.had(prize, state) then
                if prize.once.count > 0 and set.kind ~= "pick" then
                    out.again[#out.again + 1] = { prize.id, prize.once.count, Window.label({ kind = "custom", name = prize.once.custom }) }
                else
                    out.owned[#out.owned + 1] = prize.id
                end
            elseif prize.kind == "weapon" and (held["weapon:" .. prize.name] or 0) > 0 then
                state.owned[prize.name] = true
                if not prize.instead then
                    out.owned[#out.owned + 1] = prize.id
                end
            elseif prize.list then
                look(prize.list.prizes)
            end
        end
    end
    look(set.prizes)
    for id, chance in pairs(Rules.chances(set, state)) do
        out.chances[#out.chances + 1] = { id, chance }
    end
    for i, limit in ipairs(numbers.limits) do
        out.limits[i] = { used = limit[1], left = limit[2] }
    end
    return out
end

--@ Only what the price names
local function heldNow()
    local all, out = Config.FrameworkHeld(), {}
    for _, thing in ipairs(Window.purse(open.set, open.machine)) do
        local id = thing.kind .. ":" .. thing.name
        out[id] = all[id] or thing.kind == "custom" and open.numbers.customs and open.numbers.customs[thing.name] or 0
    end
    return out
end

--@ Items change in many ways, so the window looks at them itself while it is open
local function watch(mine)
    CreateThread(function()
        while open == mine do
            Wait(400)
            if open == mine and Window.dead(mine.machine) then
                Window.close()
            elseif open == mine then
                local held, changed = heldNow(), false
                for id, count in pairs(held) do
                    changed = changed or mine.held[id] ~= count
                end
                if changed then
                    mine.held = held
                    send("held", { held = held })
                end
            end
        end
    end)
end

--@ The size and colours of the config, then of the machine, then of the set
local function lookOf(set, machine)
    local out = { scale = nil, colors = {} }
    for _, look in ipairs({ Config.Look or {}, machine and machine.look or {}, { colors = { accent = machine and machine.color } }, set.look or {}, { colors = { accent = set.color } } }) do
        out.scale = look.scale or out.scale
        for name, value in pairs(look.colors or {}) do
            out.colors[name] = value
        end
    end
    return out
end

local function tabsOf(machine)
    local out = {}
    for i, set in ipairs(machine and #machine.sets > 1 and machine.sets or {}) do
        out[i] = { index = i, label = set.label, icon = set.icon }
    end
    return out
end

---@param options table What book.window says
---@param showOnly boolean|nil Another script gives a prize, there is nothing to press
function Window.open(set, machine, options, numbers, showOnly)
    local mine = { set = set, machine = machine, options = options, numbers = numbers }
    local again = open ~= nil
    open = mine
    mine.held = heldNow()
    local place = 0
    for i, other in ipairs(machine and machine.sets or {}) do
        place = other == set and i or place
    end
    local limits = machine or set
    send("open", {
        set = readSet(set, machine),
        state = readState(set, numbers, Config.FrameworkHeld()),
        held = mine.held,
        title = machine and machine.label or set.label,
        tabs = tabsOf(machine), tab = place,
        options = { speed = options.speed, each = options.each == true, showOnly = showOnly == true },
        --@ Time that only counts while others wait is up to the server
        idle = limits.idle or nil, time = limits.time and not limits.time.waiting and limits.time.seconds or nil,
        locale = L.ui,
        look = lookOf(set, machine),
        rarities = Config.Rarities,
        big = Config.BigFrom,
        images = Config.ImagePath,
        vehicles = Config.VehicleImagePath,
        icons = Config.AccountIcons,
        customs = Config.Customs,
    })
    if not again then
        focus(true)
    end
    watch(mine)
end

---@return boolean closed
function Window.close()
    if not open then
        return false
    end
    open = nil
    send("close")
    focus(false)
    holdPause()
    Window.closed()
    return true
end

--@ What the prizes added to things only the server counts. The window sees it the next time it looks
function Window.counted(customs)
    if open and customs then
        open.numbers.customs = customs
    end
end

--@ rows = { { top, prize, count, guaranteed, last, points }, ... }
function Window.drawn(rows, numbers)
    if not open then
        return
    end
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = {
            top = row.top.id, prize = plain(row.prize), count = row.count, guaranteed = row.guaranteed or nil, last = row.last or nil,
            points = row.points and Window.label({ kind = "custom", name = row.prize.once.custom }) or nil,
        }
    end
    if numbers.customs == nil then
        numbers.customs = open.numbers.customs
    end
    open.numbers = numbers
    send("drawn", { results = out, state = readState(open.set, numbers, Config.FrameworkHeld()) })
end

function Window.refused()
    if open then
        send("refused")
    end
end

function Window.waiting(count)
    if open then
        open.numbers.waiting = count > 0 and count or nil
        send("waiting", { count = count })
    end
end

function Window.tell(text, kind)
    if open then
        send("text", { text = text, kind = kind })
    end
end

RegisterNUICallback("close", function(data, cb)
    cb({ ok = true })
    if Window.close() and type(data) == "table" and (data.why == "idle" or data.why == "time") then
        Window.expired(data.why)
    end
end)

RegisterNUICallback("open", function(data, cb)
    if not open or type(data) ~= "table" then
        return cb({ ok = false })
    end
    local picks = {}
    for i, place in ipairs(type(data.picks) == "table" and data.picks or {}) do
        picks[i] = math.tointeger(tonumber(place))
    end
    cb({ ok = Window.start(math.tointeger(tonumber(data.count)) or 1, picks, math.tointeger(tonumber(data.way))) == true })
end)

RegisterNUICallback("seen", function(_, cb)
    cb({ ok = true })
    Window.seen()
end)

RegisterNUICallback("lock", function(data, cb)
    cb({ ok = true })
    local id = type(data) == "table" and math.tointeger(tonumber(data.id))
    if open and id then
        open.numbers.lock = id
        Window.lock(id)
    end
end)

RegisterNUICallback("take", function(_, cb)
    cb({ ok = true })
    Window.take()
end)

RegisterNUICallback("tab", function(data, cb)
    cb({ ok = true })
    if open and type(data) == "table" then
        Window.tab(math.tointeger(tonumber(data.index)))
    end
end)

--@ What was offered is over, there may be something new
RegisterNUICallback("again", function(_, cb)
    cb({ ok = true })
    if open then
        Window.again()
    end
end)

RegisterNUICallback("sound", function(data, cb)
    cb({ ok = true })
    if not open or type(data) ~= "table" then
        return
    end
    local own = open.set.sound
    local sound = type(own) == "table" and own[data.name]
    if type(own) ~= "table" or sound == nil then
        sound = Config.Sounds and Config.Sounds[data.name]
    end
    if sound then
        Config.Hooks.PlaySound(sound)
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and open then
        focus(false)
    end
end)
