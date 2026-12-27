--@ Every usable item. Fields:
--@ duration   ms the use takes. 0 is instant, the item is checked and used in one round trip
--@ label      text for the progress bar
--@ anim       { dict, clip, flag, every } every replays the clip each that many ms (looping CPR)
--@ block      { move, combat, vehicle } controls held while the use runs
--@ onFoot     refuse inside a vehicle
--@ target     "vehicle" (vehicle in front), "dead_player" (closest dead player) or nil
--@ distance   metres to the target, checked on the server
--@ driverFree the vehicle's driver seat must be empty
--@ hood       open the bonnet while the use runs
--@ require    raven_core requirement, for example Config.Agency or { jobs = { mechanic = 0 } }
--@ area       name from Config.Areas the player must stand in
--@ check      name from Config.ClientChecks run before the use starts
--@ consume    false keeps the item
--@ effect     what happens when the time is up:
--@   { type = "give", items = { name = count } }
--@   { type = "ammo", weapon = "WEAPON_X", amount = n, max = n }
--@   { type = "heal", amount = n }
--@   { type = "armour", amount = n }
--@   { type = "repair" }                    needs target = "vehicle"
--@   { type = "revive" }                    needs target = "dead_player"
--@   { type = "revive_near", radius = n }   every dead player around
--@   { type = "reskin" }                    the character creator, see Config.Hooks.Reskin
--@   { type = "client", name = "x", args = {} }  runs Config.ClientEffects.x on the user's client

local repairAnim = { dict = "mini@repair", clip = "fixing_a_player", flag = 49 }
local cprAnim = { dict = "mini@cpr@char_a@cpr_str", clip = "cpr_pumpchest", flag = 1, every = 800 }

local function unjail(minutes)
    return {
        duration = 0,
        effect = { type = "client", name = "unjail", args = { seconds = minutes * 60, label = ("UNJAIL %d MIN"):format(minutes) } },
    }
end

local function box(give)
    return {
        duration = 0,
        area = "council",
        effect = { type = "give", items = { [give] = 20 } },
    }
end

Config.Items = {
    i_repair = {
        duration = 10000,
        label = "REPAIR VEHICLE..",
        anim = repairAnim,
        block = { move = true, combat = true, vehicle = true },
        onFoot = true,
        target = "vehicle",
        distance = 4.0,
        driverFree = true,
        hood = true,
        effect = { type = "repair" },
    },
    i_repair_e = {
        duration = 10000,
        label = "REPAIR VEHICLE..",
        anim = repairAnim,
        block = { move = true, combat = true, vehicle = true },
        onFoot = true,
        target = "vehicle",
        distance = 4.0,
        driverFree = true,
        hood = true,
        require = Config.Agency,
        effect = { type = "repair" },
    },
    i_aed_all = {
        duration = 15000,
        label = "AED REVIVE..",
        anim = cprAnim,
        block = { combat = true, vehicle = true },
        onFoot = true,
        check = "on_land",
        effect = { type = "revive_near", radius = 10.0 },
    },
    i_bodybag = {
        duration = 7000,
        label = "USE BODYBAG..",
        anim = { dict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@", clip = "machinic_loop_mechandplayer", flag = 9 },
        block = { move = true, combat = true, vehicle = true },
        onFoot = true,
        target = "dead_player",
        distance = 3.0,
        require = Config.Agency,
        effect = { type = "client", name = "bodybag" },
    },
    i_ammo_shotgun = {
        duration = 0,
        require = Config.Agency,
        effect = { type = "ammo", weapon = "WEAPON_PUMPSHOTGUN", amount = 100 },
    },
    i_ammo_rev = {
        duration = 0,
        effect = { type = "ammo", weapon = "WEAPON_REVOLVER_RT", amount = 6, max = 48 },
    },
    i_dive_e = {
        duration = 0,
        consume = false,
        require = Config.Agency,
        check = "in_water",
        effect = { type = "client", name = "oxygen" },
    },
    i_tomtun = {
        duration = 0,
        consume = false,
        effect = { type = "client", name = "ped", args = { ped = "5" } },
    },
    card_reskin = {
        duration = 0,
        onFoot = true,
        effect = { type = "reskin" },
    },
    box_pain = box("i_pain"),
    box_aed = box("i_aed"),
    box_armor = box("i_armor"),
    card_unjail_5 = unjail(5),
    card_unjail_10 = unjail(10),
    card_unjail_15 = unjail(15),
    card_unjail_30 = unjail(30),
    card_unjail_60 = unjail(60),
}
