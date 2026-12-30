local Rules, Effects, Window = GameshopRules, RavenEffects, GameshopWindow
local L = Config.Locale
local book = GameshopBook.new(Config)
local notice = RavenNotice.new(L, Config.FrameworkLabel)

local job = nil
local blocked = {}
--@ What the server showed last: { set, machine, point, numbers, options }
local here = nil
--@ What the player does at a machine until the prize is there: { act, work, spot, best }
local mine = nil
--@ Every point as raven_lib placed it: { [machine index] = { [point index] = point } }
local placed = {}
--@ What goes on around players close by, by their player id
local theirs = {}
--@ How many sets of other scripts were read
local synced = 0
local LATE_MS <const> = 30000
local BLANK <const> = { id = 0, kind = "nothing", name = "nothing", label = L.ui.nothing_title, rarity = 1 }
local STATE <const> = GetCurrentResourceName()
local spots = {}
local drawingBlips = false
local bigFrom = 1
for i, rarity in ipairs(Config.Rarities) do
    if rarity.name == Config.BigFrom then
        bigFrom = i
    end
end

RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
RavenPoints.entered = Config.Hooks.EnteredPoint
RavenPoints.exited = Config.Hooks.ExitedPoint
--@ Points are shown to dead players when one machine wants it, canSee hides the others
RavenPoints.whileDead = Config.UseWhileDead == true
for _, machine in ipairs(book.machines) do
    RavenPoints.whileDead = RavenPoints.whileDead or machine.whileDead
end
RavenPoints.spawned = function(...)
    RavenHooks.run("PropSpawned", ...)
end
RavenPoints.removed = function(...)
    RavenHooks.run("PropRemoved", ...)
end

local function refreshBlips()
    drawingBlips = true
    RavenPoints.refreshBlips()
    drawingBlips = false
end

local function say(text, kind, code)
    Window.tell(text, kind)
    if not Window.speaks() then
        Config.Hooks.Notify(text, kind, code)
    end
end

--@ why is a key of config.locale.lua or a text from a hook
local function tell(why, kind, ...)
    if type(L[why]) == "string" then
        say(select("#", ...) > 0 and L[why]:format(...) or L[why], kind, why)
    elseif why then
        say(why, kind)
    end
end

RegisterNetEvent("raven_gameshop:notify", function(...)
    say(notice.read(...))
end)

local function moves(machine)
    return machine.roam ~= nil or machine.open ~= nil and machine.hide.closed == true
end

--@ The server says where a machine is that moves or closes. Every other one is always there
local function there(machine, index)
    if not moves(machine) then
        return true
    end
    for _, point in ipairs(spots[tostring(machine.index)] or {}) do
        if point == index then
            return true
        end
    end
    return false
end

--@ Whether the player is dead and this is not for the dead
local function barred(machine)
    if Config.UseWhileDead or machine and machine.whileDead then
        return false
    end
    --@ IsEntityDead answers 1 or true
    local dead = IsEntityDead(PlayerPedId())
    return dead ~= nil and dead ~= false and dead ~= 0
end

local function canSee(machine)
    if not drawingBlips and barred(machine) then
        return false
    end
    return Rules.jobOk(machine.jobs, job and job.name, job and job.grade)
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

--@ The points that can come and go: { machine, point }
local roaming = {}

local function arrange()
    for _, row in ipairs(roaming) do
        row.point.hidden = not there(row.machine, row.point.index)
    end
end

local function build()
    RavenPoints.clear()
    roaming, placed = {}, {}
    for _, machine in ipairs(book.machines) do
        placed[machine.index] = {}
        for _, point in ipairs(machine.points) do
            local added = RavenPoints.add({
                key = machine.name,
                index = point.index,
                coords = point.coords,
                radius = point.radius,
                marker = machine.marker,
                blip = machine.blip,
                title = machine.title,
                object = turned(machine.object, point),
                ped = turned(machine.ped, point),
                vehicle = false,
                text = machine.text or L.press_open:format(machine.label),
                canSee = function()
                    return canSee(machine)
                end,
                onExit = function()
                    if here and here.machine or Window.fronted() then
                        Window.close(true)
                    end
                end,
            })
            placed[machine.index][point.index] = added
            if moves(machine) then
                roaming[#roaming + 1] = { machine = machine, point = added }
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
    for _, machine in ipairs(book.machines) do
        local key = tostring(machine.index)
        local was, now = before[key], spots[key]
        if machine.roam and machine.roam.tell and was and now and #was > 0 and #now > 0 and table.concat(was, ",") ~= table.concat(now, ",")
            and Rules.jobOk(machine.jobs, job and job.name, job and job.grade) then
            tell("moved_on", "info", machine.label)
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
    TriggerServerEvent("raven_gameshop:ready")
end)

