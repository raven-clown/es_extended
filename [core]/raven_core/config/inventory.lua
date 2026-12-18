--@ true = you use your own inventory resource, the core does not register the give/drop/use item events. Default | false @boolean
Config.CustomInventory = false

--@ Longest distance for giving items, meters. Default | 3.0 @number
Config.DistanceGive = 3.0

--@ Most ammo per weapon. Default | 9999 @number
Config.MaxAmmo = 9999
--@ How far the client's ammo report may exceed the server before it is logged as abnormal. Default | 5 @number
Config.AmmoTolerance = 5

--@ Collect each player's item changes and send them as one packet every this many ms
--@ Giving 20 items at once = 1 packet, not 20. Default | 50 @number
Config.InventorySyncInterval = 50
--@ Most item notifications per packet, keeps the screen readable during big hand-outs. Default | 8 @number
Config.InventoryNotifyLimit = 8

--@ Per player limit on how often clients may send these events
--@ burst = how many in a row, refill = one more allowed every this many ms
--@ use is sized for fights: 3-4 items every 0.5 s (about 8 per second) still passes
Config.RateLimits = {
    give = { burst = 3, refill = 333 },
    remove = { burst = 3, refill = 333 },
    use = { burst = 10, refill = 100 },
    ammo = { burst = 10, refill = 100 },
    weaponskin = { burst = 2, refill = 1000 },
}
