--@ What the server asks other scripts. Each one can be missing, stopped or another one than ours: change its function here.
--@ A function that fails counts as if the script was not there

---@param resource string
---@return boolean
local function runs(resource)
    return GetResourceState(resource) == "started"
end

--@ How many are on duty in a service, as the script counts that is named in Config.Duty
---@param service table an entry of Config.Duty
---@return integer|nil nil counts them by job
function Config.ServiceCount(service)
    if not service.resource or not runs(service.resource) then
        return nil
    end
    return tonumber(exports[service.resource][service.export](nil))
end

--@ Config.Features.duty of raven_hud, so police and medics are hidden in both with one setting. Read from its config, that is the only
--@ place where it is written
---@return table|nil { police = boolean, medics = boolean }, nil while raven_hud does not run
function Config.ServiceHud()
    if not runs("raven_hud") then
        return nil
    end
    local text = LoadResourceFile("raven_hud", "config/config.features.lua")
    local own = { Config = {} }
    local run = text and load(text, "@raven_hud/config/config.features.lua", "t", own)
    if not run or not pcall(run) or type(own.Config.Features) ~= "table" then
        return nil
    end
    local duty = own.Config.Features.duty
    if type(duty) == "table" then
        return { police = duty.police ~= false, medics = duty.medics ~= false }
    end
    return { police = duty ~= false, medics = duty ~= false }
end

---@param playerId integer the server id of the player
---@return string|nil the phone number as players read it
function Config.ServiceNumber(playerId)
    if not runs("raven_phone") then
        return nil
    end
    local number = exports.raven_phone:getNumber(playerId)
    return number and exports.raven_phone:formatNumber(number) or nil
end

--@ The time online today and its rewards
---@param playerId integer the server id of the player
---@return table|nil { seconds, still = true while the time does not count, list = { { minutes, state, kind, name, count }, ... } }.
--- state is "open", "ready", "waits", "taken" or "locked" for somebody who can not get it, kind is "item", "account", "weapon", "vehicle" or "custom"
function Config.ServiceRewards(playerId)
    if not runs("raven_rewards") then
        return nil
    end
    local now, today = exports.raven_rewards:getProgress(playerId), exports.raven_rewards:getToday(playerId)
    if not now or not today then
        return nil
    end
    local list = {}
    for i, entry in ipairs(today) do
        local first = entry.things[1] or {}
        local locked = entry.premium and not now.premium and entry.state == "open"
        list[i] = { minutes = entry.minutes, state = locked and "locked" or entry.state, kind = first.kind, name = first.name, count = first.count }
    end
    return { seconds = now.seconds, still = now.still, list = list }
end

--@ The matches that are planned, the next one first
---@return table[]|nil { { at = os.time(), mode, note }, ... }
function Config.ServiceBattles()
    return runs("raven_battleworld") and exports.raven_battleworld:getSchedule() or nil
end
