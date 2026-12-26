BattleLens = {}

--@ What every camera of a match needs

local Lens = BattleLens

--@ How much of the way to the camera is free of walls, 0 to 1
function Lens.free(x, y, z, toX, toY, toZ)
    local probe = StartExpensiveSynchronousShapeTestLosProbe(x, y, z, toX, toY, toZ, 1, 0, 4)
    local _, hit, at = GetShapeTestResult(probe)
    if hit ~= 1 and hit ~= true then
        return 1.0
    end
    local long = math.sqrt((toX - x) ^ 2 + (toY - y) ^ 2 + (toZ - z) ^ 2)
    return math.max(0.15, math.sqrt((at.x - x) ^ 2 + (at.y - y) ^ 2 + (at.z - z) ^ 2) / math.max(0.1, long) - 0.08)
end

--@ Where the name of somebody is, as small numbers for the page: place, then the point on the screen and the size in parts of a thousand
---@param out integer[] gets four more when they are to be seen
---@param at vector3 where they stand
---@param eye vector3 where the camera is
---@param reach number meters
function Lens.name(out, place, at, eye, reach)
    local far = #(at - eye)
    if far > reach then
        return
    end
    local seen, x, y = GetScreenCoordFromWorldCoord(at.x, at.y, at.z + 1.15)
    if seen then
        local n = #out
        out[n + 1], out[n + 2], out[n + 3] = place, math.floor(x * 1000 + 0.5), math.floor(y * 1000 + 0.5)
        out[n + 4] = math.floor(math.max(0.82, math.min(1.0, 1.05 - far / reach * 0.3)) * 1000)
    end
end

return Lens
