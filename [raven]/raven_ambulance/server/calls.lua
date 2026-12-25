MedicCalls = {}

--@ Calling for help: the medics on duty, the own gang, the team of an event. Who gets a call sees the place on the map. The call of the
--@ medics stays there until the player is up, also for a medic who comes on duty later

local Calls, Down, Medics, Modes, Cases, Dispatch = MedicCalls, MedicDown, MedicMedics, MedicModes, MedicCases, MedicDispatch
local Wire = MedicWire

local features <const>, settings <const> = Medics.book.features, Medics.book.settings
--@ ms between two looks at how far the medics and the team are, and meters a distance has to change to be sent
local LOOK_MS <const>, STEP <const> = 2000, 5

--@ { [case] = playerId } who waits for a medic
local open = {}

local function send(to, down, playerId, kind, quiet)
    local at = Down.coords(playerId) or down
    TriggerClientEvent("raven_ambulance:call", to, down.id, Wire.CALL[kind], down.name, at.x, at.y, at.z, quiet or nil)
end

local function allowed(playerId, who)
    local ok, why = RavenHooks.allow("WillCall", playerId, who)
    return ok, why or "not_now"
end

local function called(playerId, who, down)
    TriggerEvent("raven_ambulance:called", playerId, who, Down.public(playerId, down))
end

--@ { [identifier] = { times = { os.time, ... }, paused } } who gave up while a medic was on the way
local played = {}

--@ Whether somebody can not call for a while, and for how many minutes
---@return integer|nil minutes
local function paused(identifier)
    local entry = played[identifier]
    local left = entry and entry.paused and entry.paused - os.time() or 0
    return left > 0 and math.ceil(left / 60) or nil
end

