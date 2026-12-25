--@ How the server finds out that somebody is down. It reads the health itself, the player's game is never believed
Config.Death = {
    --@ Seconds between two looks at everybody, for a death the game of the player did not report. 0 only looks when it is reported
    scan = 5,
    --@ Health at which somebody counts as down
    health = 0,
    --@ Somebody who is up although nobody helped them: "down" lays them down again and reports it when it happens often, "accept" takes
    --@ it as the revive of another script
    others = "down",
}

--@ Seconds until somebody gets up by themself
Config.Wait = {
    few = 180,          --@ fewer medics on duty than Config.Medics.need
    full = 2700,        --@ enough of them
    --@ These jobs on duty wait this long, however many medics there are. The lowest grade is left out, all of them count
    agencies = { ambulance = 300, police = 300, council = 300 },
    --@ When medics go off duty and too few are left, the time gets shorter for whoever waits. It never gets longer
    shorter = true,
    --@ true lets the time go on while a player is away. false keeps what was left until they are back
    away = false,
}

--@ Getting up because the time is over
Config.Expire = {
    at = "here",        --@ "here" or "hospital"
    health = 20,        --@ percent
    fee = 0,
    --@ These are at least this much afterwards, percent. raven_core fills all of them after a death while ResetOnDeath is on
    least = { hunger = 10, thirst = 10 },
}

--@ Giving up. The key has to be held
Config.GiveUp = {
    after = 180,        --@ seconds down before it is possible
    hold = 3,           --@ seconds
    fee = 3000,
    health = 60,        --@ percent
    least = { hunger = 10, thirst = 10 },
}

--@ Moving a body that is stuck in something
Config.Move = {
    cooldown = 15,      --@ seconds
    up = 0.5,           --@ meters
}

--@ A mode another script gave with setMode, where it does not say something itself
Config.Events = {
    health = 100,       --@ percent after respawning there
    leave = 60,         --@ percent after leaving, at the nearest hospital
    ask = 10,           --@ seconds until the team can be asked for help again
}

--@ The keys of the screen. Players can change them in the settings of the game
Config.Keys = {
    call = "G",
    gang = "Y",
    move = "X",
    leave = "T",
    respawn = "E",
    vote = "F",
    back = "A",
    next = "D",
}

--@ The screen
Config.Screen = {
    scale = 1.0,                --@ 0.8 to 1.3
    --@ The world behind it. Any timecycle modifier of the game, strength 0 to 1
    grade = { name = "MP_death_grade", strength = 0.55 },
    --@ Meters between the camera and the body: the first one, the nearest and the furthest with the mouse wheel
    camera = { far = 3.6, least = 1.8, most = 6.0 },
    --@ Controls that still work while a player is down: 245 chat, 249 push to talk, 200 pause menu
    controls = { 199, 200, 245, 249 },
    --@ Meters at which a medic counts as far away. The dot on the line starts there
    line = 1500,
}