RegisterNetEvent(Config.EventRoute.setJob, function(newJob)
    job = Config.FrameworkJob(newJob)
    refreshBlips()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        job = Config.FrameworkJob()
        build()
        TriggerServerEvent("raven_gameshop:ready")
    end
end)

--@ Sets of other scripts come in the order the server read them, or their prizes would have other numbers here
RegisterNetEvent("raven_gameshop:add", function(place, raw)
    if place == synced + 1 then
        synced = place
        book.add(raw, "server")
    elseif place > synced then
        TriggerServerEvent("raven_gameshop:ready")
    end
end)

--@ The sets of other scripts by their place, to take the right one away again
local function forget(raw)
    local set = raw and book.set(raw.name)
    if set and set.owner then
        book.remove(set)
    end
end

RegisterNetEvent("raven_gameshop:sets", function(rows)
    for place = synced + 1, #rows do
        synced = place
        book.add(rows[place].raw, "server")
        if rows[place].gone then
            forget(rows[place].raw)
        end
    end
end)

RegisterNetEvent("raven_gameshop:gone", function(name)
    forget({ name = name })
end)

---@return boolean asked
local function ask(p, tab)
    if next(blocked) or mine or (Window.shown() or Window.fronted()) and not tab then
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen", p.key)
    if not allowed then
        tell(why, "error")
        return false
    end
    local machine = book.machine(p.key)
    if machine.store then
        TriggerServerEvent("raven_gameshop:enter", machine.index, p.index)
    else
        TriggerServerEvent("raven_gameshop:look", machine.index, p.index, tab or 1)
    end
    return true
end

RavenPoints.input(Config.Interact.command, L.open, Config.Interact.key, ask)

---@param way integer|nil Which of the ways to pay
local function start(count, picks, way)
    if not here or mine then
        return false
    end
    TriggerServerEvent("raven_gameshop:open", count, picks, here.numbers.term, way)
    return true
end

local function leave()
    if here then
        here = nil
        TriggerServerEvent("raven_gameshop:leave")
    end
end

--@ A window that is off, or a script that wants none, opens one at once
local function silent(options, set)
    return options.enable == false and set.kind ~= "pick"
end

RegisterNetEvent("raven_gameshop:show", function(setIndex, machineIndex, pointIndex, numbers)
    local set, machine = book.sets[setIndex], book.machines[machineIndex]
    if not set then
        return
    end
    local options = book.window(set, machine)
    local point = RavenPoints.active()
    --@ The player may have walked on before the server answered
    if next(blocked) or numbers.store and not Window.fronted() or machine and (not point or point.key ~= machine.name or point.index ~= pointIndex) then
        return TriggerServerEvent("raven_gameshop:leave")
    end
    local before = here
    here = { set = set, machine = machine, point = pointIndex, numbers = numbers, options = options }
    --@ A click in the shop only looks at the box
    if silent(options, set) and not numbers.store then
        --@ There is no button to take what waits, so using it again does that first
        if numbers.waiting then
            TriggerServerEvent("raven_gameshop:take")
            return leave()
        end
        return start(1, {})
    end
    Window.open(set, machine, options, numbers)
    if not before then
        RavenHooks.run("Opened", set.name, machine and machine.name)
    end
    --@ The same set again is only a new offer, nobody asked to open another one
    if options.instant and not machine and not numbers.store and set.kind ~= "pick" and not numbers.waiting and not (before and before.set == set) then
        start(1, {})
    end
end)

--@ The player looks at the prop or ped of the machine while they use it
local function lookAt(point)
    local entity = point and (point.object_entity or point.ped_entity)
    if entity and DoesEntityExist(entity) then
        local me = PlayerPedId()
        local gap = GetEntityCoords(entity) - GetEntityCoords(me)
        SetEntityHeading(me, GetHeadingFromVector_2d(gap.x, gap.y))
    end
end

local function endMine(won)
    local craft = mine
    if not craft then
        return
    end
    mine = nil
    craft.act.stop()
    craft.work.stop()
    if won and craft.effects then
        Effects.play(craft.best >= bigFrom and craft.effects.rare or craft.effects.won, craft.spot)
    end
end

local function describe(rows)
    local things = Rules.merge(rows)
    if #things == 0 then
        return tell("received_none", "info")
    end
    for _, thing in ipairs(things) do
        tell("received", "success", (thing.count > 1 and "%s x%d" or "%s"):format(Window.label(thing), thing.count))
    end
