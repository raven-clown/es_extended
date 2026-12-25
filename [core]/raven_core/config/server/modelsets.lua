--@ Lists of models for Entities.BlockedSets in config/server/anticheat.lua. A list does nothing until it is turned on there
--@ Names or hashes. Take out what a script of yours needs, or add lists of your own
Config.ModelSets = {
    --@ Planes, airships and the submarine, 35 meters and longer
    hugeVehicles = {
        'kosatka', 'cargoplane', 'cargoplane2', 'jet', 'blimp', 'blimp2', 'blimp3', 'alkonost', 'volatol', 'titan', 'titan2', 'bombushka',
    },

    --@ Ships, dock cranes, big wheels and windmills
    hugeScenery = {
        'apa_mp_apa_yacht', 'h4_mp_apa_yacht', 'm23_2_mp2023_02_additions_cargoship', 'imp_prop_ship_01a', 'gr_prop_damship_01a',
        'des_shipsink_01', 'des_shipsink_02', 'des_shipsink_03', 'des_shipsink_04', 'des_shipsink_05',
        'prop_dock_crane_01', 'prop_dock_crane_02', 'prop_dock_crane_04', 'p_ferris_wheel_amo_l', 'p_ferris_wheel_amo_l2',
        'prop_ld_ferris_wheel', 'prop_windmill_01',
    },

    --@ Large ramps, loops, tubes, road pieces, building blocks and giant balls of the stunt races, jumps of the arena. Leave it off when a race script on the client builds with them
    trackPieces = {
        'stt_prop_ramp_adj_hloop', 'stt_prop_ramp_adj_loop', 'stt_prop_ramp_jump_l', 'stt_prop_ramp_jump_xl', 'stt_prop_ramp_jump_xxl',
        'stt_prop_ramp_multi_loop_rb', 'stt_prop_ramp_spiral_l', 'stt_prop_ramp_spiral_l_l', 'stt_prop_ramp_spiral_l_m',
        'stt_prop_ramp_spiral_l_s', 'stt_prop_ramp_spiral_l_xxl', 'stt_prop_ramp_spiral_m', 'stt_prop_ramp_spiral_s',
        'stt_prop_ramp_spiral_xxl', 'ar_prop_ar_bblock_huge_01', 'ar_prop_ar_bblock_huge_02', 'ar_prop_ar_bblock_huge_03',
        'ar_prop_ar_bblock_huge_04', 'ar_prop_ar_bblock_huge_05', 'as_prop_as_bblock_huge_04', 'as_prop_as_bblock_huge_05',
        'bkr_prop_biker_bblock_huge_01', 'bkr_prop_biker_bblock_huge_02', 'bkr_prop_biker_bblock_huge_03', 'bkr_prop_biker_bblock_huge_04',
        'bkr_prop_biker_bblock_huge_05', 'bkr_prop_biker_bblock_xl1', 'bkr_prop_biker_bblock_xl2', 'bkr_prop_biker_bblock_xl3',
        'sr_prop_special_bblock_xl1', 'sr_prop_special_bblock_xl2', 'sr_prop_special_bblock_xl3', 'sr_prop_special_bblock_xl3_fixed',
        'stt_prop_stunt_bblock_huge_01', 'stt_prop_stunt_bblock_huge_02', 'stt_prop_stunt_bblock_huge_03', 'stt_prop_stunt_bblock_huge_04',
        'stt_prop_stunt_bblock_huge_05', 'stt_prop_stunt_bblock_xl1', 'stt_prop_stunt_bblock_xl2', 'stt_prop_stunt_bblock_xl3',
        'stt_prop_stunt_bowling_ball', 'stt_prop_stunt_jump_loop', 'stt_prop_stunt_landing_zone_01', 'stt_prop_stunt_soccer_ball',
        'stt_prop_stunt_soccer_lball', 'stt_prop_stunt_track_dwslope15', 'stt_prop_stunt_track_dwslope30', 'stt_prop_stunt_track_dwslope45',
        'stt_prop_stunt_track_dwturn', 'stt_prop_stunt_track_dwuturn', 'stt_prop_stunt_track_fork', 'stt_prop_stunt_track_funlng',
        'stt_prop_stunt_track_funnel', 'stt_prop_stunt_track_hill', 'stt_prop_stunt_track_hill2', 'stt_prop_stunt_track_jump',
        'stt_prop_stunt_track_slope15', 'stt_prop_stunt_track_slope30', 'stt_prop_stunt_track_slope45', 'stt_prop_stunt_track_start',
        'stt_prop_stunt_track_start_02', 'stt_prop_stunt_track_straight', 'stt_prop_stunt_track_straightice', 'stt_prop_stunt_track_turn',
        'stt_prop_stunt_track_turnice', 'stt_prop_stunt_track_uturn', 'stt_prop_stunt_tube_crn', 'stt_prop_stunt_tube_crn2',
        'stt_prop_stunt_tube_cross', 'stt_prop_stunt_tube_fork', 'stt_prop_stunt_tube_jmp', 'stt_prop_stunt_tube_jmp2',
        'stt_prop_stunt_tube_l', 'stt_prop_stunt_tube_m', 'stt_prop_stunt_wideramp', 'stt_prop_track_bend2_l', 'stt_prop_track_bend2_l_b',
        'stt_prop_track_bend_180d', 'stt_prop_track_bend_l', 'stt_prop_track_bend_l_b', 'stt_prop_track_chicane_l',
        'stt_prop_track_chicane_l_02', 'stt_prop_track_chicane_r', 'stt_prop_track_chicane_r_02', 'stt_prop_track_cross',
        'stt_prop_track_fork', 'stt_prop_track_funnel', 'stt_prop_track_start', 'stt_prop_track_start_02', 'stt_prop_track_straight_l',
        'stt_prop_track_straight_lm', 'stt_prop_track_tube_01', 'stt_prop_track_tube_02', 'sr_prop_spec_tube_l_01a',
        'sr_prop_spec_tube_l_02a', 'sr_prop_spec_tube_l_03a', 'sr_prop_spec_tube_l_04a', 'sr_prop_spec_tube_l_05a',
        'sr_prop_track_straight_l_d15', 'sr_prop_track_straight_l_d30', 'sr_prop_track_straight_l_d45', 'sr_prop_track_straight_l_d5',
        'sr_prop_track_straight_l_u15', 'sr_prop_track_straight_l_u30', 'sr_prop_track_straight_l_u45', 'sr_prop_track_straight_l_u5',
        'xs_prop_arena_jump_xl_01a', 'xs_prop_arena_jump_xl_01a_sf', 'xs_prop_arena_jump_xl_01a_wl', 'xs_prop_arena_jump_xxl_01a',
        'xs_prop_arena_jump_xxl_01a_sf', 'xs_prop_arena_jump_xxl_01a_wl',
    },
}
