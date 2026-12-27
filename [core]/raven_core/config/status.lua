--@ Character max health, set the same for male and female on every spawn or model change (the game gives female characters 175)
--@ Default | 200 @number
Config.MaxHealth = 200

--@ Status system built into the core, replaces esx_status and esx_basicneeds
--@ Values are kept on the server (players cannot change them) and saved on the character with health and armour
--@ Server side:  xPlayer.getStatus('hunger')  xPlayer.setStatus('hunger', 50)  xPlayer.addStatus('thirst', 20)
--@               xPlayer.clearStatus('sick')   exports.raven_core:addStatus(playerId, 'stress', 10)
--@ Client side:  exports.raven_core:getStatus('hunger')   event 'esx:status:tick' (sends every status to the HUD)
Config.Status = {
    Enabled = true,

    --@ Update statuses every this many seconds (server and client use the same value). Default | 30 @number
    TickInterval = 30,
    --@ The server sends the real values over the client's own estimate every this many minutes (stops drift). Default | 5 @number
    ResyncMinutes = 5,
    --@ New characters and respawns after death reset statuses to their defaults
    ResetOnDeath = true,
    DeathCheckInterval = 5, --@ The server reads health to detect death and revival every this many seconds (used when ResetOnDeath is on)
    --@ Let old client scripts call esx_status:set / add / remove
    --@ false = refused (safe, cheaters cannot refill food themselves), scripts should call the server side instead. Default | false @boolean
    LegacyClientEvents = false,

    --@ Status list, add as many as you like
    --@   label     display name
    --@   default   starting value    max  highest value (lowest is 0)
    --@   rate      change per minute on its own (negative = keeps dropping)
    --@   visible   false = not sent to the HUD
    --@   when      extra rate based on another status, for example getting sick when starving
    --@             { status = 'hunger', below = 1, rate = 2 }   (use below or above)
    --@   effects   effects on the character when the value meets the condition (use below or above)
    --@       damage = 2, interval = 5    lose 2 health every 5 seconds
    --@       speed = 0.8                 walk and run at 80%
    --@       noSprint = true             cannot sprint
    --@       noJump = true               cannot jump
    --@       screen = 'drug_wobbly', strength = 0.6   screen effect (timecycle modifier)
    --@       shake = 0.4                 camera shake
    --@       walk = 'move_m@injured'     walk style
    --@       ragdoll = 30                fall over every this many seconds
    --@       notify = 'text'             one notification when the condition starts
    List = {
        hunger = {
            label = 'Hunger',
            default = 100, max = 100, rate = -0.6,
            effects = {
                { below = 20, notify = 'You are hungry' },
                { below = 1, damage = 2, interval = 5, noSprint = true },
            },
        },

        thirst = {
            label = 'Thirst',
            default = 100, max = 100, rate = -0.8,
            effects = {
                { below = 20, notify = 'You are thirsty' },
                { below = 1, damage = 2, interval = 5, noSprint = true },
            },
        },

        -- stress = {
        --     label = 'Stress',
        --     default = 0, max = 100, rate = -0.5,
        --     effects = {
        --         { above = 70, shake = 0.3 },
        --         { above = 90, screen = 'drug_wobbly', strength = 0.5 },
        --     },
        -- },

        -- sick = {
        --     label = 'Sick',
        --     default = 0, max = 100, rate = 0, visible = false,
        --     when = {
        --         { status = 'hunger', below = 1, rate = 3 },
        --         { status = 'thirst', below = 1, rate = 3 },
        --     },
        --     effects = {
        --         { above = 30, speed = 0.85, notify = 'You feel sick, take some medicine' },
        --         { above = 70, speed = 0.7, damage = 1, interval = 10, walk = 'move_m@injured' },
        --     },
        -- },

        -- drunk = {
        --     label = 'Drunk',
        --     default = 0, max = 100, rate = -4,
        --     effects = {
        --         { above = 30, screen = 'spectator5', strength = 0.6, walk = 'move_m@drunk@slightlydrunk' },
        --         { above = 70, shake = 0.6, walk = 'move_m@drunk@verydrunk', ragdoll = 40 },
        --     },
        -- },
    },

    --@ Items that change statuses when used (food, water, medicine)
    --@   add      add to / subtract from a status          set    set it directly
    --@   clear    statuses reset to their defaults (cures), 'all' = every status
    --@   heal     add health    armor  add armour
    --@   consume  the item is used up. Default true
    --@   needs    only usable while a status meets a condition, for example { status = 'sick', above = 1 }
    --@   anim     'eat' | 'drink' | 'pill' | false animation while using
    --@   prop     model held during the animation
    --@   require  who may use it { jobs, ranks, groups, items, ... } same as outfits
    Items = {
        food_bread = { add = { hunger = 25 }, anim = 'eat', prop = 'prop_cs_burger_01' },
        food_water = { add = { thirst = 30 }, anim = 'drink', prop = 'prop_ld_flow_bottle' },
        --@ The names older ESX databases have
        bread = { add = { hunger = 25 }, anim = 'eat', prop = 'prop_cs_burger_01' },
        water = { add = { thirst = 30 }, anim = 'drink', prop = 'prop_ld_flow_bottle' },

        -- med_pain = { clear = { 'sick' }, needs = { status = 'sick', above = 1 }, anim = 'pill' },
        -- med_bandage = { heal = 25, anim = 'pill' },
        -- food_beer = { add = { thirst = 10, drunk = 25 }, anim = 'drink', prop = 'prop_amb_beer_bottle' },
        -- med_antidote = { clear = 'all', require = { jobs = { ambulance = 0 } } },
    },

    --@ Admin commands (false = disabled)
    Commands = {
        set = "setstatus", --@ /setstatus [id] [status] [value]
        heal = "healstatus", --@ /healstatus [id] resets every status to its default
        playtime = "playtime", --@ players see their own playtime and last login
    },
}
