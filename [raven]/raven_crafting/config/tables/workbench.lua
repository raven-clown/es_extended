--@ One table of the server. Copy this file for another one, every .lua file in this folder is loaded.
--@ An item is written { item = "bread", count = 2 }, a weapon { weapon = "WEAPON_PISTOL", ammo = 24 }, money
--@ { account = "money", count = 500 }. A list takes one of them or several.
--@
--@ TABLE
--@ name        the id of the table, unique
--@ label       what players read
--@ points      { { coords = vector3(...), radius = 1.5, heading = 0.0 } }. No points: only scripts can start it
--@ recipes     see below
--@ categories  { { name = "tools", label = "Tools", icon = "wrench", recipes = { "lockpick", "WEAPON_BAT" } } }. A recipe is
--@             named by its name or by what it makes, and can be in several
--@ hide        { all = true, categories = true, recipes = true, locked = true } hides the category All, the categories, the list of
--@             recipes, or the recipes this player may not craft
--@ theme       a CSS class for the window, see html/custom.css
--@ jobs        { police = 2 } grade 2 and up, { police = { 2, 4 } } only these grades, { police = true } everyone in the job
--@ require     more rules, the same table raven_core uses: { groups = { vip = true }, duty = true, ranks = { gold = 1 } }
--@ bucket      only in this routing bucket
--@ whileDead   true lets a dead player use it
--@ log         false writes no logs for it
--@ marker      { sprite, size, height, distance, offset, rotate, idle, active }, colors as { r, g, b, a }
--@ blip        { enable = true, name = "Workbench", sprite = 566, color = 3, scale = 0.8 }
--@ title       { text = "Workbench", distance = 10.0, offset = 0.85, scale = 0.35 }, text in the world
--@ object      { model = "prop_tool_bench02", heading, offset, ground = true, collision = true }
--@ ped         { model = "s_m_y_construct_01", heading, offset, animation = { scenario = "WORLD_HUMAN_HAMMERING" } }
--@ duration, most, game, act, effects, vaults   for every recipe that does not set its own
--@
--@ RECIPE
--@ name         the id of the recipe. Left out it is the name of what it makes
--@ label, description
--@ image        a picture of your own: a whole address, or a file in Config.ImagePath. Left out it is the picture of what it makes
--@ gives        what it makes. The first one is the recipe itself, others can have a chance: { item = "scrap", chance = 20 }
--@ methods      several ways to make it: { { name = "cheap", label = "Cheap", chance = 50 }, { name = "sure" } }. Everything
--@              below can stand in the recipe or in a method. A method uses what the recipe says when it says nothing,
--@              false turns that off for the method
--@ uses         used up every time
--@ cost         money for every craft: 500, or { account = "bank", count = 500 }
--@ needs        has to be there but stays: { item = "hammer", onFail = "break" }. onSuccess and onFail take it ("break") or turn
--@              it into something: onSuccess = { weapon = "WEAPON_PISTOL_MK2" }
--@ chance       1 to 100, 100 when left out. hideChance = true does not tell the player
--@ boost        the player can add these to raise the chance: { item = "lucky_charm", count = 1, chance = 10, most = 3 }.
--@              They are used up either way
--@ protect      the player can add one of these, then a failure does not break or turn anything in needs. It is used up either
--@              way. savesUses = true keeps the ingredients and the money on a failure as well, onFail gives nothing then
--@ onFail       what the player gets when it fails
--@ guarantee    { name = "rifles", after = 10 }: after ten failures the next one works for sure, and uses no boosters or
--@              protection. Recipes with the same name share the count. reset = true starts over after every success
--@ limit        { count = 5, hours = 24 }: how many each player can make in that time (days, hours, minutes, seconds).
--@              tries = true counts failures too, name = "..." shares it with other recipes
--@ duration     ms one craft takes
--@ most         the most in a row
--@ game         a game of raven_minigames that comes first: "ring", or { name = "ring", difficulty = "hard" }. Losing it is a
--@              failure and ends the row, lost = "stop" stops without using anything
--@ act          what the player does meanwhile, a name of config.effects.lua or a table
--@ effects      { start, success, guaranteed, failed, protected, stop }, names of config.effects.lua or tables
--@ vaults       vaults the ingredients and the money can come from, see config/functions/config.vault.server.lua
--@ jobs, require   like in the table
--@ hint         a text shown with the recipe

AddTable({
    name = "workbench",
    label = "Workbench",
    points = {
        { coords = vector3(-341.55, -139.86, 39.01), radius = 1.8, heading = 70.0 },
    },
    title = { text = "Workbench", distance = 10.0 },
    blip = { enable = true, name = "Workbench", sprite = 566, color = 3, scale = 0.7 },
    marker = { sprite = 27, size = 1.2, distance = 12.0 },
    act = "bench",
    effects = { success = "shine", failed = "smoke" },
    vaults = {
        { source = "raven_vault", vault = "personal", label = "Personal vault" },
    },
    categories = {
        { name = "tools", label = "Tools", icon = "wrench", recipes = { "lockpick", "fixkit" } },
        { name = "medical", label = "Medical", icon = "heart", recipes = { "bandage" } },
    },
    recipes = {
        {
            gives = { item = "bandage", count = 2 },
            uses = { { item = "fabric", count = 3 } },
            duration = 2500,
        },
        {
            gives = { { item = "lockpick" }, { item = "iron", chance = 15 } },
            uses = { { item = "iron", count = 2 } },
            needs = { item = "hammer" },
            chance = 80,
            act = "hammer",
        },
        {
            gives = { item = "fixkit" },
            duration = 6000,
            most = 10,
            methods = {
                {
                    name = "scrap",
                    label = "From scrap",
                    uses = { { item = "iron", count = 5 }, { item = "copper", count = 3 } },
                    chance = 60,
                    boost = { item = "blowtorch", chance = 20, most = 1 },
                    guarantee = { name = "fixkit", after = 4 },
                },
                {
                    name = "parts",
                    label = "From new parts",
                    uses = { { item = "iron", count = 5 }, { item = "copper", count = 3 } },
                    cost = 750,
                },
            },
        },
    },
})
