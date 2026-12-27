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
        effect = { type = "client", name = "unjail", args = { seconds = minutes * 60, label = ("%d minutes less in jail"):format(minutes) } },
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
    tool_fixkit = {
        duration = 10000,
        label = "Repairing the vehicle",
        anim = repairAnim,
        block = { move = true, combat = true, vehicle = true },
        onFoot = true,
        target = "vehicle",
        distance = 4.0,
        driverFree = true,
        hood = true,
        effect = { type = "repair" },
    },
    tool_fixkit_city = {
        duration = 10000,
        label = "Repairing the vehicle",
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
    med_aed_area = {
        duration = 15000,
        label = "Using the defibrillator",
        anim = cprAnim,
        block = { combat = true, vehicle = true },
        onFoot = true,
        check = "on_land",
        effect = { type = "revive_near", radius = 10.0 },
    },
    med_bodybag = {
        duration = 7000,
        label = "Closing the body bag",
        anim = { dict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@", clip = "machinic_loop_mechandplayer", flag = 9 },
        block = { move = true, combat = true, vehicle = true },
        onFoot = true,
        target = "dead_player",
        distance = 3.0,
        require = Config.Agency,
        effect = { type = "client", name = "bodybag" },
    },
    ammo_shotgun = {
        duration = 0,
        require = Config.Agency,
        effect = { type = "ammo", weapon = "WEAPON_PUMPSHOTGUN", amount = 100 },
    },
    ammo_revolver = {
        duration = 0,
        effect = { type = "ammo", weapon = "WEAPON_REVOLVER_RT", amount = 6, max = 48 },
    },
    gear_dive = {
        duration = 0,
        consume = false,
        require = Config.Agency,
        check = "in_water",
        effect = { type = "client", name = "oxygen" },
    },
    wear_costume = {
        duration = 0,
        consume = false,
        effect = { type = "client", name = "ped", args = { ped = "5" } },
    },
    card_look = {
        duration = 0,
        onFoot = true,
        effect = { type = "reskin" },
    },
    box_pain = box("med_pain"),
    box_aed = box("med_aed"),
    box_armor = box("gear_armor"),
    card_unjail_5 = unjail(5),
    card_unjail_10 = unjail(10),
    card_unjail_15 = unjail(15),
    card_unjail_30 = unjail(30),
    card_unjail_60 = unjail(60),
}
