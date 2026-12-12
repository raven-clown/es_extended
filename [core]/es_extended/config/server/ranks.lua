--@ Special ranks: privileges not tied to a job, such as VIP, donator, monthly member, or the right to wear a sold outfit
--@ Stored on the character (metadata), with a level and an optional expiry. Usable anywhere that has require / access
--@   for example outfits in config/skin.lua          require = { ranks = { vip = 2 } }
--@               dimensions in config/dimensions.lua access = { ranks = { donator = 1 } }
--@ Server side:  xPlayer.setRank('vip', 2, 30 * 86400)   xPlayer.getRank('vip')   xPlayer.hasRank('vip', 2)
--@               xPlayer.removeRank('vip')   exports.es_extended:setRank(playerId, 'vip', 1, seconds)
Config.Ranks = {
    Enabled = true,

    --@ Rank list (optional), sets the display name and the highest level
    --@ Strict = true only accepts ranks listed in List
    Strict = false,
    List = {
        -- vip = { label = 'VIP', max = 3 },
        -- donator = { label = 'Donator', max = 1 },
    },

    --@ Items that grant a rank when used (the item is consumed), good for things you sell
    --@   rank   rank name   level  level granted
    --@   days   lifetime in days, left out = permanent. Using it on the same level extends the expiry
    --@   upgrade  true = still usable when the current level is higher (only extends, never lowers the level)
    Items = {
        -- vip_card_30d = { rank = 'vip', level = 1, days = 30 },
        -- outfit_ticket_gold = { rank = 'outfit_gold', level = 1 },
    },

    --@ Admin command /setrank [id] [rank] [level] [days]  level 0 = remove the rank  (false = disabled)
    Command = "setrank",
}
