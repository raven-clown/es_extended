local settings = (Config.AntiCheat or {}).Farm or {}
local logged = settings.Log or {}
local slack <const> = settings.Slack or 300
local defaultRadius <const> = settings.Radius or 5.0
local oneAtATime <const> = settings.OneAtATime ~= false
local enabled <const> = (Config.AntiCheat or {}).Enabled ~= false
local repeatWindow <const> = 10000
local bootGrace <const> = (settings.MaxWait or 60000) * 2
local bootedAt <const> = GetGameTimer()

local farms = {}
local sessions = {}
local claimed = {}

local function caller()
    return GetInvokingResource and GetInvokingResource() or ""
end

local function toPoint(value)
    if type(value) ~= "table" and type(value) ~= "vector3" then
        return nil
    end

    local x, y, z = tonumber(value.x), tonumber(value.y), tonumber(value.z)

    return x and y and z and { x = x, y = y, z = z } or nil
end

local function distance(a, b)
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z

    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function normalize(spec, owner)
    if type(spec) ~= "table" then
        return nil
    end

    local duration = tonumber(spec.duration)

    if not duration or duration < 0 then
        return nil
    end

    local given = spec.points or { spec.coords }

    if type(given) ~= "table" then
        return nil
    end

    local points = {}

    for i = 1, #given do
        local point = toPoint(given[i])

        if not point then
            return nil
        end

        points[i] = point
    end

    if spec.points and #points == 0 then
        return nil
    end

    local radius = tonumber(spec.radius) or defaultRadius

    return {
        duration = math.floor(duration),
        points = points,
        radius = radius,
        maxAge = tonumber(spec.maxAge) or (duration + (settings.MaxWait or 60000)),
        bucket = tonumber(spec.bucket),
        owner = owner,
    }
end

local function position(playerId)
    local ped = GetPlayerPed(playerId)

    if not ped or ped == 0 then
        return nil
    end

    return GetEntityCoords(ped)
end

local function nearestPoint(farm, coords)
    local best, bestGap = nil, math.huge

    for i = 1, #farm.points do
        local gap = distance(coords, farm.points[i])

        if gap < bestGap then
            best, bestGap = i, gap
        end
    end

    return best, bestGap
end

local function flag(check, playerId, detail)
    if enabled and logged[check] ~= false then
        Core.Flag(playerId, check, detail)
    end
end

---@param name string unique name, use "resource:spot"
---@param spec { duration: number, points?: vector3[], coords?: vector3, radius?: number, maxAge?: number, bucket?: number }
---@return boolean
function Core.RegisterFarm(name, spec)
    if type(name) ~= "string" or name == "" then
        return false
    end

    local farm = normalize(spec, caller())

    if not farm then
        return false
    end

    local current = farms[name]

    if current and current.owner ~= farm.owner and current.owner ~= "" and GetResourceState(current.owner) == "started" then
        return false
    end

    farms[name] = farm
    return true
end

---@param playerId number
---@param name string a registered farm, or any name when spec is given
---@param spec? table same fields as RegisterFarm, for a one-off round
---@return boolean started
---@return string? reason 'bad' | 'unknown' | 'offline' | 'far' | 'bucket'
function Core.StartFarm(playerId, name, spec)
    playerId = tonumber(playerId)

    if not playerId or type(name) ~= "string" then
        return false, "bad"
    end

    local farm

    if spec ~= nil then
        farm = normalize(spec)

        if not farm then
            return false, "bad"
        end
    else
        farm = farms[name]

        if not farm then
            return false, "unknown"
        end
    end

    local coords = position(playerId)

    if not coords then
        return false, "offline"
    end

    local bucket = GetPlayerRoutingBucket(playerId)

    if farm.bucket and bucket ~= farm.bucket then
        return false, "bucket"
    end

    local point = nil

    if #farm.points > 0 then
        local gap
        point, gap = nearestPoint(farm, coords)

        if gap > farm.radius then
            flag("farmFar", playerId, ("%s start, %.1f m from the spot"):format(name, gap))
            return false, "far"
        end
    end

    local owner = caller()
    local list = sessions[playerId]

    if not list then
        list = {}
        sessions[playerId] = list
    elseif oneAtATime then
        for other, session in pairs(list) do
            if session.owner == owner then
                list[other] = nil
            end
        end
    end

    list[name] = { started = GetGameTimer(), farm = farm, point = point, bucket = bucket, owner = owner }
    return true
end

---@param playerId number
---@param name string
---@return boolean ok the round is done, hand out the reward
---@return string? reason 'bad' | 'none' | 'early' | 'expired' | 'offline' | 'far' | 'bucket'
---@return number? remaining ms left when reason is 'early'
function Core.ClaimFarm(playerId, name)
    playerId = tonumber(playerId)

    if not playerId or type(name) ~= "string" then
        return false, "bad"
    end

    local list = sessions[playerId]
    local session = list and list[name]

    if not session then
        local now = GetGameTimer()
        local last = claimed[playerId] and claimed[playerId][name]

        if (not last or now - last > repeatWindow) and now - bootedAt > bootGrace then
            flag("farmUnstarted", playerId, ("%s claimed without a start"):format(name))
        end

        return false, "none"
    end

    local farm = session.farm
    local elapsed = GetGameTimer() - session.started

    if elapsed + slack < farm.duration then
        flag("farmEarly", playerId, ("%s after %d ms of %d ms"):format(name, elapsed, farm.duration))
        return false, "early", farm.duration - elapsed
    end

    list[name] = nil

    local done = claimed[playerId]

    if not done then
        done = {}
        claimed[playerId] = done
    end

    done[name] = GetGameTimer()

    if elapsed > farm.maxAge then
        return false, "expired"
    end

    local coords = position(playerId)

    if not coords then
        return false, "offline"
    end

    if GetPlayerRoutingBucket(playerId) ~= session.bucket then
        return false, "bucket"
    end

    if session.point then
        local gap = distance(coords, farm.points[session.point])

        if gap > farm.radius then
            flag("farmFar", playerId, ("%s claim, %.1f m from the spot"):format(name, gap))
            return false, "far"
        end
    end

    return true
end

---@param playerId number
---@param name? string nil cancels every round the calling resource started for the player
function Core.CancelFarm(playerId, name)
    playerId = tonumber(playerId)
    local list = playerId and sessions[playerId]

    if not list then
        return
    end

    if name then
        list[name] = nil
        return
    end

    local owner = caller()

    for other, session in pairs(list) do
        if session.owner == owner then
            list[other] = nil
        end
    end
end

---@param playerId number
---@param name string
---@return number? remaining ms until the round can be claimed, nil when no round is running
function Core.GetFarmRemaining(playerId, name)
    local list = sessions[tonumber(playerId)]
    local session = list and list[name]

    if not session then
        return nil
    end

    return math.max(0, session.farm.duration - (GetGameTimer() - session.started))
end

exports("registerFarm", Core.RegisterFarm)
exports("startFarm", Core.StartFarm)
exports("claimFarm", Core.ClaimFarm)
exports("cancelFarm", Core.CancelFarm)
exports("getFarmRemaining", Core.GetFarmRemaining)

AddEventHandler("playerDropped", function()
    sessions[source] = nil
    claimed[source] = nil
end)

AddEventHandler("onResourceStop", function(resource)
    for name, farm in pairs(farms) do
        if farm.owner == resource then
            farms[name] = nil
        end
    end

    for _, list in pairs(sessions) do
        for name, session in pairs(list) do
            if session.owner == resource then
                list[name] = nil
            end
        end
    end
end)