end

RegisterNetEvent("raven_gameshop:drawn", function(setIndex, flat, numbers)
    local set = book.sets[setIndex]
    if not set then
        return
    end
    local rows = Rules.unpack(book, flat)
    --@ Everything in it had a chance and none of them came
    if #rows == 0 then
        rows[1] = { top = BLANK, prize = BLANK, count = 0 }
    end
    local best = 1
    for _, row in ipairs(rows) do
        best = math.max(best, row.points and 1 or math.max(row.top.rarity, row.prize.rarity))
    end
    endMine()
    local machine = here and here.set == set and here.machine or nil
    local effects = machine and machine.effects
    local spot = machine and { ped = PlayerPedId(), point = placed[machine.index][here.point], own = true } or nil
    if machine and machine.act and machine.act.face ~= false then
        lookAt(spot.point)
    end
    mine = {
        act = RavenAct.start(machine and machine.act or {}, -1), effects = effects, spot = spot, best = best, rows = rows,
        work = Effects.play(effects and effects.work, spot, true),
    }
    if effects then
        Effects.play(effects.start, spot)
    end
    if not here or here.set ~= set then
        here = { set = set, options = book.window(set), numbers = numbers }
        if not silent(here.options, set) then
            Window.open(set, nil, here.options, numbers, true)
        end
    end
    here.numbers = numbers
    if Window.shown() then
        Window.drawn(rows, numbers)
    else
        describe(rows)
        endMine(true)
        leave()
    end
end)

RegisterNetEvent("raven_gameshop:store", function(numbers)
    if next(blocked) then
        return TriggerServerEvent("raven_gameshop:exit")
    end
    local point = RavenPoints.active()
    local machine = point and book.machine(point.key)
    Window.front(book, machine and machine.store and machine or nil, numbers)
end)

RegisterNetEvent("raven_gameshop:stocked", function(numbers)
    Window.stocked(numbers)
end)

RegisterNetEvent("raven_gameshop:order", function(order, good)
    Window.order(book, order, good)
end)

RegisterNetEvent("raven_gameshop:paid", function(id, points)
    Window.paid(id, points)
end)

RegisterNetEvent("raven_gameshop:history", function(kind, rows)
    Window.history(book, kind, rows)
end)

---@return boolean asked The server has to say yes as well
local function enter()
    if next(blocked) or mine or Window.shown() or Window.fronted() or not book.store.enable or barred() then
        return false
    end
    TriggerServerEvent("raven_gameshop:enter")
    return true
end

if book.store.enable and book.store.anywhere and Config.Store.command then
    RegisterCommand(Config.Store.command, enter, false)
    RegisterKeyMapping(Config.Store.command, L.open_store, "keyboard", Config.Store.key or "")
end

--@ What the player does in the shop
Window.shop = function(name, data)
    local whole = function(value)
        return math.tointeger(tonumber(value))
    end
    if name == "visit" then
        TriggerServerEvent("raven_gameshop:visit", whole(data.index))
    elseif name == "buy" then
        TriggerServerEvent("raven_gameshop:buy", whole(data.package) or 0, whole(data.amount), whole(data.channel))
    elseif name == "cancel" then
        TriggerServerEvent("raven_gameshop:cancel")
    elseif name == "proof" and type(data.text) == "string" and #data.text <= 500 then
        TriggerServerEvent("raven_gameshop:proof", whole(data.kind), data.text)
    elseif name == "history" then
        TriggerServerEvent("raven_gameshop:history", whole(data.kind))
    else
        return false
    end
    return true
end
Window.left = function()
    TriggerServerEvent("raven_gameshop:exit")
end

Window.start = start
Window.dead = barred
Window.purse = book.purse
Window.ways = book.ways
Window.seen = function()
    if mine then
        endMine(true)
        TriggerServerEvent("raven_gameshop:seen")
    end
end
Window.lock = function(id)
    TriggerServerEvent("raven_gameshop:lock", id)
end
Window.take = function()
    TriggerServerEvent("raven_gameshop:take")
end
Window.tab = function(index)
    local point = RavenPoints.active()
    if here and here.machine and here.machine.sets[index] and point and point.key == here.machine.name then
        ask(point, index)
    end
end
Window.again = function()
    if here and not mine then
        TriggerServerEvent("raven_gameshop:again")
    end
end
Window.closed = function()
    local was = here
    --@ Closed before the picture was over, so say it in words
    if mine and was then
        describe(mine.rows)
    end
    endMine(true)
    leave()
    if was then
        RavenHooks.run("Closed", was.set.name, was.machine and was.machine.name)
    end
