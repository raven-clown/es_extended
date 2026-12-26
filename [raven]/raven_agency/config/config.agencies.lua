--@ The agencies. The name of each is the name of its job, and members are whoever has this job: an admin who changes the job of somebody
--@ changes the list too. There is no second job for people off duty, raven_core knows who is on duty

--@ What an agency has when it says nothing of its own. Every line can be repeated in an agency
Config.Everyone = {
    --@ Members at most, false has no limit
    most = false,
    --@ The grade of somebody who joins. nil takes the lowest there is
    start = nil,
    --@ What each grade may do. A grade also has everything of the grades below it:
    --@   see      the window: the overview and the members
    --@   hours    how long the others were on duty. Everybody sees their own time
    --@   invite   asking somebody to join
    --@   rank     changing the rank of somebody below. Nobody gives a rank as high as their own, so the highest one only comes from an admin
    --@   kick     throwing out somebody below
    --@   money    what is in the account, as long as the bank lets them see it too
    --@   log      the history of everybody. Everybody sees their own
    --@   pay      the pay of everybody, paying now, a bonus or a deduction for somebody below, and the rules. Everybody sees their own pay
    rights = {
        [0] = { "see" },
        [2] = { "hours" },
        [3] = { "invite", "rank", "kick", "money", "log", "pay" },
    },
    --@ Where its members come on duty and leave it: { coords = vec3(x, y, z), radius = 2.0 }
    points = {},
    --@ true lets them come on duty everywhere, with the button of the window. Without a point it has to be true
    anywhere = false,
    --@ The same for leaving duty
    leaveAnywhere = true,
    --@ The account of raven_banking. nil takes "job:" and the name of the agency, false has none
    account = nil,
    --@ Features.pay: what is another one than in config.pay.lua, for example { share = 40, salary = { [0] = 800 } }. false does not pay them
    pay = nil,
    --@ Features.pay: the resource that tells what its members did, and the export it does it with, see README. Without one, and while this
    --@ resource is not on the server, only the time on duty is paid
    work = nil,
    --@ Items for the time on duty, Features.gear: { "armband" } or { armband = 1, radio = 1 }
    gear = false,
    --@ The job after leaving it: { job = "unemployed", grade = 0 }. nil takes Config.Home
    leave = nil,
    --@ What it is called. nil takes the label of the job
    label = nil,
}

Config.Agencies = {
    police = {
        most = 60,
        points = { { coords = vec3(441.2, -981.9, 30.7), radius = 2.0 } },
        rights = {
            [0] = { "see" },
            [2] = { "hours" },
            [3] = { "invite", "rank", "kick", "money", "log", "pay" },
        },
        work = { resource = "raven_police", export = "getWork" },
    },
    ambulance = {
        most = 60,
        points = { { coords = vec3(311.5, -593.2, 43.3), radius = 2.0 } },
        work = { resource = "raven_ambulance", export = "getWork" },
    },
    council = {
        most = 20,
        points = { { coords = vec3(-544.8, -204.4, 38.2), radius = 2.0 } },
    },
}
