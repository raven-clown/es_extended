--@ The work notifications a medic chose on their phone: "down" is somebody who calls the medics, "queue" is the question of the queue.
--@ Change this file for another phone. While no phone answers, everything is on
Config.WorkNotices = {}

local OFF <const>, SILENT <const>, HIDDEN <const> = 1, 2, 8

local function bits(row)
    if GetResourceState("raven_phone") ~= "started" then
        return 0
    end
    --@ An older phone has no such export
    local ok, now = pcall(function()
        return exports.raven_phone:getWork(row)
    end)
    return ok and now or 0
end

local function buzz(row)
    if GetResourceState("raven_phone") == "started" then
        pcall(function()
            exports.raven_phone:buzzWork(row)
        end)
    end
end

--@ Somebody who is down called. The place on the map is there either way
---@param text string
---@param code string the key of the text
function Config.WorkNotices.call(text, code)
    local off = bits("down")
    if off & OFF ~= 0 then
        return
    end
    buzz("down")
    if off & HIDDEN ~= 0 then
        return
    elseif off & SILENT ~= 0 and GetResourceState("raven_notify") == "started" then
        exports.raven_notify:push({ text = text, kind = "info", sound = false })
        return
    end
    Config.Hooks.Notify(text, "info", code)
end

--@ The queue asks this medic
---@return boolean loud false for no sound
function Config.WorkNotices.asked()
    buzz("queue")
    return bits("queue") & SILENT == 0
end
