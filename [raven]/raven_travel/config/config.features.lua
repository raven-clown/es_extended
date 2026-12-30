--@ Every part on its own: true, false, or a table with its options. What is off is gone from the screen, and the server does not ask for it

--@ points      the places on the map of config.points.lua
--@ anywhere    the window also opens away from the points, for example from raven_hub. Off at first
--@ countdown   the time before somebody leaves. false leaves at once
--@             seconds    how long, a destination can say its own with countdown = 10
--@             hit        being hurt stops it
--@             meters     walking this far stops it, 0 lets them walk
--@ vehicles    a vehicle can come along where a destination says so. false: everybody has to get out first
--@ prices      false makes every destination free
--@ waits       false forgets the time between two journeys
--@ hours       false keeps everything open all day
--@ dead, cuffed, jailed, carried, activity, fight, wanted    who can not travel
--@             carried    also whoever carries somebody
--@             activity   in a match, watching one, or during community service
--@             fight      seconds   how long after hurting somebody or being hurt by a player
Config.Features = {
    points = true,
    anywhere = false,
    countdown = { seconds = 5, hit = true, meters = 4 },
    vehicles = true,
    prices = true,
    waits = true,
    hours = true,

    dead = true,
    cuffed = true,
    jailed = true,
    carried = true,
    activity = true,
    fight = { seconds = 30 },
    wanted = true,
}
