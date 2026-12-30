ProcessGate = {}

--@ Who may work where, asked on the server every time

local Gate, Rules = ProcessGate, ProcessRules
local SLACK <const> = tonumber(Config.DistanceSlack) or 1.5
local FAR <const> = tonumber(Config.CheatDistance) or 15.0
local POLICE_MS <const> = 5000

--@ ms a hook may think. After that everything goes on as if it had said late
local HOOK_MOST <const> = 30000

Gate.SLACK, Gate.FAR = SLACK, FAR

--@ Asks a hook that somebody is kept waiting for
---@param late table what counts when it does not answer in time
---@param ask function of RavenHooks, the rest is what it gets
---@return any ... what the hook said
function Gate.hook(name, late, ask, ...)
    if not Config.Hooks[name] then
        return ask(...)
    end
    local args, waiting, said = table.pack(...), nil, nil
    Citizen.CreateThreadNow(function()
        local answer = table.pack(ask(table.unpack(args, 1, args.n)))
        if not said then
            said = answer
            if waiting then
                waiting:resolve(true)
            end
        end
    end)
    if not said then
        waiting = promise.new()
        SetTimeout(HOOK_MOST, function()
            if not said then
                said = table.pack(table.unpack(late))
                Console.error("hooks", "Config.Hooks.%s did not answer within %d seconds, it goes on without it", name, HOOK_MOST // 1000)
                waiting:resolve(true)
            end
        end)
        Citizen.Await(waiting)
    end
    return table.unpack(said, 1, said.n)
end

---@return number|nil metres nil without a ped
function Gate.gap(playerId, point)
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and #(GetEntityCoords(ped) - point.coords) or nil
end

--@ Why the player can not do anything right now, wherever they are
---@param bucket integer|nil the routing bucket it began in
---@return string|nil why
function Gate.body(playerId, place, bucket)
    if RavenHooks.blocks("IsDead", playerId) then
        return "dead"
    end
    if RavenHooks.blocks("ItemGuarded", playerId) then
        return "guarded"
    end
    local now = GetPlayerRoutingBucket(playerId)
    if bucket and now ~= bucket or place.bucket and now ~= place.bucket then
        return "no_access"
    end
end

---@return string|nil why
function Gate.at(playerId, point)
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return "refused"
    end
    if GetVehiclePedIsIn(ped, false) ~= 0 then
        return "vehicle"
    end
    return #(GetEntityCoords(ped) - point.coords) > point.radius + SLACK and "too_far" or nil
end

--@ Tells the anti-cheat about a request from where nobody could have pressed the key
---@param ... table the points they could have been at
function Gate.faraway(playerId, place, ...)
    local gap
    for _, point in ipairs({ ... }) do
        local own = Gate.gap(playerId, point)
        if not own or own <= point.radius + SLACK + FAR then
            return
        end
        gap = math.min(gap or own, own)
    end
    if gap then
        Config.FrameworkFlag(playerId, ("asked to work at %s from %d metres away"):format(place.name, math.floor(gap)))
    end
end

---@return string|nil why, integer|nil value
function Gate.rights(playerId, player, place, recipe)
    if not Rules.jobOk(place.jobs, player.job, player.grade) or not Rules.jobOk(recipe and recipe.jobs, player.job, player.grade) then
        return "no_access"
    end
    if place.require and not Config.FrameworkAllowed(playerId, place.require) or recipe and recipe.require and not Config.FrameworkAllowed(playerId, recipe.require) then
        return "no_access"
    end
    if place.gang and not Config.FrameworkGang(playerId, place.gang) then
        return "not_your_gang"
    end
    if place.open then
        local open, seconds = Rules.open(place.open, os.time())
        if not open then
            return seconds and "closed" or "closed_over", seconds and math.ceil(seconds / 60)
        end
    end
end

local counted = {}

--@ Asked once for everybody and used for a few seconds
function Gate.police(place)
    local rule = place.police
    if not rule then
        return nil
    end
    local now, key = GetGameTimer(), table.concat(rule.jobs, ",") .. (rule.duty and "+" or "-")
    local entry = counted[key]
    if not entry or now - entry.at > POLICE_MS then
        entry = { at = now, count = Config.FrameworkWorkers(rule.jobs, rule.duty) }
        counted[key] = entry
    end
    return entry.count < rule.count and "few_police" or nil
end

--@ The level of raven_alljob, and why it is not enough
---@return integer|nil level, string|nil why, integer|nil needed
function Gate.level(playerId, recipe)
    local skill = recipe.skill
    if not skill then
        return nil
    end
    local level = Config.FrameworkLevel(playerId, skill.name)
    --@ Without raven_alljob nobody has a level, and a server without it must not close its places. With it the level has to be known
    if not level and skill.level > 0 and Config.Uses("raven_alljob") then
        return nil, "later"
    end
    if level and level < skill.level then
        return level, "low_level", skill.level
    end
    return level
end

return ProcessGate
