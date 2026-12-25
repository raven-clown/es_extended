--@ Tells the anti-cheat of the core about a win that was not possible. What happens then is set there in Actions as "minigames".
--@ Return false when nobody was told, the console then has a line about it
function Config.FrameworkFlag(playerId, detail)
    if GetResourceState("raven_core") ~= "started" then
        return false
    end
    --@ raven_core before 3.11.0 has no report. flag would follow Action there and could ban
    local ok, taken = pcall(function()
        return exports.raven_core:report(playerId, "minigames", detail)
    end)
    return ok and taken == true
end
