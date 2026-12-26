BattleHere = {}

--@ The match the player is in, as the server told it. Every other file asks here or listens

local Here, Screen, Wire = BattleHere, BattleScreen, BattleWire

Here.PHASE = { base = 1, intro = 2, fight = 3, result = 4, field = 5, final = 6, over = 7 }
local PHASE <const> = Here.PHASE

--@ { code, place, side, arena = place in the config, size, need, time, locker, revives, people = { [place] = person }, phase, round, till, paused, scoreA,
--@   scoreB, based, last = who won the last round }, nil outside of a match
local match = nil
local listeners = {}

---@param run fun(what: string, match: table, value: any) what is "enter", "phase", "person" or "leave"
function Here.listen(run)
    listeners[#listeners + 1] = run
end

local function tell(what, value)
    for _, run in ipairs(listeners) do
        run(what, match, value)
    end
end

---@return table|nil
function Here.match()
    return match
end

---@return table arena of the settings
function Here.arena()
    return Screen.settings.arenas[match.arena]
end

---@return boolean
function Here.fighting()
    return match ~= nil and match.phase == PHASE.fight and not match.paused
end

---@return table the own person
function Here.me()
    return match.people[match.place] or {}
end

---@return boolean
function Here.standing()
    return match ~= nil and not Here.me().out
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
        resume = row[12],
    }
end

local function people(rows)
    local list = Wire.person.unpackAll(rows)
    for _, person in ipairs(list) do
        match.people[person.place] = person
    end
    return list
end

RegisterNetEvent("raven_battleworld:enter", function(data)
    match = {
        code = data.code, place = data.place, side = data.side, arena = data.arena, size = data.size, need = data.need, time = data.time, locker = data.locker, revives = data.revives,
        limits = data.limits, people = {}, phase = 0,
    }
    data.people = people(data.people)
    match.a, match.b = Wire.side.unpack(data.a), Wire.side.unpack(data.b)
    data.a, data.b, data.phase = match.a, match.b, readPhase(data.phase)
    Screen.send("enter", data)
    tell("enter")
    tell("phase")
    RavenHooks.run("Entered", { code = match.code, side = match.side, arena = Here.arena().name, size = match.size, need = match.need })
end)

RegisterNetEvent("raven_battleworld:phase", function(row)
    if not match then
        return
    end
    local before = match.phase
    local phase = readPhase(row)
    Screen.send("phase", phase)
    tell("phase")
    if phase.phase == PHASE.result and before ~= PHASE.result then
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
    tell("leave")
    match = nil
    Screen.send("leave")
    RavenHooks.run("Left")
end

return Here
