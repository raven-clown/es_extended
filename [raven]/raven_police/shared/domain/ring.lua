PoliceRing = {}

--@ An area with a middle, a radius and a height, measured the same way on both sides

local Ring = PoliceRing

---@param ring table { x, y, z, radius }
---@param at table { x, y, z }
---@param height number meters above and below the middle
---@return number gap meters to the edge, below zero for who is inside
function Ring.gap(ring, at, height)
    local x, y = at.x - ring.x, at.y - ring.y
    return math.max(math.sqrt(x * x + y * y) - ring.radius, math.abs(at.z - ring.z) - height)
end

--@ How long nobody has to look again: as long as the fastest way to the edge takes
---@param gap number
---@param speed number meters in a second
---@param least integer ms
---@param most integer ms
---@return integer ms
function Ring.rest(gap, speed, least, most)
    return math.floor(math.max(least, math.min(most, gap / speed * 1000)))
end

return Ring
