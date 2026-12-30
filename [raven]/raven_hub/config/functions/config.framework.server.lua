--@ What the server reads from the framework. Change this file to use another one
local ESX = exports.raven_core:getSharedObject()

---@param playerId integer the server id of the player
---@return string|nil identifier of the character, nil without one and while they leave
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and not xPlayer.dropping and xPlayer.identifier or nil
end

--@ How many are on duty in these jobs. The core keeps the players of each job in a list of their own
---@param jobs string[] names of jobs
---@return integer
function Config.FrameworkOnDuty(jobs)
    local count = 0
    for _, name in ipairs(jobs) do
        for _, xPlayer in ipairs(ESX.GetExtendedPlayers("job", name)) do
            local job = xPlayer.getJob()
            if job and job.onDuty ~= false then
                count = count + 1
            end
        end
    end
    return count
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
function Config.FrameworkEvent(name, run)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        --@ Nothing happens here, it only answers with numbers
        alive = false,
        payload = { args = 2, string = 1, depth = 1, entries = 1 },
    }, function(playerId, ...)
        local args = table.pack(...)
        CreateThread(function()
            run(playerId, table.unpack(args, 1, args.n))
        end)
    end)
    if not ok then
        Console.error("events", "the event %s could not be registered: %s", name, tostring(why))
    end
end
