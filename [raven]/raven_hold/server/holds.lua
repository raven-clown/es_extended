--@ Begins and ends carrying, and looks after it while it lasts

HoldDesk = {}

local Desk, People, Rules, Setup = HoldDesk, HoldPeople, HoldRules, HoldSetup
local book <const>, features <const>, limits <const>, forbidden <const> = Setup.book, Setup.features, Setup.limits, Setup.forbidden

local NONE <const>, CARRIES <const>, CARRIED <const> = 0, 1, 2
--@ How long the anti-cheat still leaves the movement alone after a look. It ends by itself, also when this resource stops
local EXEMPT <const> = 2000
--@ Until then nobody else looks at who was put down: one round of the anti-cheat after it looks again
local ROUND <const> = 3000
local STEP <const> = 1000
--@ Metres a second. Faster than this nobody gets away from where they were put down
local JUMP <const> = 100.0
--@ The ends after which that is looked at. A script that moves somebody calls release first, which is none of them
local PLAIN <const> = { put_down = true, freed = true, apart = true }
--@ After these a body can be anywhere
local MOVED <const> = { script = true, forbidden = true, left = true }

local watching = false
--@ The carrying after which a player is followed
local followed = {}

local function exempt(hold)
    Config.FrameworkExempt(hold.target, limits.check + EXEMPT)
end

---@param who integer|nil The other player
local function tell(playerId, role, who, pose)
    TriggerClientEvent("raven_hold:state", playerId, role, who, pose and pose.index)
end

--@ The last look that found the two together
local function together(hold, at, now)
    hold.at, hold.seen = at, now
end

--@ Who was put down is followed for as long as the anti-cheat may still leave them alone. Their own game says where they are, so each
--@ place is compared with the one before: first with where the two were seen together and where the carrier is at the end
---@param at vector3 The carrier at the end
local function follow(hold, at)
    local id, bucket = hold.target, GetPlayerRoutingBucket(hold.carrier)
    local before, since, till = { hold.at, at }, hold.seen, GetGameTimer() + limits.check + EXEMPT + ROUND
    followed[id] = hold
    local function step()
        if followed[id] ~= hold then
            return
        end
        local side, now = not book.of(id) and People.look(id), GetGameTimer()
        if not side or side.dead ~= hold.dead or side.bucket ~= bucket then
            followed[id] = nil
            return
        end
        if GetEntityAttachedTo(side.ped) == 0 then
            local place, gap = GetEntityCoords(side.ped), math.huge
            for i = 1, #before do
                gap = math.min(gap, #(place - before[i]))
            end
            if gap > JUMP * (now - since) / 1000 then
                followed[id] = nil
                return Config.FrameworkFlag(id, ("was suddenly %.0f m away after player %s carried them"):format(gap, hold.carrier))
            end
            before, since = { place }, now
        end
        if now >= till then
            followed[id] = nil
            return
        end
        SetTimeout(STEP, step)
    end
    SetTimeout(STEP, step)
end

local function land(hold, reason)
    local carrier = People.ped(hold.carrier)
    local at = carrier and GetEntityCoords(carrier) or hold.at
    People.land(hold.target, reason == "apart" and hold.at or at, hold.dead and not MOVED[reason])
    if carrier and limits.report > 0 and PLAIN[reason] then
        follow(hold, at)
    end
end

--@ reason is one of: put_down, freed, carrier_dead, woke_up, died, apart, cuffed, vehicle, zone, forbidden, taken, left, script
---@param moves boolean|nil The body goes to somebody else right now, its game hears only of the new carrier
---@return boolean ended
function Desk.finish(hold, reason, moves)
    if not book.finish(hold) then
        return false
    end
    tell(hold.carrier, NONE)
    if not moves then
        tell(hold.target, NONE)
        land(hold, reason)
    end
    if reason == "zone" or reason == "forbidden" then
        Config.FrameworkNotify(hold.carrier, reason, "error")
    elseif reason == "taken" then
        Config.FrameworkNotify(hold.carrier, "taken_over", "error")
    end
    RavenHooks.run("Released", hold.carrier, hold.target, { pose = hold.pose.key, dead = hold.dead, reason = reason })
    Config.FrameworkLog("Carrying ended", ("%s put down %s (%s)"):format(GetPlayerName(hold.carrier) or hold.carrier, GetPlayerName(hold.target) or hold.target, reason), hold.carrier, hold.target)
    return true
end

local function examine(hold, now)
    local me, other = People.look(hold.carrier), People.look(hold.target)
    if not me or not other then
        return Desk.finish(hold, "left")
    end
    local at = GetEntityCoords(me.ped)
    local reason, far = Rules.over(hold, me, other, GetEntityAttachedTo(other.ped) == me.ped, #(at - GetEntityCoords(other.ped)), limits.gap,
        now, People.inZone(hold.carrier, at))
    if reason then
        return Desk.finish(hold, reason)
    end
    hold.dead = other.dead
    if not far then
        together(hold, at, now)
        exempt(hold)
    end
    HoldRot.look(hold, now)
end

--@ A mistake, in an edited config file for example, ends this carrying and not the loop for all of them
local function safely(hold, now)
    local ok, err = pcall(examine, hold, now)
    if not ok then
        Console.error("carrying", "%s could not be looked after and is put down: %s", hold.target, tostring(err))
        Desk.finish(hold, "script")
    end
end

local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        while not book.empty() do
            Wait(limits.check)
            local now = GetGameTimer()
            for _, hold in ipairs(book.list()) do
                if book.lasts(hold) then
                    safely(hold, now)
                end
            end
        end
        watching = false
    end)
