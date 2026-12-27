# Item names

The example configs of release 1.0.0 used other item names. This is the list from old to new, for a server that has the old ones in its database.

## What to do on a server that runs already

Keep your own configs. A config with the old names works as before, nothing in the scripts asks for a new name.

When you take the new example configs over the old ones, the items in them have to be in your `items` table. Import [`examples.sql`](../examples.sql) for that. Players still have the old items in their bags then, so either keep the old names in the configs or rename the items yourself, everywhere they are kept: `items`, the bags of players, vaults, trunks and the tables of raven_expire. No script and no migration does that for you, make a backup first.

Cards that run out need care: raven_expire only looks at names that are in its `config/config.items.lua`. Leave the old names in that list until the last card with one has run out, otherwise it stays forever.

Shops, sets, machines and packages have new names too. Limits, stock, guarantees and boxes of players are kept under those names, so they start again when the names change.

## Items

| Old | New |
| --- | --- |
| `bread`, `water` | `food_bread`, `food_water`. The old two still fill hunger and thirst |
| `bandage` | `med_bandage` |
| `medikit`, `i_medkit` | `med_kit` |
| `i_saline`, `i_pain`, `i_bodybag` | `med_saline`, `med_pain`, `med_bodybag` |
| `i_aed`, `i_aed_all` | `med_aed`, `med_aed_area` |
| `phone`, `phone_pro_max` | `tool_phone` |
| `radio` | `tool_radio` |
| `fixkit`, `repairkit`, `i_repair` | `tool_fixkit` |
| `i_repair_e` | `tool_fixkit_city` |
| `lockpick`, `pliers`, `hammer`, `blowtorch` | `tool_lockpick`, `tool_pliers`, `tool_hammer`, `tool_blowtorch` |
| `i_armor`, `i_dive_e` | `gear_armor`, `gear_dive` |
| `i_ammo_shotgun`, `i_ammo_rev` | `ammo_shotgun`, `ammo_revolver` |
| `fas_example_backpack`, `fas_example_radio`, `fas_example_pair` | `wear_backpack`, `wear_radio`, `wear_cuffs` |
| `i_tomtun` | `wear_costume` |
| `iron`, `copper`, `plastic`, `glass`, `fabric` | `mat_iron`, `mat_copper`, `mat_plastic`, `mat_glass`, `mat_fabric` |
| `work_stone`, `work_tree` | `mat_stone`, `mat_wood` |
| `work_scr_steel`, `scr_steel` | `mat_scrap` |
| `steel_parts` | `mat_parts` |
| `work_rice`, `work_shoyu` | `farm_rice`, `farm_soy` |
| `work_shellfish`, `work_seaweed`, `work_shrimp`, `work_crab`, `work_squid` | `sea_shellfish`, `sea_seaweed`, `sea_shrimp`, `sea_crab`, `sea_squid` |
| `work_fish_1`, `work_fish_2`, `work_fish_3`, `work_salmon` | `sea_mackerel`, `sea_sardine`, `sea_bass`, `sea_salmon` |
| `b_cocain` | `drug_coca` |
| `card_newplayer`, `card_premium_v2` | `card_new`, `card_premium2` |
| `card_reskin`, `fas_booster` | `card_look`, `card_booster` |
| `doo_vip_1` to `doo_vip_30` | `box_vip_1d` to `box_vip_30d` |
| `box_x2_3hr`, `box_x2_1` to `box_x2_30` | `box_x2_3h`, `box_x2_1d` to `box_x2_30d` |
| `box_card_new`, `box_booster` | `box_new_7d`, `box_booster_30d` |
| `doo_premium`, `doo_premium_v2` | `box_premium_31d`, `box_premium2_31d` |
| `doo_premium_max`, `doo_premium_max_v2` | `box_premium_max_31d`, `box_premium2_max_31d` |
| `box_fmj`, `box_sandking`, `box_gtb2` | `box_car_fmj_14d`, `box_car_sandking_14d`, `box_car_gtb_14d` |
| `doo_car_99`, `doo_car_259`, `doo_car_499`, `doo_car_799`, `doo_car_1299` | `box_car_shabu_1d`, `box_car_shabu_3d`, `box_car_shabu_7d`, `box_car_shabu_15d`, `box_car_shabu_30d` |
| `box_boat3`, `box_boat5`, `box_boat7` | `box_boat_3d`, `box_boat_5d`, `box_boat_7d` |
| `box_bottle`, `box_pool` | `box_bottle_10d`, `box_cue_10d` |
| `starter_box`, `newcomer_set`, `tool_choice`, `surprise_bag` | `box_starter`, `box_newcomer`, `box_tools`, `box_surprise` |
| `supply_cards`, `supply_box`, `street_case`, `weapon_crate` | `box_cards`, `box_supply`, `box_street`, `box_weapon` |
| `holiday_crate`, `tarot_deck` | `box_holiday`, `box_tarot` |
| `holiday_key`, `gate_key`, `scratch_ticket` | `key_holiday`, `key_gate`, `ticket_scratch` |

`card_vip`, `card_x2`, `card_premium`, `card_unlock`, `card_unjail_*`, `coin_exp`, `box_pain`, `box_aed` and `box_armor` kept their names.

## Other names in the configs

| Where | Old | New |
| --- | --- | --- |
| raven_gameshop, sets | `surprise_box`, `holiday_keys`, `point_shop`, `black_market` | `lucky`, `shop_keys`, `shop_points`, `shop_black` |
| raven_gameshop, sets | `lucky_slots`, `fortune_wheel`, `fortune_sticks`, `coin_toss`, `ticket_board` | `game_slots`, `game_wheel`, `game_sticks`, `game_coin`, `game_board` |
| raven_gameshop, machines | `gachapon`, `arcade`, `fortune`, `black_dealer`, `shop_counter`, `holiday_stand` | `stand_gacha`, `stand_slots`, `stand_fortune`, `stand_black`, `stand_counter`, `stand_holiday` |
| raven_gameshop, packages and promotions | `starter_pack`, `holiday_pack`, `holidays`, `night_sale` | `pack_starter`, `pack_holiday`, `sale_holiday`, `sale_night` |
| raven_economy, shops | `economy`, `economy_fish`, `fence` | `buyer_seafood`, `buyer_fish`, `buyer_fence` |
| raven_economy, shops | `corner_store`, `workshop_exchange`, `harbor_missions` | `shop_corner`, `swap_workshop`, `daily_harbor` |
| raven_economy, offers | `seafood_set`, `water_pack`, `steel_parts` | `set_seafood`, `pack_water`, `make_parts` |
| raven_crafting, guarantee | `fixkit` | `tool_fixkit` |
| raven_banking, places | `mechanic_sign` | `sign_mechanic` |
