--@ Takes who is carried along when their carrier is suddenly in another dimension or somewhere else on the map

HoldFollow = {}

local Follow, People, Setup = HoldFollow, HoldPeople, HoldSetup
local on <const> = Setup.features.follow

--@ Metres a second, on foot and in a vehicle. Faster than this, and further than LEAST, nobody gets by themself
local FOOT <const> = 30.0
local DRIVE <const> = 120.0
local LEAST <const> = 30.0
--@ How long the game of who is carried may still say that the two are together after that, in ms
local LATE <const> = 5000

--@ The game of who comes along has to put them on their carrier again
local function again(hold, now)
    hold.settles, hold.calm, hold.away = now, 0, 0
    Config.FrameworkExempt(hold.target, Setup.exempt)
end

--@ Every look tells where the carrier is
---@param me table What People.look returned for them
function Follow.watch(hold, me, at, now)
    local from, since = hold.place or hold.at, hold.stood or hold.seen
    local fast = (me.vehicle or hold.drove) and DRIVE or FOOT
    if #(at - from) > math.max(LEAST, fast * (now - since) / 1000) then
        hold.leapt = now
    end
    hold.place, hold.stood, hold.drove = at, now, me.vehicle
end

--@ The carrier is in another dimension. Whoever may not go there by themself stays
---@return boolean taken
function Follow.dimension(hold, me, other, now)
    if not on or me.bucket == other.bucket or other.bucket ~= hold.bucket or not Config.FrameworkDimension(hold.target, me.bucket) then
        return false
    end
    hold.bucket = me.bucket
    again(hold, now)
    return true
end

--@ The two are far apart. Only when it was the carrier who was suddenly gone, and once each time
---@return boolean taken
function Follow.fetch(hold, at, now)
    if not on or not hold.leapt or now - hold.leapt > LATE then
        return false
    end
    hold.leapt = nil
    hold.sent = at
    again(hold, now)
    SetEntityCoords(People.ped(hold.target), at.x, at.y, at.z, false, false, false, false)
    return true
end
