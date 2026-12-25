--@ Commands, the list of poses, and what the server says about this player

local Pose, Setup = HoldPose, HoldSetup
local features <const>, poses <const>, keys <const> = Setup.features, Setup.poses, Setup.keys
local texts <const> = Config.Locale
local notice = RavenNotice.new(texts)

local ROLES <const> = { "carrier", "carried" }
local PAUSE <const> = 500

--@ { role = 1 carries, 2 is carried, who = server id, pose } or nil
local now = nil
local listed = false
local nextUse = 0
--@ A table of its own for every time an old body begins to harm this player, nil while none does
local rotting = nil

local function say(key, kind, ...)
    local text = texts[key]
    Config.Hooks.Notify(text and (select("#", ...) > 0 and text:format(...) or text) or key, kind, text and key or nil)
end

--@ The nearest player this pose is for. Only a wish, the server measures again
---@return integer|nil serverId
local function nearest(pose)
    local own = PlayerPedId()
    local at, best, bestGap = GetEntityCoords(own), nil, pose.distance
    for _, player in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(player)
        if ped ~= own and ped ~= 0 then
            local gap = #(at - GetEntityCoords(ped))
            if gap <= bestGap then
                local id = GetPlayerServerId(player)
                if HoldPoses.fits(pose, RavenHooks.blocks("IsDead", id, ped)) and not IsPedInAnyVehicle(ped, false) then
                    best, bestGap = id, gap
                end
            end
        end
    end
    return best
end

---@return boolean sent
---@return string|nil why
local function carry(targetId, pose)
    if now then
        return false, "busy"
    end
    local allowed, why = RavenHooks.allow("WillCarry", targetId, pose.key)
    if not allowed then
        return false, why or "not_here"
    end
    TriggerServerEvent("raven_hold:carry", targetId, pose.index)
    return true
end

local function release()
    if not now then
        return false
    end
    TriggerServerEvent("raven_hold:release")
    return true
end

local function take(pose)
    local target = nearest(pose)
    if not target then
        return say(pose.alive and "nobody" or "no_body", "error")
    end
    local sent, why = carry(target, pose)
    if not sent then
        say(why, "error")
    end
end

local function closeMenu()
    if listed then
        listed = false
        Config.FrameworkCloseMenu()
    end
end

local function openMenu()
    local elements = {}
    for _, pose in ipairs(poses.list) do
        if not pose.cuffed then
            elements[#elements + 1] = { label = pose.label or texts["pose_" .. pose.key] or pose.key, value = pose.index }
        end
    end
    if #elements == 0 then
        return say("off", "error")
    end
    listed = Config.FrameworkMenu(texts.title, elements, function(index)
        listed = false
        local pose = poses.byIndex[index]
        if pose and not now then
            take(pose)
        end
    end)
    if not listed then
        say("no_menu", "error", keys.menu.command)
    end
end

--@ True when a key may do something now. Holding it down or hitting it again and again asks the server only once
local function ready()
    local time = GetGameTimer()
    if time < nextUse or IsPauseMenuActive() or not Config.FrameworkLoaded() then
        return false
    end
    nextUse = time + PAUSE
    return true
end

--@ Who carries nobody and wants to begin has to stand on their own feet
local function able()
    local ped = PlayerPedId()
    if RavenHooks.blocks("IsDead", GetPlayerServerId(PlayerId()), ped) then
        return false
    end
    if IsPedInAnyVehicle(ped, false) then
        say("in_vehicle", "error")
        return false
    end
    return true
end

local function command(entry, label, run)
    RegisterCommand(entry.command, function(_, args)
        if not ready() then
            return
        end
        if now then
            release()
        elseif able() then
            run(args)
        end
    end, false)
    RegisterKeyMapping(entry.command, label, "keyboard", entry.key)
end

command(keys.menu, texts.key_menu, function(args)
    if args and args[1] then
        local pose = poses.byKey[args[1]:lower()]
        if not pose or pose.cuffed then
            return say("no_pose", "error")
        end
        take(pose)
    elseif features.menu then
        openMenu()
    else
        say("no_menu", "error", keys.menu.command)
    end
end)

if features.quick and features.bodies then
    command(keys.body, texts.key_body, function()
        for _, pose in ipairs(poses.list) do
            if pose.dead then
                return take(pose)
            end
        end
    end)
end

local function heal()
    if rotting then
        rotting = nil
        StopGameplayCamShaking(true)
    end
end

local function finish()
    local was = now
    now = nil
    heal()
    if not was then
        return
    end
    if was.role == 1 then
        Pose.drop()
    else
        Pose.stop()
    end
    RavenHooks.run("Released", ROLES[was.role], was.who, was.pose.key)
end

--@ role is 0 for nothing, 1 for carrying who, 2 for being carried by who
RegisterNetEvent("raven_hold:state", function(role, who, index)
    finish()
    local pose = poses.byIndex[index]
    if role == 0 or not pose then
        return
    end
    closeMenu()
    HoldQuestion.over()
    now = { role = role, who = who, pose = pose }
    if role == 1 then
        Pose.carry(pose, release)
    else
        Pose.carried(pose, who)
    end
    RavenHooks.run("Carried", ROLES[role], who, pose.key)
end)

RegisterNetEvent("raven_hold:notify", function(...)
    local text, kind, key = notice.read(...)
    if text then
        Config.Hooks.Notify(text, kind, key)
    end
end)

--@ The server says when an old body begins to harm its carrier and when that is over
if features.rot then
    RegisterNetEvent("raven_hold:rot", function(on)
        heal()
        if not on or not now or now.role ~= 1 then
            return
        end
        local mine = {}
        rotting = mine
        say("rotting", "error")
        if features.rot.shake then
            ShakeGameplayCam("FAMILY5_DRUG_TRIP_SHAKE", 1.0)
        end
        CreateThread(function()
            while rotting == mine do
                local ped = PlayerPedId()
                local health = GetEntityHealth(ped)
                if health > features.rot.least then
                    SetEntityHealth(ped, math.floor(math.max(health - features.rot.loss, features.rot.least)))
                end
                Wait(math.floor(features.rot.every * 1000))
            end
        end)
    end)
end

AddEventHandler("onClientResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    HoldQuestion.over()
    closeMenu()
    finish()
end)

--@ pose is a key or a number of config.poses.lua, the first one that fits when it is left out. Only asks the server, whose answer
--@ is a message or the hook Carried
---@return boolean sent
---@return string|nil why
exports("carry", function(targetId, pose)
    targetId = math.tointeger(tonumber(targetId))
    if not targetId then
        return false, "gone"
    end
    local player = GetPlayerFromServerId(targetId)
    if player == -1 then
        return false, "gone"
    end
    local found = HoldPoses.find(poses, pose, RavenHooks.blocks("IsDead", targetId, GetPlayerPed(player)))
    if not found or found.cuffed then
        return false, "no_pose"
    end
    return carry(targetId, found)
end)

--@ Puts down who this player carries, or gets off
---@return boolean asked false when they do neither
exports("release", release)

exports("isCarrying", function()
    return now ~= nil and now.role == 1
end)

---@return boolean carried
---@return integer|nil carrier server id
exports("isCarried", function()
    local carried = now ~= nil and now.role == 2
    return carried, carried and now.who or nil
end)

---@return integer|nil target server id
---@return string|nil pose
exports("getCarried", function()
    if now and now.role == 1 then
        return now.who, now.pose.key
    end
end)
