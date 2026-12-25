--@ Begins and ends carrying, and looks after it while it lasts

HoldDesk = {}

local Desk, People, Rules, Setup = HoldDesk, HoldPeople, HoldRules, HoldSetup
local book <const>, features <const>, limits <const> = Setup.book, Setup.features, Setup.limits

local NONE <const>, CARRIES <const>, CARRIED <const> = 0, 1, 2
--@ How long the anti-cheat still leaves the movement alone after a look. It ends by itself, also when this resource stops
local EXEMPT <const> = 4000
--@ The game of both needs a moment to put them together
local SETTLE <const> = 4000

local watching = false

local function exempt(hold)
    Config.FrameworkExempt(hold.target, limits.check + EXEMPT)
end

---@param who integer|nil The other player
local function tell(playerId, role, who, pose)
    TriggerClientEvent("raven_hold:state", playerId, role, who, pose and pose.index)
end

--@ reason is one of: put_down, freed, carrier_dead, woke_up, died, apart, cuffed, vehicle, zone, taken, left, script
---@param moves boolean|nil The body goes to somebody else right now, its game hears only of the new carrier
---@return boolean ended
function Desk.finish(hold, reason, moves)
    if not book.finish(hold) then
        return false
    end
    tell(hold.carrier, NONE)
    if not moves then
        tell(hold.target, NONE)
    end
    if reason == "zone" then
        Config.FrameworkNotify(hold.carrier, "zone", "error")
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
    local gap = now - hold.since > SETTLE and #(at - GetEntityCoords(other.ped)) or nil
    local reason = Rules.over(hold, me, other, GetEntityAttachedTo(other.ped) == me.ped, gap, limits.gap, People.inZone(hold.carrier, at))
    if reason then
        return Desk.finish(hold, reason)
    end
    hold.dead = other.dead
    exempt(hold)
    HoldRot.look(hold, now)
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
                    examine(hold, now)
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
        examine(hold, GetGameTimer())
    end
end

--@ Everything that has to be true, read fresh by the server. Asked before the question, and again with the answer
---@param force boolean|nil A script wants it: the pause between two carriers does not count
---@return string|nil why A key of config.locale.lua, nil when it can begin
---@return table|nil what { pose, dead, takeover }
---@return number|nil gap Metres between them
local function look(playerId, targetId, pose, force)
    local me, other = People.look(playerId), People.look(targetId)
    if not me or not other then
        return "gone"
    end
    local at = GetEntityCoords(me.ped)
    local gap = #(at - People.at(targetId))
    if book.of(playerId) then
        return "busy", nil, gap
    elseif book.carries(targetId) then
        return "target_busy", nil, gap
    end
    local why = Rules.start(pose, me, other, gap, limits.room)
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
---@return boolean begun
local function begin(playerId, targetId, pose, what, forced)
    local old = book.held(targetId)
    if old then
        Desk.finish(old, "taken", true)
    end
    local hold = book.begin(playerId, targetId, pose, what.dead, GetGameTimer())
    if not hold then
        --@ The hook of the one that ended was faster
        if not book.held(targetId) then
            tell(targetId, NONE)
        end
        return false
    end
    hold.forced = forced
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
    return true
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
    if not begin(playerId, targetId, pose, now, not now.dead and not how.agreed) then
        return false, "taken"
    end
    return true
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
    HoldRot.forget(playerId)
end
