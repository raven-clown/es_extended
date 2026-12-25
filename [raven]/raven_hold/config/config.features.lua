--@ Every part on its own: true, false, or a table with its options. What is off is gone for the player, and the server refuses it

--@ menu        the list of poses. Without it the commands with the name of a pose still work
--@ quick       the command that picks up the nearest body
--@ bodies      carrying the dead
--@ living      carrying the living. They are asked first
--@             seconds    how long they have to answer
--@             again      seconds before the same player can ask them again after a no or no answer
--@ jobs        Config.Jobs carry the living without asking
--@ free        a living player who is carried can get off by themself
--@             forced     also when a job picked them up without asking
--@ takeover    taking a body from somebody who carries it
--@             pause      seconds before it can be taken again
--@             jobs       false: from Config.Jobs nobody takes a body
--@ vehicle     who carries a body can get into a vehicle with it. Poses with vehicle = true in config.poses.lua
--@ follow      who is carried goes along when their carrier is teleported or gets into another dimension. Without it they are put down
--@ zones       the places of config.zones.lua
--@ rot         an old body costs its carrier health. Config.Jobs are left alone
--@             after      seconds since the death
--@             every      seconds between two losses
--@             loss       health lost each time
--@             least      the health it stops at. A player dies at 100
--@             shake      the picture sways meanwhile

Config.Features = {
    menu = true,
    quick = true,
    bodies = true,
    living = { seconds = 6, again = 10 },
    jobs = true,
    free = { forced = true },
    takeover = { pause = 5, jobs = true },
    vehicle = true,
    follow = true,
    zones = true,
    rot = false,
    -- rot = { after = 600, every = 2, loss = 5, least = 110, shake = true },
}
