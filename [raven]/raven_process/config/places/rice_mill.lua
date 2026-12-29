--@ One place of the server. Copy this file for another one, every .lua file in this folder is loaded.
--@
--@ PLACE
--@ name        the id of the place, unique, up to 40 letters
--@ label       what players read
--@ way         "hand", "steady", "batch", "furnace" or "chain", see config.features.lua
--@ points      where it is, as many as you like: { vector3(...), { coords = vector3(...), radius = 1.5, heading = 90.0 } }
--@ stations    only for "chain", see foundry.lua
--@ furnaces    only for "furnace", how many everybody has here, 1 to 6, see smelter.lua
--@ recipes     see below. With several of them the arrow keys choose one
--@ enable      false leaves the place out
--@ radius      metres around the points
--@ people      how many can work at one point at once. Left out has no end
--@ helpers     { faster = 10, most = 30 }, or false. Left out takes Config.Helpers
--@ jobs        { miner = 0, police = 2 } is this grade and up, { miner = true } everybody in the job, { miner = { 1, 3 } } only these
--@ gang        true for every gang, "family" for a kind of them, { kind = "family", names = { "Vagos" } } for some
--@ require     every rule of the core, for example { groups = { vip = true }, duty = true }
--@ police      2, or { count = 2, jobs = { "police", "sheriff" }, duty = true }
--@ open        { from = "20:00", to = "23:00", days = { "fri", "sat" } } or a list of them, in the time of the server
--@ bucket      only in this routing bucket
--@ blip        { sprite = 478, color = 5, scale = 0.7, label = "Rice mill" }
--@ marker      { sprite = 27, size = 1.0, distance = 8.0 }, or false
--@ object      a prop at every point: { model = "prop_...", heading = 0.0 }
--@ ped         somebody who stands there: { model = "s_m_y_chef_01", scenario = "WORLD_HUMAN_CLIPBOARD" }
--@ text        what stands at the point instead of the name of the recipe
--@ log         false writes no logs for this place
--@
--@ RECIPE
--@ name        unique in the place
--@ label       what players read. Left out takes the name of the first thing it gives
--@ takes       what one round needs: { { item = "farm_rice", count = 2 }, { account = "black_money", count = 100 } }
--@ gives       what one round gives: { { item = "food_rice", count = { 1, 2 }, chance = 80 } }. chance is out of 100
--@ jobs        like in a place, only for this recipe
--@ require     like in a place, only for this recipe
--@
--@ A PLACE, A RECIPE AND Config.Defaults CAN SAY THESE. The recipe comes first
--@ duration    ms of one round, from 500
--@ most        rounds in a row, up to 1000
--@ tools       have to be in the bag: { { item = "tool_hammer", breaks = 2 } }. breaks is the chance out of 100 in every round
--@ boosts      make it faster while they are in the bag: { { item = "card_booster", faster = 25, breaks = 0.5 } }. The best one counts
--@ skill       a level of raven_alljob: { name = "farmer", level = 0, xp = 2, faster = 1, extra = 0.5 }. level is the lowest that may
--@             work, xp comes with every round, faster and extra are percent for every level
--@ extra       chance out of 100 for one more, for who won the game or did a chain with all stars
--@ game        by hand and in a chain: "ring" or { name = "ring", difficulty = "easy" }, a game of raven_minigames
--@ act         what they do, a name of config.effects.lua
--@ effects     { start, work, round, lucky, stop }, names of config.effects.lua
--@ fuel        only for "furnace": { item = "mat_wood", count = 1, every = 5 } burns one for every 5 rounds
AddPlace({
    name = "rice_mill",
    label = "Rice mill",
    way = "steady",
    points = {
        { coords = vector3(2885.21, 4386.92, 50.72), radius = 2.0 },
        { coords = vector3(2890.44, 4390.78, 50.72), radius = 2.0 },
    },
    blip = { sprite = 478, color = 5, scale = 0.7, label = "Rice mill" },
    skill = { name = "farmer", xp = 1, faster = 0.5, extra = 0.2 },
    act = "watch",
    effects = { work = "grinding", lucky = "shine" },
    recipes = {
        {
            name = "rice",
            takes = { { item = "farm_rice", count = 2 } },
            gives = {
                { item = "food_rice", count = 1 },
                { item = "farm_bran", count = 1, chance = 25 },
            },
            duration = 4000,
            most = 50,
        },
        {
            name = "flour",
            takes = { { item = "farm_rice", count = 3 } },
            gives = { { item = "food_flour", count = { 1, 2 } } },
            duration = 5000,
            most = 50,
        },
    },
})
