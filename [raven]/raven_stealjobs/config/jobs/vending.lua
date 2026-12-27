--@ Machines of the map with a game, and one cooldown for the whole server on top. Every option is explained in bins.lua
AddJob({
    name = "vending",
    label = "Vending machine",
    models = { "prop_vend_soda_01", "prop_vend_soda_02", "prop_vend_snak_01", "prop_vend_water_01", "prop_vend_coffe_01" },
    radius = 1.8,
    height = 1.0,
    text = "[E] Break open",
    working = "Breaking it open",
    prompt = { place = "screen", icon = "lock" },
    needs = { { item = "tool_lockpick", take = "failed" } },
    cooldown = { server = 60, point = { minutes = 30 }, player = { minutes = 5 } },
    duration = 6000,
    act = { "tinker", "crouch" },
    effects = { work = "rattle", success = "done", failed = "click" },
    game = { name = "ring", difficulty = "normal" },
    gives = { account = "money", count = { 50, 180 } },
    bonus = {
        { item = "food_water", count = { 1, 2 }, chance = 40 },
        { item = "food_bread", count = 1, chance = 40 },
    },
    bonusMost = 1,
    alert = { on = { "start" }, chance = 35, delay = 4000 },
})
