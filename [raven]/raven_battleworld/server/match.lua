BattleMatch = {}

--@ A match from the first base to the way home. server/fight.lua has what happens during a round

local Match, Book, Records, Points, State, Bodies, Live, Buffs = BattleMatch, BattleBook, BattleRecords, BattlePoints, BattleState, BattleBodies, BattleLive, BattleBuffs
local Flow, Rules, Wire, Arena, Sides, Replay = BattleFlow, BattleRules, BattleWire, BattleArena, BattleSides, BattleReplay

local features <const>, settings <const> = Book.features, Book.settings
local PHASE <const> = Flow.PHASE
--@ ms between two looks at a match
local STEP <const> = 200
--@ ms a base phase needs to have left for somebody to come in
local LATE <const> = 4000
--@ ms until the server sees somebody at the place they were brought to
local MOVING <const> = 4000
--@ ms until the gangs are asked again when they did not answer
local ASK <const> = 5000
--@ Seconds of the best moment besides the moment itself, and all of it when it is only a pose
local AROUND <const>, POSE <const> = 1.6, 6

--@ Matches that run, and the worlds they have
local running, worlds, looping = {}, {}, false
local L <const> = Config.Locale

---@param run fun(room: table) called when a match is gone
local over = function() end
function Match.whenOver(run)
    over = run
end

--@ A room changed in a way the list shows
local changed = function() end
function Match.whenChanged(run)
    changed = run
end

local function freeWorld()
    for world = settings.worlds.first, settings.worlds.first + settings.worlds.most - 1 do
        if not worlds[world] then
            return world
        end
    end
end

---@return boolean
function Match.room()
    return freeWorld() ~= nil
end

local function tell(name, room, ...)
    TriggerEvent("raven_battleworld:" .. name, room.code, ...)
end

