local Rules, Effects, Props, Alert, Debug = StealRules, RavenEffects, StealProps, StealAlert, StealDebug
local L = Config.Locale
local book = StealBook.new(Config)
local notice = RavenNotice.new(L, Config.FrameworkLabel)

local STATE <const> = GetCurrentResourceName()
--@ A theft close by may end without a word when its player leaves
local LATE_MS <const> = 3000
--@ What a theft leaves a player at least, so an after with hurt never kills
local HEALTH_LEAST <const> = 105

local job = nil
local blocked = {}
--@ The theft the server was asked for: { job, point }
local asked = nil
--@ The theft that runs: { job, point, act, work, since, duration }
local mine = nil
--@ What the player does after a theft, see after of a job
local after = nil
--@ Every point as raven_lib placed it: { [number of the job] = { [number of the point] = point } }
local placed = {}
--@ What goes on around players close by who steal, by their player id
local theirs = {}
--@ The points of the jobs that move, close or are gone for a while: { [number of the job as a text] = { point, ... } }
local spots = {}

RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
RavenPoints.holding = Config.Hooks.Holding or RavenPoints.holding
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

RegisterNetEvent("raven_stealjobs:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

local function may(entry)
    return Rules.mayJob(entry, job and job.name, job and job.grade)
end

local function theftOf(theft)
    local point = theft.point
    return { job = theft.job.name, label = theft.job.label, coords = point and (point.at or point.coords), point = point and point.index }
end

--@ How the text of a job looks: Config.Prompt, and what the job says on top of it
local function styleOf(entry)
    local out = {}
    for _, set in ipairs({ Config.Prompt or {}, entry.prompt }) do
        for key, value in pairs(set) do
            out[key] = value
        end
    end
    return out
end

--@ Text, key to hold and time of a point as they are right now
local function refresh(p)
    local entry, look, text = p.job, styleOf(p.job), nil
    local now = GetGameTimer()
    p.hold = nil
    if mine and mine.point == p then
        if entry.holding then
            text = entry.working or L.keep_holding
        elseif entry.show == "prompt" and mine.since then
            text = entry.working or L.working
            if entry.cancel and Config.Cancel then
                look.keys = { { key = Config.Cancel.key, text = L.give_up } }
            end
        end
        if entry.show == "prompt" and mine.since then
            look.fill = math.max(1, mine.duration - (now - mine.since))
        end
    elseif p.ends and p.ends > now then
        text = L.cooling:format(Rules.clock(math.ceil((p.ends - now) / 1000)))
    else
        text = entry.text or L.press:format(entry.label)
        p.hold, look.hold = entry.hold, entry.hold
    end
    p.look = look
    RavenPoints.retext(p, text)
end

local ticking = false

--@ Counts the cooldown down while the player stands there
local function tick()
    if ticking then
        return
    end
    ticking = true
    CreateThread(function()
        while true do
            local p, now = RavenPoints.active(), GetGameTimer()
            if not p or not p.ends or mine then
                break
            end
            if p.ends <= now then
                p.ends = nil
            end
            refresh(p)
            if not p.ends then
                break
            end
            Wait((p.ends - now - 1) % 1000 + 1)
        end
        ticking = false
    end)
end

local function cool(p, seconds)
    p.ends = seconds > 0 and GetGameTimer() + seconds * 1000 or nil
    if not (mine and mine.point == p) then
        refresh(p)
        tick()
    end
end

--@ place is the number of a point or the coords of a prop
local function pointAt(entry, place)
    if type(place) == "number" then
        return placed[entry.index] and placed[entry.index][place]
    end
    return place and Props.at(entry, place, tonumber(Config.SameProp) or 0.7)
end

local function moves(entry)
    return entry.roam ~= nil or entry.gone or entry.open ~= nil and entry.hide.closed == true
end

--@ The server says which points are there of a job that moves. Every other job always has all of them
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

--@ The heading of a point turns its prop and ped. They stand at the coords, only the text and the reach are height above them
local function turned(look, point, height, usual)
    if not look or not look.model then
        return nil
    end
    local out = {}
    for key, value in pairs(look) do
        out[key] = value
    end
    out.heading = point.heading or look.heading
    out.offset = (tonumber(look.offset) or usual) - height
    return out
end

--@ The server is asked how long the place still rests. Nobody hears about places they are not at
local function entered(p)
    if p.ends then
        tick()
    end
    local rule = p.job.cooldown
    if rule.server or rule.point or rule.player then
        TriggerServerEvent("raven_stealjobs:look", p.job.index, p.index or p.at)
    end
end

local function exited(p)
    p.ends = nil
    refresh(p)
end

local function add(entry, fields)
    fields.key, fields.job, fields.vehicle = entry.name, entry, false
    fields.marker, fields.title = entry.marker, entry.title
    fields.canSee = function()
        return may(entry)
    end
    fields.onEnter, fields.onExit = entered, exited
    refresh(fields)
    return RavenPoints.add(fields)
end

local function addProp(entry, entity, coords)
    Debug.tell(entry, entity, coords)
    return add(entry, { prop = entity, at = coords, coords = vector3(coords.x, coords.y, coords.z + entry.height), radius = entry.radius })
end

local function arrange()
    for index, points in pairs(placed) do
        for number, point in pairs(points) do
            point.hidden = not there(book.jobs[index], number)
        end
    end
end

local function build()
    RavenPoints.clear()
    Props.forget()
    placed = {}
    for _, entry in ipairs(book.jobs) do
        placed[entry.index] = {}
        for _, point in ipairs(entry.points) do
            local at = point.coords
            placed[entry.index][point.index] = add(entry, {
                index = point.index,
                coords = vector3(at.x, at.y, at.z + entry.height),
                radius = point.radius,
                heading = point.heading,
                blip = entry.blip,
                object = turned(entry.object, point, entry.height, 0.0),
                ped = turned(entry.ped, point, entry.height, -1.0),
            })
        end
    end
    arrange()
    RavenPoints.refreshBlips()
end

spots = GlobalState[STATE] or {}
AddStateBagChangeHandler(STATE, "global", function(_, _, value)
    local before = spots
    spots = type(value) == "table" and value or {}
    arrange()
    RavenPoints.refreshBlips()
    for _, entry in ipairs(book.jobs) do
        local key = tostring(entry.index)
        local was, now = before[key], spots[key]
        if entry.roam and entry.roam.tell and not entry.gone and was and now and #was > 0 and #now > 0 and table.concat(was, ",") ~= table.concat(now, ",")
            and may(entry) then
            tell("moved_on", "info", entry.label)
        end
    end
end)

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    job = Config.FrameworkJob(data and data.job)
    build()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(newJob)
    job = Config.FrameworkJob(newJob)
    RavenPoints.refreshBlips()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        job = Config.FrameworkJob()
        build()
    end
end)

