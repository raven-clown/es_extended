BattleHere = {}

--@ The match the player is in, as the server told it. Every other file asks here or listens

local Here, Screen, Wire = BattleHere, BattleScreen, BattleWire

Here.PHASE = { base = 1, intro = 2, fight = 3, result = 4, field = 5, final = 6, over = 7 }
local PHASE <const> = Here.PHASE

--@ { code, place, side, arena = place in the config, size, need, time, locker, revives, people = { [place] = person }, phase, round, till, paused, scoreA,
--@   scoreB, based, last = who won the last round, kind = OWN, COUNCIL or STANDS }, nil outside of a match
local match = nil
--@ A match the player fights in, one they are in with council mode, and one they watch from outside
local OWN <const>, COUNCIL <const>, STANDS <const> = 1, 2, 3
local listeners = { {}, {}, {} }
--@ What the server says about a match, by the name of the event
local hear = {}
--@ ms after which a kill is only written down
local OLD <const> = 3000

---@param run fun(what: string, match: table, value: any) what is "enter", "phase", "person" or "leave"
function Here.listen(run)
    table.insert(listeners[OWN], run)
end

--@ The same for a match that is only watched in council mode
function Here.look(run)
    table.insert(listeners[COUNCIL], run)
end

--@ And for one that is watched from outside. what can be "hands" as well
function Here.sit(run)
    table.insert(listeners[STANDS], run)
end

local function tell(what, value)
    for _, run in ipairs(listeners[match.kind]) do
        run(what, match, value)
    end
end

---@return table|nil the match the player fights in
function Here.match()
    return match and match.kind == OWN and match or nil
end

---@return table|nil the match the player watches in council mode
function Here.seen()
    return match and match.kind == COUNCIL and match or nil
end

---@return table|nil the match the player watches from outside
function Here.stands()
    return match and match.kind == STANDS and match or nil
end

---@return table arena of the settings
function Here.arena()
    return Screen.settings.arenas[match.arena]
end

---@return boolean
function Here.fighting()
    return match ~= nil and match.kind == OWN and match.phase == PHASE.fight and not match.paused
end

---@return table the own person
function Here.me()
    return match.people[match.place] or {}
end

---@return boolean
function Here.standing()
    return match ~= nil and match.kind == OWN and not Here.me().out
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

local function begin(data, kind)
    match = {
        kind = kind,
        code = data.code, place = data.place, side = data.side, arena = data.arena, size = data.size, need = data.need, time = data.time, locker = data.locker, revives = data.revives,
        limits = data.limits, people = {}, phase = 0,
    }
    data.people = people(data.people)
    match.a, match.b = Wire.side.unpack(data.a), Wire.side.unpack(data.b)
    data.a, data.b, data.phase, data.watched = match.a, match.b, readPhase(data.phase), kind == COUNCIL
    data.stands = kind == STANDS
    Screen.send("enter", data)
    tell("enter")
    tell("phase")
end

RegisterNetEvent("raven_battleworld:enter", function(data)
    begin(data, OWN)
    RavenHooks.run("Entered", { code = match.code, side = match.side, arena = Here.arena().name, size = match.size, need = match.need })
end)

RegisterNetEvent("raven_battleworld:watch", function(data)
    begin(data, COUNCIL)
end)

RegisterNetEvent("raven_battleworld:unwatch", function()
    if Here.seen() then
        Here.leave()
    end
end)

function hear.phase(row)
    local before = match.phase
    local phase = readPhase(row)
    Screen.send("phase", phase)
    tell("phase")
    if phase.phase == PHASE.result and before ~= PHASE.result and match.kind == OWN then
        RavenHooks.run("RoundOver", phase.round, phase.last, match.side)
    end
end

function hear.people(rows)
    Screen.send("people", people(rows))
    tell("person")
end

---@param old boolean|nil it happened a while ago, the list of kills does not need it
function hear.kill(row, old)
    local victim = match.people[row[2]]
    if victim then
        victim.out = true
    end
    Screen.send("kill", { killer = row[1], victim = row[2], weapon = row[3], ring = row[4] == true, head = row[5] == true, assists = row[6] or {}, old = old })
    tell("person", victim)
end

function hear.upright(place, by)
    local person = match.people[place]
    if person then
        person.out = nil
        Screen.send("upright", { place = place, by = by })
        tell("person", person)
    end
end

function hear.live(values)
    local out = {}
    for i, value in ipairs(values) do
        local place, health, armour = Wire.readVitals(value)
        out[i] = { place, health, armour }
    end
    Screen.send("live", out)
end

function hear.stats(rows)
    Screen.send("stats", Wire.stats.unpackAll(rows))
end

--@ What is in the hands, only whoever watches gets it
function hear.hands(values)
    local out = {}
    for i, value in ipairs(values) do
        out[i] = { Wire.readHand(value) }
    end
    Screen.send("hands", out)
    tell("hands", out)
end

function hear.limits(limits)
    match.limits = limits
    Screen.send("limits", limits)
end

function hear.ready(a, allA, b, allB)
    Screen.send("ready", { a, allA, b, allB })
end

function hear.buff(place, buff, seconds)
    Screen.send("buff", { place = place, buff = buff, seconds = seconds })
end

function hear.final(data)
    data.people = Wire.last.unpackAll(data.people)
    match.final = data
    if data.story then
        data.story = { name = data.story[1], a = data.story[2], b = data.story[3], plusA = data.story[4], plusB = data.story[5] }
    end
    Screen.send("final", data)
    tell("final", data)
end

for name, run in pairs(hear) do
    RegisterNetEvent("raven_battleworld:" .. name, function(...)
        if match and match.kind ~= STANDS then
            run(...)
        end
    end)
end

--@ The clocks of a phase that began earlier
local function late(row, age)
    if row[6] == 0 then
        row[2] = math.max(0, row[2] - age)
    elseif row[6] == 2 then
        row[12] = math.max(0, row[12] - age)
    end
end

--@ Something of a match that is watched from outside
---@param name string of Wire.TAPE
---@param age integer ms since it happened there
function Here.take(name, age, ...)
    local a, b, c = ...
    if name == "watch" then
        late(a.phase, age)
        begin(a, STANDS)
    elseif Here.stands() and hear[name] then
        if name == "phase" then
            late(a, age)
        elseif name == "buff" then
            c = math.max(0, c - age / 1000)
        elseif name == "kill" then
            b = age > OLD
        end
        hear[name](a, b, c, select(4, ...))
    end
end

--@ Everything of the match is gone
function Here.leave()
    if not match then
        return
    end
    local own = match.kind == OWN
    tell("leave")
    match = nil
    Screen.send("leave")
    if own then
        RavenHooks.run("Left")
    end
end

return Here
