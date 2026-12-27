--@ One table of the server. Copy this file for another one, every .lua file in this folder is loaded.
--@ An item is written { item = "food_bread", count = 2 }, a weapon { weapon = "WEAPON_PISTOL", ammo = 24 }, money
--@ { account = "money", count = 500 }, points of another script { custom = "exp", count = 50 } (see Config.Customs). A list takes
--@ one of them or several.
--@
--@ TABLE
--@ name        the id of the table, unique
--@ label       what players read
--@ points      { { coords = vector3(...), radius = 1.5, heading = 0.0 } }. No points: only scripts can start it
--@ recipes     see below
--@ categories  { { name = "tools", label = "Tools", icon = "wrench", recipes = { "tool_lockpick", "WEAPON_BAT" } } }. A recipe is
--@             named by its name or by what it makes, and can be in several
--@ hide        { all = true, categories = true, recipes = true, locked = true } hides the category All, the categories, the list of
--@             recipes, or the recipes this player may not craft
--@ layout      "side" a small panel at the edge, "stage" a big picture in the middle, "grid" the whole list. Left out the
--@             number of recipes decides, see Config.Window
--@ position    where the panel of "side" is: right, left, center, top-right, bottom-right, top-left or bottom-left
--@ icon        in the corner of the window: a name of the icons of the categories or the address of a picture
--@ theme       a CSS class for the window, see html/custom.css
--@ jobs        { police = 2 } grade 2 and up, { police = { 2, 4 } } only these grades, { police = true } everyone in the job
--@ require     more rules, the same table raven_core uses: { groups = { vip = true }, duty = true, ranks = { gold = 1 } }
--@ bucket      only in this routing bucket
--@ whileDead   true lets a dead player use it
--@ log         false writes no logs for it
--@ marker      { sprite, size, height, distance, offset, rotate, idle, active }, colors as { r, g, b, a }
--@ blip        { enable = true, name = "Workbench", sprite = 566, color = 3, scale = 0.8 }
--@ title       { text = "Workbench", distance = 10.0, offset = 0.85, scale = 0.35 }, text in the world
--@ people      how many can use one point at the same time: 1, 2, ... The others wait in line, see Config.Queue. Left out it is
--@             everybody. A window that is closed gives the place away, a craft that still runs keeps it
--@ idle        seconds without a click, a key or a move of the mouse until the window closes by itself. A table with people
--@             uses 60 when it is left out, every other one what Config.Window says. false never closes it
--@ time        seconds until the window closes even when the player is busy with it: 120, or { seconds = 120, waiting = true }
--@             to count only while somebody waits. A craft that runs is finished first
--@ queue       { enable = true, turn = 15, open = false }, see Config.Queue. false has no line, the others just hear it is in use
--@ window      any option of Config.Window for this table: { stay = false, closeWhenDone = true, search = false, enable = false }
--@ look        size and colours of its window: { scale = 1.1, colors = { accent = "#ffb340" } }
--@ text        the text of the key at the point, left out it is "[E] label"
--@ progress    true or false, instead of Config.Progress
--@ nearby      false keeps its effects to the player who crafts
--@ object      { model = "prop_tool_bench02", heading, offset, ground = true, collision = true }. effects can move it
--@ ped         { model = "s_m_y_construct_01", heading, offset, animation = { scenario = "WORLD_HUMAN_HAMMERING" } }
--@ duration, most, game, act, effects, vaults, verb   for every recipe that does not set its own
--@ open        when it can be used: { from = "20:00", to = "23:00", days = { "fri", "sat" } }, a list has several times. Dates work
--@             too: { after = "2026-12-24", before = "2027-01-02 06:00" }. The clock is the one of the server
--@ roam        { show = 1, minutes = 30 } only this many of the points are there, others take their place after the time.
--@             tell = true sends everyone a message when it moves
--@ hide        closed = true also takes the points away while the table is closed
--@
--@ RECIPE
--@ name         the id of the recipe. Left out it is the name of what it makes
--@ label, description
--@ image        a picture of your own: a whole address, or a file in Config.ImagePath. Left out it is the picture of what it makes
--@ gives        what it makes. The first one is the recipe itself, others can have a chance: { item = "mat_scrap", chance = 20 }.
--@              Left out it gives nothing by itself, then it needs send and a label. image is its picture
--@ send         tells another script: { export = "my_exp:add", args = { 50 } }, { event = "name" } on the server or
--@              { clientEvent = "name" }. It gets the player (not a clientEvent), args, the craft and the outcome. on = "success" (when left out),
--@              "failed" or "always". must = true asks an export first: when it returns false everything goes back
--@ verb         the words of the button and the messages: exchange, deliver, sell, wash, claim, upgrade, see verbs in
--@              config.locale.lua, or a text of your own for the button
--@ open         like in the table
--@ methods      several ways to make it: { { name = "cheap", label = "Cheap", chance = 50 }, { name = "sure" } }. Everything
--@              below can stand in the recipe or in a method. A method uses what the recipe says when it says nothing,
--@              false turns that off for the method
--@ uses         used up every time. It can be left out when the recipe has a limit, or with free = true
--@ cost         money for every craft: 500, or { account = "bank", count = 500 }
--@ needs        has to be there but stays: { item = "tool_hammer", onFail = "break" }. onSuccess and onFail take it ("break") or turn
--@              it into something: onSuccess = { weapon = "WEAPON_PISTOL_MK2" }
--@ chance       1 to 100, 100 when left out. hideChance = true does not tell the player
--@ boost        the player can add these to raise the chance: { item = "lucky_charm", count = 1, chance = 10, most = 3 }.
--@              They are used up either way
--@ protect      the player can add one of these, then a failure does not break or turn anything in needs. It is used up either
--@              way. savesUses = true keeps the ingredients and the money on a failure as well, onFail gives nothing then
--@ onFail       what the player gets when it fails
--@ guarantee    { name = "rifles", after = 10 }: after ten failures the next one works for sure, and uses no boosters or
--@              protection. Recipes with the same name share the count. reset = true starts over when it works by luck
--@              before that, left out the failures stay counted until the guarantee was used. hide = true does not tell the player
--@ limit        how many can be made. A list has several, all of them count
--@                { count = 5, hours = 24 }                      24 hours after the first one (days, hours, minutes, seconds)
--@                { count = 5, every = "day", at = "06:00" }     starts over at that time: "hour", "day", "week" with
--@                                                               on = "mon", "month" with on = 1 to 28
--@                { count = 1, ever = true }                     once and never again
--@              per = "player" (when left out), "job" or "server" is who shares the count
--@              tries = true counts failures too, name = "..." shares it with other recipes
--@              whileJob = true starts over when the player leaves the jobs that may use the recipe. A list names them:
--@              whileJob = { "police", "offpolice" }, so going off duty does not count as leaving
--@              takeBack = true also takes what it made when they leave
--@              What they do not have any more stays counted, so it does not come back with the job
--@              owned = true only counts what the player still carries, so what was lost can be made again. Things in a vault
--@              or a car are not carried
--@ duration     ms one craft takes
--@ most         the most in a row
--@ game         a game of raven_minigames that comes first: "ring", or { name = "ring", difficulty = "hard" }. Losing it is a
--@              failure and ends the row, lost = "stop" stops without using anything
--@ act          what the player does meanwhile, a name of config.effects.lua or a table
--@ effects      { start, work, success, guaranteed, failed, protected, stop }, names of config.effects.lua, tables like the ones
--@              there, or a list of them. What the player, the prop and the ped of the table do, particles, light and sound
--@ vaults       vaults the ingredients and the money can come from, see config/functions/config.vault.server.lua. The player picks
--@              one of them. group = "Family" puts them under that name in the list
--@ jobs, require   like in the table
--@ hint         a text shown with the recipe

