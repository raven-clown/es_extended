BattleFight = {}

--@ What happens during a round. Damage is the health and armour the server sees going away, given to whoever hit that player before.
--@ A client only says what it holds and whom it wants to get up, and both are looked at again

local Fight, Book, State, Live, Records, Replay = BattleFight, BattleBook, BattleState, BattleLive, BattleRecords, BattleReplay
local Arena, Wire = BattleArena, BattleWire

local features <const>, settings <const> = Book.features, Book.settings
local weapons <const>, lock <const>, ring <const> = settings.weapons, settings.lock, settings.ring
--@ ms in which a hit has to show in the health
local LAND <const> = 1500
--@ ms between two lines about the same hand
local REPEAT <const> = 3000
--@ ms the server may still see nothing left after somebody got up
local RISING <const> = 5000
--@ Seconds somebody may ignore what the ring does to them
local STUBBORN <const> = 3
--@ ms something that was thrown can still hit after the hand holds something else
local THROWN <const> = 10000
local MELEE <const> = BattleWeapons.KIND.melee

local function settle(person, health, armour, now, tally)
    local drop = person.health + person.armour - health - armour
    person.health, person.armour = health, armour
    local hits = person.hits
    if not hits or #hits == 0 then
        return
    end
    if drop <= 0 then
        while hits[1] and now - hits[1].at > LAND do
            table.remove(hits, 1)
        end
        return
    end
    for _, hit in ipairs(hits) do
        if tally.damage(hit.by.who, person.who, hit.code, drop / #hits, now, hit) then
            hit.by.version = hit.by.version + 1
        end
    end
    person.hits = {}
end

--@ Somebody is down
---@param ringed boolean the ring did it
function Fight.fall(room, person, now, ringed)
    if not person.alive then
        return
    end
    settle(person, 0, 0, now, room.tally)
    person.alive, person.hits, person.died = false, nil, now
    person.armed = room.limits.holds(person.who)
    room.limits.lower(person.who)
    person.hand = nil
    local kill = room.tally.death(person.who, now)
    if not kill then
        return
    end
    kill.at = room.terms.time + (room.flow.given - room.flow.left(now)) / 1000
    person.version = person.version + 1
    for _, who in ipairs({ kill.killer, table.unpack(kill.assists) }) do
        room.byWho[who].version = room.byWho[who].version + 1
    end
    Live.kill(room, kill, ringed and not kill.killer)
    local killer = kill.killer and room.byWho[kill.killer]
    Replay.kill(room, killer, person, kill.weapon, now)
    TriggerEvent("raven_battleworld:died", room.code, {
        round = kill.round, killer = killer and killer.id or nil, victim = person.id, weapon = kill.weapon and Book.weaponName(kill.weapon) or nil, head = kill.head, distance = kill.far,
    })
    RavenHooks.run("Died", State.brief(room), kill)
    if ringed then
        TriggerClientEvent("raven_battleworld:drop", person.id)
    end
end

--@ raven_ambulance or the own look says that somebody is down
function Fight.down(playerId)
    local room, person = State.inside(playerId)
    if not room then
        return
    end
    if room.flow.fighting() then
        local ringed = person.outside and GetGameTimer() - person.outside >= ring.wait * 1000
        Fight.fall(room, person, GetGameTimer(), ringed)
    elseif person.alive then
        person.rising, person.zero = GetGameTimer(), 0
        --@ Nobody dies in a break. A moment later, so whoever says that they are down has finished with it
        SetTimeout(1500, function()
            if person.id == playerId and person.here and person.alive then
                person.rising = GetGameTimer()
                Config.Medic.revive(playerId, 100, nil)
            end
        end)
    end
end

--@ Another script got somebody up
function Fight.risen(playerId)
    local room, person = State.inside(playerId)
    if room and not person.alive and room.flow.fighting() then
        person.alive, person.outside, person.rising, person.zero = true, nil, GetGameTimer(), 0
        room.tally.revive(person.who)
        Live.up(room, person)
    end
end

--@ The server saw it in the hand
local function saw(person, code, now)
    code = code or 0
    person.seen, person.claims = person.seen or {}, person.claims or {}
    person.seen[code], person.claims[code] = now, nil
end

--@ That counts as carried in this round
local function carry(room, person, code)
    if code and person.carried ~= code then
        person.carried = code
        room.tally.carried(person.who, code)
        person.version = person.version + 1
    end
end

--@ Whether the hand holds what a hit says, 0 are fists. What changed just now is not seen yet, that is believed once until it is
local function real(person, code, now)
    saw(person, weapons.code(Config.FrameworkHand(person.id)), now)
    local at = person.seen[code]
    if at and now - at <= ((code == 0 or weapons.kind(code) == MELEE) and lock.patience or THROWN) then
        return true
    elseif code ~= 0 and not weapons.known(code) then
        return false
    end
    person.claims[code] = person.claims[code] or now
    return now - person.claims[code] <= lock.patience
end

---@param code integer|nil
---@return boolean allowed
local function raise(room, person, code, now)
    if code and person.refused == code and now - person.refusedAt < 500 then
        return false
    end
    local ok, place = room.limits.raise(person.who, person.side, code)
    person.hand = ok and code or nil
    if ok then
        person.refused = nil
        return true
    end
    local again = person.refused == code and now - person.refusedAt < REPEAT
    person.refused, person.refusedAt = code, now
    TriggerClientEvent("raven_battleworld:hand", person.id, code, place == 0 and Wire.HAND.banned or Wire.HAND.most, room.terms.tell and not again)
    --@ Each weapon once in a round, and nobody fills the log alone
    if not person.logged[code] and now - (person.loggedAt or -REPEAT) >= REPEAT then
        person.logged[code], person.loggedAt = true, now
        Records.log({ code = room.code, round = room.flow.round, kind = Wire.LOG.weapon, identifier = person.who, name = person.name, what = Book.weaponName(code), count = place })
        Config.FrameworkLog("Weapon put away", ("%s, %s"):format(person.name, Book.weaponName(code)), person.id, { { name = "Code", value = room.code } })
    end
    return false
end

--@ Their game says what is in the hand. That is the order in which weapons were raised, the server looks at the hand itself afterwards
function Fight.hand(playerId, hash)
    local room, person = State.inside(playerId)
    if not room or not person.alive or room.flow.phase ~= BattleFlow.PHASE.fight and room.flow.phase ~= BattleFlow.PHASE.intro then
        return
    end
    local now, code = GetGameTimer(), weapons.code(hash)
    --@ Anything that is not in the config waits until the server sees it
    if code and not weapons.known(code) then
        return
    end
    person.hinted = now
    raise(room, person, code, now)
end

local function look(room, person, now)
    local code = weapons.code(Config.FrameworkHand(person.id))
    saw(person, code, now)
    if code == person.hand then
        person.doubt = nil
        return carry(room, person, code)
    end
    --@ What their game said a moment ago is not seen here yet. Saying it again and again does not make that longer
    person.doubt = person.doubt or now
    if now - (person.hinted or -lock.patience) < lock.patience and now - person.doubt < lock.patience then
        return
    end
    person.doubt = nil
    if raise(room, person, code, now) then
        carry(room, person, code)
    end
end

--@ Every hit on somebody or from somebody in a match, before it does something
---@return boolean|nil false takes it away
function Fight.hit(attacker, victim, hash, head)
    local room, by = State.inside(attacker)
    local other, person = State.inside(victim)
    if BattleCouncil.of(attacker) or BattleCouncil.of(victim) then
        return false
    elseif not room and not other then
        return nil
    end
    if room ~= other or not room.flow.fighting() or not person.alive or by.side == person.side and not room.terms.friendly then
        return false
    end
    local now, code = GetGameTimer(), weapons.code(hash)
    if not by.alive and (not by.died or now - by.died > settings.kills.trade or by.armed ~= code) then
        return false
    end
    local a, b = Config.FrameworkPlace(attacker), Config.FrameworkPlace(victim)
    local far, reach = a and b and Arena.flat(a, b) or 0, settings.kills.reach
    if reach > 0 and far > reach and (not code or weapons.kind(code) == MELEE) then
        return false
    end
    if code and by.alive and not real(by, code, now) then
        return false
    elseif not code and by.alive and not real(by, 0, now) then
        --@ Fists with something in the hand count as what is in it
        code = weapons.code(Config.FrameworkHand(attacker))
    end
    if not code and not settings.fists or code and by.alive and room.limits.holds(by.who) ~= code and not raise(room, by, code, now) then
        return false
    end
    local health, armour = Config.FrameworkVitals(victim)
    settle(person, health, armour, now, room.tally)
    person.hits, person.fought, by.fought = person.hits or {}, now, now
    BattleStands.hit(room, by, now)
    if #person.hits < 32 then
        person.hits[#person.hits + 1] = { by = by, code = code or 0, at = now, head = head, far = far }
    end
    return true
end

--@ Weapons somebody had when a round started and does not have any more
---@return table[]
function Fight.lost(person)
    local has, out = {}, {}
    if not next(person.lost or {}) and not person.arms then
        return out
    end
    for _, weapon in ipairs(Config.FrameworkArms(person.id)) do
        has[weapon.name] = true
    end
    for _, list in ipairs({ person.arms or {}, person.lost or {} }) do
        for _, weapon in ipairs(list) do
            if not has[weapon.name] then
                has[weapon.name] = true
                out[#out + 1] = weapon
            end
        end
    end
    return out
end

--@ The round is over. In a break weapons go into lockers and to friends, that is not lost
function Fight.count(room)
    if features.correct then
        for _, person in ipairs(State.present(room)) do
            if person.arms then
                person.lost, person.arms = Fight.lost(person), nil
            end
        end
    end
end

--@ Everybody is ready to start a round
function Fight.prepare(room, now)
    local whos, kit = {}, BattleGear.of(room)
    room.limits.clear()
    room.saves, room.given = {}, nil
    for _, person in ipairs(State.present(room)) do
        whos[#whos + 1] = person.who
        person.hits, person.outside, person.hurt, person.hand, person.hinted, person.refused = nil, nil, 0, nil, nil, nil
        person.gave, person.saves, person.played, person.died, person.zero = false, 0, room.flow.round, nil, 0
        person.seen, person.claims, person.logged, person.carried, person.doubt = {}, {}, {}, nil, nil
        BattleMatch.shut(person)
        if features.correct then
            --@ With the locker shut nothing leaves the bag but by losing it
            person.lost, person.arms = Fight.lost(person), Config.FrameworkArms(person.id)
        end
        BattleGear.give(room, person)
        local armour = kit and kit.armour or settings.round.armour
        if settings.round.health or kit and kit.armour then
            Config.FrameworkExempt(person.id, 5000, "vitals")
            TriggerClientEvent("raven_battleworld:fit", person.id, settings.round.health or Config.FrameworkVitals(person.id), armour)
        end
    end
    room.tally.start(room.flow.round, whos)
    Replay.start(room)
    for _, person in ipairs(State.present(room)) do
        person.version = person.version + 1
        BattleMatch.mode(room, person)
    end
end

--@ Nothing goes on any more: no ring, nobody is being got up
function Fight.calm(room)
    for _, save in pairs(room.saves) do
        if save.by.id then
            TriggerClientEvent("raven_battleworld:saving", save.by.id, 0, 0)
        end
    end
    room.saves = {}
    for _, person in ipairs(State.present(room)) do
        if person.outside then
            person.outside, person.hurt = nil, 0
            TriggerClientEvent("raven_battleworld:ring", person.id, false)
        end
    end
end

local function watchRing(room, person, now, radius)
    local at = Config.FrameworkPlace(person.id)
    if not at then
        return
    end
    if Arena.inside(settings.arenas[room.terms.arena], at, radius) then
        if person.outside then
            person.outside, person.hurt = nil, 0
            TriggerClientEvent("raven_battleworld:ring", person.id, false)
        end
        return
    end
    if not person.outside then
        person.outside, person.hurt, person.hurtHealth = now, 0, nil
        TriggerClientEvent("raven_battleworld:ring", person.id, true, ring.wait)
        return
    end
    local late = (now - person.outside) / 1000 - ring.wait
    if late < 0 then
        return
    end
    person.hurtHealth = person.hurtHealth or person.health + person.armour
    local seconds = math.floor(late) + 1
    if seconds > person.hurt then
        local lost = (seconds - person.hurt) * ring.hurt
        person.hurt = seconds
        --@ Their own game takes it away. When it does not, the server has counted along
        if person.hurtHealth - (seconds - STUBBORN) * ring.hurt <= 0 then
            return Fight.fall(room, person, now, true)
        end
        TriggerClientEvent("raven_battleworld:hurt", person.id, lost)
    end
end

--@ The vitals of everybody, for the screen
local function vitals(room, person, now)
    local health, armour = Config.FrameworkVitals(person.id)
    if not person.alive then
        person.health, person.armour = 0, 0
        return
    end
    settle(person, health, armour, now, room.tally)
end

local function saves(room, now)
    for place, save in pairs(room.saves) do
        local by, target = save.by, save.target
        local a, b = by.id and Config.FrameworkPlace(by.id), target.id and Config.FrameworkPlace(target.id)
        if not by.alive or not by.here or target.alive or not target.here or not a or not b or Arena.flat(a, b) > settings.revive.distance + 1.5 or math.abs(a.z - b.z) > 3 then
            room.saves[place] = nil
            if by.id then
                TriggerClientEvent("raven_battleworld:saving", by.id, 0, 0)
            end
        elseif now >= save.till then
            room.saves[place] = nil
            by.saves, by.version, target.version = by.saves + 1, by.version + 1, target.version + 1
            target.alive, target.gave, target.outside, target.zero, target.died = true, false, nil, 0, nil
            --@ Until their game answers the server still sees nothing left
            target.rising = now
            room.tally.revive(target.who, by.who)
            Replay.revive(room, by, target, now)
            Config.Medic.revive(target.id, settings.revive.health, nil, by.id)
            Live.up(room, target, by)
            TriggerClientEvent("raven_battleworld:saving", by.id, 0, 0)
        end
    end
end

---@param now integer GetGameTimer
function Fight.step(room, now)
    local radius = features.ring and Arena.radius(settings.arenas[room.terms.arena], room.flow.left(now) / 1000, ring.shrink)
    for _, person in ipairs(State.present(room)) do
        vitals(room, person, now)
        if person.alive then
            --@ Two looks without any health. The medics say it sooner, unless it happened before they listened
            if now - (person.rising or -RISING) >= RISING then
                person.zero = person.health <= 0 and person.zero + 1 or 0
                if person.zero >= 2 then
                    Fight.down(person.id)
                end
            end
            if person.alive then
                look(room, person, now)
                if radius then
                    watchRing(room, person, now, radius)
                end
            end
        end
    end
    saves(room, now)
    Replay.step(room, now)
end

--@ Between two rounds only the screen needs it
function Fight.rest(room, now)
    if now - (room.restedAt or 0) < 600 then
        return
    end
    room.restedAt = now
    for _, person in ipairs(State.present(room)) do
        person.hits = nil
        local health, armour = Config.FrameworkVitals(person.id)
        person.health, person.armour = person.alive and health or 0, person.alive and armour or 0
        --@ Without the medics nobody says that somebody died in a break
        if person.alive and now - (person.rising or -RISING) >= RISING then
            person.zero = health <= 0 and (person.zero or 0) + 1 or 0
            if person.zero >= 2 then
                Fight.down(person.id)
            end
        end
        if room.flow.phase == BattleFlow.PHASE.intro then
            look(room, person, now)
        end
    end
end

--@ Starts to get a member of the own side up
---@param place integer who
function Fight.revive(room, person, place)
    local target = room.people[place]
    if not features.revive or not room.flow.fighting() or not person.here or not person.alive or not target or target == person or target.side ~= person.side then
        return false, "not_now"
    elseif not target.here or target.alive then
        return false, "not_down"
    elseif person.saves >= room.terms.revives then
        return false, "no_revives"
    end
    local a, b = Config.FrameworkPlace(person.id), Config.FrameworkPlace(target.id)
    if not a or not b or Arena.flat(a, b) > settings.revive.distance + 1 then
        return false, "too_far"
    end
    for _, save in pairs(room.saves) do
        if save.target == target and save.by ~= person then
            return false, "busy"
        end
    end
    room.saves[person.place] = { by = person, target = target, till = GetGameTimer() + settings.revive.seconds * 1000 }
    TriggerClientEvent("raven_battleworld:saving", person.id, target.place, settings.revive.seconds)
    return true
end

--@ The key was let go
function Fight.let(room, person)
    if room.saves and room.saves[person.place] then
        room.saves[person.place] = nil
        TriggerClientEvent("raven_battleworld:saving", person.id, 0, 0)
    end
    return true
end

--@ Somebody who is down wants to give the round up. More than half of the side has to
function Fight.give(room, person)
    if not features.surrender or not room.flow.fighting() or not person.here or person.alive or person.gave then
        return false, "not_now"
    end
    person.gave = true
    local present, votes = State.present(room, person.side), 0
    for _, other in ipairs(present) do
        votes = votes + (other.gave and 1 or 0)
    end
    if votes * 2 > #present then
        room.given = person.side
        return true
    end
    --@ The ones who still stand see the right count when it is their turn
    for _, other in ipairs(present) do
        BattleMatch.mode(room, other)
    end
    return true
end

return Fight
