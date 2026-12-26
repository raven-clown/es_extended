local HASHES <const> = {
    WEAPON_BAT = -1786099057,
    WEAPON_BAT_LV1 = 11,
    WEAPON_BAT_GOLD = 12,
    WEAPON_BAT_GOLD_LV2 = 13,
    WEAPON_BATTLEAXE = 14,
    WEAPON_PISTOL = 15,
}
local BAT <const> = HASHES.WEAPON_BAT & 0xFFFFFFFF
local warnings

local function boot(melee, own)
    warnings = {}
    joaat = function(name) return HASHES[name] or 99 end
    Console = { warning = function(_, text, ...) warnings[#warnings + 1] = text:format(...) end }
    Config = { AntiCheat = { Melee = melee }, Weapons = own }
    Core = {}
    load_module("raven_core/server/modules/meleeweapons.lua")
    return Core.MeleeWeapons
end

local OWN <const> = {
    { name = "WEAPON_BAT" }, { name = "WEAPON_BAT_LV1" }, { name = "WEAPON_BATTLEAXE" }, { name = "WEAPON_PISTOL" },
}

test("a_variant_counts_as_the_weapon_it_is_named_after", function()
    eq(boot({ Weapons = { "WEAPON_BAT" } }, OWN), { [BAT] = BAT, [11] = BAT })
end)

test("a_name_that_only_starts_the_same_is_another_weapon", function()
    local list = boot({ Weapons = { "WEAPON_BAT" } }, OWN)
    eq({ list[14], list[15] }, {})
end)

test("variants_can_be_turned_off", function()
    eq(boot({ Weapons = { "WEAPON_BAT" }, Variants = false }, OWN), { [BAT] = BAT })
end)

test("a_variant_in_the_list_stands_for_itself_and_for_its_own", function()
    local own = { { name = "WEAPON_BAT_GOLD" }, { name = "WEAPON_BAT_GOLD_LV2" }, { name = "WEAPON_BAT_LV1" } }
    for _, order in ipairs({ { "WEAPON_BAT", "WEAPON_BAT_GOLD" }, { "WEAPON_BAT_GOLD", "WEAPON_BAT" } }) do
        eq(boot({ Weapons = order }, own), { [BAT] = BAT, [11] = BAT, [12] = 12, [13] = 12 })
    end
end)

test("upper_and_lower_case_are_the_same", function()
    eq(boot({ Weapons = { "WEAPON_BAT" } }, { { name = "weapon_bat_lv1" } })[11], BAT)
end)

test("numbers_and_missing_lists_work", function()
    eq(boot({ Weapons = { 15, -1786099057 } }, OWN), { [15] = 15, [BAT] = BAT })
    eq(boot({ Weapons = { "WEAPON_BAT" } }, nil), { [BAT] = BAT })
    eq(boot({}, { {}, { name = 5 } }), { [99] = 99 }, "bare hands without a list")
    eq(boot(nil, OWN), { [99] = 99 })
end)

test("an_entry_that_does_not_fit_is_named", function()
    eq(boot({ Weapons = { "WEAPON_BAT", true, 1.5 } }, OWN), { [BAT] = BAT, [11] = BAT })
    eq(warnings, { "Melee.Weapons takes weapon names, true does not fit", "Melee.Weapons takes weapon names, 1.5 does not fit" })
end)
