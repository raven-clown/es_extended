PoliceActions = {}

--@ What an officer does to somebody or to a vehicle. The client only says what and whom, everything else is read here, and once more after
--@ every wait

local Actions, Officers, People, Cuffs, Rules, Wire, Bans = PoliceActions, PoliceOfficers, PolicePeople, PoliceCuffs, PoliceRules, PoliceWire, PoliceBans

local features <const>, settings <const> = Officers.book.features, Officers.book.settings
local STEP <const> = 200
--@ ms the game of somebody has to get into a vehicle or out of it
local SEAT_MS <const> = 5000

--@ { [playerId] = work } of officers and of whom they are busy with, { [entity] = work } of vehicles
local busy, cars = {}, {}
--@ { [officerId] = playerId } whom each officer searched last
local searching = {}

--@ Which right of Config.Jobs each of them needs
local RIGHT <const> = {
    card = "card", cuff = "cuff", uncuff = "cuff", escort = "escort", enter = "vehicle", exit = "vehicle", search = "search", owner = "owner", impound = "impound",
    chase = "chase",
}

local function name(playerId)
    local player = Config.FrameworkPlayer(playerId)
    return player and player.name() or GetPlayerName(playerId) or tostring(playerId)
end

--@ Lets time pass while check() finds nothing wrong
---@param work table { stopped }
---@param check fun(): string|nil
---@return string|nil why
local function pass(work, ms, check)
    local ends = GetGameTimer() + ms
    while true do
        if work.stopped then
            return work.stopped
        end
        local why = check()
        if why or GetGameTimer() >= ends then
            return why
        end
        Wait(math.min(STEP, math.max(0, ends - GetGameTimer())))
    end
end

--@ Both sides of something between two people
---@return table|nil me, table|nil other, string|nil why, number|nil gap
local function both(officerId, targetId, distance)
    local me, other = People.look(officerId), targetId and targetId ~= officerId and People.look(targetId) or nil
    if not me or not other then
        return nil, nil, "nobody"
    end
    local gap = #(me.at - other.at)
    return me, other, Rules.meet(me, other, gap, distance), gap
end

--@ Ends work wherever it is, and only that
local function free(work)
    for _, list in ipairs({ busy, cars }) do
        for key, entry in pairs(list) do
            if entry == work then
                list[key] = nil
            end
        end
    end
end

---@return boolean allowed, string|nil why
local function asked(officerId, what, target)
    local ok, why = RavenHooks.allow("WillAct", officerId, what, target)
    if not ok then
        return false, why or "not_now"
    end
    return Officers.may(officerId, RIGHT[what]) ~= nil, "no_right"
end

---@param target integer|string|nil a player id, or the plate of a vehicle
---@param plate string|nil the vehicle somebody was put into or taken out of
local function told(officerId, what, target, title, text, plate)
    local player = type(target) == "number" and Config.FrameworkPlayer(target)
    RavenHooks.run("Acted", officerId, what, target)
    Config.FrameworkLog(title, text, officerId, nil, { target = player and player.identifier or nil, plate = plate or type(target) == "string" and target or nil })
end

--@ Whom officers look for shows only to a job with somebody who can look people up. The council checks cards too, and is not told
---@return table|nil row
local function badge(officerId, identifier)
    return features.wanted and features.wanted.badge and Officers.could(officerId, "records") and PoliceWanted.of(identifier) or nil
end

local RUN = {}

--@ Asks the hook, and looks again when it is done: it may have waited
---@param check fun(): string|nil, number|nil why, gap
---@return boolean allowed, string|nil why, number|nil gap
local function agreed(officerId, what, target, check)
    local why, gap = check()
    if why then
        return false, why, gap
    end
    local ok, no = asked(officerId, what, target)
    why = not ok and no or check()
    return not why, why
end

