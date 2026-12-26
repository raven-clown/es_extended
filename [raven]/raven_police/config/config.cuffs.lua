--@ Handcuffs. The server keeps who has them on, and looks at the distance, the duty and that both stand on their feet, before and while they
--@ are put on

Config.Cuffs = {
    --@ On and off for whoever stands closest. Players can change the key in the settings of the game
    command = "cuff",
    key = "J",

    distance = 1.5,     --@ meters
    on = 3.0,           --@ seconds until they are on
    off = 2.0,          --@ seconds until they are off

    --@ Which of these is enough to put handcuffs on somebody. All of them false: anybody can be handcuffed at any time
    needs = {
        hands = true,       --@ hands up, from raven_inventory
        fallen = true,      --@ lying on the ground, but alive
        stunned = true,     --@ hit with a stun gun by an officer
    },
    stun = 10,          --@ seconds somebody counts as stunned after the hit

    --@ Minutes in which somebody who left the game comes back in handcuffs, Features.cuff.rejoin
    rejoin = 10,
    --@ Minutes after which they come off by themselves. 0 never
    free = 0,

    --@ Controls of the game that do nothing in handcuffs, by their number: sprinting, jumping, getting into and out of vehicles, driving,
    --@ weapons, aiming, punching, cover, ducking and the phone of the game
    controls = {
        21, 22, 23, 24, 25, 27, 36, 37, 44, 45, 47, 58, 59, 63, 64, 71, 72, 75, 76, 140, 141, 142, 143, 257, 263, 264, 288,
    },
    --@ Resources that stay closed in handcuffs. Each one has the client export block(true or false), one that is not running is skipped
    block = {
        "raven_inventory", "raven_phone", "raven_keys", "raven_banking", "raven_billing", "raven_crafting", "raven_gameshop", "raven_gangsystem", "raven_market",
        "raven_stealjobs",
    },

    --@ How they stand in them, and what both do while they are put on: { dict, clip, flag }
    idle = { dict = "mp_arresting", clip = "idle", flag = 49 },
    officer = { dict = "mp_arrest_paired", clip = "cop_p2_back_right", flag = 16 },
    suspect = { dict = "mp_arrest_paired", clip = "crook_p2_back_right", flag = 32 },
    release = { dict = "mp_arresting", clip = "a_uncuff", flag = 16 },
}
