RavenPointsRules = {}

local R = RavenPointsRules

local STREAM_IN <const> = 60.0
local STREAM_OUT <const> = 70.0
local ACTIVE <const> = { 62, 199, 88, 150 }
local IDLE <const> = { 103, 177, 186, 150 }

function R.prepare(p)
    p.alive = true
    p.radius = p.radius or 1.5
    p.drawDistance = p.marker and p.marker.distance or 15.0
    return p
end

function R.visible(p)
    return p.canSee == nil or p.canSee(p) == true
end

---@return string? what "spawn", "despawn" or nil for the point's prop at distance d
function R.stream(p, d)
    if not p.object then
        return nil
    end
    if d <= STREAM_IN and not p.entity and not p.spawning then
        return "spawn"
    end
    if d > STREAM_OUT and p.entity then
        return "despawn"
    end
    return nil
end

---@param distanceOf fun(p: table): number
---@param onStream fun(p: table, what: string)
---@return table[] near points whose marker is drawn, table? best the active point
function R.scan(points, distanceOf, dead, inVehicle, onStream)
    local near, n = {}, 0
    local best, bestDist = nil, nil
    for i = 1, #points do
        local p = points[i]
        local d = distanceOf(p)
        local what = R.stream(p, d)
        if what then
            onStream(p, what)
        end
        if d <= p.drawDistance and not dead and (p.vehicle == nil or p.vehicle == inVehicle) and R.visible(p) then
            if p.marker and p.marker.enable ~= false then
                n = n + 1
                near[n] = p
            end
            if d <= p.radius and (not bestDist or d < bestDist) then
                best, bestDist = p, d
            end
        end
    end
    return near, best
end

function R.markerColor(p, active)
    local m = p.marker
    if p == active then
        return m.active or ACTIVE
    end
    return m.idle or IDLE
end

function R.markerSize(p)
    return p.marker.size or p.radius * 2.0
end

function R.nextWait(drawn, best)
    return (drawn > 0 or best) and 250 or 750
end
