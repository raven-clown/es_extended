--@ Disable health regeneration. Default | false @boolean
Config.DisableHealthRegeneration = true
--@ Disable weapon pickups from vehicles. Default | false @boolean
Config.DisableVehicleRewards = true
--@ Disable NPC drops. Default | false @boolean
Config.DisableNPCDrops = true
--@ Disable emergency service vehicles on the streets. Default | true @boolean
Config.DisableDispatchServices = true
--@ Disable scenarios such as fighter jets. Default | true @boolean
Config.DisableScenarios = true
--@ Disable aim assist, affects controller players. Default | false @boolean
Config.DisableAimAssist = true
--@ Disable shuffling to the other seat. Default | false @boolean
Config.DisableVehicleSeatShuff = true
--@ Hide the ammo count. Default | false @boolean
Config.DisableDisplayAmmo = true
--@ Enable player versus player combat. Default | true @boolean
Config.EnablePVP = true
--@ Wanted level system. Default | false @boolean
Config.EnableWantedLevel = false
--@ Vehicles spawned by admins get full upgrades. Default | true @boolean
Config.SpawnVehMaxUpgrades = true

Config.RemoveHudComponents = {
    [1] = true, --@ WANTED_STARS
    [2] = true, --@ WEAPON_ICON
    [3] = true, --@ CASH
    [4] = true, --@ MP_CASH
    [5] = true, --@ MP_MESSAGE
    [6] = true, --@ VEHICLE_NAME
    [7] = true, --@ AREA_NAME
    [8] = true, --@ VEHICLE_CLASS
    [9] = true, --@ STREET_NAME
    [10] = false, --@ HELP_TEXT
    [11] = false, --@ FLOATING_HELP_TEXT_1
    [12] = false, --@ FLOATING_HELP_TEXT_2
    [13] = true, --@ CASH_CHANGE
    [14] = false, --@ RETICLE
    [15] = false, --@ SUBTITLE_TEXT
    [16] = true, --@ RADIO_STATIONS
    [17] = true, --@ SAVING_GAME
    [18] = true, --@ GAME_STREAM
    [19] = true, --@ WEAPON_WHEEL
    [20] = true, --@ WEAPON_WHEEL_STATS
    [21] = true, --@ HUD_COMPONENTS
    [22] = true, --@ HUD_WEAPONS
}

--@ NPC and vehicle density multipliers
Config.Multipliers = {
    Usables = true, --@ Apply the multipliers. Default | true @boolean
    pedDensity = 1.0, --@ NPC density. Default | 1.0 @number
    scenarioPedDensityInterior = 0.0, --@ Indoor NPC density. Default | 0.0 @number
    scenarioPedDensityExterior = 1.0, --@ Outdoor NPC density. Default | 1.0 @number
    ambientVehicleRange = 1.0, --@ Vehicle spawn range. Default | 1.0 @number
    parkedVehicleDensity = 1.0, --@ Parked vehicle density. Default | 1.0 @number
    randomVehicleDensity = 1.0, --@ Moving vehicle density. Default | 1.0 @number
    vehicleDensity = 1.0, --@ Overall vehicle density. Default | 1.0 @number
}
