--@ true = you use your own inventory resource, the core does not register the give/drop/use item events. Default | false @boolean
Config.CustomInventory = false

--@ Longest distance for giving items, meters. Default | 3.0 @number
Config.DistanceGive = 3.0

--@ Most ammo per weapon. Default | 9999 @number
Config.MaxAmmo = 9999
--@ How far the client's ammo report may exceed the server before it is logged as abnormal. Default | 5 @number
Config.AmmoTolerance = 5

--@ Item changes go to the player's client as totals in packets with a running number
--@ A player who got nothing in the last this many ms gets the first change at once, the ones right after it wait and leave together when the time is up
--@ Giving 20 items at once = 2 packets, not 20. 0 = send every change at once. Default | 50 @number
Config.InventorySyncInterval = 50
--@ Caps the batched sends only: most players whose waiting changes go out in one server tick, the rest follow on the next tick, oldest first
--@ A first change after a quiet moment and a flush (flushInventory, xPlayer.triggerEvent) go out at once and do not count
--@ Keeps a server wide hand-out from sending thousands of packets in one frame. Default | 300 @number
Config.InventorySyncPerTick = 300
--@ After /refreshitems each client that already has the item catalog waits a random time below this many ms before it downloads the new one
--@ Spreads the downloads so a full server does not ask at once. The first download at join is never delayed. 0 = download at once. Default | 15000 @number
Config.CatalogRefreshSpread = 15000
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
    resync = { burst = 2, refill = 3000 },
}