end

--@ Looks at the carrying of a player at once instead of at the next turn
function Desk.examine(playerId)
    local hold = book.of(playerId)
    if hold then
        safely(hold, GetGameTimer())
    end
end

local function isForbidden(playerId, targetId)
    return forbidden.has(playerId) or forbidden.has(targetId)
end

--@ Everything that has to be true, read fresh by the server. Asked before the question, and again with the answer
---@param force boolean|nil A script wants it: the pause between two carriers does not count
---@return string|nil why A key of config.locale.lua, nil when it can begin
---@return table|nil what { pose, dead, takeover }
---@return number|nil gap The least metres there can be between them, for what is reported
local function look(playerId, targetId, pose, force)
    if not Config.FrameworkPerson(playerId) or not Config.FrameworkPerson(targetId) then
        return "gone"
    end
    local me, other = People.look(playerId), People.look(targetId)
    if not me or not other then
        return "gone"
    end
    local at = GetEntityCoords(me.ped)
    local near, gap = People.gap(at, targetId, other), People.least(playerId, me, targetId, other)
    if isForbidden(playerId, targetId) then
        return "forbidden", nil, gap
    elseif book.of(playerId) then
        return "busy", nil, gap
    elseif book.carries(targetId) then
        return "target_busy", nil, gap
    end
    local why = Rules.start(pose, me, other, near, limits.room)
    if why then
        return why, nil, gap
    elseif People.inZone(playerId, at) then
        return "zone", nil, gap
    end
    local hold = book.held(targetId)
    if hold then
        local carrier = People.look(hold.carrier)
        local guarded = carrier and People.official(Config.FrameworkPerson(hold.carrier))
        why = carrier and Rules.takeover(features.takeover, hold, carrier, guarded, force and math.huge or GetGameTimer())
        if why then
            return why, nil, gap
        end
    end
    return nil, { pose = pose.key, dead = other.dead, takeover = hold and hold.carrier or nil }, gap
end

