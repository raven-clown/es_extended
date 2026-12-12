--@ Character skin system built into the core, a drop-in replacement for esx_skin and skinchanger (turn those two off when this is on)
--@ The server owns skin data, clients cannot change it except through channels the server opens
--@ Data uses the old skinchanger keys (tshirt_1, torso_1, mask_1 ...), skins already in the database keep working
Config.Skin = {
    Enabled = true,

    --@ Model per sex value (0 = male, 1 = female)
    Models = {
        [0] = 'mp_m_freemode_01',
        [1] = 'mp_f_freemode_01',
    },
    --@ Extra models allowed in skin.model (for example animal peds or admin peds)
    ExtraModels = {
        -- ['a_c_husky'] = true,
    },

    --@ Starting skin for new characters (keys left out = 0)
    Default = {
        sex = 0,
        tshirt_1 = 15, torso_1 = 15, arms = 15, pants_1 = 21, shoes_1 = 34,
        helmet_1 = -1, glasses_1 = -1, ears_1 = -1, watches_1 = -1, bracelets_1 = -1,
    },

    --@ Skin edits from the player side (clothing shops, barbers, character creation)
    --@ A player can only submit a skin to save while the server has opened an "edit session" for them
    Edit = {
        --@ Edit session lifetime, seconds. Default | 600 @number
        Time = 600,
        --@ New characters (never saved a skin) get one edit session automatically. Default | true @boolean
        NewCharacter = true,
        --@ Open the built-in editor for new characters right away. Set false if another resource (identity / multichar) opens its own menu. Default | true @boolean
        NewCharacterMenu = true,
        --@ Clients may ask for an edit session themselves while standing in these zones (for shops written purely client side, such as the old esx_clotheshop)
        --@   keys = 'all' | 'clothes' | 'face' | { 'mask_1', 'mask_2' }
        Zones = {
            -- { coords = vector3(72.3, -1399.1, 28.4), radius = 12.0, keys = 'clothes' },
            -- { coords = vector3(-814.3, -183.8, 36.6), radius = 10.0, keys = 'face' },
        },
        --@ Allow asking for an edit session anywhere (not recommended, testing only). Default | false @boolean
        Anywhere = false,
    },

    --@ Temporary outfits sent by the client itself (for example old scripts calling skinchanger:loadClothes on the client)
    --@   'deny'    refused, only server resources calling xPlayer.setOutfit may do it (safest)
    --@   'clothes' only clothes and accessories are accepted, face, hair, sex and model cannot change
    --@ Default | 'clothes' @string
    ClientOutfits = 'clothes',

    --@ Ready-made outfits worn on top without saving to the skin, taking them off restores the previous clothes
    --@ Worn through an item (use to wear, use again to take off) or by another resource calling xPlayer.wearOutfit('name')
    --@   layer    outfit layer, outfits on the same layer replace each other (for example 'mask', 'uniform'). Left out = the outfit name
    --@   data     skin keys to put on top, a full outfit or a single piece
    --@   male / female  used instead of data when male and female values differ
    --@   item     item used to wear or take off this outfit
    --@   consume  the item is used up when worn (not returned when taken off). Default false. When false, running out of the item takes the outfit off
    --@   require  conditions that must all pass
    --@       jobs   = { police = 2 }            job and lowest grade
    --@                { police = { 3, 5, 9 } }  or list the allowed grades one by one, several jobs allowed
    --@       duty   = true                      must be on duty
    --@       groups = { admin = true }          permission groups
    --@       ranks  = { vip = 2 }               special rank and lowest level, not tied to jobs (config/server/ranks.lua), for outfits you sell
    --@       items  = { police_badge = 1 }      must carry these items (not consumed)
    --@       meta   = { vip = true }            values in player metadata (special states)
    --@       any    = { {conditions A}, {conditions B} }   passing any one set is enough
    --@   strict   take the outfit off as soon as a condition fails (job change, off duty, item gone). Default true
    Outfits = {
        -- mask_skull = { layer = 'mask', item = 'mask_skull', data = { mask_1 = 2, mask_2 = 0 } },

        -- police_patrol = {
        --     layer = 'uniform',
        --     item = 'uniform_police',
        --     require = { jobs = { police = 0 }, duty = true },
        --     male = { tshirt_1 = 58, tshirt_2 = 0, torso_1 = 55, torso_2 = 0, arms = 41, pants_1 = 25, pants_2 = 0, shoes_1 = 25, shoes_2 = 0 },
        --     female = { tshirt_1 = 35, tshirt_2 = 0, torso_1 = 48, torso_2 = 0, arms = 44, pants_1 = 34, pants_2 = 0, shoes_1 = 27, shoes_2 = 0 },
        -- },

        -- gold_suit = {
        --     layer = 'uniform',
        --     item = 'suit_gold',
        --     require = { ranks = { outfit_gold = 1 } },
        --     male = { torso_1 = 4, torso_2 = 2, pants_1 = 10, pants_2 = 2, shoes_1 = 10, shoes_2 = 0 },
        --     female = { torso_1 = 7, torso_2 = 2, pants_1 = 6, pants_2 = 2, shoes_1 = 6, shoes_2 = 0 },
        -- },

        -- police_swat = {
        --     layer = 'uniform',
        --     require = { any = { { jobs = { police = { 6, 7, 8, 9 } }, items = { swat_card = 1 } }, { groups = { admin = true } } } },
        --     data = { mask_1 = 52, torso_1 = 53, pants_1 = 31, shoes_1 = 24, bproof_1 = 16 },
        -- },
    },

    --@ Disguise check: nearby clients compare the clothes they actually see with what the server announced
    Verify = {
        Enabled = true,
        Interval = 4000, --@ Check nearby players every this many ms
        Distance = 40.0, --@ Only players within this range are checked
        MaxPlayers = 16, --@ Players checked per round
        Strikes = 3, --@ Consecutive mismatches before reporting
        Witnesses = 2, --@ Different witnesses needed before the server treats it as real
        Window = 120, --@ Witnesses are counted within this many seconds
        --@ After the first full set of witnesses the server resends the correct outfit to the target. Only if it still mismatches and witnesses report again is 'skin' flagged
        MaxTargets = 5, --@ Different players one witness may report in 10 minutes, beyond that reports are ignored and the witness is flagged 'skinReport'
        --@ Clothing slots checked (1 mask 3 arms 4 legs 6 shoes 7 neck 8 undershirt 9 armour 10 decals 11 top)
        --@ 2 (hair) and 5 (bags / parachutes the game puts on) are not checked by default
        Components = { 1, 3, 4, 6, 7, 8, 9, 10, 11 },
        --@ Prop slots checked (0 hat 1 glasses 2 ears 6 watch 7 bracelet). Props that fall off on their own do not count
        Props = { 1, 2, 6, 7 },
        --@ The player's own client checks itself and puts the correct clothes back automatically. Default | false @boolean
        --@ Turn on once no resource changes clothes with natives directly, bypassing the core
        SelfHeal = false,
    },

    --@ Commands (false = disabled)
    Commands = {
        skin = "skin", --@ admins open the skin editor for a player /skin [id]
        reload = "reloadskin", --@ players reload their own skin
    },
}
