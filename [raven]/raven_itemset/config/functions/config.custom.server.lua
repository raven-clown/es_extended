--@ Things another script keeps for a player: experience, coins, reputation. Name them in Config.Customs of config.general.lua,
--@ write how to read, take and give them here, and use them in a set like an item:
--@   cost = { custom = "exp", count = 100 }      prizes = { { custom = "exp", count = 50, weight = 10 } }
--@
--@ get(playerId)                  how many the player has. It has to answer at once, without a Wait or a database call
--@ take(playerId, count, reason)  false when it could not be taken, then nothing is opened
--@ give(playerId, count, reason)  false when it could not be given
Config.CustomActions = {
    -- exp = {
    --     get = function(playerId)
    --         return exports.my_exp:get(playerId)
    --     end,
    --     take = function(playerId, count, reason)
    --         return exports.my_exp:remove(playerId, count)
    --     end,
    --     give = function(playerId, count, reason)
    --         return exports.my_exp:add(playerId, count)
    --     end,
    -- },
}