end
Window.expired = function(why)
    tell(why == "time" and "time_closed" or "idle_closed", "info")
end

RegisterNetEvent(Config.EventRoute.playerLogout or "esx:onPlayerLogout", function()
    job = nil
    --@ First, or closing would tell the next one in words what came out
    endMine()
    Window.close(true)
    leave()
    RavenPoints.clear()
    roaming, placed = {}, {}
end)

RegisterNetEvent("raven_gameshop:refused", function()
    Window.refused()
    if here and not Window.shown() then
        leave()
    end
end)

--@ The prizes are in the bag, waiting had no room
RegisterNetEvent("raven_gameshop:given", function(waiting, customs)
    Window.counted(customs)
    if waiting > 0 then
        tell("waiting", "error", waiting)
        Window.waiting(waiting)
    end
end)

--@ Points came or went while the window is open
RegisterNetEvent("raven_gameshop:counted", function(customs)
    Window.counted(customs)
end)

RegisterNetEvent("raven_gameshop:taken", function(left)
    Window.waiting(left)
end)

RegisterNetEvent("raven_gameshop:announce", function(name, setIndex, prizeId, count)
    local set, prize = book.sets[setIndex], book.prizes[prizeId]
    if not set or not prize then
        return
    end
    local label = Window.label(prize)
    label = count > 1 and ("%s x%d"):format(label, count) or label
    local text = name and L.announce:format(name, label, set.label) or L.announce_nameless:format(label, set.label)
    RavenHooks.run("Announced", text, prize.kind, prize.name, Config.Rarities[prize.rarity] and Config.Rarities[prize.rarity].name)
end)

--@ The player waited in line for a machine with people, and a place is free now
RegisterNetEvent("raven_gameshop:turn", function(machineIndex, pointIndex)
    local machine = book.machines[machineIndex]
    local point = RavenPoints.active()
    if not machine then
        return
    end
    tell("your_turn", "success", machine.label)
    if machine.queue.open and point and point.key == machine.name and point.index == pointIndex then
        ask(point)
    end
end)

RegisterNetEvent("raven_gameshop:late", function(over)
    if here and here.machine and Window.close() then
        tell(over and "time_closed" or "others_wait", "info")
    end
end)

local function endTheirs(playerId, run)
    if theirs[playerId] and (not run or theirs[playerId] == run) then
        theirs[playerId].stop()
        theirs[playerId] = nil
    end
end

--@ Somebody close by uses a machine. moment is 0 when they pay, 1 when the prize comes out, 2 when it is a big one
RegisterNetEvent("raven_gameshop:nearby", function(playerId, machineIndex, pointIndex, moment)
    local machine = book.machines[machineIndex]
    local player = GetPlayerFromServerId(playerId)
    endTheirs(playerId)
    if not machine or player == -1 then
        return
    end
    local effects = machine.effects
    local spot = { ped = GetPlayerPed(player), point = placed[machineIndex] and placed[machineIndex][pointIndex] }
    if moment ~= 0 then
        Effects.play(moment == 2 and effects.rare or effects.won, spot)
        return
    end
    Effects.play(effects.start, spot)
    if Rules.seen(effects.work) then
        local run = Effects.play(effects.work, spot, true)
        theirs[playerId] = run
        CreateThread(function()
            Wait(LATE_MS)
            endTheirs(playerId, run)
        end)
    end
end)

--@ Uses the machine the player stands at, like the key does
---@return boolean asked The server has to say yes as well
exports("open", function()
    local point = RavenPoints.active()
    return point ~= nil and ask(point)
end)

---@return boolean closed What was paid for is given anyway
exports("close", function()
    return Window.close(true)
end)

--@ The front of the shop
---@return boolean asked
exports("openStore", enter)

--@ The name of the set in the window, nil when there is none
exports("getOpen", function()
    local set = Window.set()
    return set and set.name or nil
end)

--@ true takes the machines and boxes away while the player is handcuffed or in a game of yours. They come back when every script
--@ that took them gave them back or stopped
exports("block", function(value)
    blocked[GetInvokingResource() or GetCurrentResourceName()] = value == true or nil
    if next(blocked) then
        Window.close(true)
    end
end)

--@ This event also comes for the resource itself, the one for clients comes too late to give the player back
AddEventHandler("onResourceStop", function(name)
    blocked[name] = nil
    if name ~= GetCurrentResourceName() then
        return
    end
    endMine()
    for playerId in pairs(theirs) do
        endTheirs(playerId)
    end
    Effects.clear()
end)
