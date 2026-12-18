--@ Most of an item one player may hold. Overrides the `limit` column of the items table
--@ Items left out keep the database value. -1 = no limit, 0 = may not hold any
--@ Example: Config.ItemLimits = { aed = 50, bandage = 20 }
--@ /refreshitems reads this file and the items table again while the server runs. Default | {} @table
Config.ItemLimits = {}