AddTable({
    name = "workbench",
    label = "Workbench",
    points = {
        { coords = vector3(-341.55, -139.86, 39.01), radius = 1.8, heading = 70.0 },
    },
    people = 2,
    object = { model = "prop_tool_bench02", ground = true },
    title = { text = "Workbench", distance = 10.0 },
    blip = { enable = true, name = "Workbench", sprite = 566, color = 3, scale = 0.7 },
    marker = { sprite = 27, size = 1.2, distance = 12.0 },
    act = "bench",
    effects = { work = "sparks", success = { "shine", "thumbs_up" }, failed = { "smoke", "facepalm" } },
    vaults = {
        { source = "raven_vault", vault = "personal", label = "Personal vault" },
        { source = "raven_vault", vault = "family", label = "Family vault" },
    },
    categories = {
        { name = "tools", label = "Tools", icon = "wrench", recipes = { "tool_lockpick", "tool_fixkit" } },
        { name = "medical", label = "Medical", icon = "heart", recipes = { "med_bandage" } },
    },
    recipes = {
        {
            gives = { item = "med_bandage", count = 2 },
            uses = { { item = "mat_fabric", count = 3 } },
            duration = 2500,
        },
        {
            gives = { { item = "tool_lockpick" }, { item = "mat_iron", chance = 15 } },
            uses = { { item = "mat_iron", count = 2 } },
            needs = { item = "tool_hammer" },
            chance = 80,
            act = "hammer",
            effects = { work = "hammering", failed = { "broken", "facepalm" } },
        },
        {
            gives = { item = "tool_fixkit" },
            duration = 6000,
            most = 10,
            methods = {
                {
                    name = "scrap",
                    label = "From scrap",
                    uses = { { item = "mat_iron", count = 5 }, { item = "mat_copper", count = 3 } },
                    chance = 60,
                    boost = { item = "tool_blowtorch", chance = 20, most = 1 },
                    guarantee = { name = "tool_fixkit", after = 4 },
                },
                {
                    name = "parts",
                    label = "From new parts",
                    uses = { { item = "mat_iron", count = 5 }, { item = "mat_copper", count = 3 } },
                    cost = 750,
                },
            },
        },
    },
})
