--@ Things another script keeps for a player: points, experience, reputation. Name them in Config.Customs of config.general.lua, write
--@ here how to give them, and use them like an item: give = { custom = "points", count = 50 }
--@
--@ ready()                             false while they can not be given, for example because the script is not running
--@ give(playerId, count, reason, ref)  false when it was not given, then it is tried again. ref is the same text whenever one reward is
--@                                     tried again, a script that remembers it never gives one twice
--@
--@ When the server goes down while give is on its way nobody knows whether it was given. It is not given again then, and the console
--@ says so. again = true gives it again, only for scripts that remember ref
Config.CustomActions = {
    points = {
        ---@return boolean
        ready = function()
            return GetResourceState("raven_gameshop") == "started"
        end,
        ---@param playerId integer the server id of the player
        ---@param count integer how many
        ---@return boolean false when they were not given
        give = function(playerId, count)
            return exports.raven_gameshop:addPoints(playerId, count, "points")
        end,
    },
    -- exp = {
    --     again = true,
    --     give = function(playerId, count, reason, ref)
    --         return exports.my_exp:add(playerId, count, ref)
    --     end,
    -- },
}
