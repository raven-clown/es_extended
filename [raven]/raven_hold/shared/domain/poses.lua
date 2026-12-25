HoldPoses = {}

--@ Config.Poses as both sides use it. The number of a pose is its place in the config and is what travels, so a pose that is left
--@ out keeps its number free

local Poses, Check = HoldPoses, HoldCheck

local WHO <const> = { dead = true, alive = true, any = true }
local FAR <const> = 20.0
local FIELDS <const> = {
    key = true, label = true, who = true, distance = true, hands = true, blocked = true, vehicle = true, cuffed = true, enabled = true, carrier = true,
    carried = true,
}

local function clip(raw)
    if type(raw) ~= "table" or type(raw.dict) ~= "string" or raw.dict == "" or type(raw.clip) ~= "string" or raw.clip == "" then
        return nil
    end
    return { dict = raw.dict, clip = raw.clip, flag = math.tointeger(raw.flag) or 49 }
end

local function spot(raw)
    local pos, rot = Check.xyz(raw.pos), Check.xyz(raw.rot)
    if not pos or not rot then
        return nil
    end
    return { bone = math.tointeger(raw.bone), pos = pos, rot = rot }
end

local function read(raw, n, features, say)
    local name = type(raw.key) == "string" and raw.key or ("number %d"):format(n)
    if type(raw.key) ~= "string" or not raw.key:match("^[%w_]+$") then
        say("%s needs a key of letters, numbers and _", name)
        return nil
    end
    for field in pairs(raw) do
        if not FIELDS[field] then
            say("%s does not know %s", name, tostring(field))
        end
    end
    if not WHO[raw.who] then
        say("%s: who has to be dead, alive or any", name)
        return nil
    end
    if not Check.number(raw.distance, 0.5, FAR) then
        say("%s: distance has to be a number from 0.5 to %s", name, FAR)
        return nil
    end
    local carried = type(raw.carried) == "table" and spot(raw.carried)
    if not carried then
        say("%s: carried needs pos and rot", name)
        return nil
    end
    carried.act = clip(raw.carried)
    if raw.carrier ~= nil and not clip(raw.carrier) then
        say("%s: carrier needs dict and clip, there is no animation", name)
    end
    if raw.carried.walk ~= nil then
        carried.walk = clip(raw.carried.walk)
        if not carried.walk then
            say("%s: walk needs dict and clip, there is no animation for it", name)
        end
    end
    local cuffed = raw.cuffed == true
    if cuffed and raw.who ~= "alive" then
        say("%s: cuffed is only for the living", name)
        return nil
    end
    local dead, alive = raw.who ~= "alive" and features.bodies ~= false, raw.who ~= "dead" and (cuffed or features.living ~= false)
    if raw.enabled == false or not dead and not alive then
        return nil
    end
    local vehicle = raw.vehicle and features.vehicle ~= false and dead
    local seat = nil
    if vehicle and type(raw.vehicle) == "table" then
        seat = spot(raw.vehicle)
        if not seat then
            say("%s: vehicle needs pos and rot or true, the body keeps its place", name)
        end
    end
    local blocked = {}
    for _, control in ipairs(type(raw.blocked) == "table" and raw.blocked or {}) do
        blocked[#blocked + 1] = math.tointeger(control)
    end
    return {
        index = n,
        key = raw.key,
        label = type(raw.label) == "string" and raw.label or nil,
        dead = dead,
        alive = alive,
        cuffed = cuffed,
        distance = raw.distance + 0.0,
        hands = raw.hands == true,
        blocked = blocked,
        vehicle = vehicle and true or false,
        seat = seat,
        carrier = clip(raw.carrier),
        carried = carried,
    }
end

---@param raw any Config.Poses
---@param features table What HoldFeatures.read returned
---@param say fun(text: string, ...)
---@return table poses { list, byIndex, byKey }
function Poses.read(raw, features, say)
    local out = { list = {}, byIndex = {}, byKey = {} }
    if type(raw) ~= "table" then
        say("has to be a list, nobody can be carried until it is")
        return out
    end
    for n, entry in ipairs(raw) do
        if type(entry) ~= "table" then
            say("number %d has to be a table", n)
        else
            local pose = read(entry, n, features, say)
            if pose and out.byKey[pose.key] then
                say("%s is there twice, only the first one counts", pose.key)
            elseif pose then
                out.list[#out.list + 1] = pose
                out.byIndex[n] = pose
                out.byKey[pose.key] = pose
            end
        end
    end
    return out
end

---@return boolean
function Poses.fits(pose, dead)
    if dead then
        return pose.dead
    end
    return pose.alive
end

--@ A pose by its key, its number, or the first one that fits when nothing is named
---@param poses table What Poses.read returned
---@param wanted string|integer|nil
---@param dead boolean
function Poses.find(poses, wanted, dead)
    if wanted ~= nil then
        return poses.byKey[wanted] or poses.byIndex[wanted]
    end
    for _, pose in ipairs(poses.list) do
        if not pose.cuffed and Poses.fits(pose, dead) then
            return pose
        end
    end
    return nil
end

return Poses
