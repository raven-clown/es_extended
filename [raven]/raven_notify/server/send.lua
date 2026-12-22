--@ What an export takes as target:
--@   a player id, a list of targets, -1 for everyone
--@   { job = "police", grade = 2 }                 everyone in a job, grade is the lowest one
--@   { near = vector3 or a player id, distance }   everyone around a place or a player, 20 metres when nothing is said

local function place(near)
    if type(near) == "number" then
        local ped = GetPlayerPed(near)
        return ped and ped ~= 0 and GetEntityCoords(ped) or nil
    end
    return near
end

local function around(near, distance)
    local at, list = place(near), {}
    if not at then
        return list
    end
    distance = (RavenNote.number(distance) or 20.0) ^ 2
    for _, id in ipairs(GetPlayers()) do
        local ped = GetPlayerPed(id)
        local pos = ped and ped ~= 0 and GetEntityCoords(ped)
        if pos and (pos.x - at.x) ^ 2 + (pos.y - at.y) ^ 2 + (pos.z - at.z) ^ 2 <= distance then
            list[#list + 1] = id
        end
    end
    return list
end

local function each(target, event, ...)
    if type(target) == "table" then
        if target.job then
            target = RavenHooks.ask("JobPlayers", {}, target.job, math.tointeger(tonumber(target.grade)) or 0)
        elseif target.near then
            target = around(target.near, target.distance)
        end
        for i = 1, #target do
            each(target[i], event, ...)
        end
        return
    end
    target = math.tointeger(tonumber(target))
    if target and (target == -1 or target > 0) then
        TriggerClientEvent(event, target, ...)
    end
end

--@ Resources with something on a screen that stays there, it goes with them
local stayers = {}

--@ For the other files of the server
NotifySend = each
NotifyStays = function(owner)
    if owner then
        stayers[owner] = true
    end
    return owner
end

AddEventHandler("onResourceStop", function(resource)
    if stayers[resource] then
        stayers[resource] = nil
        TriggerClientEvent("raven_notify:stopped", -1, resource)
    end
end)
