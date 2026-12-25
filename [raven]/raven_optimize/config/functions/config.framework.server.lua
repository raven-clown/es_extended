--@ Tells the anti-cheat of the core about props that are not allowed. What happens then is set there in Actions as "optimize".
--@ Return false when nobody was told, the console then has a line about it
function Config.FrameworkFlag(playerId, detail)
    if GetResourceState("raven_core") ~= "started" then
        return false
    end
    return (pcall(function()
        exports.raven_core:flag(playerId, "optimize", detail)
    end))
end
