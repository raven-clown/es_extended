--@ The poses, in the order of the list. Both sides read this file, so give everyone the same one.
--@
--@ key        its name for commands, exports and the text pose_<key> in config.locale.lua
--@ label      a text in place of the one in config.locale.lua
--@ who        "dead", "alive" or "any"
--@ distance   metres to the other player
--@ hands      true: both hands are full, see Config.Blocked.hands
--@ blocked    more controls of the game that do nothing for the carrier, { 21 } is sprinting
--@ vehicle    true: a body stays with its carrier in a vehicle. { bone, pos, rot } is another place for it in there.
--@            In every other pose the carrier puts the player down
--@ cuffed     true: only for somebody in handcuffs, see IsCuffed in config.functions.server.lua. It ends when they come off, who is
--@            carried can not get off, and only the export of the server begins it: it is not in the list and no command knows it
--@ enabled    false leaves the pose out
--@ carrier    { dict, clip, flag } the animation of who carries, nil for none
--@ carried    { dict, clip, flag, bone, pos, rot, walk } the animation of who is carried, and where they are on the carrier.
--@            bone is the id of a bone of the carrier, without it they hang on the middle of the carrier.
--@            walk = { dict, clip, flag } is played instead while the carrier moves.
--@            A dead ped plays no animation, the place counts for it as well

Config.Poses = {
    {
        key = "body",
        who = "dead",
        distance = 3.0,
        vehicle = true,
        carried = { dict = "nm", clip = "firemans_carry", flag = 33, bone = 0, pos = vector3(0.27, 0.15, 0.7), rot = vector3(0.0, 0.0, 180.0) },
    },
    {
        key = "arms",
        who = "alive",
        distance = 2.0,
        hands = true,
        carrier = { dict = "anim@heists@box_carry@", clip = "idle", flag = 51 },
        carried = { dict = "amb@code_human_in_car_idles@generic@ps@base", clip = "base", flag = 33, pos = vector3(0.0, 0.38, 0.11), rot = vector3(0.0, 0.0, 90.0) },
    },
    {
        key = "piggyback",
        who = "alive",
        distance = 2.0,
        hands = true,
        carrier = { dict = "anim@arena@celeb@flat@paired@no_props@", clip = "piggyback_c_player_a", flag = 49 },
        carried = { dict = "amb@prop_human_seat_computer@male@react_shock", clip = "forward", flag = 33, pos = vector3(0.0, -0.35, 0.11), rot = vector3(0.0, 0.0, 0.0) },
    },
    {
        key = "shoulder",
        who = "alive",
        distance = 2.0,
        hands = true,
        carrier = { dict = "missfinale_c2mcs_1", clip = "fin_c2_mcs_1_camman", flag = 49 },
        carried = { dict = "nm", clip = "firemans_carry", flag = 33, bone = 0, pos = vector3(0.27, 0.15, 0.63), rot = vector3(0.0, 0.0, 0.0) },
    },
    {
        --@ Walking somebody in handcuffs along, begun by raven_police
        key = "escort",
        who = "alive",
        cuffed = true,
        distance = 2.0,
        blocked = { 21, 22 },
        carried = {
            dict = "mp_arresting", clip = "idle", flag = 33, pos = vector3(0.2, 0.5, 0.0), rot = vector3(0.0, 0.0, 0.0),
            walk = { dict = "anim@move_m@prisoner_cuffed", clip = "walk", flag = 33 },
        },
    },
}
