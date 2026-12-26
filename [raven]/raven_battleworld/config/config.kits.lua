--@ Kits a room can hand out, so everybody fights with the same. What a player had of these weapons is kept as it was and comes back when
--@ they leave the match, also after a crash. Other weapons of their own can not be raised meanwhile, their items can be used as always.
--@ A kit is filled up again before each round, nobody can give it away or throw it away, and rooms with one have no locker.
--@ An arena should have no shop or vault of another script inside of it
--@   name        of the kit, its text is in Config.Locale.kits. Rooms on the schedule keep it, so do not change it later
--@   weapons     { name, ammo, tint, components }. Each one has to be in Config.Weapons and in the weapons of your framework, ammo is for
--@               guns and things to throw
--@   armour      0 to 100 at the start of a round, nil takes Config.Round.armour
Config.Kits = {
    {
        name = "street",
        weapons = {
            { name = "WEAPON_BAT" },
            { name = "WEAPON_KNUCKLE" },
        },
    },
    {
        name = "blades",
        weapons = {
            { name = "WEAPON_DAGGER" },
            { name = "WEAPON_BATTLEAXE" },
        },
    },
    --@ With guns, once your framework knows them
    -- {
    --     name = "pistols",
    --     armour = 50,
    --     weapons = {
    --         { name = "WEAPON_COMBATPISTOL", ammo = 120, components = { "flashlight" } },
    --         { name = "WEAPON_KNIFE" },
    --     },
    -- },
}