if features.calm then
    Down.on("ending", function(_, down, how)
        if how ~= "giveup" or not Dispatch.coming(down.id) then
            return
        end
        local rule, now = settings.calm, os.time()
        for identifier, entry in pairs(played) do
            if (entry.paused or 0) <= now and now - entry.times[#entry.times] > rule.within then
                played[identifier] = nil
            end
        end
        local times = {}
        for _, at in ipairs(played[down.identifier] and played[down.identifier].times or {}) do
            if now - at <= rule.within then
                times[#times + 1] = at
            end
        end
        times[#times + 1] = now
        played[down.identifier] = { times = times, paused = #times >= rule.count and now + rule.pause or nil }
    end)
end

---@return boolean ok, string|nil why, any value
function Calls.medic(playerId)
    local down, entry = Down.of(playerId), Modes.of(playerId)
    if not down then
        return false, "not_down"
    elseif paused(down.identifier) then
        return false, "call_paused", paused(down.identifier)
    elseif not features.call or entry and not entry.mode.call then
        return false, "not_now"
    elseif Medics.count() == 0 then
        return false, "no_medic"
    elseif down.callAgain > os.time() then
        return false, "call_wait"
    end
    local ok, why = allowed(playerId, "medic")
    if not ok or Down.of(playerId) ~= down then
        return false, why
    end
    down.called = os.time()
    down.callAgain = down.called + settings.calls.medic.cooldown
    open[down.id] = playerId
    if down.saved then
        Cases.change(down)
    end
    local quiet = Dispatch.asks()
    for medicId in pairs(Medics.all()) do
        send(medicId, down, playerId, "medic", quiet)
    end
    Down.show(playerId)
    Dispatch.called(playerId, down, quiet)
    called(playerId, "medic", down)
    Config.FrameworkLog("Medic called", ("%s called a medic"):format(down.name), playerId, nil, { case = down.id })
    return true
end

---@return boolean ok, string|nil why
function Calls.gang(playerId)
    local down, rule = Down.of(playerId), settings.calls.gang
    if not down then
        return false, "not_down"
    elseif not features.gang or Modes.of(playerId) then
        return false, "not_now"
    elseif down.ringAgain > os.time() then
        return false, "call_wait"
    end
    --@ Taken before anything waits, a second press in the meantime does nothing
    local before = down.ringAgain
    down.ringAgain = os.time() + rule.cooldown
    local function no(why)
        down.ringAgain = before
        return false, why
    end
    local player = Config.FrameworkPlayer(playerId)
    if not player or rule.item and player.count(rule.item) < 1 then
        return no("no_radio")
    end
    local ok, why = allowed(playerId, "gang")
    if not ok then
        return no(why)
    end
    local members = Config.Gang.members(playerId, rule.types)
    if not members or #members == 0 then
        return no("no_gang")
    elseif Down.of(playerId) ~= down then
        return false, "not_down"
    end
    for _, memberId in ipairs(members) do
        send(memberId, down, playerId, "gang")
    end
    Down.show(playerId)
    called(playerId, "gang", down)
    return true
end

--@ The team of an event, see Down.act
function Calls.team(playerId, down, entry)
    local now = os.time()
    if (entry.askAgain or 0) > now then
        return false, "call_wait"
    end
    --@ Taken before the hook waits, a second press in the meantime does nothing
    entry.askAgain = now + settings.events.ask
    local ok, why = allowed(playerId, "team")
    if not ok then
        entry.askAgain = nil
        return false, why
    end
    for _, memberId in ipairs(entry.mode.team) do
        if memberId ~= playerId and not Down.of(memberId) and GetPlayerName(memberId) then
            send(memberId, down, playerId, "team")
        end
    end
    called(playerId, "team", down)
    return true
end

--@ How many of the gang are here, for the button. Asked once for each death
local function members(playerId, down)
    if not features.gang or Modes.of(playerId) then
        return
    end
    CreateThread(function()
        local rule, player = settings.calls.gang, Config.FrameworkPlayer(playerId)
        if not player or rule.item and player.count(rule.item) < 1 then
            return
        end
        local list = Config.Gang.members(playerId, rule.types)
        if list and #list > 0 and Down.of(playerId) == down then
            down.members = #list
            Down.show(playerId)
        end
    end)
end

Dispatch.onUnheard(function(playerId)
    local down = Down.of(playerId)
    for medicId in pairs(down and Medics.all() or {}) do
        send(medicId, down, playerId, "medic")
    end
end)

Down.on("down", function(playerId, down)
    members(playerId, down)
    --@ Somebody who called and came back
    if down.called > 0 and features.call then
        open[down.id] = playerId
        for medicId in pairs(Medics.all()) do
            send(medicId, down, playerId, "medic", true)
        end
        Dispatch.called(playerId, down)
    end
end)

Down.on("up", function(_, down)
    if open[down.id] then
        open[down.id] = nil
        for medicId in pairs(Medics.all()) do
            TriggerClientEvent("raven_ambulance:callEnd", medicId, down.id)
        end
    end
end)

--@ Every call that is open, for a medic who comes on duty
function Calls.showAll(medicId)
    for _, playerId in pairs(open) do
        local down = Down.of(playerId)
        if down then
            send(medicId, down, playerId, "medic", true)
        end
    end
end

Medics.onChange(function(medicId, on)
    if on then
        Calls.showAll(medicId)
    else
        TriggerClientEvent("raven_ambulance:callEnd", medicId)
    end
end)

--@ Meters to the next medic on duty
local function nearest(playerId)
    local best
    for medicId in pairs(Medics.all()) do
        local meters = not Down.of(medicId) and Down.gap(playerId, medicId)
        if meters and (not best or meters < best) then
            best = meters
        end
    end
    return best
end

local function lookMedic(playerId, down)
    local meters = nearest(playerId)
    meters = meters and math.floor(meters) or false
    if meters == down.near or meters and down.near and math.abs(meters - down.near) < STEP then
        return
    end
    down.near = meters
    TriggerClientEvent("raven_ambulance:near", playerId, meters)
end

--@ What somebody in a team sees of the others: how many still stand, and who is the nearest of them
local function lookTeam(playerId, down, mode)
    if mode.watch then
        Config.FrameworkExemptCamera(playerId, LOOK_MS * 3)
    end
    local alive, best = {}, nil
    for _, memberId in ipairs(mode.team) do
        if memberId ~= playerId and not Down.of(memberId) and Down.coords(memberId) then
            alive[#alive + 1] = memberId
            local meters = Down.gap(playerId, memberId)
            if meters and (not best or meters < best) then
                best = meters
            end
        end
    end
    local meters = best and math.floor(best / STEP) * STEP or false
    local key = ("%s %s %d"):format(table.concat(alive, ","), meters, #mode.team)
    if key == down.teamKey then
        return
    end
    down.teamKey = key
    local names = {}
    for i, memberId in ipairs(mode.watch and alive or {}) do
        local player = Config.FrameworkPlayer(memberId)
        names[i] = player and player.name() or GetPlayerName(memberId)
    end
    TriggerClientEvent("raven_ambulance:team", playerId, #alive, #mode.team, meters, mode.watch and alive or nil, mode.watch and names or nil)
end

function Calls.start()
    --@ With the dispatch they are told who is coming instead
    local medic <const> = features.screen and features.screen.medic and features.call and not features.dispatch
    if not medic and not features.events then
        return
    end
    CreateThread(function()
        while true do
            Wait(LOOK_MS)
            local ids = {}
            for playerId in pairs(Down.all()) do
                ids[#ids + 1] = playerId
            end
            for i, playerId in ipairs(ids) do
                local down, entry = Down.of(playerId), Modes.of(playerId)
                if down and entry and #entry.mode.team > 0 then
                    lookTeam(playerId, down, entry.mode)
                elseif down and medic and open[down.id] then
                    lookMedic(playerId, down)
                end
                if i % 50 == 0 then
                    Wait(0)
                end
            end
        end
    end)
end

return Calls
