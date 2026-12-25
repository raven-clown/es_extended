BattleHere = {}

--@ The match the player is in, as the server told it. Every other file asks here or listens

local Here, Screen, Wire = BattleHere, BattleScreen, BattleWire

Here.PHASE = { base = 1, intro = 2, fight = 3, result = 4, field = 5, final = 6, over = 7 }
local PHASE <const> = Here.PHASE

--@ { code, place, side, arena = place in the config, size, need, time, locker, revives, people = { [place] = person }, phase, round, till, paused, scoreA,
--@   scoreB, based, last = who won the last round, watched = true in council mode }, nil outside of a match
local match = nil
local listeners, lookers = {}, {}

---@param run fun(what: string, match: table, value: any) what is "enter", "phase", "person" or "leave"
function Here.listen(run)
    listeners[#listeners + 1] = run
end

--@ The same for a match that is only watched in council mode
function Here.look(run)
    lookers[#lookers + 1] = run
end

local function tell(what, value)
    for _, run in ipairs(match.watched and lookers or listeners) do
        run(what, match, value)
    end
end

---@return table|nil the match the player fights in
function Here.match()
    return match and not match.watched and match or nil
end

---@return table|nil the match the player watches in council mode
function Here.seen()
    return match and match.watched and match or nil
end

---@return table arena of the settings
function Here.arena()
    return Screen.settings.arenas[match.arena]
end

---@return boolean
function Here.fighting()
    return match ~= nil and not match.watched and match.phase == PHASE.fight and not match.paused
end

---@return table the own person
function Here.me()
    return match.people[match.place] or {}
end

---@return boolean
function Here.standing()
    return match ~= nil and not match.watched and not Here.me().out
end

--@ Seconds the phase still has
function Here.left()
    return math.max(0, (match.paused and match.rest or match.till - GetGameTimer()) / 1000)
end

local function readPhase(row)
    local before = match.phase
    match.phase, match.round, match.scoreA, match.scoreB = row[1], row[3], row[4], row[5]
    match.rest, match.till, match.paused, match.last = row[2], GetGameTimer() + row[2], row[6] ~= 0, row[8]
    if before ~= match.phase then
        match.based = match.phase == PHASE.base
        if match.phase ~= PHASE.fight and match.phase ~= PHASE.result then
            for _, person in pairs(match.people) do
                person.out = nil
            end
        end
    end
    return {
        phase = row[1], left = row[2], round = row[3], a = row[4], b = row[5], paused = row[6], deciding = row[7] == true, last = row[8], how = row[9], winner = row[10], walkover = row[11] == true,
        resume = row[12], took = row[13],
    }
end

local function people(rows)
    local list = Wire.person.unpackAll(rows)
    for _, person in ipairs(list) do
        match.people[person.place] = person
    end
    return list
end

---@param watched boolean council mode
local function begin(data, watched)
    match = {
        watched = watched,
        code = data.code, place = data.place, side = data.side, arena = data.arena, size = data.size, need = data.need, time = data.time, locker = data.locker, revives = data.revives,
        limits = data.limits, people = {}, phase = 0,
    }
    data.people = people(data.people)
    match.a, match.b = Wire.side.unpack(data.a), Wire.side.unpack(data.b)
    data.a, data.b, data.phase, data.watched = match.a, match.b, readPhase(data.phase), watched
    Screen.send("enter", data)
    tell("enter")
    tell("phase")
end

RegisterNetEvent("raven_battleworld:enter", function(data)
    begin(data, false)
    RavenHooks.run("Entered", { code = match.code, side = match.side, arena = Here.arena().name, size = match.size, need = match.need })
end)

RegisterNetEvent("raven_battleworld:watch", function(data)
    begin(data, true)
end)

RegisterNetEvent("raven_battleworld:unwatch", function()
    if Here.seen() then
        Here.leave()
    end
end)

RegisterNetEvent("raven_battleworld:phase", function(row)
    if not match then
        return
    end
    local before = match.phase
    local phase = readPhase(row)
    Screen.send("phase", phase)
    tell("phase")
    if phase.phase == PHASE.result and before ~= PHASE.result and not match.watched then
        RavenHooks.run("RoundOver", phase.round, phase.last, match.side)
    end
end)

RegisterNetEvent("raven_battleworld:people", function(rows)
    if match then
        Screen.send("people", people(rows))
        tell("person")
    end
end)

RegisterNetEvent("raven_battleworld:kill", function(row)
    if not match then
        return
    end
    local victim = match.people[row[2]]
    if victim then
        victim.out = true
    end
    Screen.send("kill", { killer = row[1], victim = row[2], weapon = row[3], ring = row[4] == true, head = row[5] == true, assists = row[6] or {} })
    tell("person", victim)
end)

RegisterNetEvent("raven_battleworld:upright", function(place, by)
    local person = match and match.people[place]
    if person then
        person.out = nil
        Screen.send("upright", { place = place, by = by })
        tell("person", person)
    end
end)

RegisterNetEvent("raven_battleworld:live", function(values)
    if not match then
        return
    end
    local out = {}
    for i, value in ipairs(values) do
        local place, health, armour = Wire.readVitals(value)
        out[i] = { place, health, armour }
    end
    Screen.send("live", out)
end)

RegisterNetEvent("raven_battleworld:stats", function(rows)
    if match then
        Screen.send("stats", Wire.stats.unpackAll(rows))
    end
end)

--@ What is in the hands, only council mode gets it
RegisterNetEvent("raven_battleworld:hands", function(values)
    if not match then
        return
    end
    local out = {}
    for i, value in ipairs(values) do
        out[i] = { Wire.readHand(value) }
    end
    Screen.send("hands", out)
end)

RegisterNetEvent("raven_battleworld:limits", function(limits)
    if match then
        match.limits = limits
        Screen.send("limits", limits)
    end
end)

RegisterNetEvent("raven_battleworld:ready", function(a, allA, b, allB)
    if match then
        Screen.send("ready", { a, allA, b, allB })
    end
end)

RegisterNetEvent("raven_battleworld:buff", function(place, buff, seconds)
    if match then
        Screen.send("buff", { place = place, buff = buff, seconds = seconds })
    end
end)

RegisterNetEvent("raven_battleworld:final", function(data)
    if not match then
        return
    end
    data.people = Wire.last.unpackAll(data.people)
    match.final = data
    if data.story then
        data.story = { name = data.story[1], a = data.story[2], b = data.story[3], plusA = data.story[4], plusB = data.story[5] }
    end
    Screen.send("final", data)
    tell("final", data)
end)

--@ Everything of the match is gone
function Here.leave()
    if not match then
        return
    end
    local watched = match.watched
    tell("leave")
    match = nil
    Screen.send("leave")
    if not watched then
        RavenHooks.run("Left")
    end
end

return Here
