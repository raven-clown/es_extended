--@ Tells the anti-cheat of the core about props that are not allowed. What happens then is set there in Actions as "optimize".
--@ Return false when nobody was told, the console then has a line about it
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
---@return boolean false when nobody was told
function Config.FrameworkFlag(playerId, detail)
    if GetResourceState("raven_core") ~= "started" then
        return false
    end
    --@ raven_core before 3.11.0 has no report. flag would follow Action there and could ban
    local ok, taken = pcall(function()
        return exports.raven_core:report(playerId, "optimize", detail)
    end)
    return ok and taken == true
end
