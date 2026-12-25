MedicDown = {}

--@ Who is down. The server reads the health itself, sets Player(id).state.isDead, keeps the time and decides when somebody gets up.
--@ Everything that brings somebody back goes through Down.raise

local Down, Medics, Modes, Cases, Fees = MedicDown, MedicMedics, MedicModes, MedicCases, MedicFees
local Time, Mode, Wire = MedicWait, MedicMode, MedicWire

local features <const>, settings <const> = Medics.book.features, Medics.book.settings
local HEARTBEAT <const>, CONFIRM <const> = 30, { 0, 400, 1000, 1500 }
--@ ms the client has to get up after it was told, how often it is told, and seconds somebody who came back has to lie down again
local RISE_MS <const>, RISE_TRIES <const>, SETTLE <const> = 5000, 6, 60
--@ Seconds of being up without help until it is reported
local WRONG <const> = 5
local EXEMPT_MS <const> = 10000

--@ { [playerId] = down }
local downs = {}
--@ { [playerId] = { at, tries, send, acked } } was told to get up, the server still sees no health
local rising = {}
--@ Players whose health the server saw above zero, a new ped has none for a moment
local seen = {}
--@ { [playerId] = true } what the table says about them is still being read
local loading = {}
--@ { [playerId] = { data, again } } a death they reported is being looked at
local hints = {}
local listeners = { down = {}, ending = {}, up = {} }

local function tell(kind, ...)
    for _, run in ipairs(listeners[kind]) do
        run(...)
    end
end

