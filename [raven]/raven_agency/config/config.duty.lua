--@ Coming on duty and leaving it. Who is on duty is kept by raven_core in job.onDuty, also when somebody uses its command, so there is one
--@ truth for every script. Leaving duty by walking too far away is leaveDistance in Config.Duty.Jobs of raven_core

Config.Duty = {
    --@ The key at a point. Players can change it in the settings of the game
    key = "E",
    --@ Seconds between two changes
    cooldown = 30,
    --@ The circle on the ground of a point, false draws none
    marker = { sprite = 27, size = 1.4, color = { 10, 175, 251, 150 }, distance = 15.0 },
}

--@ Features.idle: somebody who does not move for this long is not working
Config.Idle = {
    after = 10,         --@ minutes, the time after them does not count until they move again
    meters = 3.0,       --@ how far counts as moving
    --@ Minutes after which they leave duty by themselves. false never does
    out = false,
}

--@ Features.gear: the items themselves are in config.agencies.lua
Config.Gear = {
    --@ What was given and did not come back, for example because it was lost, is given again only after so many hours. That way nobody
    --@ collects items by coming on duty again and again
    again = 24,
}