---@param forced boolean A living player was picked up without being asked
---@return string|nil why nil when it began
local function begin(playerId, targetId, pose, what, forced)
    local old = book.held(targetId)
    if old then
        Desk.finish(old, "taken", true)
    end
    local ped = People.ped(playerId)
    local why = isForbidden(playerId, targetId) and "forbidden" or not ped and "gone" or nil
    local hold = not why and book.begin(playerId, targetId, pose, what.dead, GetGameTimer())
    if not hold then
        --@ The hook of the one that ended was faster
        if not book.held(targetId) then
            tell(targetId, NONE)
        end
        return why or "taken"
    end
    hold.forced = forced
    together(hold, GetEntityCoords(ped), hold.since)
    HoldQuestions.drop(playerId)
    HoldQuestions.drop(targetId)
    exempt(hold)
    tell(playerId, CARRIES, targetId, pose)
    tell(targetId, CARRIED, playerId, pose)
    RavenHooks.run("Carried", playerId, targetId, what)
    local how = what.takeover and "%s took %s over (%s)" or "%s carries %s (%s)"
    Config.FrameworkLog(what.takeover and "Took over a body" or "Carried a player", how:format(GetPlayerName(playerId) or playerId, GetPlayerName(targetId) or targetId, pose.key), playerId, targetId)
    if book.lasts(hold) then
        HoldRot.look(hold, hold.since)
        watch()
    end
end

--@ how = { agreed = the player said yes, force = a script wants it without a question }
---@return boolean done Carrying, or asked
---@return string|nil why A key of config.locale.lua or a text of a hook when it can not, "asked" when an answer has to come first
---@return number|nil gap
function Desk.start(playerId, targetId, pose, how)
    if playerId == targetId then
        return false, "nobody"
    end
    local me = Config.FrameworkPerson(playerId)
    if not me or not Config.FrameworkPerson(targetId) then
        return false, "gone"
    end
    local why, what, gap = look(playerId, targetId, pose, how.force)
    if why then
        return false, why, gap
    end
    local asks = not what.dead and not how.agreed and not how.force and not (features.jobs and People.official(me))
    what.agreed, what.asks = how.agreed == true, asks
    local allowed, text = RavenHooks.allow("WillCarry", playerId, targetId, what)
    if not allowed then
        return false, text or "not_here"
    end
    --@ The hook may have waited, and everything can be different by now
    local again, now = look(playerId, targetId, pose, how.force)
    if again then
        return false, again
    elseif now.dead ~= what.dead then
        return false, now.dead and "is_dead" or "not_dead"
    elseif asks then
        return HoldQuestions.ask(playerId, targetId, pose, me)
    end
    now.agreed, now.asks = what.agreed, false
    local late = begin(playerId, targetId, pose, now, not now.dead and not how.agreed)
    return late == nil, late
end

--@ Another resource keeps this player out of carrying, or takes its word back
---@param owner string The resource
function Desk.forbid(playerId, owner, on)
    forbidden.set(playerId, owner, on)
    if not on then
        return
    end
    HoldQuestions.drop(playerId, "forbidden")
    local hold = book.of(playerId)
    if hold then
        Desk.finish(hold, "forbidden")
    end
end

--@ A player lets go. The carrier always can, who is carried only while they are alive and features.free lets them
---@return boolean released
---@return string|nil why
function Desk.letGo(playerId)
    local hold = book.carries(playerId)
    if hold then
        return Desk.finish(hold, "put_down")
    end
    hold = book.held(playerId)
    if not hold then
        return false
    end
    local free = features.free
    if RavenHooks.blocks("IsDead", playerId) or not free or hold.forced and not free.forced then
        return false, "cannot_free"
    end
    return Desk.finish(hold, "freed")
end

function Desk.leave(playerId)
    local hold = book.of(playerId)
    if hold then
        Desk.finish(hold, "left")
    end
    HoldQuestions.drop(playerId)
    book.forget(playerId)
    People.forget(playerId)
    followed[playerId] = nil
    HoldRot.forget(playerId)
end
