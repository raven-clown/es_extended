local BAT <const>, FIST <const>, GUN <const> = 1001, 1002, 1003
local OWN_BAT <const> = 1004
local HASHES <const> = { WEAPON_BAT = BAT, WEAPON_UNARMED = FIST, WEAPON_BAT_LV1 = OWN_BAT }
local HEAD <const>, SHOULDER <const> = 20, 10
local handlers, reports, warnings, replies, commands, exported, now, world

local function boot(heads, melee, anticheat)
    handlers, reports, warnings, replies, commands, exported, now = {}, {}, {}, {}, {}, {}, 100000
    world = { license = {}, heading = {}, at = {}, health = {}, vehicle = {}, attached = {}, npc = {}, exempt = {}, admin = {} }
    Config = { AntiCheat = anticheat or {} }
    Config.AntiCheat.Melee = melee or { Weapons = { "WEAPON_BAT", "WEAPON_UNARMED" } }
    Config.AntiCheat.Melee.Heads = heads
    Core = {
        IsPlayerAdmin = function(id) return world.admin[id] == true end,
        IsAntiCheatExempt = function(id, check) return world.exempt[id] == check end,
        Report = function(...) reports[#reports + 1] = { ... } return true end,
        HitEntity = function(data) return data.hitGlobalId or 0 end,
    }
    Console = {
        warning = function(_, text, ...) warnings[#warnings + 1] = text:format(...) end,
        reply = function(text, ...) replies[#replies + 1] = text:format(...) end,
    }
    joaat = function(name) return HASHES[name] or 1 end
    exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })
    RegisterCommand = function(name, fn, restricted) commands[name] = { fn, restricted } end
    GetGameTimer = function() return now end
    GetPlayerIdentifierByType = function(id) return world.license[tonumber(id)] or "license:" .. id end
    GetPlayerPing =function() return 40 end
    AddEventHandler = function(name, fn) handlers[name] = fn end
    GetPlayerPed = function(id) return id * 100 end
    NetworkGetEntityOwner = function(ped) return ped // 100 end
    DoesEntityExist = function() return true end
    IsPedAPlayer = function(ped) return not world.npc[ped] end
    GetEntityHealth = function(ped) return world.health[ped] or 200 end
    GetVehiclePedIsIn = function(ped) return world.vehicle[ped] or 0 end
    GetEntityAttachedTo = function(ped) return world.attached[ped] or 0 end
    GetEntityHeading = function(ped) return world.heading[ped] or 0.0 end
    GetEntityCoords = function(ped) return { x = 0.0, y = world.at[ped] or 0.0, z = 0.0 } end
    Config.Weapons = { { name = "WEAPON_BAT_LV1" } }
    load_module("raven_core/server/modules/meleeweapons.lua")
    load_module("raven_core/server/modules/meleeheads.lua")
end

--@ Heading 0 looks along +y, so the victim is right in front unless turned says otherwise
local function hit(attacker, victim, part, turned, gap, change)
    world.at[attacker * 100], world.at[victim * 100] = 0.0, gap or 1.0
    world.heading[attacker * 100] = turned or 0.0
    local data = { weaponType = BAT, hitGlobalId = victim * 100, hitComponent = part, weaponDamage = 10 }
    for k, v in pairs(change or {}) do data[k] = v end
    now = now + 500
    handlers.weaponDamageEvent(tostring(attacker), data)
end

--@ One hit in four on the head, always in front and close, between players nobody looks at
local function crowd(count, change)
    for i = 1, count do hit(50 + i % 7, 60 + i % 9, i % 4 == 0 and HEAD or SHOULDER, 0.0, 1.0, change) end
end

local ON <const> = { Enabled = true }

test("nothing_runs_until_it_is_turned_on", function()
    for _, value in ipairs({ false, "x", {}, { Enabled = false } }) do
        boot(value)
        eq(next(handlers), nil)
        eq(next(commands), nil)
        eq(next(exported), nil)
    end
    boot(ON, { Enabled = false })
    eq(next(handlers), nil)
    boot(ON, nil, { Enabled = false })
    eq(next(handlers), nil)
    boot(true)
    eq(handlers.weaponDamageEvent ~= nil, true)
end)

test("a_normal_fight_reports_nobody", function()
    boot(ON)
    crowd(6000)
    eq(reports, {})
end)

test("who_is_only_hit_on_the_shoulder_is_reported", function()
    boot(ON)
    crowd(400)
    for i = 1, 47 do hit(1 + i % 3, 7, SHOULDER) end
    eq(reports, {})
    for i = 48, 51 do hit(1 + i % 3, 7, SHOULDER) end
    eq(#reports, 1)
    eq({ reports[1][1], reports[1][2] }, { 7, "headNever" })
    eq(reports[1][3], "0 of 51 melee hits of 3 players on the head, 12 expected, ping 40")
end)

test("somebody_with_a_few_head_hits_is_fine", function()
    boot(ON)
    crowd(400)
    for i = 1, 300 do hit(1 + i % 3, 7, i % 12 == 0 and HEAD or SHOULDER) end
    eq(reports, {})
end)

test("one_or_two_players_can_not_get_a_victim_reported", function()
    boot(ON)
    crowd(400)
    for i = 1, 900 do hit(1 + i % 2, 7, SHOULDER) end
    eq(reports, {})
    boot(ON)
    crowd(400)
    hit(3, 7, SHOULDER)
    for i = 1, 200 do hit(1 + i % 2, 7, SHOULDER) end
    eq(reports, {}, "a single hit of a third one does not help")
end)

test("coming_back_does_not_make_somebody_a_new_attacker", function()
    boot(ON)
    crowd(400)
    for session = 1, 6 do
        world.license[session] = "license:same"
        for _ = 1, 17 do hit(session, 7, SHOULDER) end
        source = session
        handlers.playerDropped()
    end
    eq(reports, {})
end)

test("one_busy_attacker_does_not_outweigh_the_others", function()
    boot(ON)
    crowd(400)
    for _ = 1, 200 do hit(1, 7, SHOULDER) end
    for i = 1, 200 do hit(2 + i % 2, 7, i % 5 == 0 and HEAD or SHOULDER) end
    eq(reports, {})
end)

test("hits_without_damage_or_from_another_place_do_not_count", function()
    boot(ON)
    crowd(400)
    for i = 1, 90 do hit(1 + i % 3, 7, SHOULDER, 0.0, 1.0, { overrideDefaultDamage = true, weaponDamage = 0 }) end
    for i = 1, 90 do hit(1 + i % 3, 7, SHOULDER, 0.0, 3000.0) end
    eq(reports, {})
    eq(exported.getMeleeStats().hits, 400)
end)

test("somebody_who_goes_on_for_hours_is_still_reported", function()
    boot({ Enabled = true, Often = false })
    crowd(600)
    for i = 1, 3000 do hit(1, 60 + i % 5, HEAD, 110.0) end
    eq(#reports, 100)
end)

test("one_player_can_not_move_what_is_normal", function()
    boot({ Enabled = true, Often = false })
    for i = 1, 900 do hit(50 + i % 7, 60 + i % 9, HEAD, i % 10 < 3 and 110.0 or 0.0) end
    for i = 1, 6000 do hit(2, 60 + i % 5, HEAD) end
    for i = 1, 30 do hit(1, 60 + i % 5, HEAD, i % 10 < 4 and 110.0 or 0.0) end
    eq(reports, {})
    boot({ Enabled = true, Often = false })
    crowd(400)
    for i = 1, 6000 do hit(2, 60 + i % 5, HEAD) end
    for i = 1, 200 do hit(3 + i % 5, 7, i % 5 == 0 and HEAD or SHOULDER) end
    eq(reports, {})
end)

test("one_player_can_not_make_head_hits_look_normal_where_they_are_rare", function()
    for _, sessions in ipairs({ 1, 6 }) do
        boot({ Enabled = true, Often = false })
        for i = 1, 400 do hit(50 + i % 7, 60 + i % 9, i % 50 == 0 and HEAD or SHOULDER) end
        for session = 1, sessions do
            world.license[20 + session] = "license:same"
            for i = 1, 60 do hit(20 + session, 60 + i % 9, HEAD) end
            source = 20 + session
            handlers.playerDropped()
        end
        for i = 1, 300 do hit(1 + i % 6, 7, i % 50 == 0 and HEAD or SHOULDER) end
        eq(reports, {})
    end
end)

test("a_report_takes_as_many_attackers_as_the_config_says", function()
    boot({ Enabled = true, Never = { Attackers = 10 } })
    for i = 1, 600 do hit(50 + i % 7, 60 + i % 9, i % 2 == 0 and HEAD or SHOULDER) end
    for i = 1, 400 do hit(1 + i % 9, 80, SHOULDER) end
    eq(reports, {})
    for _ = 1, 5 do hit(10, 80, SHOULDER) end
    eq(#reports, 1)
end)

test("a_high_expected_number_is_still_reached", function()
    boot({ Enabled = true, Never = { Expected = 300, Attackers = 3 } })
    crowd(400)
    for i = 1, 1300 do hit(1 + i % 3, 7, SHOULDER) end
    eq(#reports, 1)
end)

test("nobody_is_judged_before_there_is_something_to_compare_with", function()
    boot(ON)
    crowd(200)
    for i = 1, 90 do hit(1 + i % 3, 7, SHOULDER) end
    for _ = 1, 90 do hit(1, 8, HEAD, 120.0) end
    eq(reports, {})
end)

test("a_game_that_never_names_the_head_reports_nobody", function()
    boot(ON)
    for i = 1, 3000 do hit(50 + i % 7, 60 + i % 9, 0) end
    for i = 1, 400 do hit(1 + i % 3, 7, 0) end
    eq(reports, {})
end)

test("weapons_are_compared_with_themselves", function()
    boot(ON)
    for i = 1, 400 do hit(50 + i % 7, 60 + i % 9, SHOULDER, 0.0, 1.0, { weaponType = FIST }) end
    crowd(400)
    for i = 1, 400 do hit(1 + i % 3, 7, SHOULDER, 0.0, 1.0, { weaponType = FIST }) end
    eq(reports, {})
end)

test("head_hits_from_a_wide_angle_are_reported", function()
    boot(ON)
    crowd(600)
    for i = 1, 29 do hit(1, 60 + i % 5, HEAD, i % 2 == 0 and 110.0 or 0.0) end
    eq(reports, {})
    hit(1, 60, HEAD, 250.0)
    eq(#reports, 1)
    eq({ reports[1][1], reports[1][2] }, { 1, "headWide" })
    eq(reports[1][3], "15 of 30 melee head hits from over 60 degrees or 2.5 m, 0.0 expected, ping 40")
end)

test("head_hits_from_far_are_reported", function()
    boot(ON)
    crowd(600)
    for i = 1, 30 do hit(1, 60 + i % 5, HEAD, 0.0, 3.5) end
    eq(#reports, 1)
    eq(reports[1][2], "headWide")
end)

test("body_hits_from_a_wide_angle_do_not_count", function()
    boot(ON)
    crowd(600)
    for i = 1, 300 do hit(1, 60 + i % 5, i % 4 == 0 and HEAD or SHOULDER, i % 4 == 0 and 0.0 or 110.0) end
    eq(reports, {})
end)

test("what_everybody_does_is_normal", function()
    boot(ON)
    for i = 1, 900 do hit(50 + i % 7, 60 + i % 9, HEAD, i % 2 == 0 and 110.0 or 0.0) end
    for i = 1, 90 do hit(1, 60 + i % 5, HEAD, i % 2 == 0 and 110.0 or 0.0) end
    eq(reports, {})
end)

test("somebody_who_does_it_most_of_the_time_can_not_hide_in_the_average", function()
    boot({ Enabled = true, Wide = { Baseline = 50 } })
    crowd(240)
    for i = 1, 300 do hit(1, 60 + i % 5, HEAD, 110.0) end
    eq(#reports > 0, true)
    eq(reports[1][1], 1)
end)

--@ share is how many of ten hits land on the head
local function fighter(id, count, share, victims, change)
    for i = 1, count do hit(id, 60 + i % (victims or 5), i % 10 < share and HEAD or SHOULDER, 0.0, 1.0, change) end
end

test("who_hits_nearly_only_the_head_is_reported", function()
    boot(ON)
    crowd(800)
    fighter(1, 99, 9)
    eq(reports, {})
    fighter(1, 1, 9)
    eq(#reports, 1)
    eq({ reports[1][1], reports[1][2] }, { 1, "headOften" })
    eq(reports[1][3], "90 of 100 melee hits on 5 players on the head, 25 expected, ping 40")
end)

test("somebody_who_is_good_at_it_is_fine", function()
    boot(ON)
    crowd(800)
    fighter(1, 3000, 6)
    eq(reports, {})
end)

test("hitting_the_same_few_players_is_not_judged", function()
    boot(ON)
    crowd(800)
    fighter(1, 3000, 10, 3)
    eq(reports, {})
    for _ = 1, 24 do hit(1, 80, HEAD) end
    eq(reports, {})
    hit(1, 80, HEAD)
    eq(#reports, 1)
end)

test("a_victim_who_comes_back_is_not_a_new_one", function()
    boot(ON)
    crowd(800)
    for victim = 30, 40 do
        world.license[victim] = "license:same"
        for _ = 1, 30 do hit(1, victim, HEAD) end
        source = victim
        handlers.playerDropped()
    end
    eq(reports, {})
end)

test("where_everybody_hits_the_head_nobody_is_reported", function()
    boot(ON)
    for i = 1, 900 do hit(50 + i % 7, 60 + i % 9, i % 20 == 0 and SHOULDER or HEAD) end
    fighter(1, 500, 10)
    eq(reports, {})
end)

test("half_of_all_hits_on_the_head_is_still_told_from_all_of_them", function()
    boot(ON)
    for i = 1, 900 do hit(50 + i % 7, 60 + i % 9, i % 2 == 0 and HEAD or SHOULDER) end
    fighter(1, 100, 10)
    eq(#reports, 1)
end)

local function reportsOf(id)
    local count = 0
    for _, entry in ipairs(reports) do count = count + (entry[1] == id and 1 or 0) end
    return count
end

test("one_player_can_not_get_another_attacker_reported", function()
    boot({ Enabled = true, Never = false })
    for i = 1, 240 do hit(50 + i % 4, 60 + i % 9, i % 20 < 3 and SHOULDER or HEAD) end
    for i = 1, 6000 do hit(2, 60 + i % 9, SHOULDER) end
    for i = 1, 1000 do hit(1, 60 + i % 5, i % 20 == 0 and SHOULDER or HEAD) end
    eq(reports, {})
end)

test("one_player_can_not_make_hitting_the_head_normal", function()
    boot(ON)
    crowd(800)
    for i = 1, 6000 do hit(2, 60 + i % 9, HEAD) end
    fighter(1, 100, 10)
    eq(reportsOf(1), 1)
end)

test("the_judged_player_is_never_left_out_twice", function()
    boot({ Enabled = true, Never = false })
    for i = 1, 60 do hit(1, 60 + i % 5, SHOULDER) end
    crowd(800)
    fighter(1, 400, 10)
    eq(reports[1][3], "100 of 100 melee hits on 5 players on the head, 25 expected, ping 40")
end)

test("who_comes_back_is_judged_all_the_same", function()
    boot(ON)
    crowd(800)
    for session = 1, 4 do
        world.license[session] = "license:same"
        fighter(session, 25, 10)
        source = session
        handlers.playerDropped()
    end
    eq(#reports, 1)
    eq({ reports[1][1], reports[1][2] }, { 4, "headOften" })
end)

test("what_somebody_did_long_ago_is_forgotten", function()
    boot(ON)
    crowd(800)
    fighter(1, 60, 10)
    for _ = 1, 2 do
        now = now + 7 * 3600000
        hit(3, 60, SHOULDER)
    end
    fighter(1, 99, 10)
    eq(reports, {})
    fighter(1, 1, 10)
    eq(#reports, 1)
end)

test("it_takes_exactly_as_many_players_as_the_config_says", function()
    for _, case in ipairs({ { 100, 3 }, { 100, 6 }, { 100, 30 }, { 100, 60 }, { 30, 20 } }) do
        for less = 1, 0, -1 do
            boot({ Enabled = true, Never = false, Often = { Hits = case[1], Victims = case[2] } })
            for i = 1, 800 do hit(50 + i % 7, 300 + i % 9, i % 4 == 0 and HEAD or SHOULDER) end
            fighter(1, 1000, 10, case[2] - less)
            eq(#reports > 0, less == 0, ("%d hits, %d players, %d less"):format(case[1], case[2], less))
        end
    end
end)

test("admins_and_exempt_players_can_hit_the_head", function()
    for _, change in ipairs({ "exempt", "admin" }) do
        boot(ON)
        crowd(800)
        world[change][1] = change == "exempt" and "melee" or true
        fighter(1, 300, 10)
        eq(reports, {})
    end
end)

test("own_variants_are_compared_with_the_weapon_they_are_named_after", function()
    boot(ON)
    crowd(800)
    fighter(1, 100, 9, 5, { weaponType = OWN_BAT })
    eq(#reports, 1)
    eq(exported.getMeleeStats().hits, 900)
end)

test("more_victims_than_hits_can_not_be_asked_for", function()
    boot({ Enabled = true, Often = { Hits = 30, Victims = 40 } })
    eq(warnings, { "Melee.Heads.Often.Victims can not be over Hits, 30 is used" })
end)

test("some_hits_do_not_count", function()
    boot(ON)
    crowd(600)
    local before = exported.getMeleeStats().hits
    hit(1, 7, HEAD, 0.0, 1.0, { weaponType = GUN })
    hit(1, 7, HEAD, 0.0, 1.0, { weaponType = "x" })
    hit(1, 7, HEAD, 0.0, 1.0, { canceled = true })
    hit(1, 7, HEAD, 0.0, 1.0, { hitGlobalId = 0 })
    hit(1, 7, "x")
    hit(1, 7, 1.5)
    hit(1, 7, 5000)
    hit(1, 1, HEAD)
    world.npc[700] = true
    hit(1, 7, HEAD)
    world.npc[700], world.health[700] = nil, 0
    hit(1, 7, HEAD)
    world.health[700], world.vehicle[700] = nil, 5
    hit(1, 7, HEAD)
    world.vehicle[700], world.attached[100] = nil, 5
    hit(1, 7, HEAD)
    world.attached[100] = nil
    handlers.weaponDamageEvent("1", nil)
    handlers.weaponDamageEvent(nil, {})
    eq(exported.getMeleeStats().hits, before)
    hit(1, 7, HEAD)
    eq(exported.getMeleeStats().hits, before + 1)
    now = now - 450
    hit(1, 7, HEAD)
    eq(exported.getMeleeStats().hits, before + 1, "one swing counts once")
end)

test("exempt_players_and_admins_are_left_out", function()
    for _, change in ipairs({ "exempt", "admin" }) do
        boot(ON)
        crowd(600)
        world[change][7] = change == "exempt" and "melee" or true
        world[change][1] = world[change][7]
        for i = 1, 200 do hit(1 + i % 3, 7, SHOULDER) end
        for i = 1, 60 do hit(1, 60 + i % 5, HEAD, 110.0) end
        eq(reports, {})
    end
    boot(ON, nil, { ExemptAdmins = false })
    crowd(600)
    world.admin[1] = true
    for i = 1, 30 do hit(1, 60 + i % 5, HEAD, 110.0) end
    eq(#reports, 1)
end)

test("an_exempt_victim_is_left_out_whoever_hits", function()
    boot(ON)
    crowd(600)
    world.exempt[7] = "melee"
    for i = 1, 200 do hit(1 + i % 3, 7, SHOULDER) end
    eq(reports, {})
    world.exempt[7] = nil
    for i = 1, 60 do hit(1 + i % 3, 7, SHOULDER) end
    eq(#reports, 1)
end)

test("coming_back_does_not_start_the_other_two_over", function()
    boot({ Enabled = true, Often = false })
    crowd(600)
    for i = 1, 29 do hit(1, 60 + i % 5, HEAD, 110.0) end
    source = 1
    handlers.playerDropped()
    hit(1, 60, HEAD, 110.0)
    eq(#reports, 1)
    eq(reports[1][2], "headWide")
    for i = 1, 30 do hit(2 + i % 3, 7, SHOULDER) end
    source = 7
    handlers.playerDropped()
    for i = 1, 21 do hit(2 + i % 3, 7, SHOULDER) end
    eq(#reports, 2)
    eq({ reports[2][1], reports[2][2] }, { 7, "headNever" })
end)

test("the_next_player_with_the_same_id_starts_fresh", function()
    boot(ON)
    crowd(600)
    for i = 1, 29 do hit(1, 60 + i % 5, HEAD, 110.0) end
    source = 1
    handlers.playerDropped()
    world.license[1] = "license:other"
    hit(1, 60, HEAD, 110.0)
    eq(reports, {})
end)

test("every_check_has_its_own_switch", function()
    boot({ Enabled = true, Never = false, Wide = { Enabled = false }, Often = false })
    crowd(600)
    for i = 1, 200 do hit(1 + i % 3, 7, SHOULDER) end
    for i = 1, 60 do hit(1, 60 + i % 5, HEAD, 110.0) end
    eq(reports, {})
    eq(exported.getMeleeStats().hits, 860, "the numbers are still collected")
end)

test("the_numbers_say_where_hits_land_and_from_where", function()
    boot(ON)
    hit(1, 7, HEAD, 0.0, 1.2)
    hit(1, 7, SHOULDER, 100.0, 2.6)
    hit(1, 7, HEAD, 200.0, 5.0)
    local stats = exported.getMeleeStats()
    eq({ stats.hits, stats.heads }, { 3, 2 })
    eq(stats.parts, { [HEAD] = 2, [SHOULDER] = 1 })
    eq(stats.angle, { { 1, 1 }, { 0, 0 }, { 0, 0 }, { 1, 0 }, { 0, 0 }, { 1, 1 } })
    eq(stats.distance, { { 0, 0 }, { 0, 0 }, { 1, 1 }, { 0, 0 }, { 0, 0 }, { 1, 0 }, { 0, 0 }, { 1, 1 } })
    eq(stats.side[6], { 3, 2 }, "the victim looks away from the attacker")
end)

test("the_command_is_for_the_server_console", function()
    boot(ON)
    commands.meleestats[1](0)
    eq(replies, { "No melee hits between players yet" })
    crowd(8)
    replies = {}
    commands.meleestats[1](5)
    eq(replies, {})
    eq(commands.meleestats[2], true)
    commands.meleestats[1](0)
    eq(replies[1], "8 melee hits between players, 2 on the head (25%)")
    eq(replies[2], "Attacker turned away 0 to 30 degrees: 8 hits, 25% on the head")
    hit(1, 7, HEAD, 0.0, 5.0)
    replies = {}
    commands.meleestats[1](0)
    eq(replies[5], "Distance 3.5 m or more: 1 hits, 100% on the head")
end)

test("one_part_can_be_a_plain_number", function()
    boot({ Enabled = true, Parts = SHOULDER })
    hit(1, 7, SHOULDER)
    eq(exported.getMeleeStats().heads, 1)
    boot({ Enabled = true, Parts = "head" })
    eq(#warnings, 1)
    hit(1, 7, HEAD)
    eq(exported.getMeleeStats().heads, 0)
end)

test("values_that_do_not_fit_are_named_and_replaced", function()
    boot({ Enabled = true, Parts = { "head" }, Never = { Expected = "many" }, Wide = { Angle = -5 } })
    eq(warnings, {
        "Melee.Heads.Never.Expected takes a number from 5, 12 is used",
        "Melee.Heads.Wide.Angle takes a number from 1, 60 is used",
        "Melee.Heads.Parts takes numbers from 0 to 255, head does not fit",
    })
    crowd(400)
    eq(exported.getMeleeStats().heads, 0, "no part that fits is left")
end)

test("all_reasons_are_guesses", function()
    Config, Core, Console = { AntiCheat = { Enabled = false } }, {}, { warning = function() end }
    load_module("raven_core/server/modules/guesses.lua")
    eq({ Core.GuessReasons.headNever, Core.GuessReasons.headWide, Core.GuessReasons.headOften }, { true, true, true })
end)

test("the_shipped_config_is_off_and_fits", function()
    vector3 = function() end
    joaat = function() return 1 end
    Config = {}
    local text = __read("raven_core/config/server/anticheat.lua"):gsub("`([^`]+)`", 'joaat("%1")')
    assert(load(text))()
    local shipped = Config.AntiCheat.Melee.Heads
    eq(shipped.Enabled, false)
    shipped.Enabled = true
    boot(shipped)
    eq(warnings, {})
    crowd(400)
    for i = 1, 60 do hit(1 + i % 3, 7, SHOULDER) end
    eq(#reports, 1)
end)

test("more_wide_hits_than_are_looked_at_can_not_be_asked_for", function()
    boot({ Enabled = true, Wide = { Heads = 30, Least = 40 } })
    eq(warnings, { "Melee.Heads.Wide.Least can not be over Heads, 30 is used" })
    crowd(600)
    for i = 1, 30 do hit(1, 60 + i % 5, HEAD, 110.0) end
    eq(#reports, 1)
end)
