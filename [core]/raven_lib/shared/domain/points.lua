RavenPointsRules = {}

local R = RavenPointsRules

local STREAM_IN <const> = 60.0
local STREAM_OUT <const> = 70.0
local ACTIVE <const> = { 62, 199, 88, 150 }
local IDLE <const> = { 103, 177, 186, 150 }

function R.prepare(p)
    p.alive = true
    p.radius = p.radius or 1.5
    if p.title and (p.title.enable == false or not p.title.text) then
        p.title = nil
    end
    p.drawDistance = p.marker and p.marker.enable ~= false and p.marker.distance or p.title and p.title.distance or 15.0
    return p
end

--@ hidden = true takes a point away with its prop, ped and blip until it is false again
function R.visible(p)
    return not p.hidden and (p.canSee == nil or p.canSee(p) == true)
end

---@return string? what "spawn", "despawn" or nil for the prop and ped of the point at distance d
function R.stream(p, d)
    if not p.object and not p.ped then
        return nil
    end
    if p.hidden then
        return p.entity and "despawn" or nil
    end
    if d <= STREAM_IN and not p.entity and not p.spawning and not p.failed then
        return "spawn"
    end
    if d > STREAM_OUT then
        p.failed = nil
        if p.entity then
            return "despawn"
        end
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
            if (p.marker and p.marker.enable ~= false) or p.title then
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

--@ Colour of the text floating over a point: marker colours unless the text has its own
function R.titleColor(p, active)
    local t = p.title
    local own = p == active and (t.active or t.idle) or t.idle
    return own or (p.marker and R.markerColor(p, active)) or (p == active and ACTIVE or IDLE)
end

function R.nextWait(drawn, best)
    return (drawn > 0 or best) and 250 or 750
end