---@return boolean asked The server answers with the theft or a message
local function press(p)
    if mine or asked or after or next(blocked) or p.ends and p.ends > GetGameTimer() then
        return false
    end
    local allowed, why = RavenHooks.allow("CanSteal", theftOf({ job = p.job, point = p }))
    if not allowed then
        tell(why, "error")
        return false
    end
    asked = { job = p.job, point = p }
    TriggerServerEvent("raven_stealjobs:start", p.job.index, p.index or p.at)
    return true
end

--@ The key came up. Before the server answered it counts too
local function release()
    local theft = mine or asked
    if theft and theft.job.holding then
        TriggerServerEvent("raven_stealjobs:stop", true)
    end
end

RavenPoints.holdInput(Config.Interact.command, L.interact, Config.Interact.key, press, release)

local function stop()
    if not mine or not mine.job.cancel then
        return false
    end
    TriggerServerEvent("raven_stealjobs:stop")
    return true
end

if Config.Cancel then
    RegisterCommand(Config.Cancel.command, stop, false)
    RegisterKeyMapping(Config.Cancel.command, L.give_up, "keyboard", Config.Cancel.key)
end

--@ The player looks at what they steal from
local function face(p)
    local me = PlayerPedId()
    local entity = p.prop or p.object_entity or p.ped_entity
    if entity and DoesEntityExist(entity) then
        local gap = GetEntityCoords(entity) - GetEntityCoords(me)
        SetEntityHeading(me, GetHeadingFromVector_2d(gap.x, gap.y))
    elseif p.heading then
        SetEntityHeading(me, p.heading + 0.0)
    end
