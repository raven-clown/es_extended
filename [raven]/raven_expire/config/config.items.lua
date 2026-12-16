--@ Items and weapons that expire. Use names that exist only for this purpose:
--@ a name listed here is bound everywhere, so a normal copy of it would be bound too.
--@
--@ Items
--@   mode  "pass":  at most one, reusable until it expires. Giving it again adds time.
--@         "stack": many, each use consumes one, every batch expires on its own deadline.
--@   vault true lets the item sit in the owner's personal vault (it still expires there).
--@         false keeps it in the inventory only.
--@
--@ Bound items and weapons can never be given, traded, dropped or put in a trunk or shared vault.
--@ Weapons can never be stored anywhere.

Config.Items = {
    card_vip = { mode = "pass", vault = true },
    card_x2 = { mode = "pass", vault = true },
    card_newplayer = { mode = "pass", vault = true },
    card_premium = { mode = "pass", vault = true },
    card_premium_v2 = { mode = "pass", vault = true },
    fas_booster = { mode = "pass", vault = true },
}

Config.Weapons = {
    WEAPON_BOTTLE_LV1 = {},
    WEAPON_POOLCUE_LV1 = {},
}
