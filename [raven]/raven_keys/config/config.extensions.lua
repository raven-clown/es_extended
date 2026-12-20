Config.Extensions = {
    --@ Where vehicle owners come from
    --@ "raven_garage": owners and renters, and a key opens only the vehicle the garage spawned
    --@ "owned_vehicles": the owned_vehicles table, for other garage scripts. Owners only
    garage = "raven_garage",

    --@ Seconds an owned_vehicles row stays in memory
    garageCache = 30,
}
