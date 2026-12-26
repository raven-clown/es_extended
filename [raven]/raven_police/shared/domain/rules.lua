PoliceRules = {}

--@ What has to be true before an officer does something. A side is { dead, cuffed, vehicle, bucket }, everything in it read by the server

local Rules = PoliceRules

--@ Meters on top of every distance, for people who move while the server hears of it
Rules.SLACK = 1.0

--@ Two people on foot, close to each other and alive
---@param gap number
---@return string|nil why a key of config.locale.lua
function Rules.meet(me, other, gap, most)
    if me.dead then
        return "you_dead"
    elseif me.cuffed then
        return "you_in_cuffs"
    elseif me.vehicle then
        return "in_vehicle"
    elseif me.bucket ~= other.bucket or not (gap <= most + Rules.SLACK) then
        return "too_far"
    elseif other.vehicle then
        return "target_vehicle"
    elseif other.dead then
        return "target_dead"
    end
end

--@ An officer and somebody who is charged. Both can sit in a vehicle
---@param cuffed boolean they have to wear handcuffs
---@return string|nil why
function Rules.charge(me, other, gap, most, cuffed)
    if me.dead then
        return "you_dead"
    elseif me.cuffed then
        return "you_in_cuffs"
    elseif me.bucket ~= other.bucket or not (gap <= most + Rules.SLACK) then
        return "too_far"
    elseif other.dead then
        return "target_dead"
    elseif cuffed and not other.cuffed then
        return "no_cuffs"
    end
end

--@ An officer who tells a vehicle to stop
---@return string|nil why
function Rules.chase(me)
    if me.dead then
        return "you_dead"
    elseif me.cuffed then
        return "you_in_cuffs"
    elseif not me.vehicle then
        return "no_seat"
    end
end

--@ Whether they can not run from the handcuffs
---@param needs table { hands, fallen, stunned } what is enough
---@param state table the same, what is true right now
---@return boolean
function Rules.helpless(needs, state)
    if not needs.hands and not needs.fallen and not needs.stunned then
        return true
    end
    return needs.hands and state.hands or needs.fallen and state.fallen or needs.stunned and state.stunned or false
end

--@ Handcuffs after somebody was away
---@param worn table { since, till, away } moments, 0 for never. away 0: they never left
---@param now integer
---@param rejoin number minutes
---@return boolean
function Rules.still(worn, now, rejoin)
    if worn.till > 0 and worn.till <= now then
        return false
    end
    return worn.away == 0 or now - worn.away <= rejoin * 60
end

--@ An officer and a vehicle
---@param car table { gap, bucket, locked, speed, driver, taken = somebody sits in it }
---@param rule table { distance, open = not locked, still = it does not move, inside = the officer may sit in one, driver = that seat is empty, empty = all are }
---@return string|nil why
function Rules.car(me, car, rule)
    if me.dead then
        return "you_dead"
    elseif me.cuffed then
        return "you_in_cuffs"
    elseif me.vehicle and not rule.inside then
        return "in_vehicle"
    elseif me.bucket ~= car.bucket or not (car.gap <= rule.distance + Rules.SLACK) then
        return "car_far"
    elseif rule.still and car.speed > 1.0 then
        return "car_moves"
    elseif rule.open and car.locked then
        return "car_locked"
    elseif rule.driver and car.driver then
        return "car_driver"
    elseif rule.empty and car.taken then
        return "car_taken"
    end
end

return Rules
