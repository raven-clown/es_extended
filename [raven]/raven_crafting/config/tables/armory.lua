--@ Hands out one taser to every officer and upgrades a weapon the player carries. Every option is explained in workbench.lua
AddTable({
    name = "armory",
    label = "Police armory bench",
    jobs = { police = 2 },
    points = {
        { coords = vector3(454.12, -980.12, 30.69), radius = 1.5 },
    },
    marker = { sprite = 27, size = 1.0, distance = 8.0 },
    --@ One officer at a time, the window closes after 45 seconds without anything
    people = 1,
    idle = 45,
    act = "bench",
    effects = { work = "rattle", success = "shine", failed = "broken" },
    vaults = {
        { source = "raven_vault", vault = "police", label = "Police armory", jobs = { police = 2 } },
    },
    recipes = {
        --@ Takes nothing. Who leaves the police gives it back, and gets a new one when they are hired again. Going off duty is not
        --@ leaving, write the name of your job for that in whileJob. With owned = true a lost one can be replaced
        {
            gives = { weapon = "WEAPON_STUNGUN" },
            verb = "claim",
            limit = { count = 1, ever = true, whileJob = { "police", "offpolice" }, takeBack = true },
            act = "check",
            effects = { work = false, success = "done" },
            duration = 1500,
            most = 1,
            hint = "One for every officer",
        },
        {
            name = "battleaxe",
            gives = { weapon = "WEAPON_BATTLEAXE" },
            uses = { { weapon = "WEAPON_BAT" }, { item = "mat_iron", count = 10 } },
            cost = { account = "bank", count = 2500 },
            chance = 70,
            onFail = { weapon = "WEAPON_BAT" },
            guarantee = { name = "police_weapons", after = 3, reset = true },
            limit = { count = 1, hours = 24 },
            duration = 8000,
            game = { name = "ring", difficulty = "normal" },
            hint = "The bat comes back when it fails, the iron does not",
        },
    },
})