end

--@ Where effects with at = "target" show up. A prop of the map is not one raven_lib placed, so it only stands in here
local function targetOf(p)
    if p and p.prop then
        return { object_entity = p.prop, coords = p.coords }
    end
    return p
end

local function control(theft)
    local list = theft.job.controls
    if list == nil then
        list = Config.Controls
    end
    if type(list) ~= "table" or #list == 0 then
        return
    end
    CreateThread(function()
        while mine == theft do
            for i = 1, #list do
                DisableControlAction(0, list[i], true)
            end
            Wait(0)
        end
    end)
end

RegisterNetEvent("raven_stealjobs:refused", function()
    asked = nil
end)

RegisterNetEvent("raven_stealjobs:started", function(jobIndex)
    local entry = book.jobs[jobIndex]
    if not entry then
        return
    end
    local point = asked and asked.job == entry and asked.point or RavenPoints.active()
    asked = nil
    point = point and point.job == entry and point or nil
    mine = { job = entry, point = point, act = RavenAct.start({}, -1), work = Effects.play(nil) }
    if point then
        refresh(point)
    end
    control(mine)
    RavenHooks.run("BlockInventory", true)
    RavenHooks.run("Started", theftOf(mine))
end)

local function showBar(theft)
    CreateThread(function()
        if mine ~= theft then
            return
        end
        theft.bar = true
        --@ The key in front of the text is for the prompt
        local text = (theft.job.working or L.working):gsub("^%[[^%]]*%]%s*", "")
        local done = RavenHooks.ask("Progress", true, text, theft.duration, theft.job.cancel)
        local ours = theft.bar
        theft.bar = nil
        if ours and done == false and mine == theft then
            stop()
        end
    end)
end

--@ The game is over when there was one, the time begins
RegisterNetEvent("raven_stealjobs:working", function(duration)
    local theft = mine
    if not theft then
        return
    end
    theft.since, theft.duration = GetGameTimer(), duration
    local entry, point = theft.job, theft.point
    local act = #entry.act > 0 and entry.act[math.random(#entry.act)] or {}
    if point and act.face ~= false then
        face(point)
    end
    theft.act.stop()
    theft.act = RavenAct.start(act, -1)
    theft.spot = { ped = PlayerPedId(), point = targetOf(point), own = true }
    Effects.play(entry.effects.start, theft.spot)
    theft.work = Effects.play(entry.effects.work, theft.spot, true)
    if point then
        refresh(point)
    end
    if entry.show == "bar" then
        showBar(theft)
    end
end)

--@ What the player does when it is over: a pose, a fall, a wound
local function follow(theft, look)
    local ped = PlayerPedId()
    local run = { act = RavenAct.start(look.act or {}, -1) }
    after = run
    if look.hurt then
        SetEntityHealth(ped, math.max(math.min(GetEntityHealth(ped), HEALTH_LEAST), math.floor(GetEntityHealth(ped) - look.hurt)))
    end
    if look.ragdoll then
        SetPedToRagdoll(ped, math.floor(look.ragdoll), math.floor(look.ragdoll), 0, false, false, false)
    end
    CreateThread(function()
        Wait(look.duration)
        if after == run then
            after = nil
            run.act.stop()
            RavenHooks.run("BlockInventory", false)
        end
    end)
end