--@ What raven_ambulance shows while they are down
function Match.mode(room, person)
    if not person.here or not Config.Medic.here() then
        return
    end
    local team, votes, size = {}, 0, 0
    for _, other in ipairs(State.present(room, person.side)) do
        team[#team + 1] = other.id
        size, votes = size + 1, votes + (other.gave and 1 or 0)
    end
    local actions = {}
    if room.terms.revives > 0 then
        actions[#actions + 1] = { id = "help", kind = "help", key = "respawn" }
    end
    if features.surrender then
        actions[#actions + 1] = { id = "give", kind = "custom", key = "vote", label = L.mode_give, count = { votes, size // 2 + 1 }, on = not person.gave }
    end
    actions[#actions + 1] = { id = "leave", kind = "custom", key = "leave", label = L.mode_leave, hold = 2 }
    local fighting = room.flow.fighting()
    Config.Medic.mode(person.id, {
        name = "battle:" .. room.code, label = L.mode_label, style = "battle", ends = fighting and math.ceil(room.flow.left(GetGameTimer()) / 1000) or nil, team = team, watch = true, killer = true,
        treat = false, call = false, save = false, record = false, expire = false, actions = actions,
    })
end

--@ The clock of the round is on that screen, it starts and stops with the round
local function modes(room)
    for _, person in ipairs(State.present(room)) do
        Match.mode(room, person)
    end
end

Match.modes = modes

--@ The list of rooms shows it
function Match.touch(room)
    changed(room)
end

--@ Everybody whose body is not in their base yet is brought there
local function home(room)
    local arena, index = settings.arenas[room.terms.arena], { 0, 0 }
    for _, person in ipairs(State.present(room)) do
        index[person.side] = index[person.side] + 1
        local at = Config.FrameworkPlace(person.id)
        --@ A move of a moment ago is not seen on the server yet
        if GetGameTimer() - (person.placed or -MOVING) >= MOVING
            and (not at or Config.FrameworkWorld(person.id) ~= room.world or Arena.flat(arena.bases[person.side], at) > arena.base + settings.round.base) then
            Bodies.toBase(room, person, index[person.side])
        end
    end
end

--@ Everybody stands again
---@param atBase boolean the ones who were down come up in their base
local function raise(room, atBase)
    local arena, index = settings.arenas[room.terms.arena], { 0, 0 }
    for _, person in ipairs(State.present(room)) do
        index[person.side] = index[person.side] + 1
        if not person.alive then
            person.alive = true
            local at = nil
            if atBase then
                local x, y, z, h = Arena.spot(arena, person.side, index[person.side])
                at = { x = x, y = y, z = z, h = h }
                person.placed = GetGameTimer()
            end
            Config.Medic.revive(person.id, 100, at)
            Live.up(room, person)
        end
    end
end

--@ Gets one person up where they are
function Match.stand(room, person)
    person.alive, person.gave, person.outside, person.zero, person.died, person.rising = true, false, nil, 0, nil, GetGameTimer()
    room.tally.revive(person.who)
    Config.Medic.revive(person.id, 100, nil)
    Live.up(room, person)
end

local function turnAway(person, why)
    Config.FrameworkNotify(person.id, why, "error")
    State.drop(person)
    person.gone, person.waiting = true, false
end

local function waits(person, now)
    return person.waiting and person.id ~= nil and now >= (person.later or 0)
end

--@ Takes in everybody who waits for it and still may
local function arrive(room, now)
    local list, people = {}, {}
    for _, person in ipairs(room.people) do
        if waits(person, now) then
            list[#list + 1] = person
        end
    end
    for _, person in ipairs(list) do
        local playerId = person.id
        local fits, why = Sides.fits(room, playerId, person.side)
        if person.id ~= playerId then
            fits = nil
        elseif fits == nil then
            person.later = GetGameTimer() + ASK
        elseif not fits then
            turnAway(person, why or "not_taken")
        end
        people[#people + 1] = fits and person or nil
    end
    if #people == 0 then
        return
    end
    for _, person in ipairs(people) do
        person.waiting = false
    end
    if not Bodies.take(room, people) then
        for _, person in ipairs(people) do
            if person.id then
                turnAway(person, "not_now")
            end
        end
        return
    end
    for _, person in ipairs(people) do
        if person.here then
            person.alive, person.health, person.armour, person.sent, person.gave, person.ready = true, 100, 0, nil, false, false
            person.saves, person.buffs = 0, {}
            person.leads = features.agree and Sides.leads(person.id, room, person.side) or false
        end
    end
    local fresh = {}
    for _, person in ipairs(people) do
        if person.here and running[room.code] == room then
            fresh[person.place] = true
            BattleGear.give(room, person)
            Live.enter(room, person, now)
            BattleStands.dress(room, person)
            Buffs.whole(room, person)
            RavenHooks.run("Entered", person.id, State.brief(room), person.side)
            TriggerEvent("raven_battleworld:entered", person.id, room.code, person.side)
        end
    end
    local index = { 0, 0 }
    for _, person in ipairs(State.present(room)) do
        index[person.side] = index[person.side] + 1
        if fresh[person.place] then
            Bodies.toBase(room, person, index[person.side])
        end
        --@ The others only have to hear about the new ones
        if fresh[person.place] and room.flow.round > 0 then
            Live.person(room, person)
        end
    end
    BattleChat.heads(room, true)
    changed(room)
end

--@ Who gets what, and everything into the database
local function conclude(room)
    local flow, tally, terms = room.flow, room.tally, room.terms
    --@ From here on it counts, also while the database is asked
    room.decided = true
    local people, played = {}, { 0, 0 }
    for _, person in ipairs(room.people) do
        if tally.total(person.who).rounds > 0 then
            people[#people + 1] = person.who
            played[person.side] = played[person.side] + 1
        end
    end
    local finale = { order = tally.order(people), mvp = features.mvp and tally.best(people, flow.winner) or nil, awards = {}, each = {} }
    for _, award in ipairs(features.awards and tally.awards(people) or {}) do
        finale.awards[award.who] = award
    end
    finale.worth = Points.of({ terms = terms, winner = flow.winner, walkover = flow.walkover, played = played, score = flow.score, story = room.story, today = room.today })
    local worth, now = finale.worth, os.time()
    local rows, arms = {}, {}
    for i, who in ipairs(people) do
        local person, total = room.byWho[who], tally.total(who)
        local points = worth.ranked and (person.side == 1 and worth.a or worth.b) or 0
        finale.each[who] = points
        rows[i] = {
            identifier = who, name = person.name, side = person.side, rounds = total.rounds, kills = total.kills, deaths = total.deaths, assists = total.assists, revives = total.revives,
            revived = total.revived, damage = math.floor(total.damage + 0.5), first = total.first, clutch = total.clutch, best = total.best, heads = total.heads, mvp = who == finale.mvp,
            award = finale.awards[who] and settings.awards[finale.awards[who].award].name or nil, points = points, won = flow.winner == person.side, lost = flow.winner == 3 - person.side,
        }
        for code, one in pairs(total.weapons) do
            arms[#arms + 1] = {
                identifier = who, weapon = Book.weaponName(code), rounds = one.rounds, kills = one.kills, deaths = one.deaths, damage = math.floor(one.damage + 0.5), heads = one.heads,
            }
        end
    end
    local kills, rounds = {}, {}
    for i, kill in ipairs(tally.kills) do
        kills[i] = {
            round = kill.round, at = math.floor(math.max(0, kill.at or 0)), killer = kill.killer, victim = kill.victim, weapon = kill.weapon and Book.weaponName(kill.weapon) or nil, head = kill.head,
            far = math.floor(kill.far * 10 + 0.5) / 10,
        }
    end
    for i, round in ipairs(flow.rounds) do
        rounds[i] = { round.winner, round.how, round.seconds }
    end
    finale.play = not flow.walkover and Replay.best(room) or nil
    if finale.play then
        finale.play.seconds = finale.play.again and finale.play.length / 1000 + AROUND or POSE
    end
    finale.seconds = flow.walkover and 0 or settings.finale.winner + settings.finale.victory + (finale.play and finale.play.seconds or 0)
    room.finale = finale

    local owes = worth.ranked and worth.a + worth.b > 0 or worth.storyA + worth.storyB > 0
    local match = {
        id = room.id, code = room.code, days = BattleBoards.written(Book.day(room.started)), mode = terms.mode, a = terms.a or 0, b = terms.b or 0, nameA = room.sides[1].name,
        nameB = room.sides[2].name, worth = ("%d,%d,%d"):format(terms.win or 0, terms.draw or 0, terms.lose or 0), arena = Book.arena(terms.arena), ended = now, scoreA = flow.score[1], scoreB = flow.score[2],
        winner = flow.winner, walkover = flow.walkover, rounds = json.encode(rounds), pointsA = worth.a, pointsB = worth.b, ranked = worth.ranked, story = worth.story, storyA = worth.storyA,
        storyB = worth.storyB, step = owes and 1 or 0,
    }
    if finale.play then
        Live.play(room, finale.play)
    end
    BattleNews.tell(room, finale.mvp and room.byWho[finale.mvp].name or nil)
    local brief = State.brief(room)
    local shared = { mode = terms.mode, walkover = flow.walkover, ranked = worth.ranked, winner = flow.winner, played = played, rounds = #flow.rounds, mvp = finale.mvp }
    Records.finish(match, rows, arms, kills, function()
        match.prizes = BattleRewards.of(shared, rows, brief)
    end, function()
        BattleRewards.written(match.prizes)
        for _, who in ipairs(people) do
            Records.forget(who)
        end
        if owes then
            Points.owe({
                id = room.id, code = room.code, mode = terms.mode, a = terms.a or 0, b = terms.b or 0, pointsA = worth.a, pointsB = worth.b, ranked = worth.ranked, story = worth.story,
                storyA = worth.storyA, storyB = worth.storyB,
            })
        end
    end)
    tell("over", room, flow.winner, flow.score[1], flow.score[2])
    RavenHooks.run("Over", State.brief(room), flow.winner, rows)
    Config.FrameworkLog("Match over", ("%s %d : %d %s"):format(room.sides[1].name, flow.score[1], flow.score[2], room.sides[2].name), nil, {
        { name = "Code", value = room.code }, { name = "Arena", value = match.arena }, { name = "Rounds", value = tostring(#flow.rounds) },
    }, { code = room.code, winner = flow.winner })
end

--@ A round is over
---@param side integer
---@param how integer
function Match.finish(room, side, how, now)
    local flow = room.flow
    local fighting = flow.phase == PHASE.fight
    local standing = side > 0 and State.standing(room, side) or {}
    if not flow.finish(side, how, now) then
        return false
    end
    if fighting then
        local whos, size = {}, 0
        for i, person in ipairs(standing) do
            whos[i] = person.who
        end
        for _, person in ipairs(room.people) do
            size = size + (person.side == side and person.played == flow.round and 1 or 0)
        end
        room.tally.finish(side, whos, size, how == Flow.HOW.out)
        Replay.finish(room, side, how == Flow.HOW.out, standing, size, now)
    end
    Match.entered(room, now)
    tell("roundOver", room, flow.round, side)
    RavenHooks.run("RoundOver", State.brief(room), flow.round, side)
    return true
end

--@ One side has nobody left
local function walk(room, side, now)
    if room.flow.walk(side, now) then
        Match.entered(room, now)
        return true
    end
    return false
end

--@ What a new phase does
function Match.entered(room, now)
    local flow = room.flow
    local phase = flow.phase
    for _, person in ipairs(room.people) do
        person.ready, person.based = false, false
    end
    if phase == PHASE.base or phase == PHASE.result then
        BattleFight.count(room)
    end
    if phase == PHASE.base then
        raise(room, true)
        arrive(room, now)
        if running[room.code] ~= room then
            return
        end
        home(room)
        --@ Coming in waits for the database, the time of the base starts afterwards
        flow.extend(GetGameTimer() - now)
        now = GetGameTimer()
    elseif phase == PHASE.intro then
        local a, b = #State.present(room, 1), #State.present(room, 2)
        if a == 0 or b == 0 then
            flow.round = flow.round - 1
            if a + b == 0 then
                return Match.cancel(room)
            end
            walk(room, a > 0 and 1 or 2, now)
            return
        end
        if room.nextLimits then
            room.terms.limits, room.nextLimits = room.nextLimits, nil
            State.tell(room, nil, "raven_battleworld:limits", room.terms.limits)
        end
        BattleFight.prepare(room, now)
        home(room)
        tell("roundStart", room, flow.round)
    elseif phase == PHASE.fight then
        modes(room)
    elseif phase == PHASE.result then
        BattleFight.calm(room)
        --@ The screen does not wait for the database
        Live.phase(room, now)
        if flow.winner then
            conclude(room)
        end
        return changed(room)
    elseif phase == PHASE.field then
        raise(room, false)
    elseif phase == PHASE.final then
        raise(room, false)
        flow.extend(math.floor(room.finale.seconds * 1000))
        for _, person in ipairs(State.present(room)) do
            Live.finale(room, person)
        end
        if room.tape then
            Live.finale(room, room.tape)
        end
    elseif phase == PHASE.over then
        return Match.close(room)
    end
    Live.phase(room, now)
    if phase == PHASE.base or phase == PHASE.field or phase == PHASE.final then
        Live.ready(room)
    end
    changed(room)
end

--@ Everybody goes home and the room is gone
function Match.close(room)
    if running[room.code] ~= room then
        return
    end
    running[room.code], worlds[room.world] = nil, nil
    BattleChat.close(room.code)
    BattleCouncil.close(room)
    BattleStands.over(room)
    --@ Nobody comes in any more
    room.viewers = nil
    for _, person in ipairs(room.people) do
        local playerId, here = person.id, person.here
        if playerId then
            if here then
                Match.shut(person)
                Bodies.free(person)
                BattleGear.back(playerId)
            end
            State.drop(person)
            Live.leave(playerId)
            if here then
                RavenHooks.run("Left", playerId, State.brief(room))
                TriggerEvent("raven_battleworld:left", playerId, room.code)
            end
        end
    end
    over(room)
end

--@ It ends now and does not count
---@param by table|nil { identifier, name }
---@param reason string|nil
function Match.cancel(room, by, reason)
    if running[room.code] ~= room or room.decided then
        return false, "too_late"
    end
    if room.id then
        Records.cancel(room.id)
    end
    for _, person in ipairs(State.present(room)) do
        Config.FrameworkNotify(person.id, "match_cancelled", "info")
    end
    Records.log({ code = room.code, round = room.flow.round, kind = Wire.LOG.cancel, identifier = by and by.identifier or "", name = by and by.name or "", what = reason })
    Config.FrameworkLog("Match cancelled", ("%s, %s : %s"):format(room.code, room.sides[1].name, room.sides[2].name), by and by.identifier or nil, { { name = "Reason", value = reason or "" } })
    tell("cancelled", room)
    RavenHooks.run("Cancelled", State.brief(room))
    Match.close(room)
    return true
end

--@ Somebody is gone: they left the server, or they want to
---@param quit boolean they wanted to
function Match.leave(room, person, quit)
    local playerId, here = person.id, person.here
    if room.flow and room.flow.fighting() and here and person.alive then
        BattleFight.fall(room, person, GetGameTimer(), false)
    end
    room.limits.leave(person.who)
    if here then
        Match.shut(person)
    end
    if quit and here then
        Bodies.free(person)
        BattleGear.back(playerId)
    elseif here then
        Bodies.lose(playerId)
    end
    State.drop(person)
    person.gone, person.quit, person.gave = true, quit, false
    Live.leave(playerId)
    Buffs.leave(playerId)
    if here then
        Live.person(room, person)
        Live.ready(room)
        RavenHooks.run("Left", playerId, State.brief(room))
        TriggerEvent("raven_battleworld:left", playerId, room.code)
    end
    BattleChat.heads(room)
    changed(room)
    Match.quorum(room)
end

--@ Runs something that must not meet the next look at the match, and waits for its turn
---@param run fun(): boolean, string|nil
---@return boolean ok, string|nil why, any ...
function Match.alone(room, run)
    local till = GetGameTimer() + 3000
    while room.busy and GetGameTimer() < till do
        Wait(50)
    end
    if room.busy or running[room.code] ~= room then
        return false, "not_now"
    end
    room.busy = true
    local answer = table.pack(pcall(run))
    room.busy = false
    if not answer[1] then
        Console.error("match", "%s: %s", room.code, tostring(answer[2]))
        return false, "not_now"
    end
    return table.unpack(answer, 2, answer.n)
end

--@ The round never happened and is played again. Only inside of Match.alone
---@return boolean ok, string|nil why
function Match.replay(room)
    if room.decided then
        return false, "too_late"
    end
    local now = GetGameTimer()
    local number = room.flow.replay(now)
    if not number then
        return false, "not_now"
    end
    BattleFight.calm(room)
    room.tally.takeBack(number)
    Replay.takeBack(room, number)
    room.given, room.wish = nil, nil
    for _, person in ipairs(room.people) do
        person.version = person.version + 1
    end
    Match.entered(room, now)
    TriggerEvent("raven_battleworld:replay", room.code, number)
    return true
end

--@ All who are here are ready
function Match.quorum(room)
    local flow = room.flow
    if not features.ready or flow.paused then
        return
    end
    local present = State.present(room)
    for _, person in ipairs(present) do
        if not person.ready then
            return
        end
    end
    if #present > 0 and flow.skip(GetGameTimer()) then
        Live.phase(room, GetGameTimer())
    end
end

function Match.ready(room, person)
    local phase = room.flow.phase
    if not features.ready or not person.here or phase ~= PHASE.base and phase ~= PHASE.field and phase ~= PHASE.final then
        return false, "not_now"
    end
    person.ready = not person.ready
    Live.ready(room)
    Match.quorum(room)
    return true
end

--@ Back to the base while the buffs run out
function Match.base(room, person)
    if room.flow.phase ~= PHASE.field or room.flow.paused or not person.here or person.based then
        return false, "not_now"
    end
    person.based = true
    local index = 0
    for i, other in ipairs(State.present(room, person.side)) do
        index = other == person and i or index
    end
    Bodies.toBase(room, person, index)
    return true
end

---@param which integer 1 for the own vault, 2 for the one of the gang
function Match.locker(room, person, which)
    local phase, terms = room.flow.phase, room.terms
    if not features.locker or not person.here or phase ~= PHASE.base and not (phase == PHASE.field and person.based) then
        return false, "not_now"
    end
    if which == 1 and terms.locker ~= 2 and terms.locker ~= 4 or which == 2 and terms.locker < 3 or which ~= 1 and which ~= 2 then
        return false, "no_locker"
    end
    if which == 2 and room.sides[person.side].id == 0 then
        return false, "no_locker"
    end
    local at, base = Config.FrameworkPlace(person.id), settings.arenas[terms.arena].bases[person.side]
    if not at or Arena.flat(at, base) > settings.locker.distance + 1.5 or math.abs(at.z - base.z) > 5 then
        return false, "too_far"
    end
    local vaults = type(Config.Locker) == "table" and type(Config.Locker.vaults) == "table" and Config.Locker.vaults or {}
    person.vault = true
    --@ What they lost can lie in there, so the council gives nothing back from here on
    person.lost = nil
    Config.Vault.open(person.id, which == 1 and (vaults.personal or "personal") or (vaults.gang or "gang"))
    return true
end

function Match.shut(person)
    if person.vault then
        person.vault = nil
        Config.Vault.close(person.id)
    end
end

--@ A council member stops or starts the clock
function Match.pause(room, on, by)
    local now = GetGameTimer()
    if on and not room.flow.pause(now) or not on and not room.flow.resume(now) then
        return false, "not_now"
    end
    --@ A pause both heads agreed on ends by itself, any other one does not
    room.truce = nil
    if on then
        BattleFight.calm(room)
    end
    modes(room)
    Live.phase(room, now)
    Records.log({ code = room.code, round = room.flow.round, kind = on and Wire.LOG.pause or Wire.LOG.resume, identifier = by.identifier, name = by.name })
    if on then
        Config.FrameworkLog("Match paused", room.code, by.identifier)
    end
    changed(room)
    return true
end

--@ More people standing, then more health
local function decide(room, now)
    local a, b = State.standing(room, 1), State.standing(room, 2)
    if #a ~= #b then
        return Match.finish(room, #a > #b and 1 or 2, Flow.HOW.time, now)
    end
    local sums = { 0, 0 }
    for side, list in ipairs({ a, b }) do
        for _, person in ipairs(list) do
            sums[side] = sums[side] + math.floor(person.health + person.armour + 0.5)
        end
    end
    if sums[1] ~= sums[2] then
        return Match.finish(room, sums[1] > sums[2] and 1 or 2, Flow.HOW.health, now)
    end
    return Match.finish(room, 0, Flow.HOW.draw, now)
end

--@ Whether a side has nobody standing any more
local function eliminated(room, now)
    local a, b = #State.standing(room, 1), #State.standing(room, 2)
    if a > 0 and b > 0 then
        return false
    end
    if a + b == 0 then
        if #State.present(room) == 0 then
            return Match.cancel(room)
        end
        return Match.finish(room, 0, Flow.HOW.draw, now)
    end
    local winner = a > 0 and 1 or 2
    return Match.finish(room, winner, #State.present(room, 3 - winner) == 0 and Flow.HOW.left or Flow.HOW.out, now)
end

--@ Whether somebody can still come in before the next round
local function open(room)
    local flow = room.flow
    return flow.phase == PHASE.base and not flow.paused and flow.left(GetGameTimer()) > LATE
end

local function anyone(room, now)
    for _, person in ipairs(room.people) do
        if waits(person, now) then
            return true
        end
    end
    return false
end

local function step(room, now)
    local flow = room.flow
    local change = flow.step(now)
    if change == "time" then
        BattleFight.step(room, now)
        if not eliminated(room, now) then
            decide(room, now)
        end
    elseif change == "resumed" then
        modes(room)
        Live.phase(room, now)
    elseif change then
        Match.entered(room, now)
    end
    if running[room.code] ~= room then
        return
    end
    if flow.fighting() then
        BattleFight.step(room, now)
        if not eliminated(room, now) and room.given then
            Match.finish(room, 3 - room.given, Flow.HOW.gave, now)
        end
        room.given = nil
    else
        if open(room) and anyone(room, now) then
            arrive(room, now)
        end
        BattleFight.rest(room, now)
    end
    if running[room.code] ~= room then
        return
    end
    Live.vitals(room)
    if now - (room.lookedAt or 0) >= 500 then
        room.lookedAt = now
        Live.stats(room)
        for _, person in ipairs(room.people) do
            --@ What came back from anywhere is not lost any more, also when it is gone again
            if person.here and person.lost then
                person.lost = BattleFight.lost(person)
            end
        end
    end
    if #State.present(room) == 0 then
        if room.decided then
            Match.close(room)
        else
            Match.cancel(room)
        end
    end
end

local function loop()
    if looping then
        return
    end
    looping = true
    CreateThread(function()
        while next(running) do
            for _, room in pairs(running) do
                --@ Coming in waits for the database. The others go on meanwhile
                if not room.busy then
                    room.busy = true
                    CreateThread(function()
                        local ok, why = pcall(step, room, GetGameTimer())
                        room.busy = false
                        if not ok then
                            Console.error("match", "%s: %s", room.code, tostring(why))
                        end
                    end)
                end
            end
            Wait(STEP)
        end
        looping = false
    end)
end

--@ A room is full, or its time is over
---@return boolean started
function Match.begin(room)
    local world = freeWorld()
    if not world then
        return false
    end
    worlds[world] = true
    room.world, room.state, room.started = world, Wire.STATE.running, os.time()
    local terms = room.terms
    local ok, id = Records.try("a match could not be written", Config.DatabaseBegin, {
        code = room.code, mode = terms.mode, arena = Book.arena(terms.arena), size = terms.size, need = terms.need, arms = terms.weapons, a = terms.a or 0, b = terms.b or 0,
        nameA = room.sides[1].name, nameB = room.sides[2].name, creator = room.creator.identifier, creatorName = room.creator.name, started = room.started,
    })
    if not ok or id == 0 or State.rooms[room.code] ~= room then
        worlds[world], room.state = nil, Wire.STATE.lobby
        if ok and id ~= 0 then
            Records.cancel(id)
        end
        return false
    end
    room.id, room.today = id, Points.today(terms)
    if State.rooms[room.code] ~= room then
        worlds[world] = nil
        Records.cancel(id)
        return false
    end
    room.flow = Flow.new(terms, settings)
    room.tally = BattleTally.new(settings, function(who)
        local person = room.byWho[who]
        return person and person.side or nil
    end)
    room.limits = BattleLimits.new(terms, settings.weapons, function(code)
        return Rules.allowed(terms, settings, code)
    end)
    room.saves, room.viewers = {}, {}
    Replay.begin(room)
    BattleStands.begin(room)
    running[room.code] = room
    for _, person in ipairs(room.people) do
        person.waiting = person.id ~= nil
    end
    room.flow.begin(GetGameTimer())
    room.busy = true
    local fine, why = pcall(Match.entered, room, GetGameTimer())
    room.busy = false
    if not fine then
        Console.error("match", "%s: %s", room.code, tostring(why))
        Match.cancel(room)
        return false
    end
    tell("started", room, State.brief(room))
    RavenHooks.run("Started", State.brief(room))
    Config.FrameworkLog("Match started", ("%s : %s"):format(room.sides[1].name, room.sides[2].name), nil, {
        { name = "Code", value = room.code }, { name = "Arena", value = Book.arena(terms.arena) }, { name = "People", value = tostring(#room.people) },
    }, { code = room.code })
    loop()
    return true
end

--@ Somebody joined while it runs
function Match.welcome(room, person)
    person.waiting = true
    if not open(room) then
        Config.FrameworkNotify(person.id, "next_round", "info")
    elseif not room.busy then
        --@ While somebody else comes in the next look at the match takes them
        room.busy = true
        local ok, why = pcall(arrive, room, GetGameTimer())
        room.busy = false
        if not ok then
            Console.error("match", "%s: %s", room.code, tostring(why))
        end
    end
end

---@return table<string, table>
function Match.running()
    return running
end

function Match.stop()
    BattleGear.stop()
    Bodies.stop()
end

return Match