--@ "down" run(playerId, down), "ending" run(playerId, down, how) right before they are up, and "up" run(playerId, down, identifier of the
--@ medic or nil), also for somebody who left
---@param kind string
function Down.on(kind, run)
    listeners[kind][#listeners[kind] + 1] = run
end

---@return table|nil
function Down.of(playerId)
    return downs[playerId]
end

---@return table<integer, table>
function Down.all()
    return downs
end

local function health(playerId)
    local ped = GetPlayerPed(playerId)
    if not ped or ped == 0 then
        return nil
    end
    return GetEntityHealth(ped)
end

local function isUp(playerId)
    local value = health(playerId)
    if value == nil then
        return nil
    end
    return value > settings.death.health
end

---@return vector3|nil
function Down.coords(playerId)
    local ped = GetPlayerPed(playerId)
    return ped and ped ~= 0 and GetEntityCoords(ped) or nil
end

--@ Meters between two players, nil when one has no body or they are in different routing buckets
---@return number|nil
function Down.gap(a, b)
    local at, there = Down.coords(a), Down.coords(b)
    return at and there and GetPlayerRoutingBucket(a) == GetPlayerRoutingBucket(b) and #(at - there) or nil
end

local function flag(playerId, value)
    Player(playerId).state:set("isDead", value, true)
end

--@ Seconds somebody lies there, without the time they were away
function Down.lain(down)
    return math.max(0, os.time() - down.since - down.away)
end

local function expires(playerId)
    local entry = Modes.of(playerId)
    if entry then
        return entry.mode.expire
    end
    return features.expire ~= false
end

--@ What the export getDown answers and what other scripts get
function Down.public(playerId, down)
    local entry = Modes.of(playerId)
    return {
        id = down.id, playerId = playerId, identifier = down.identifier, name = down.name, since = down.since, till = down.till, left = Time.left(down.till, os.time()),
        kind = down.kind, coords = vector3(down.x, down.y, down.z), cause = down.cause, killer = down.killer, called = down.called > 0 and down.called or nil,
        mode = entry and entry.mode.name or nil,
    }
end

--@ Sends the screen of somebody who is down. The client counts by itself, so this only runs when something changed
function Down.show(playerId)
    local down = downs[playerId]
    if not down then
        return
    end
    local now, entry = os.time(), Modes.of(playerId)
    local mode = entry and entry.mode
    local medics = features.call and (not mode or mode.call) and Medics.count() or 0
    local row = {
        left = Time.left(down.till, now), since = Down.lain(down), expires = expires(playerId), called = down.called > 0,
        giveup = not mode and features.giveup and math.max(0, settings.giveup.after - Down.lain(down)) or false,
        medics = medics > 0 and medics or false,
        members = not mode and down.members or false,
        call = math.max(0, down.callAgain - now), ring = math.max(0, down.ringAgain - now),
    }
    if mode and mode.killer and down.killer then
        row.killer, row.weapon, row.health = down.killerName, down.cause, down.killerHealth
    end
    TriggerClientEvent("raven_ambulance:down", playerId, Wire.down.pack(row), mode and Mode.pack(mode, entry.used, now) or nil, entry and entry.stamp or nil)
end

local function finishLay(playerId, down)
    downs[playerId] = down
    rising[playerId] = nil
    flag(playerId, true)
    Down.show(playerId)
    tell("down", playerId, down)
    local about = Down.public(playerId, down)
    TriggerEvent("raven_ambulance:downed", playerId, about)
    RavenHooks.run("Downed", playerId, about)
end

--@ data is what the player's game said about it. Only the weapon is taken from it, and only when the server does not know it
local function readKiller(playerId, data)
    local ped = GetPlayerPed(playerId)
    local cause = math.tointeger(GetPedCauseOfDeath(ped)) or 0
    if cause == 0 and type(data) == "table" then
        cause = math.tointeger(tonumber(data.deathCause)) or 0
    end
    local source, killer = GetPedSourceOfDeath(ped), nil
    if source and source ~= 0 and DoesEntityExist(source) and GetEntityType(source) == 2 then
        source = GetPedInVehicleSeat(source, -1)
    end
    if source and source ~= 0 and DoesEntityExist(source) then
        killer = IsPedAPlayer(source) and NetworkGetEntityOwner(source) or nil
    end
    if killer == playerId or killer and not GetPlayerName(killer) then
        killer = nil
    end
    return cause, killer
end

local function lay(playerId, data)
    local player = Config.FrameworkPlayer(playerId)
    if not player or downs[playerId] then
        return
    end
    local now, at, entry = os.time(), Down.coords(playerId) or vector3(0.0, 0.0, 0.0), Modes.of(playerId)
    local seconds, kind = Time.first(settings.wait, player.duty and player.job or nil, Medics.count())
    local cause, killer = readKiller(playerId, data)
    local by = killer and Config.FrameworkPlayer(killer)
    local down = {
        id = Cases.number(), identifier = player.identifier, name = player.name(), kind = kind, since = now, till = now + seconds, away = 0, called = 0, callAgain = 0, ringAgain = 0,
        cause = cause, killer = killer, killerName = by and by.name() or nil, killerHealth = by and math.max(0, math.min(100, (health(killer) or 100) - 100)) or nil,
        x = at.x + 0.0, y = at.y + 0.0, z = at.z + 0.0, label = entry and entry.mode.label or nil, settled = true, wrong = 0,
    }
    down.saved = not entry or entry.mode.save
    if down.saved then
        Cases.down(down)
    end
    finishLay(playerId, down)
    Config.FrameworkLog("Down", ("%s went down"):format(down.name), playerId, nil, { case = down.id, cause = cause })
end

---@return boolean dead
local function confirm(playerId)
    for _, ms in ipairs(CONFIRM) do
        Wait(ms)
        if downs[playerId] then
            return false
        end
        local rise = rising[playerId]
        if isUp(playerId) == false and (not rise or rise.acked) then
            rising[playerId] = nil
            return true
        end
    end
    return false
end

--@ The player's game says that they died. Only the health the server sees counts, it can be a moment late. One look at a time, a report in
--@ the meantime makes it look once more
function Down.hint(playerId, data)
    local hint = hints[playerId]
    if hint then
        hint.data, hint.again = data, true
        return
    end
    hint = { data = data }
    hints[playerId] = hint
    CreateThread(function()
        local until_ms = GetGameTimer() + 10000
        while loading[playerId] and GetGameTimer() < until_ms do
            Wait(200)
        end
        local dead
        repeat
            hint.again = false
            dead = confirm(playerId)
        until dead or not hint.again or downs[playerId]
        hints[playerId] = nil
        if dead then
            lay(playerId, hint.data)
        end
    end)
end

--@ The client says that it got up. That only ends the time it has for it
function Down.acked(playerId)
    local rise = rising[playerId]
    if rise then
        rise.acked = true
    end
end

--@ Gets somebody up. Between the hook and the end nothing waits, so nobody gets up twice and no item is lost
---@param how string one of MedicWire.ENDS
---@param options table|nil { by, health, armour, place, least, fee, price, counts, check = fun(): boolean, string|nil, sure }
---@return boolean ok, string|nil why a key of config.locale.lua or a text of a hook
function Down.raise(playerId, how, options)
    options = options or {}
    local down = downs[playerId]
    if not down then
        return false, "not_down"
    elseif down.raising then
        return false, "busy"
    end
    local ok, why = true, nil
    if not options.sure then
        down.raising = true
        ok, why = RavenHooks.allow("WillRevive", playerId, how, options.by)
        if ok and options.place then
            Config.Carry.free(playerId)
        end
        down.raising = nil
        if downs[playerId] ~= down then
            return false, "not_down"
        end
    end
    if ok and options.check then
        ok, why = options.check()
    end
    if not ok then
        return false, why or "not_now"
    end

    local now, entry = os.time(), Modes.of(playerId)
    local place, about = options.place, Down.public(playerId, down)
    downs[playerId] = nil
    if place then
        Config.FrameworkExempt(playerId, EXEMPT_MS)
    end
    local send = { options.health or 100, options.armour or false, place and { place.x, place.y, place.z, place.w or 0.0 } or false }
    rising[playerId] = { at = GetGameTimer(), tries = 1, send = send }
    flag(playerId, false)
    if how == "accepted" then
        TriggerClientEvent("raven_ambulance:accepted", playerId)
    else
        TriggerClientEvent("raven_ambulance:up", playerId, table.unpack(send, 1, 3))
    end

    local medic = options.by and options.by ~= playerId and Config.FrameworkPlayer(options.by) or nil
    local fee, case = options.fee or 0, nil
    if not entry or entry.mode.record or fee > 0 then
        case = {
            id = down.id, how = Wire.END[how], patient = down.identifier, patientName = down.name, medic = medic and medic.identifier, medicName = medic and medic.name(), since = down.since,
            called = down.called, ended = now, cause = down.cause, mode = entry and entry.mode.label or down.label, place = options.price or "", x = down.x, y = down.y, z = down.z,
            fee = fee, step = Fees.first(fee), counts = medic ~= nil and options.counts ~= false,
        }
    end
    tell("ending", playerId, down, how)
    if case or down.saved then
        Cases.close(down.identifier, down.saved and down or nil, case)
    end
    if options.least and next(options.least) then
        --@ The framework sets its statuses back a moment after somebody is alive again
        SetTimeout(6000, function()
            if Config.FrameworkPlayer(playerId) and not downs[playerId] then
                Config.FrameworkLeast(playerId, options.least)
            end
        end)
    end
    tell("up", playerId, down, medic and medic.identifier or nil)
    if how == "expired" then
        TriggerEvent("raven_ambulance:expired", playerId, about)
        RavenHooks.run("Expired", playerId, about)
    end
    TriggerEvent("raven_ambulance:revived", playerId, how, options.by, about)
    RavenHooks.run("Revived", playerId, how, options.by, about)
    if how == "giveup" then
        Config.FrameworkLog("Gave up", ("%s gave up"):format(down.name), playerId, nil, { case = down.id, fee = fee })
    elseif how ~= "expired" and how ~= "respawn" and how ~= "leave" and how ~= "accepted" then
        Config.FrameworkLog("Revived", ("%s was brought back (%s)"):format(down.name, how), medic and options.by or playerId, medic and { { name = "Patient", value = down.name } } or nil,
            { case = down.id, how = how, patient = down.identifier, fee = fee })
    end
    return true
end

--@ Where somebody wakes up who is sent to a hospital
function Down.hospital(down)
    return MedicSettings.hospital(settings, down)
end

function Down.giveUp(playerId)
    local down = downs[playerId]
    if not down then
        return false, "not_down"
    elseif not features.giveup or Modes.of(playerId) then
        return false, "not_now"
    end
    --@ The clock of the player can be a second ahead
    local early = settings.giveup.after - Down.lain(down)
    if early > 1 then
        if early > 5 then
            Config.FrameworkFlag(playerId, ("gave up %d s before it is possible"):format(early))
        end
        return false, "too_early"
    end
    local rule = settings.giveup
    return Down.raise(playerId, "giveup", { place = Down.hospital(down), health = rule.health, least = rule.least, fee = rule.fee, check = function()
        return not Modes.of(playerId)
    end })
end

local function chose(playerId, name, action)
    TriggerEvent("raven_ambulance:chose", playerId, name, action.id, action.kind)
    RavenHooks.run("Chose", playerId, name, action.id, action.kind)
end

--@ Somebody pressed a button of an event
---@param index integer its place in the actions
---@param stamp integer the screen they pressed it on, an old one does nothing
---@param help fun(playerId: integer, down: table, entry: table): boolean, string|nil calls the team
function Down.act(playerId, index, stamp, help)
    local down, entry = downs[playerId], Modes.of(playerId)
    local action = entry and entry.mode.actions[index]
    if not down or not entry or entry.stamp ~= stamp or not action then
        return false, "not_now"
    end
    local name = entry.mode.name
    local why, early = Mode.refuses(entry.mode, action, entry.used, Down.lain(down) + 1)
    if why then
        if early and early > 5 then
            Config.FrameworkFlag(playerId, ("pressed %s of %s %d s too early"):format(action.id, name, math.floor(early)))
        end
        return false, why
    end
    if action.kind == "help" then
        local ok, reason = help(playerId, down, entry)
        if not ok then
            return false, reason
        end
    elseif action.kind == "respawn" or action.kind == "leave" then
        local leaves = action.kind == "leave"
        local ok, reason = Down.raise(playerId, action.kind, {
            place = action.at or leaves and Down.hospital(down) or nil, armour = action.armour, fee = action.fee,
            health = action.health or (leaves and settings.events.leave or settings.events.health),
            check = function()
                if Modes.of(playerId) ~= entry then
                    return false, "not_now"
                elseif not leaves then
                    local again = Mode.refuses(entry.mode, entry.mode.actions[index], entry.used, Down.lain(down) + 1)
                    if again then
                        return false, again
                    end
                    entry.used = entry.used + 1
                end
                return true
            end,
        })
        if not ok then
            return false, reason
        end
        if leaves then
            Modes.clear(playerId)
        end
    end
    chose(playerId, name, action)
    return true
end

--@ The mode of somebody changed or went away
function Down.modeChanged(playerId)
    local down, entry = downs[playerId], Modes.of(playerId)
    if down then
        down.label = entry and entry.mode.label or down.label
        Down.show(playerId)
    end
end

--@ Somebody joined, or the resource started while they were here
---@param started boolean|nil
function Down.join(playerId, started)
    local player = Config.FrameworkPlayer(playerId)
    if not player or loading[playerId] then
        return
    end
    loading[playerId] = true
    local identifier = player.identifier
    local function here()
        local now = Config.FrameworkPlayer(playerId)
        return now ~= nil and now.identifier == identifier
    end
    local saved = Cases.of(identifier, here)
    loading[playerId] = nil
    if not here() or downs[playerId] then
        return
    elseif not saved then
        --@ They died while this resource did not run
        if started then
            Down.hint(playerId)
        end
        return
    end
    local now = os.time()
    local down = {
        id = saved.id, identifier = identifier, name = player.name(), kind = saved.kind, since = saved.since, till = Time.again(settings.wait, saved, now),
        away = saved.away + (settings.wait.away and 0 or math.max(0, now - saved.seen)), called = saved.called, callAgain = saved.called > 0 and saved.called + settings.calls.medic.cooldown or 0,
        ringAgain = 0, cause = saved.cause, x = saved.x, y = saved.y, z = saved.z, label = saved.label, saved = true, wrong = 0, laid = now,
    }
    if started and isUp(playerId) then
        --@ Somebody helped them while this resource did not run
        downs[playerId] = down
        Down.raise(playerId, "accepted", { sure = true })
        rising[playerId] = nil
        return
    end
    local till = Time.shorter(settings.wait, down, Medics.count(), now)
    if till then
        down.till, down.kind = till, Time.FEW
    end
    Cases.change(down)
    finishLay(playerId, down)
end

function Down.leave(playerId)
    local down = downs[playerId]
    if down then
        downs[playerId] = nil
        if down.saved then
            Cases.away(down)
        end
        tell("up", playerId, down)
    end
    rising[playerId], seen[playerId], loading[playerId] = nil, nil, nil
end

--@ The screen says how many medics are on duty, and with fewer of them the time gets shorter
function Down.medicsChanged(count)
    local now = os.time()
    for playerId, down in pairs(downs) do
        local till = Time.shorter(settings.wait, down, count, now)
        if till then
            down.till, down.kind = till, Time.FEW
            if down.saved then
                Cases.change(down)
            end
        end
        local entry = Modes.of(playerId)
        if till or features.call and (not entry or entry.mode.call) then
            Down.show(playerId)
        end
    end
end

local function expire(playerId, down)
    local rule = settings.expire
    local ok = Down.raise(playerId, "expired", { place = rule.hospital and Down.hospital(down) or nil, health = rule.health, least = rule.least, fee = rule.fee, check = function()
        return expires(playerId)
    end })
    if not ok then
        down.again = os.time() + 5
    end
end

--@ Somebody who is down has health again
local function wrong(playerId, down, now)
    if not down.settled and now - (down.laid or now) < SETTLE then
        return
    end
    if settings.death.accept then
        Down.raise(playerId, "accepted", { sure = true })
        return
    end
    down.wrong = down.wrong + 1
    TriggerClientEvent("raven_ambulance:lie", playerId)
    if down.wrong == WRONG then
        Config.FrameworkFlag(playerId, "got up without help while they are down")
    end
end

local function look(playerId, down, now)
    if down.raising then
        return
    end
    local up = isUp(playerId)
    if up == false then
        down.settled, down.wrong = true, 0
    elseif up then
        wrong(playerId, down, now)
        if downs[playerId] ~= down then
            return
        end
    end
    if now >= down.till and now >= (down.again or 0) and expires(playerId) then
        CreateThread(function()
            expire(playerId, down)
        end)
    end
end

--@ Somebody who was told to get up and still has no health is told again
local function lookRising(playerId, rise)
    if isUp(playerId) then
        rising[playerId] = nil
        return
    end
    local ms = GetGameTimer()
    if ms - rise.at < RISE_MS then
        return
    end
    if rise.tries >= RISE_TRIES or not Config.FrameworkPlayer(playerId) then
        rising[playerId] = nil
        return
    end
    rise.at, rise.tries = ms, rise.tries + 1
    TriggerClientEvent("raven_ambulance:up", playerId, table.unpack(rise.send, 1, 3))
end

--@ Copies, the tables change while they are gone through
local function each(list, run)
    local ids = {}
    for playerId in pairs(list) do
        ids[#ids + 1] = playerId
    end
    for _, playerId in ipairs(ids) do
        if list[playerId] then
            run(playerId, list[playerId])
        end
    end
end

--@ Everybody, a part of them at a time, for a death no game reported
local function scan()
    local every = settings.death.scan
    if every <= 0 then
        return
    end
    CreateThread(function()
        while true do
            local list = GetPlayers()
            local slice = math.max(1, math.ceil(#list / (every * 4)))
            for i, id in ipairs(list) do
                local playerId = tonumber(id)
                if not downs[playerId] and not rising[playerId] and not loading[playerId] then
                    local up = isUp(playerId)
                    if up then
                        seen[playerId] = true
                    elseif up == false and seen[playerId] then
                        seen[playerId] = nil
                        Down.hint(playerId)
                    end
                end
                if i % slice == 0 then
                    Wait(250)
                end
            end
            Wait(#list == 0 and every * 1000 or 250)
        end
    end)
end

function Down.start()
    CreateThread(function()
        while true do
            local now = os.time()
            each(downs, function(playerId, down)
                look(playerId, down, now)
            end)
            each(rising, lookRising)
            Wait(1000)
        end
    end)
    CreateThread(function()
        while true do
            Wait(HEARTBEAT * 1000)
            if Cases.ready() and next(downs) then
                local ok, err = pcall(Config.DatabaseDownsSeen, os.time())
                if not ok then
                    Console.warning("cases", "the time of everybody who is down could not be saved: %s", tostring(err))
                end
            end
        end
    end)
    scan()
end

--@ Nothing may change isDead but this resource
AddStateBagChangeHandler("isDead", nil, function(bagName, _, value)
    local playerId = tonumber(bagName:match("^player:(%d+)$"))
    if not playerId then
        return
    end
    local truth = downs[playerId] ~= nil
    if (value == true) ~= truth then
        SetTimeout(0, function()
            if GetPlayerName(playerId) then
                flag(playerId, downs[playerId] ~= nil)
            end
        end)
    end
end)

--@ Without this resource nobody keeps the state
function Down.stop()
    for playerId in pairs(downs) do
        flag(playerId, false)
    end
end

return Down
