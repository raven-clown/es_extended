--@ One job. Copy this file for another one, every .lua file in this folder is loaded. An item is written { item = "food_bread", count = 2 }
--@ or with count = { 1, 3 } for one to three of it, a weapon { weapon = "WEAPON_PISTOL", ammo = 24 }, money
--@ { account = "money", count = 500 }. A list takes one of them or several.
--@
--@ WHERE. A job has models or points, not both
--@ name         the id of the job: letters, numbers, _ and -
--@ enable       false leaves the job out
--@ label        what players and officers read
--@ models       props that are part of the map, every one of them everywhere: { "prop_bin_01a", ... }
--@ area         for models, only there: { coords = vector3(...), radius = 300.0 } or a list of them. Left out it is everywhere
--@ blocks       for models, never there: { coords = vector3(...), radius = 50.0 } or a list of them, for safe zones
--@ hideBlocked  true takes the models away inside of blocks, so nobody wonders why they do not work
--@ points       places of your own: { vector3(...), { coords = vector3(...), heading = 90.0, radius = 1.2 } }
--@ object       a prop at every point: { model = "prop_elecbox_10", heading, offset, ground = true, collision = true }
--@ ped          a ped at every point: { model = "s_m_y_dealer_01", heading, offset, animation = { scenario = "WORLD_HUMAN_SMOKING" } }
--@ gone         true takes a point with its prop away while it rests, and brings it back after cooldown.point
--@ roam         { show = 2, minutes = 30 } only this many of the points are there, others take their place after the time.
--@              tell = true sends who can do the job a message when they move, not together with gone
--@ radius       how close the player has to be in metres
--@ height       metres from the coords to where the player reaches, a prop or ped stays at the coords. Left out it is 0.8 for models and 0 for points
--@ marker       { sprite, size, height, distance, offset, rotate, idle, active }, colors as { r, g, b, a }
--@ blip         { enable = true, name = "Cables", sprite = 354, color = 5, scale = 0.7 }, only with points
--@ title        { text = "Fuse box", distance = 10.0, offset = 0.85, scale = 0.35 }, text in the world
--@
--@ TEXT AND KEY
--@ text         what stands at the place, [E] is drawn as a key: "[E] Search the bin"
--@ working      what stands there or on the bar meanwhile. With holding write the key too: "[E] Keep cutting"
--@ prompt       how the text looks, on top of Config.Prompt: { place = "world" or "screen", style = "card" or "plain", offset, distance,
--@              position, icon, kind }
--@ hold         ms the key has to be held to start: 1200. Left out one press starts it
--@ holding      true: the key has to stay down until the end, letting it go gives up
--@ show         "bar" a bar, "prompt" the text at the place fills up, "none" nothing
--@ cancel       false: the player can not give up with the cancel key, only by walking away
--@ controls     the controls that are off meanwhile, instead of Config.Controls. false leaves all of them on
--@
--@ WHO
--@ jobs         { mechanic = 2 } grade 2 and up, { mechanic = { 2, 4 } } only these grades, { mechanic = true } everyone in the job
--@ notJobs      written like jobs: these can not do it
--@ require      more rules, the same table raven_core uses: { groups = { vip = true }, duty = true, ranks = { gold = 1 } }
--@ bucket       only in this routing bucket
--@ open         when it can be done: { from = "20:00", to = "05:00", days = { "fri", "sat" } }, a list has several times. Dates work
--@              too: { after = "2026-12-24", before = "2027-01-02 06:00" }. The clock is the one of the server
--@ hide         { closed = true } also takes the points away while it is closed
--@ police       how many officers have to be there: 2, or { count = 2, jobs = { "police", "sheriff" } }
--@ atOnce       how many players can do this job at the same time
--@ needs        what the player needs: { item = "crowbar", keep = true, breaks = 20 } stays and breaks in 20 of 100 thefts,
--@              { item = "screwdriver", take = "always" } is used up. take is "start", "always" (when it is over, not when the player
--@              gives up), "success" or "failed"
--@
--@ COOLDOWN. One time, { least, most } for another one each time, in seconds or as { minutes = 10 }. Use one or all of them:
--@ cooldown     { server = 600 }   nobody can do the job anywhere, for the whole server, also for who joins later
--@              { point = 300 }    this one place rests, for everybody
--@              { player = 60 }    only the player who did it rests, everywhere
--@              group = "bins"     jobs with the same group share their cooldowns
--@              onFail = false     a failure starts none
--@              onCancel = true    giving up starts them too
--@
--@ HOW
--@ duration     ms, or { 4000, 8000 } for another time each time
--@ act          what the player does, a name of config.effects.lua, a table, or a list that picks one each time
--@ effects      { start, work, success, failed, stop }, names of config.effects.lua, tables like the ones there, or a list of them
--@ game         a game of raven_minigames: "ring", or { name = "ring", difficulty = "hard" }. Left out there is none. at = "end" plays
--@              it after the time and not before. Losing it, or giving up while it is on, is a failure. lost = "stop" ends it without using anything
--@ chance       1 to 100 that it works, 100 when left out
--@ after        what happens to the player when it is over: { failed = { act = "shocked", duration = 2500, hurt = 20, ragdoll = 1500 } },
--@              also success. hurt never kills. Nothing else can be stolen meanwhile
--@
--@ WHAT
--@ gives        what the player gets for sure. Without room for the most of it the theft does not start
--@ pick         gets only this many of gives, by chance: pick = 1. chance in gives is how likely one is next to the others then
--@ bonus        extras, each with a chance: { { item = "ring", chance = 5 } }. One without room is left behind
--@ bonusMost    the most extras at once
--@ onFail       what the player gets when it fails, chance works here too
--@
--@ POLICE
--@ alert        { on = "start", chance = 30, delay = 5000, blur = 40.0, jobs = { "police" }, blip = { sprite, color, scale, seconds, radius,
--@              route }, text }. on is "start", "success", "failed", "stop" or a list of them, blur moves the blip up to that many
--@              metres. true is every start. Config.Hooks.Alert sends it to your own dispatch
--@ log          false writes no logs
AddJob({
    name = "bins",
    label = "Bin",
    models = {
        "prop_bin_01a", "prop_bin_05a", "prop_bin_07a", "prop_bin_07b", "prop_bin_07c", "prop_bin_08a", "prop_dumpster_01a", "prop_dumpster_02a",
        "prop_dumpster_02b", "prop_dumpster_3a", "prop_dumpster_4a", "prop_dumpster_4b",
    },
    radius = 2.2,
    text = "[E] Search",
    working = "Searching",
    cooldown = { point = { minutes = 15 }, player = 8 },
    duration = { 4000, 7000 },
    act = "search",
    effects = { work = "rummage", success = "done" },
    pick = 1,
    gives = {
        { item = "mat_plastic", count = { 1, 3 }, chance = 60 },
        { item = "mat_glass", count = { 1, 2 }, chance = 30 },
        { item = "mat_iron", count = 1, chance = 10 },
    },
    bonus = {
        { account = "money", count = { 5, 40 }, chance = 15 },
    },
})
