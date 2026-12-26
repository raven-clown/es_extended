--@ Takes who is carried along when their carrier is suddenly in another dimension or somewhere else on the map

HoldFollow = {}

local Follow, People, Setup = HoldFollow, HoldPeople, HoldSetup
local on <const>, book <const>, near <const> = Setup.features.follow, Setup.book, Setup.limits.gap

--@ Metres a second, on foot and in a vehicle. Faster than this, and further than LEAST, nobody gets by themself
local FOOT <const> = 30.0
local DRIVE <const> = 120.0
local LEAST <const> = 30.0
--@ How long the game of who is carried may still say that the two are together after that, in ms
local LATE <const> = 5000
--@ How long after a new dimension the server can still have the old place of the carrier, in ms
local LAND <const> = 1500
--@ How long a script can take between the new dimension and the new place, behind a black screen for example, in ms
local SCREEN <const> = 5000
--@ Being attached proves that they are together only after the game had time for it, in ms
local SETTLED <const> = 4000
--@ After these who was carried belongs to where the carrier is now. After any other end they go back
local WITH <const> = { put_down = true, freed = true, vehicle = true, zone = true, cuffed = true, uncuffed = true, carrier_dead = true, died = true }

--@ The game of who comes along has to put them on their carrier again. Once, until both were seen in one place
---@return boolean
local function again(hold, now)
    if hold.lost then
        return false
    end
    hold.lost, hold.settles, hold.calm, hold.away = true, now, 0, 0
    Config.FrameworkExempt(hold.target, Setup.brought)
    return true
end

local function put(playerId, at)
    SetEntityCoords(People.ped(playerId), at.x, at.y, at.z, false, false, false, false)
end

--@ Every look tells where the two are
---@param me table What People.look returned for the carrier
---@param gap number Metres between them, by their places alone
---@param together boolean The game has the one attached to the other
function Follow.watch(hold, me, other, at, gap, together, now)
    local from, since = hold.place or hold.at, hold.stood or hold.seen
    local fast = (me.vehicle or hold.drove) and DRIVE or FOOT
    hold.place, hold.stood, hold.drove = at, now, me.vehicle
    if gap <= near or together and now - (hold.settles or hold.since) >= SETTLED then
        hold.lost = nil
        if hold.trip and me.bucket == other.bucket and now - hold.trip.since >= SCREEN then
            hold.trip = nil
        end
    end
    if gap <= near then
        hold.leapt = nil
    elseif #(at - from) > math.max(LEAST, fast * (now - since) / 1000) then
        hold.leapt = now
    end
end

--@ The carrier is in another dimension. Whoever may not go there by themself stays
---@return boolean taken
function Follow.dimension(hold, me, other, now)
    if not on or hold.lost or me.bucket == other.bucket or other.bucket ~= hold.bucket or not Config.FrameworkDimension(hold.target, me.bucket) then
        return false
    end
    --@ While they are attached the server can still have a place from before, so where the two were last seen counts as well
    local trip = hold.trip or { back = other.bucket, from = GetEntityCoords(other.ped), seen = hold.at }
    trip.to, trip.since = me.bucket, now
    hold.trip, hold.bucket = trip, me.bucket
    return again(hold, now)
end

--@ The two are far apart. Only when it was the carrier who was suddenly gone, and one time for each
---@return boolean taken Their games have a moment again
function Follow.fetch(hold, at, now)
    if not on or not hold.leapt or now - hold.leapt > LATE then
        return false
    end
    hold.leapt, hold.sent = nil, at
    put(hold.target, at)
    return again(hold, now)
end

--@ It ended before both were seen in the new dimension. Who was carried can be there alone, at the place the carrier came from
function Follow.over(hold, reason)
    local trip, id = hold.trip, hold.target
    if not trip then
        return
    end
    SetTimeout(LAND, function()
        local side = not book.of(id) and People.look(id)
        local here = side and GetEntityCoords(side.ped)
        --@ Somebody else has moved them
        if not side or side.bucket ~= trip.to or math.min(#(here - trip.from), #(here - trip.seen)) > LEAST then
            return
        end
        local me = reason ~= "forbidden" and People.look(hold.carrier)
        local at = me and me.bucket == trip.to and GetEntityCoords(me.ped)
        if at and #(at - here) <= LEAST then
            return
        elseif not at or not WITH[reason] then
            Config.FrameworkDimension(id, trip.back, true)
            return
        end
        HoldAfter.moved(id, at)
        Config.FrameworkExempt(id, Setup.brought)
        put(id, at)
    end)
end