function RUN.card(officerId, targetId)
    local ok, no, gap = agreed(officerId, "card", targetId, function()
        local _, _, why, far = both(officerId, targetId, settings.card.distance)
        --@ The card of somebody who is down or sits in a vehicle can be looked at too
        if why ~= "target_dead" and why ~= "target_vehicle" then
            return why, far
        end
    end)
    if not ok then
        return false, no, gap
    end
    local player = Config.FrameworkPlayer(targetId)
    if not player then
        return false, "nobody"
    end
    local card, on = player.card(), features.card
    local row = { who = targetId, name = card.name, birth = card.birth, sex = card.sex, height = card.height }
    if on.job and card.job and not settings.card.jobless[card.job] then
        row.job = card.jobLabel
    end
    if on.photo then
        local photo = RavenHooks.ask("Photo", nil, player)
        row.photo = type(photo) == "string" and photo:find("^https?://") and photo or nil
    end
    if on.group or on.logo then
        local list = Config.Gangs.of(targetId, settings.card.groups)
        row.groups = {}
        for _, gang in ipairs(list) do
            for _, value in ipairs({ tostring(gang.tag or ""), tostring(gang.name), tostring(gang.color or "") }) do
                row.groups[#row.groups + 1] = value
            end
        end
        row.logo = on.logo and list[1] and list[1].logo or nil
        row.groups = #row.groups > 0 and row.groups or nil
    end
    local wanted = badge(officerId, player.identifier)
    row.wanted = wanted and wanted.kind or nil
    TriggerClientEvent("raven_police:card", officerId, Wire.card.pack(row))
    told(officerId, "card", targetId, "Identity card", ("%s looked at the card of %s"):format(name(officerId), card.name))
    return true
end

---@param on boolean
local function cuff(officerId, targetId, on)
    local what = on and "cuff" or "uncuff"
    local function check()
        if Cuffs.is(targetId) == on then
            return on and "has_cuffs" or "no_cuffs"
        end
        local _, _, why, gap = both(officerId, targetId, settings.cuffs.distance)
        return why or Bans.why(officerId, targetId), gap
    end
    local why, gap = check()
    if why then
        return false, why, gap
    elseif on and not Cuffs.helpless(targetId, People.ped(targetId)) then
        return false, "not_helpless"
    elseif busy[officerId] or busy[targetId] then
        return false, "busy"
    end
    local work = { officer = officerId }
    busy[officerId], busy[targetId] = work, work
    local ok, no = RavenHooks.allow("WillCuff", officerId, targetId, on)
    why = not ok and (no or "not_now") or nil
    if not why then
        local ms = math.floor((on and settings.cuffs.on or settings.cuffs.off) * 1000)
        TriggerClientEvent("raven_police:work", officerId, Wire.DOES[what], ms, targetId)
        TriggerClientEvent("raven_police:held", targetId, Wire.DOES[what], ms, officerId)
        why = pass(work, ms, function()
            local reason = check()
            return reason == "too_far" and "target_moved" or reason or not Officers.may(officerId, "cuff") and "no_right" or nil
        end)
        if why then
            TriggerClientEvent("raven_police:work", officerId, false)
            TriggerClientEvent("raven_police:held", targetId, false)
        end
    end
    free(work)
    if why then
        return false, why ~= "cancelled" and why or nil
    end
    if on then
        ok, no = Cuffs.put(targetId, officerId)
    else
        ok, no = Cuffs.free(targetId, officerId)
    end
    if ok then
        Config.FrameworkNotify(officerId, on and "cuffed" or "uncuffed", "success", name(targetId))
    end
    return ok, no
end

function RUN.cuff(officerId, targetId)
    return cuff(officerId, targetId, true)
end

function RUN.uncuff(officerId, targetId)
    return cuff(officerId, targetId, false)
end

--@ What raven_hold says is only shown when there is a text for it here
local function known(why)
    return why and Config.Locale[why] and why or "not_now"
end

function RUN.escort(officerId, targetId)
    if not Config.Escorting.here() then
        return false, "not_now"
    elseif Config.Escorting.with(officerId) then
        Config.Escorting.stop(officerId)
        return true
    end
    local ok, no, gap = agreed(officerId, "escort", targetId, function()
        local _, _, why, far = both(officerId, targetId, settings.escort.distance)
        return why or Bans.why(officerId, targetId) or not Cuffs.is(targetId) and "no_cuffs" or nil, why and far or nil
    end)
    if not ok then
        return false, no, gap
    end
    ok, no = Config.Escorting.start(officerId, targetId, settings.escort.pose)
    if not ok then
        return false, known(no)
    end
    --@ raven_hold may have waited for a hook of its own
    no = Bans.why(officerId, targetId)
    if no then
        Config.Escorting.stop(officerId)
        return false, no
    end
    told(officerId, "escort", targetId, "Escort", ("%s walks %s along"):format(name(officerId), name(targetId)))
    return true
end

--@ Waits until the game of somebody did what it was told
---@return boolean
local function arrives(targetId, entity)
    local ends = GetGameTimer() + SEAT_MS
    while GetGameTimer() < ends do
        Wait(STEP)
        local ped = People.ped(targetId)
        if not ped then
            return false
        end
        if (GetVehiclePedIsIn(ped, false) == (entity or 0)) then
            return true
        end
    end
    return false
end

local SEATED <const> = { distance = settings.seats.distance, open = true, still = true }

function RUN.enter(officerId, targetId, netId)
    local function check()
        local me, _, why, gap = both(officerId, targetId, settings.seats.near)
        why = why or Bans.why(officerId, targetId)
        if why then
            return why, gap
        elseif not Cuffs.is(targetId) then
            return "no_cuffs"
        end
        local car = People.car(netId, me)
        if not car then
            return "no_vehicle"
        end
        return Rules.car(me, car, SEATED), car.gap, car
    end
    local why, gap, car = check()
    if why then
        return false, why, gap
    elseif busy[targetId] then
        return false, "busy"
    end
    local work = {}
    busy[targetId] = work
    local ok, no = asked(officerId, "enter", targetId)
    why = not ok and no or check()
    if not why and Config.Escorting.led(targetId) then
        Config.Escorting.stop(targetId)
        Wait(STEP)
        why = check()
    end
    if not why then
        Config.FrameworkExempt(targetId, SEAT_MS)
        TriggerClientEvent("raven_police:seat", targetId, netId, true)
        why = not arrives(targetId, car.entity) and "car_full" or nil
    end
    free(work)
    if why then
        return false, why
    end
    told(officerId, "enter", targetId, "Vehicle", ("%s put %s into %s"):format(name(officerId), name(targetId), car.plate), car.plate)
    return true
end

function RUN.exit(officerId, targetId)
    local function check()
        local me, other = People.look(officerId), targetId ~= officerId and People.look(targetId) or nil
        if not me or not other then
            return "nobody"
        elseif not other.vehicle then
            return "not_now"
        elseif Bans.why(officerId, targetId) then
            return Bans.why(officerId, targetId)
        elseif not Cuffs.is(targetId) then
            return "no_cuffs"
        end
        local car = People.carOf(other.vehicle, me)
        return Rules.car(me, car, SEATED), car.gap, car
    end
    local why, gap, car = check()
    if why then
        return false, why, gap
    elseif busy[targetId] then
        return false, "busy"
    end
    local work = {}
    busy[targetId] = work
    local ok, no = asked(officerId, "exit", targetId)
    why = not ok and no or check()
    if not why then
        Config.FrameworkExempt(targetId, SEAT_MS)
        TriggerClientEvent("raven_police:seat", targetId, NetworkGetNetworkIdFromEntity(car.entity), false)
        why = not arrives(targetId, nil) and "not_now" or nil
    end
    free(work)
    if why then
        return false, why
    end
    told(officerId, "exit", targetId, "Vehicle", ("%s took %s out of %s"):format(name(officerId), name(targetId), car.plate), car.plate)
    return true
end

function RUN.search(officerId, targetId)
    local ok, no, gap = agreed(officerId, "search", targetId, function()
        local _, _, why, far = both(officerId, targetId, settings.search.distance)
        if why and why ~= "target_dead" then
            return why, far
        end
        return Bans.why(officerId, targetId)
    end)
    if not ok then
        return false, no, gap
    elseif not Config.Bag.search(officerId, targetId) then
        return false, "not_now"
    end
    searching[officerId] = targetId
    --@ raven_inventory may have waited for a hook of its own
    no = Bans.why(officerId, targetId)
    if no then
        Actions.endSearch(officerId)
        return false, no
    end
    told(officerId, "search", targetId, "Search", ("%s searched %s"):format(name(officerId), name(targetId)))
    return true
end

function RUN.owner(officerId, _, netId)
    local me = People.look(officerId)
    local car = me and People.car(netId, me)
    if not car or car.plate == "" then
        return false, "no_vehicle"
    end
    local plate = car.plate
    local ok, no, gap = agreed(officerId, "owner", plate, function()
        me = People.look(officerId)
        car = me and People.car(netId, me)
        if not car or car.plate ~= plate then
            return "no_vehicle"
        end
        return Rules.car(me, car, { distance = settings.owner.distance, inside = true }), car.gap
    end)
    if not ok then
        return false, no, gap
    end
    local identifier, gang = Config.Vehicles.owner(car.plate)
    if not identifier then
        Config.FrameworkNotify(officerId, "owner_nobody", "info", car.plate)
        return true
    end
    local player, owner = Config.FrameworkPlayerOf(identifier), nil
    if player then
        owner = player.name()
    else
        local read, value = pcall(Config.DatabaseName, identifier)
        owner = read and value
        if not read then
            return false, "no_data"
        end
    end
    if not owner then
        Config.FrameworkNotify(officerId, "owner_nobody", "info", car.plate)
    elseif gang then
        Config.FrameworkNotify(officerId, "owner_group", "info", car.plate, owner, gang.name)
    else
        Config.FrameworkNotify(officerId, "owner", "info", car.plate, owner)
    end
    local wanted = owner and badge(officerId, identifier)
    if wanted then
        Config.FrameworkNotify(officerId, wanted.kind == Wire.WANT.warrant and "owner_warrant" or "owner_watch", "error", owner)
    end
    told(officerId, "owner", car.plate, "Vehicle owner", ("%s asked whose vehicle %s is"):format(name(officerId), car.plate))
    return true
end

function RUN.impound(officerId, _, netId)
    local rule = { distance = settings.impound.distance, driver = true, empty = settings.impound.empty, still = true }
    local function check()
        local me = People.look(officerId)
        local car = me and People.car(netId, me)
        if not car then
            return "no_vehicle"
        end
        return Rules.car(me, car, rule), car.gap, car
    end
    local why, gap, car = check()
    if why then
        return false, why, gap
    elseif busy[officerId] or cars[car.entity] then
        return false, "busy"
    end
    local entity, plate, work = car.entity, car.plate, { officer = officerId }
    busy[officerId], cars[entity] = work, work
    local ok, no = asked(officerId, "impound", plate)
    why = not ok and no or nil
    if not why then
        local ms = math.floor(settings.impound.seconds * 1000)
        TriggerClientEvent("raven_police:work", officerId, Wire.DOES.impound, ms)
        why = pass(work, ms, function()
            local reason, _, now = check()
            if not reason and (now.entity ~= entity or now.plate ~= plate) then
                reason = "no_vehicle"
            end
            return reason or not Officers.may(officerId, "impound") and "no_right" or nil
        end)
        if why then
            TriggerClientEvent("raven_police:work", officerId, false)
        end
    end
    if not why and not Config.Vehicles.impound(entity, plate, settings.impound.reason) then
        why = "not_now"
    end
    free(work)
    if why then
        return false, why ~= "cancelled" and why or nil
    end
    Config.FrameworkNotify(officerId, "impounded", "success")
    told(officerId, "impound", plate, "Impound", ("%s impounded %s"):format(name(officerId), plate))
    return true
end

--@ { ["v" .. entity] = ms, ["p" .. playerId] = ms } until when neither the vehicle nor the officer starts another countdown
local rests = {}

---@return boolean
local function resting(officerId, vehicle)
    local ms = GetGameTimer()
    for key, till in pairs(rests) do
        if till <= ms then
            rests[key] = nil
        end
    end
    return rests["v" .. vehicle] ~= nil or rests["p" .. officerId] ~= nil
end

function RUN.chase(officerId)
    local rule, me = settings.chase, nil
    local ok, no = agreed(officerId, "chase", nil, function()
        me = People.look(officerId)
        return me and (Rules.chase(me) or resting(officerId, me.vehicle) and "chase_early" or nil) or not me and "not_now" or nil
    end)
    if not ok then
        return false, no
    end
    local till = GetGameTimer() + rule.pause * 1000
    rests["v" .. me.vehicle], rests["p" .. officerId] = till, till
    for _, playerId in ipairs(People.around(me, rule.distance)) do
        TriggerClientEvent("raven_police:chase", playerId)
    end
    told(officerId, "chase", nil, "Chase", ("%s told a vehicle to stop"):format(name(officerId)))
    return true
end

--@ Everything the client asks for, see Wire.DO
---@return boolean ok, string|nil why
function Actions.run(officerId, code, target, netId)
    local what = Wire.DO[math.tointeger(code) or 0]
    if not what then
        Config.FrameworkFlag(officerId, "pressed something in the menu that does not exist")
        return false, "not_now"
    end
    local right = RIGHT[what]
    if not features[right] then
        return false, "not_now"
    elseif not Officers.may(officerId, right) then
        if not Officers.could(officerId, right) then
            Config.FrameworkFlag(officerId, ("asked for %s without a job that can"):format(what))
        end
        return false, "no_right"
    elseif PoliceJail.is(officerId) then
        return false, "you_in_jail"
    end
    local ok, done, why, gap = pcall(RUN[what], officerId, math.tointeger(target), netId)
    if not ok then
        Console.error("menu", "%s of %s failed: %s", what, tostring(GetPlayerName(officerId)), tostring(done))
        Actions.leave(officerId)
        return false, "not_now"
    end
    if not done and gap then
        People.far(officerId, gap, what)
    end
    return done, why
end

--@ The officer pressed the key that stops the bar. Whoever they are busy with can not
function Actions.stop(playerId)
    local work = busy[playerId]
    if work and work.officer == playerId then
        work.stopped = "cancelled"
    end
end

--@ Closes the search this player is part of, as the officer or as the other one
function Actions.endSearch(playerId)
    local ended = {}
    for officerId, targetId in pairs(searching) do
        if officerId == playerId or targetId == playerId then
            ended[officerId] = targetId
        end
    end
    for officerId, targetId in pairs(ended) do
        searching[officerId] = nil
        Config.Bag.close(officerId, targetId)
    end
end

--@ Somebody leaves, or something went wrong: nothing they were part of goes on
function Actions.leave(playerId)
    searching[playerId] = nil
    local work = busy[playerId]
    if not work then
        return
    end
    work.stopped = work.stopped or "nobody"
    free(work)
end

return Actions
