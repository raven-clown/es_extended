--@ Follows who was carried for as long as the anti-cheat may still leave their movement alone, and reports who is suddenly far away

HoldAfter = {}

local After, People, Setup = HoldAfter, HoldPeople, HoldSetup
local book <const>, limits <const> = Setup.book, Setup.limits

local STEP <const> = 1000
--@ One round of the anti-cheat, after it looks at them again
local ROUND <const> = 3000
--@ Less than this is never reported, a door of a map can be that far. More is when it was faster than JUMP metres a second
local LEAST <const> = 400.0
local JUMP <const> = 100.0
--@ Within this the server still has the place from before
local SAME <const> = 1.0
--@ The ends after which somebody else moves them. A script that does calls release first
local MOVED <const> = { script = true, forbidden = true, woke_up = true, died = true }

local followed = {}

local function tooFar(gap, ms)
    return gap > math.max(LEAST, JUMP * ms / 1000)
end

--@ A look found the two together. A carrier who is suddenly somewhere else can have lost them on the way, so that place counts too
---@param at vector3 The carrier
function After.together(hold, at, bucket, now)
    if hold.at and tooFar(#(at - hold.at), now - hold.seen) then
        hold.past = hold.at
    end
    hold.at, hold.seen, hold.bucket = at, now, bucket
end

--@ Compares where they are with where they were before, their own game says where that is
---@param last boolean|nil There is no later time to look, being attached to something is no excuse then
---@return boolean reported
local function compare(id, entry, side, now, last)
    local at, attached = GetEntityCoords(side.ped), GetEntityAttachedTo(side.ped) ~= 0
    local old = entry.own and #(at - entry.own) < SAME
    if attached and (old or not last) or old and not last then
        return false
    end
    local gap = math.huge
    for _, place in pairs(entry.before) do
        gap = math.min(gap, #(at - place))
    end
    if entry.moved then
        gap = math.min(gap, #(at - entry.moved))
    end
    if tooFar(gap, now - entry.since) then
        Config.FrameworkFlag(id, ("was suddenly %.0f m away after player %s carried them"):format(gap, entry.hold.carrier))
        return true
    end
    entry.before, entry.since = { at }, now
    return false
end

---@return table|nil side nil when there is nothing to compare any more
local function sideOf(id, entry)
    local side = People.look(id)
    if side and side.dead == entry.hold.dead and side.bucket == entry.hold.bucket then
        return side
    end
end

--@ The carrying is over
---@param at vector3 The carrier at the end
function After.follow(hold, reason, at)
    if limits.report <= 0 or MOVED[reason] then
        return
    end
    local id, till = hold.target, GetGameTimer() + (hold.settles and Setup.brought or Setup.exempt) + ROUND
    local ped = People.ped(id)
    local entry = { hold = hold, before = { hold.at, at, hold.past, hold.sent }, since = hold.seen }
    --@ When they were too far apart the server knew their place
    entry.own = reason ~= "apart" and ped and GetEntityCoords(ped) or nil
    followed[id] = entry
    local function step()
        if followed[id] ~= entry then
            return
        end
        local side, now = sideOf(id, entry), GetGameTimer()
        if not side or compare(id, entry, side, now, now >= till) or now >= till then
            followed[id] = nil
            return
        end
        SetTimeout(STEP, step)
    end
    SetTimeout(STEP, step)
end

--@ This resource puts them somewhere
function After.moved(id, at)
    if followed[id] then
        followed[id].moved = at
    end
end

--@ They are picked up again, so this is the last time to look
function After.again(id)
    local entry = followed[id]
    if not entry then
        return
    end
    followed[id] = nil
    local side = not book.of(id) and sideOf(id, entry)
    if side then
        compare(id, entry, side, GetGameTimer())
    end
end

function After.forget(id)
    followed[id] = nil
end
