Council = {}

--@ The config as the server uses it, and who may do what. The job is read from the framework every time, so nothing here can be old

local Rules = CouncilRules

Council.book = CouncilBook.new(Config, function(what, text)
    Console.warning("config", "%s %s", what, text)
end)

local settings <const> = Council.book.settings

--@ { [playerId] = true } was in one of the jobs before, so what they ask for may only be late
local known = {}

---@param right string one of config.council.lua
---@return boolean may, string|nil why
function Council.may(playerId, right)
    local player = Config.FrameworkPlayer(playerId)
    if not player or not settings.jobs[player.job] then
        return false, "no_right"
    end
    known[playerId] = true
    if settings.duty and not player.duty then
        return false, "not_now"
    end
    return Rules.has(settings.jobs, player.job, player.grade, right), "no_right"
end

---@return boolean
function Council.was(playerId)
    return known[playerId] == true
end

function Council.forget(playerId)
    known[playerId] = nil
end

return Council
