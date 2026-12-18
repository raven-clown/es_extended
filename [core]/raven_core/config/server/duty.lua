--@ Server-only file
--@ On duty / off duty. The state lives in xPlayer.job.onDuty (clients read it from ESX.PlayerData.job.onDuty)
--@ Jobs not listed in Jobs are always on duty
Config.Duty = {
    Enabled = true,

    --@ Start on duty after joining. Default | false (players clock in again every time) @boolean
    StartOnDuty = false,
    --@ Remember duty across sessions. If true the last state is used instead of StartOnDuty. Default | false @boolean
    Persist = false,

    --@ Command that toggles duty. false to disable it (other resources call xPlayer.setDuty themselves)
    Command = "duty",
    --@ Shortest time between duty toggles, seconds. Default | 30 @number
    Cooldown = 30,

    --@ Jobs that use duty
    --@   true                         clock in or out anywhere
    --@   { zones = { vector3 }, radius = 15.0 }   must be within range of one of the points (position checked on the server)
    --@   leaveDistance                going further than this many meters from every point clocks the player out (left out = not checked)
    Jobs = {
        -- police = { zones = { vector3(441.2, -981.9, 30.7) }, radius = 15.0 },
        -- ambulance = { zones = { vector3(311.5, -593.2, 43.3) }, radius = 15.0 },
        -- council = true,
    },
}