--@ seconds until this player can use the place again, given is how many things they got
RegisterNetEvent("raven_stealjobs:ended", function(ending, seconds, given)
    local theft, outcome = mine, Rules.ENDS[ending]
    if not theft or not outcome then
        return
    end
    mine = nil
    theft.act.stop()
    theft.work.stop()
    if theft.bar then
        theft.bar = nil
        RavenHooks.run("ProgressOver")
    end
    if theft.point then
        cool(theft.point, seconds)
    end
    Effects.play(theft.job.effects[outcome], theft.spot or { ped = PlayerPedId(), point = targetOf(theft.point), own = true })
    if outcome == "success" then
        tell(given > 0 and "stolen" or "nothing", given > 0 and "success" or "info")
    elseif outcome == "failed" then
        tell("failed", "error")
    end
    local look = theft.job.after[outcome]
    if look then
        follow(theft, look)
    else
        RavenHooks.run("BlockInventory", false)
    end
    RavenHooks.run("Ended", theftOf(theft), outcome)
end)

--@ told is true when the player pressed the key at a place that rests
--@ Cooldowns started over. Another one can still run, so the place is asked for again
RegisterNetEvent("raven_stealjobs:reset", function(jobIndex)
    local p, entry = RavenPoints.active(), book.jobs[jobIndex]
    if p and p.ends and (not entry or entry.cooldown.group == p.job.cooldown.group) then
        cool(p, 0)
        entered(p)
    end
end)

RegisterNetEvent("raven_stealjobs:cool", function(jobIndex, place, seconds, told)
    local entry = book.jobs[jobIndex]
    local p = entry and pointAt(entry, place)
    if p then
        cool(p, seconds)
    end
    if told then
        tell("cooling", "error", Rules.clock(seconds))
    end
end)

RegisterNetEvent("raven_stealjobs:alert", function(jobIndex, coords)
    local entry = book.jobs[jobIndex]
    if entry then
        Alert.show(entry, coords)
    end
end)

local function endTheirs(playerId, run)
    if theirs[playerId] and (not run or theirs[playerId] == run) then
        theirs[playerId].stop()
        theirs[playerId] = nil
    end
end

--@ Somebody close by steals. moment is 0 when it begins and value the ms it takes, later the number of the end and the seconds
--@ the place rests
RegisterNetEvent("raven_stealjobs:nearby", function(playerId, jobIndex, place, moment, value)
    local entry = book.jobs[jobIndex]
    local player = GetPlayerFromServerId(playerId)
    endTheirs(playerId)
    if not entry then
        return
    end
    local p = pointAt(entry, place)
    if moment ~= 0 and p and value and GetGameTimer() + value * 1000 > (p.ends or 0) then
        cool(p, value)
    end
    if player == -1 then
        return
    end
    local spot = { ped = GetPlayerPed(player), point = targetOf(p) }
    if moment ~= 0 then
        Effects.play(entry.effects[Rules.ENDS[moment]], spot)
        return
    end
    Effects.play(entry.effects.start, spot)
    if RavenThings.seen(entry.effects.work) then
        local run = Effects.play(entry.effects.work, spot, true)
        theirs[playerId] = run
        CreateThread(function()
            Wait((value or 0) + LATE_MS)
            endTheirs(playerId, run)
        end)
    end
end)

Props.start(book.jobs, may, addProp, function()
    return mine ~= nil or asked ~= nil
end)
Debug.start(book.jobs)

--@ Steals from the place the player stands at, like the key does
---@return boolean asked The server has to say yes as well
exports("steal", function()
    local p = RavenPoints.active()
    return p ~= nil and press(p)
end)

exports("stop", stop)

exports("isStealing", function()
    return mine ~= nil
end)

--@ { job, label, coords, point } while the player steals, nil otherwise
exports("getTheft", function()
    return mine and theftOf(mine) or nil
end)

--@ true takes the key away while the player is handcuffed or in a game of yours. It comes back when every script that took it
--@ gave it back or stopped
exports("block", function(value)
    blocked[GetInvokingResource() or GetCurrentResourceName()] = value == true or nil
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
    end
    if after then
        after.act.stop()
    end
    if mine or after then
        RavenHooks.run("BlockInventory", false)
    end
    mine, after = nil, nil
    for playerId in pairs(theirs) do
        endTheirs(playerId)
    end
    Effects.clear()
    Props.stop()
    Alert.clear()
    Debug.stop()
end)
