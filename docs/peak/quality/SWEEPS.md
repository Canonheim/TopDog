# The sweeps

Written by `python tools/peak/sweeps.py` (the five sweeps of QUALITY_TO_9_PLAN part 4) over the course as built. A hit is a place to look; the frame decides. The tool's docstring says what each sweep means.

| Biome | ZFIGHT | DEPTH | SKIN | STANDIN | CARD | FLOAT | SEAM |
|---|---|---|---|---|---|---|---|
| a0 La Estación | 0 | 0 | 4 | 0 | 0 | 0 | 0 |
| a1 La Mina Vieja | 0 | 15 | 22 | 0 | 3 | 0 | 0 |
| a2 Las Aguas Negras | 0 | 19 | 6 | 0 | 1 | 0 | 0 |
| a3 La Gruta de Cristal | 0 | 0 | 27 | 0 | 0 | 0 | 0 |
| a4 El Jardín de Hongos | 0 | 0 | 26 | 0 | 0 | 0 | 0 |
| a5 El Templo del Primer Perro | 0 | 18 | 12 | 0 | 0 | 0 | 0 |
| a6 La Chimenea | 0 | 0 | 9 | 0 | 3 | 0 | 0 |
| a7 Los Riscos del Viento | 0 | 0 | 24 | 7 | 0 | 0 | 0 |
| a8 El Teleférico | 0 | 13 | 16 | 0 | 0 | 0 | 0 |
| a9 El Glaciar | 0 | 2 | 31 | 6 | 0 | 0 | 4 |
| a10 La Cresta de la Tormenta | 0 | 0 | 19 | 0 | 0 | 0 | 0 |
| a11 La Cumbre | 2 | 2 | 53 | 34 | 8 | 0 | 1 |

## a0 La Estación

### SKIN (4)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a0 deco 180 | deco `mina_ride_bed_brow` | -152.9, -14.2 (z -2.0 .. 1.9) | drawn -158.0 .. -147.8 x -17.0 .. -11.4, its solid -158.0 .. -148.1 x -17.1 .. -12.0 (0.59 m off) |
| a0 deco 185 | deco `mina_ride_roof_foot` | -199.5, -20.9 (z -2.0 .. 1.9) | drawn -211.1 .. -188.0 x -24.5 .. -17.3, its solid -211.1 .. -188.0 x -24.0 .. -17.3 (0.52 m off) |
| a0 deco 278 | deco `dsc_buffer_stop` | -209.8, -28.6 (z -1.7 .. 1.7) | drawn -210.7 .. -209.0 x -29.1 .. -28.2, its solid -209.6 .. -209.0 x -29.0 .. -28.2 (1.10 m off) |
| a0 mover burro_town | mover `burro` | 17.4, 0.7 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x -0.0 .. 1.5 against its shapes -0.7 .. 1.1 x 0.0 .. 1.2 (0.30 m off) |

## a1 La Mina Vieja

### DEPTH (15)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a1 deco 55 | deco `stalactite_a` with deco `mina_rock_over_roof` (a1 deco 391) | -249.0, 32.4 (z -2.1 .. -1.3) | 0.10 m apart in depth, overlapping on screen |
| a1 deco 79 | deco `mine_fern_pale` with deco `mine_cave_rock` (a1 deco 76) | -313.2, -38.4 (z -1.4 .. -1.4) | 0.13 m apart in depth, overlapping on screen |
| a1 deco 99 | deco `mine_pile_twin` with solid `wood` (a1 solid 42) | -287.0, -47.2 (z -1.8 .. -1.4) | 0.20 m apart in depth, overlapping on screen |
| a1 deco 182 | deco `lantern_mine` with deco `mine_east_mass` (a1 deco 64) | -228.0, -17.2 (z -1.7 .. -1.5) | 0.26 m apart in depth, overlapping on screen |
| a1 deco 186 | deco `sign_pug_arrow_west` with deco `mine_east_mass` (a1 deco 64) | -233.2, -10.2 (z -1.4 .. -1.3) | 0.06 m apart in depth, overlapping on screen |
| a1 deco 220 | deco `sign_pug_skull` with deco `mine_east_mass` (a1 deco 64) | -250.4, -9.9 (z -1.4 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a1 deco 305 | deco `mine_post_tall` with deco `mine_upper_works_mass` (a1 deco 66) | -295.9, 37.7 (z -1.7 .. -1.3) | 0.11 m apart in depth, overlapping on screen |
| a1 deco 310 | deco `mine_lantern_bracket` with deco `mine_upper_works_mass` (a1 deco 66) | -288.5, 43.9 (z -1.4 .. -1.4) | 0.16 m apart in depth, overlapping on screen |
| a1 deco 311 | deco `lantern_hang` with deco `mine_upper_works_mass` (a1 deco 66) | -288.3, 43.6 (z -1.6 .. -1.3) | 0.08 m apart in depth, overlapping on screen |
| a1 deco 312 | deco `crate_ore` with deco `mine_upper_works_mass` (a1 deco 66) | -289.9, 40.9 (z -2.4 .. -1.4) | 0.17 m apart in depth, overlapping on screen |
| a1 deco 329 | deco `mine_ladder_snapped` with deco `mine_lining_derrumbe` (a1 deco 318) | -278.0, 51.9 (z -2.1 .. -2.1) | 0.27 m apart in depth, overlapping on screen |
| a1 deco 330 | deco `mine_ladder_snapped` with deco `mine_lining_derrumbe` (a1 deco 318) | -280.6, 54.3 (z -2.1 .. -2.1) | 0.26 m apart in depth, overlapping on screen |
| a1 deco 331 | deco `lantern_mine` with deco `mine_upper_works_mass` (a1 deco 66) | -280.8, 50.8 (z -1.9 .. -1.6) | 0.41 m apart in depth, overlapping on screen |
| a1 deco 357 | deco `cold_lantern` with deco `mine_upper_works_body` (a1 deco 69) | -285.2, 55.2 (z -2.0 .. -1.8) | 0.51 m apart in depth, overlapping on screen |
| a1 deco 369 | deco `mina_iron_ladder_1_12` with deco `esclusa_crane` (a1 deco 389) | -295.4, 76.2 (z -0.3 .. 0.0) | 0.91 m apart in depth, overlapping on screen |

### SKIN (22)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a1 deco 67 | deco `mine_throat_west` | -309.8, 10.0 (z -1.2 .. 1.5) | drawn -317.1 .. -302.6 x -54.0 .. 73.9, its solid -312.4 .. -303.0 x -54.0 .. 73.0 (4.70 m off) |
| a1 deco 66 | deco `mine_upper_works_mass` | -283.8, 55.5 (z -1.2 .. 1.3) | drawn -297.0 .. -270.6 x 38.0 .. 73.0, its solid -297.0 .. -273.5 x 38.0 .. 73.0 (2.90 m off) |
| a1 deco 65 | deco `mine_chamber_roof` | -240.2, 22.6 (z -1.2 .. 1.3) | drawn -273.5 .. -207.0 x 3.1 .. 42.0, its solid -273.5 .. -211.0 x 13.0 .. 42.0 (9.90 m off) |
| a1 deco 63 | deco `mine_el_diente` | -263.9, -13.0 (z -3.2 .. 1.2) | drawn -273.2 .. -254.6 x -50.1 .. 24.2, its solid -267.9 .. -256.9 x -42.5 .. 22.7 (7.63 m off) |
| a1 deco 64 | deco `mine_east_mass` | -229.0, -24.9 (z -1.2 .. 1.1) | drawn -251.0 .. -207.0 x -54.0 .. 4.3, its solid -251.0 .. -207.0 x -54.0 .. 17.5 (13.17 m off) |
| a1 deco 1 | deco `mina_gallery_beam_end` | -214.4, -26.4 (z -1.6 .. 1.2) | drawn -214.6 .. -214.2 x -27.9 .. -24.8, its solid -214.6 .. -214.2 x -27.8 .. -27.4 (2.58 m off) |
| a1 deco 2 | deco `mina_gallery_beam_end` | -215.7, -26.4 (z -1.6 .. 1.2) | drawn -215.9 .. -215.5 x -27.9 .. -24.8, its solid -215.9 .. -215.5 x -27.8 .. -27.4 (2.58 m off) |
| a1 deco 3 | deco `mina_gallery_beam_end` | -217.0, -26.4 (z -1.6 .. 1.2) | drawn -217.2 .. -216.8 x -27.9 .. -24.8, its solid -217.2 .. -216.8 x -27.8 .. -27.4 (2.58 m off) |
| a1 deco 4 | deco `mina_gallery_beam_end` | -223.6, -26.4 (z -1.6 .. 1.2) | drawn -223.8 .. -223.4 x -27.9 .. -24.8, its solid -223.8 .. -223.4 x -27.8 .. -27.4 (2.58 m off) |
| a1 deco 5 | deco `mina_gallery_beam_end` | -224.9, -26.4 (z -1.6 .. 1.2) | drawn -225.1 .. -224.7 x -27.9 .. -24.8, its solid -225.1 .. -224.7 x -27.8 .. -27.4 (2.58 m off) |
| a1 deco 10 | deco `mina_iron_ladder_1_2` | -230.5, -20.6 (z -1.5 .. 0.0) | drawn -231.1 .. -230.0 x -29.6 .. -11.5, its solid -231.1 .. -230.0 x -29.0 .. -11.6 (0.60 m off) |
| a1 deco 23 | deco `mina_derrumbe_foot` | -280.8, 42.7 (z -2.9 .. 1.4) | drawn -284.3 .. -277.3 x 39.9 .. 45.4, its solid -282.2 .. -277.4 x 40.4 .. 44.9 (2.09 m off) |
| a1 deco 26 | deco `mine_staple_bound` | -294.5, 57.8 (z -1.4 .. 0.1) | drawn -294.8 .. -294.2 x 57.5 .. 58.2, its solid -294.7 .. -294.3 x 57.5 .. 57.6 (0.58 m off) |
| a1 deco 32 | deco `mine_staple_bound` | -293.8, 65.3 (z -1.4 .. 0.1) | drawn -294.1 .. -293.5 x 65.0 .. 65.7, its solid -294.0 .. -293.6 x 65.0 .. 65.1 (0.58 m off) |
| a1 deco 43 | deco `mine_staple_bound` | -292.9, 61.6 (z -1.4 .. 0.1) | drawn -293.1 .. -292.6 x 61.2 .. 61.9, its solid -293.1 .. -292.7 x 61.2 .. 61.4 (0.58 m off) |
| a1 deco 385 | deco `esclusa_mass_low` | -258.2, 81.2 (z -1.2 .. 1.6) | drawn -295.0 .. -221.5 x 73.0 .. 89.4, its solid -295.0 .. -222.0 x 73.0 .. 89.4 (0.50 m off) |
| a1 deco 369 | deco `mina_iron_ladder_1_12` | -295.4, 76.2 (z -0.3 .. 0.0) | drawn -295.8 .. -295.0 x 73.0 .. 79.4, its solid -295.7 .. -295.1 x 73.4 .. 79.3 (0.39 m off) |
| a1 deco 366 | deco `esclusa_coping_quay` | -251.5, 78.7 (z -2.3 .. 1.3) | drawn -260.4 .. -242.6 x 78.0 .. 79.4, its solid -260.4 .. -242.6 x 78.7 .. 79.4 (0.65 m off) |
| a1 deco 370 | deco `esclusa_lower_gate` | -244.9, 82.4 (z -2.2 .. 1.2) | drawn -245.9 .. -244.0 x 75.7 .. 89.0, its solid -245.0 .. -244.0 x 75.7 .. 89.0 (0.86 m off) |
| a1 deco 367 | deco `esclusa_coping_l1` | -238.9, 82.1 (z -2.1 .. 1.3) | drawn -239.6 .. -238.2 x 81.3 .. 83.0, its solid -239.6 .. -238.2 x 82.5 .. 83.0 (1.15 m off) |
| a1 deco 368 | deco `esclusa_coping_l2` | -228.8, 80.1 (z -2.1 .. 1.3) | drawn -229.6 .. -228.0 x 79.3 .. 81.0, its solid -229.6 .. -228.0 x 80.5 .. 81.0 (1.15 m off) |
| a1 deco 392 | deco `mina_rock_west` | -328.2, 16.2 (z -1.2 .. 1.2) | drawn -351.0 .. -305.4 x -53.0 .. 85.3, its solid -351.0 .. -307.0 x -53.0 .. 83.0 (2.30 m off) |

### CARD (3)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a1 card 1 | card `back3` | -227.1, -18.5 (z -3.0 .. -3.0) | a flat card of one tone, 62 m2, at z -3.0 |
| a1 card 2 | card `back3` | -219.5, -31.6 (z -3.4 .. -3.4) | a flat card of one tone, 94 m2, at z -3.4 |
| a1 card 5 | card `back3` | -329.2, 77.5 (z -8.8 .. -8.8) | a flat card of one tone, 455 m2, at z -8.8 |

## a2 Las Aguas Negras

### DEPTH (19)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a2 deco 68 | deco `aguas_flume_landing` with deco `flume_pillar` (a2 deco 182) | -322.8, 117.6 (z -1.2 .. 1.1) | 0.09 m apart in depth, overlapping on screen |
| a2 deco 69 | deco `aguas_cascada_landing` with deco `aguas_steam_pipe` (a2 deco 207) | -381.5, 137.6 (z -1.2 .. 1.1) | 0.50 m apart in depth, overlapping on screen |
| a2 deco 82 | deco `aguas_fern_wet` with deco `aguas_borde_back_wall` (a2 deco 70) | -262.5, 93.8 (z -2.4 .. -2.4) | 0.10 m apart in depth, overlapping on screen |
| a2 deco 84 | deco `aguas_weed_tuft` with deco `aguas_borde_back_wall` (a2 deco 70) | -243.2, 95.5 (z -2.4 .. -2.4) | 0.10 m apart in depth, overlapping on screen |
| a2 deco 151 | deco `aguas_crane_beam` with deco `aguas_desague_mass` (a2 deco 53) | -263.8, 127.9 (z -1.7 .. -1.3) | 0.15 m apart in depth, overlapping on screen |
| a2 deco 152 | deco `aguas_hoist_block` with deco `aguas_works_roof` (a2 deco 50) | -258.9, 127.2 (z -1.7 .. -1.3) | 0.12 m apart in depth, overlapping on screen |
| a2 deco 153 | deco `aguas_hoist_block` with deco `aguas_desague_mass` (a2 deco 53) | -265.3, 127.2 (z -1.7 .. -1.3) | 0.12 m apart in depth, overlapping on screen |
| a2 deco 154 | deco `aguas_hoist_block` with deco `aguas_desague_mass` (a2 deco 53) | -269.3, 127.2 (z -1.7 .. -1.3) | 0.12 m apart in depth, overlapping on screen |
| a2 deco 193 | deco `mine_lantern_bracket` with deco `aguas_flume_back_wall` (a2 deco 181) | -334.8, 121.2 (z -1.8 .. -1.7) | 0.25 m apart in depth, overlapping on screen |
| a2 deco 194 | deco `aguas_works_lantern` with deco `aguas_flume_back_wall` (a2 deco 181) | -334.6, 120.8 (z -2.0 .. -1.6) | 0.08 m apart in depth, overlapping on screen |
| a2 deco 195 | deco `mine_lantern_bracket` with deco `aguas_flume_back_wall` (a2 deco 181) | -323.8, 121.5 (z -1.8 .. -1.7) | 0.25 m apart in depth, overlapping on screen |
| a2 deco 196 | deco `aguas_works_lantern` with deco `aguas_flume_back_wall` (a2 deco 181) | -323.6, 121.1 (z -2.0 .. -1.6) | 0.08 m apart in depth, overlapping on screen |
| a2 deco 206 | deco `aguas_flue` with solid `iron` (a2 solid 48) | -347.2, 119.2 (z -2.1 .. -1.5) | 0.25 m apart in depth, overlapping on screen |
| a2 deco 245 | deco `aguas_fern_wet` with deco `aguas_cascada_back_wall` (a2 deco 230) | -390.9, 147.0 (z -2.4 .. -2.4) | 0.18 m apart in depth, overlapping on screen |
| a2 deco 247 | deco `aguas_weed_tuft` with deco `aguas_cascada_back_wall` (a2 deco 230) | -383.2, 147.8 (z -2.4 .. -2.4) | 0.18 m apart in depth, overlapping on screen |
| a2 deco 250 | deco `aguas_catwalk_bracket` with deco `aguas_cascada_back_wall` (a2 deco 230) | -391.8, 152.3 (z -2.2 .. -1.3) | 0.40 m apart in depth, overlapping on screen |
| a2 deco 276 | deco `aguas_fern_wet` with deco `aguas_reach_back_wall` (a2 deco 248) | -419.6, 155.8 (z -2.0 .. -2.0) | 0.10 m apart in depth, overlapping on screen |
| a2 deco 295 | deco `aguas_crystal_point_small` with deco `aguas_presa_roof` (a2 deco 65) | -443.9, 172.8 (z -2.4 .. -1.5) | 0.29 m apart in depth, overlapping on screen |
| a2 deco 297 | deco `aguas_crystal_point_bright` with deco `aguas_presa_roof` (a2 deco 65) | -442.0, 172.8 (z -2.3 .. -1.5) | 0.28 m apart in depth, overlapping on screen |

### SKIN (6)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a2 deco 43 | deco `aguas_borde_pier` | -237.0, 90.6 (z -1.2 .. 1.1) | drawn -238.0 .. -236.0 x 89.0 .. 92.2, its solid -238.0 .. -236.0 x 89.4 .. 92.2 (0.40 m off) |
| a2 deco 8 | deco `rung_iron_rusted` | -246.5, 108.5 (z 0.0 .. 0.3) | drawn -246.9 .. -246.0 x 108.2 .. 108.8, its solid -246.6 .. -246.3 x 108.6 .. 108.7 (0.38 m off) |
| a2 deco 12 | deco `aguas_launch_ledge` | -293.7, 114.9 (z -5.8 .. 1.3) | drawn -303.4 .. -284.0 x 112.5 .. 117.4, its solid -303.4 .. -284.0 x 113.0 .. 117.4 (0.50 m off) |
| a2 deco 13 | deco `aguas_valve_hold` | -349.3, 120.2 (z -2.0 .. 0.1) | drawn -349.7 .. -348.9 x 119.8 .. 120.6, its solid -349.5 .. -349.1 x 119.8 .. 120.2 (0.41 m off) |
| a2 deco 14 | deco `aguas_valve_hold` | -377.6, 136.8 (z -2.0 .. 0.1) | drawn -378.0 .. -377.2 x 136.4 .. 137.2, its solid -377.8 .. -377.4 x 136.4 .. 136.8 (0.41 m off) |
| a2 deco 63 | deco `aguas_presa_dam` | -437.8, 124.8 (z -1.2 .. 1.1) | drawn -450.1 .. -425.5 x 83.0 .. 166.7, its solid -449.0 .. -425.5 x 83.0 .. 166.7 (1.05 m off) |

### CARD (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a2 card 1 | card `back3` | -200.3, 135.0 (z -8.8 .. -8.8) | a flat card of one tone, 5263 m2, at z -8.8 |

## a3 La Gruta de Cristal

### SKIN (27)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a3 deco 2 | deco `gruta_floor_west` | -459.0, 174.8 (z -3.8 .. 1.2) | drawn -462.0 .. -456.0 x 173.0 .. 176.5, its solid -462.0 .. -456.0 x 173.0 .. 176.0 (0.55 m off) |
| a3 deco 3 | deco `gruta_floor` | -429.6, 174.8 (z -5.3 .. 1.2) | drawn -449.0 .. -410.3 x 173.0 .. 176.6, its solid -449.0 .. -410.3 x 173.0 .. 176.0 (0.63 m off) |
| a3 deco 11 | deco `gruta_west_wall` | -460.2, 190.4 (z -1.2 .. 1.2) | drawn -462.0 .. -458.5 x 176.0 .. 204.8, its solid -462.0 .. -459.0 x 176.0 .. 204.7 (0.53 m off) |
| a3 deco 27 | deco `gruta_wall_point` | -411.3, 176.1 (z -2.8 .. 0.7) | drawn -414.2 .. -408.3 x 174.3 .. 177.9, its solid -414.2 .. -411.4 x 175.8 .. 177.9 (3.08 m off) |
| a3 deco 29 | deco `gruta_wall_point` | -416.3, 178.4 (z -2.8 .. 0.7) | drawn -419.2 .. -413.3 x 176.6 .. 180.1, its solid -419.2 .. -411.5 x 175.8 .. 180.1 (1.84 m off) |
| a3 deco 31 | deco `gruta_wall_point` | -421.3, 180.6 (z -2.8 .. 0.7) | drawn -424.2 .. -418.3 x 178.9 .. 182.4, its solid -424.2 .. -416.4 x 178.1 .. 182.4 (1.84 m off) |
| a3 deco 33 | deco `gruta_wall_point` | -426.2, 182.9 (z -2.8 .. 0.7) | drawn -429.2 .. -423.3 x 181.2 .. 184.7, its solid -429.2 .. -421.4 x 180.3 .. 184.7 (1.83 m off) |
| a3 deco 35 | deco `gruta_wall_point` | -431.2, 185.2 (z -2.8 .. 0.7) | drawn -434.2 .. -428.3 x 183.4 .. 187.0, its solid -434.2 .. -426.4 x 182.6 .. 187.0 (1.84 m off) |
| a3 deco 37 | deco `gruta_wall_point_snapped` | -434.5, 188.0 (z -2.8 .. 1.1) | drawn -439.3 .. -429.6 x 186.3 .. 189.6, its solid -439.3 .. -435.7 x 187.3 .. 189.6 (6.04 m off) |
| a3 deco 66 | deco `gruta_rest_r2` | -446.6, 197.3 (z -3.8 .. 1.2) | drawn -448.3 .. -444.9 x 195.8 .. 198.7, its solid -448.0 .. -444.9 x 196.3 .. 198.7 (0.47 m off) |
| a3 deco 93 | deco `gruta_rest_r4` | -415.2, 213.5 (z -3.8 .. 1.2) | drawn -417.0 .. -413.3 x 212.6 .. 214.4, its solid -417.0 .. -413.5 x 213.0 .. 214.4 (0.40 m off) |
| a3 deco 99 | deco `gruta_needle_first` | -414.1, 215.3 (z -0.5 .. 0.5) | drawn -414.9 .. -413.4 x 213.7 .. 217.0, its solid -414.9 .. -413.4 x 214.4 .. 217.0 (0.70 m off) |
| a3 deco 102 | deco `gruta_needle_last` | -387.0, 223.1 (z -0.5 .. 0.5) | drawn -387.6 .. -386.4 x 221.6 .. 224.5, its solid -387.6 .. -386.4 x 222.3 .. 224.5 (0.70 m off) |
| a3 deco 105 | deco `gruta_rest_r5` | -385.4, 221.3 (z -3.8 .. 1.2) | drawn -387.7 .. -383.1 x 220.2 .. 222.3, its solid -387.7 .. -383.1 x 220.7 .. 222.3 (0.47 m off) |
| a3 deco 117 | deco `gruta_crazed_plate` | -380.8, 226.2 (z -3.0 .. 1.0) | drawn -381.4 .. -380.1 x 226.0 .. 226.5, its solid -381.4 .. -380.4 x 226.3 .. 226.5 (0.30 m off) |
| a3 deco 123 | deco `gruta_rest_r6` | -373.2, 230.7 (z -3.8 .. 1.2) | drawn -377.3 .. -369.1 x 229.7 .. 231.8, its solid -377.3 .. -369.1 x 230.2 .. 231.8 (0.52 m off) |
| a3 deco 133 | deco `gruta_rest_r7` | -345.9, 230.7 (z -3.8 .. 1.2) | drawn -351.0 .. -340.7 x 229.6 .. 231.8, its solid -350.9 .. -340.7 x 230.2 .. 231.8 (0.57 m off) |
| a3 deco 130 | deco `gruta_roof_fin` | -349.0, 242.9 (z -1.2 .. 1.0) | drawn -349.7 .. -348.3 x 236.8 .. 249.0, its solid -349.3 .. -348.7 x 236.8 .. 249.0 (0.38 m off) |
| a3 deco 140 | deco `gruta_tooth` | -342.1, 234.0 (z -1.5 .. 1.0) | drawn -342.7 .. -341.4 x 233.3 .. 234.7, its solid -342.3 .. -341.9 x 233.4 .. 234.2 (0.49 m off) |
| a3 deco 161 | deco `gruta_shelf_r9` | -318.9, 264.8 (z -3.8 .. 1.2) | drawn -324.3 .. -313.4 x 263.5 .. 266.0, its solid -324.3 .. -313.4 x 264.0 .. 266.0 (0.47 m off) |
| a3 deco 177 | deco `gruta_horn` | -313.5, 268.3 (z -2.7 .. 1.0) | drawn -322.4 .. -304.6 x 265.0 .. 271.5, its solid -321.4 .. -304.6 x 265.0 .. 271.5 (0.95 m off) |
| a3 deco 199 | deco `gruta_roof_prism_a` | -453.5, 202.6 (z -1.2 .. 1.0) | drawn -455.1 .. -451.9 x 199.0 .. 206.2, its solid -454.8 .. -452.2 x 199.0 .. 206.2 (0.32 m off) |
| a3 deco 201 | deco `gruta_roof_prism_b` | -425.9, 217.2 (z -1.2 .. 0.9) | drawn -427.4 .. -424.5 x 213.5 .. 220.9, its solid -427.2 .. -424.8 x 213.5 .. 220.9 (0.33 m off) |
| a3 deco 203 | deco `gruta_roof_prism_c` | -392.9, 234.0 (z -2.8 .. 1.0) | drawn -394.2 .. -391.6 x 232.0 .. 236.0, its solid -394.2 .. -391.8 x 232.0 .. 236.4 (0.42 m off) |
| a3 deco 204 | deco `gruta_roof_prism_d` | -368.5, 247.3 (z -2.8 .. 1.0) | drawn -369.8 .. -367.2 x 245.5 .. 249.0, its solid -369.6 .. -367.4 x 245.5 .. 249.7 (0.65 m off) |
| a3 deco 206 | deco `gruta_roof_prism_d` | -318.5, 276.8 (z -2.8 .. 1.0) | drawn -319.8 .. -317.2 x 275.0 .. 278.5, its solid -319.6 .. -317.4 x 275.0 .. 279.2 (0.65 m off) |
| a3 deco 205 | deco `gruta_roof_prism_e` | -353.4, 247.6 (z -2.8 .. 0.9) | drawn -354.5 .. -352.3 x 246.1 .. 249.1, its solid -354.5 .. -352.5 x 245.9 .. 249.7 (0.65 m off) |

## a4 El Jardín de Hongos

### SKIN (26)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a4 deco 7 | deco `jardin_floor_hall` | -273.1, 261.8 (z -4.3 .. 1.2) | drawn -291.1 .. -255.1 x 259.6 .. 264.0, its solid -291.0 .. -255.1 x 261.0 .. 264.0 (1.42 m off) |
| a4 deco 8 | deco `jardin_ramp` | -233.9, 276.5 (z -1.2 .. 1.7) | drawn -255.1 .. -212.7 x 261.0 .. 291.9, its solid -255.1 .. -213.5 x 261.0 .. 291.9 (0.79 m off) |
| a4 deco 9 | deco `jardin_pocket_wall` | -213.7, 303.7 (z -1.2 .. 1.2) | drawn -216.0 .. -211.4 x 289.4 .. 317.9, its solid -215.2 .. -212.2 x 289.5 .. 318.0 (0.80 m off) |
| a4 deco 10 | deco `jardin_floor_garden` | -202.8, 316.1 (z -1.4 .. 1.2) | drawn -215.5 .. -190.0 x 314.3 .. 318.0, its solid -215.2 .. -190.0 x 315.0 .. 318.0 (0.70 m off) |
| a4 deco 11 | deco `jardin_east_wall` | -188.4, 330.5 (z -1.2 .. 1.2) | drawn -190.5 .. -186.2 x 315.0 .. 346.0, its solid -190.0 .. -187.0 x 315.0 .. 346.0 (0.84 m off) |
| a4 deco 14 | deco `jardin_roof_bridge` | -250.4, 378.8 (z -6.4 .. 1.2) | drawn -277.1 .. -223.8 x 369.1 .. 388.4, its solid -262.9 .. -226.4 x 369.1 .. 376.8 (14.16 m off) |
| a4 deco 15 | deco `jardin_roof_ojos` | -271.6, 371.1 (z -1.6 .. 1.4) | drawn -281.6 .. -261.6 x 364.2 .. 378.0, its solid -281.6 .. -261.7 x 365.0 .. 378.0 (0.77 m off) |
| a4 deco 16 | deco `jardin_roof_west` | -282.7, 382.8 (z -6.4 .. 1.2) | drawn -291.3 .. -274.2 x 377.4 .. 388.3, its solid -291.0 .. -277.0 x 377.4 .. 382.6 (5.67 m off) |
| a4 deco 193 | deco `jardin_well_wall_east` | -291.0, 285.3 (z -3.6 .. 1.5) | drawn -295.1 .. -287.0 x 174.0 .. 396.6, its solid -294.0 .. -291.0 x 378.0 .. 380.0 (203.95 m off) |
| a4 deco 194 | deco `jardin_root_beam` | -291.9, 278.8 (z -3.9 .. 0.4) | drawn -296.9 .. -286.9 x 277.0 .. 280.5, its solid -296.5 .. -291.4 x 278.8 .. 279.2 (4.51 m off) |
| a4 deco 44 | deco `jardin_entry_sill` | -291.5, 262.4 (z -1.2 .. 1.2) | drawn -295.0 .. -288.0 x 260.8 .. 264.0, its solid -295.0 .. -288.0 x 262.0 .. 264.0 (1.15 m off) |
| a4 deco 43 | deco `jardin_root_stump` | -287.4, 265.4 (z -2.3 .. 1.2) | drawn -290.5 .. -284.2 x 263.5 .. 267.2, its solid -289.6 .. -285.4 x 264.0 .. 267.2 (1.16 m off) |
| a4 deco 50 | deco `jardin_moss_mound` | -278.6, 264.9 (z -1.2 .. 1.2) | drawn -280.4 .. -276.8 x 264.0 .. 265.8, its solid -280.4 .. -276.8 x 264.0 .. 265.4 (0.42 m off) |
| a4 deco 23 | deco `jardin_island` | -246.0, 310.1 (z -1.4 .. 1.1) | drawn -266.9 .. -225.0 x 287.1 .. 333.0, its solid -266.9 .. -225.0 x 288.0 .. 333.0 (0.85 m off) |
| a4 deco 24 | deco `jardin_terrace` | -245.3, 332.6 (z -3.6 .. 1.2) | drawn -266.0 .. -224.6 x 331.5 .. 333.6, its solid -266.0 .. -224.6 x 332.7 .. 333.6 (1.20 m off) |
| a4 deco 139 | deco `jardin_root_arm` | -216.1, 319.7 (z -1.0 .. 0.8) | drawn -218.7 .. -213.4 x 317.6 .. 321.8, its solid -218.6 .. -214.0 x 318.0 .. 321.8 (0.59 m off) |
| a4 deco 152 | deco `jardin_giant_crown` | -232.0, 345.9 (z -1.3 .. 0.8) | drawn -234.3 .. -229.7 x 345.2 .. 346.7, its solid -234.0 .. -230.0 x 346.2 .. 346.5 (0.97 m off) |
| a4 deco 162 | deco `jardin_stalactite_mass` | -231.1, 359.0 (z -3.5 .. 1.3) | drawn -236.0 .. -226.2 x 347.3 .. 370.7, its solid -236.0 .. -229.1 x 350.5 .. 370.5 (3.23 m off) |
| a4 deco 166 | deco `jardin_spur` | -246.6, 351.5 (z -3.4 .. 1.4) | drawn -251.3 .. -241.9 x 342.1 .. 361.0, its solid -249.1 .. -242.8 x 344.5 .. 361.0 (2.42 m off) |
| a4 deco 163 | deco `jardin_root_end` | -232.6, 349.6 (z -0.7 .. 0.5) | drawn -233.3 .. -232.0 x 348.0 .. 351.3, its solid -232.7 .. -232.5 x 348.4 .. 350.6 (0.65 m off) |
| a4 deco 164 | deco `jardin_root_end_b` | -234.2, 349.9 (z -0.7 .. 0.5) | drawn -235.0 .. -233.5 x 348.6 .. 351.3, its solid -234.0 .. -233.8 x 348.9 .. 350.6 (0.97 m off) |
| a4 deco 165 | deco `jardin_root_end_c` | -235.0, 350.2 (z -0.8 .. 0.4) | drawn -235.7 .. -234.3 x 349.1 .. 351.3, its solid -235.3 .. -235.1 x 349.4 .. 350.6 (0.81 m off) |
| a4 deco 183 | deco `jardin_pit_climb_root` | -249.3, 357.4 (z -0.7 .. 1.2) | drawn -250.4 .. -248.2 x 353.5 .. 361.3, its solid -250.4 .. -249.0 x 353.9 .. 361.3 (0.78 m off) |
| a4 deco 182 | deco `jardin_pit_sling` | -257.8, 356.3 (z -2.5 .. 1.3) | drawn -266.9 .. -248.6 x 352.0 .. 360.6, its solid -267.0 .. -249.0 x 352.3 .. 355.6 (4.98 m off) |
| a4 deco 185 | deco `jardin_ledge_l8` | -264.8, 360.5 (z -3.0 .. 1.2) | drawn -266.6 .. -263.0 x 359.9 .. 361.1, its solid -266.0 .. -263.0 x 360.4 .. 361.0 (0.64 m off) |
| a4 deco 200 | deco `jardin_diving_board` | -288.6, 366.2 (z -6.1 .. 1.3) | drawn -294.0 .. -283.2 x 361.9 .. 370.5, its solid -294.0 .. -283.2 x 363.2 .. 370.5 (1.25 m off) |

## a5 El Templo del Primer Perro

### DEPTH (18)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a5 deco 59 | deco `templo_chain_boss` with deco `temple_banner` (a5 deco 0) | -303.0, 379.3 (z -0.5 .. 0.1) | 0.78 m apart in depth, overlapping on screen |
| a5 deco 129 | deco `templo_serpent_bed` with deco `templo_upper_back_wall` (a5 deco 113) | -353.4, 458.2 (z -2.2 .. -1.3) | 0.41 m apart in depth, overlapping on screen |
| a5 deco 130 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 113) | -360.6, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 131 | deco `templo_ram_slot_c` with deco `templo_upper_back_wall` (a5 deco 113) | -358.6, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 132 | deco `templo_ram_slot_b` with deco `templo_upper_back_wall` (a5 deco 113) | -356.7, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 133 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 113) | -354.7, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 134 | deco `templo_ram_slot_b` with deco `templo_upper_back_wall` (a5 deco 113) | -352.8, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 135 | deco `templo_ram_slot_c` with deco `templo_upper_back_wall` (a5 deco 113) | -350.8, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 136 | deco `templo_ram_slot_b` with deco `templo_upper_back_wall` (a5 deco 113) | -348.9, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 137 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 113) | -346.9, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 141 | deco `templo_serpent_tail` with deco `templo_serpent_bed` (a5 deco 129) | -363.5, 457.5 (z -0.6 .. 0.6) | 0.66 m apart in depth, overlapping on screen |
| a5 deco 152 | deco `templo_ledge_block` with deco `templo_upper_back_wall` (a5 deco 113) | -338.6, 470.2 (z -2.4 .. -2.0) | 0.21 m apart in depth, overlapping on screen |
| a5 deco 153 | deco `templo_offering_sprig` with deco `templo_upper_back_wall` (a5 deco 113) | -338.6, 470.7 (z -2.4 .. -2.3) | 0.24 m apart in depth, overlapping on screen |
| a5 deco 156 | deco `templo_axle_cheeks` with deco `templo_sun_stone` (a5 deco 155) | -318.0, 474.4 (z -2.5 .. -1.3) | 0.07 m apart in depth, overlapping on screen |
| a5 deco 159 | deco `templo_column` with deco `templo_upper_back_wall` (a5 deco 113) | -331.0, 470.9 (z -2.5 .. -1.4) | 0.11 m apart in depth, overlapping on screen |
| a5 deco 160 | deco `templo_column_b` with deco `templo_upper_back_wall` (a5 deco 113) | -324.2, 470.9 (z -2.5 .. -1.4) | 0.11 m apart in depth, overlapping on screen |
| a5 deco 180 | deco `templo_chain_boss` with deco `templo_well_back` (a5 deco 177) | -303.0, 493.4 (z -0.7 .. 0.2) | 0.58 m apart in depth, overlapping on screen |
| a5 deco 181 | deco `templo_chain_boss` with deco `templo_well_back` (a5 deco 177) | -297.1, 493.4 (z -0.7 .. 0.2) | 0.58 m apart in depth, overlapping on screen |

### SKIN (12)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a5 deco 28 | deco `templo_dock_face` | -340.5, 354.0 (z -1.2 .. 1.2) | drawn -342.0 .. -339.0 x 345.0 .. 363.0, its solid -342.0 .. -339.0 x 345.0 .. 366.0 (3.02 m off) |
| a5 deco 30 | deco `templo_salon_wall_west` | -433.4, 376.0 (z -1.4 .. 1.0) | drawn -434.9 .. -431.9 x 345.0 .. 407.0, its solid -435.0 .. -432.0 x 348.0 .. 404.0 (2.98 m off) |
| a5 deco 27 | deco `templo_shaft_wall_low` | -374.6, 405.6 (z -1.2 .. 1.4) | drawn -377.3 .. -371.9 x 399.6 .. 411.6, its solid -377.3 .. -372.0 x 399.6 .. 412.8 (1.17 m off) |
| a5 deco 32 | deco `templo_gear_wall_west` | -374.8, 422.5 (z -1.2 .. 1.2) | drawn -377.5 .. -372.0 x 411.0 .. 434.0, its solid -377.5 .. -372.0 x 409.2 .. 434.0 (1.78 m off) |
| a5 deco 36 | deco `templo_stair_roof` | -333.7, 472.8 (z -1.2 .. 1.2) | drawn -344.0 .. -323.5 x 469.5 .. 476.0, its solid -344.0 .. -323.5 x 466.5 .. 476.0 (3.02 m off) |
| a5 deco 37 | deco `templo_altar_roof` | -317.7, 481.5 (z -1.3 .. 1.1) | drawn -326.5 .. -309.0 x 476.0 .. 487.0, its solid -326.5 .. -309.0 x 473.0 .. 487.0 (2.99 m off) |
| a5 deco 99 | deco `templo_campeon_a` | -354.4, 433.1 (z -2.8 .. 0.4) | drawn -357.5 .. -351.3 x 429.9 .. 436.3, its solid -357.1 .. -351.3 x 431.8 .. 433.9 (2.45 m off) |
| a5 deco 100 | deco `templo_campeon_b` | -344.7, 416.5 (z -9.4 .. 0.4) | drawn -347.7 .. -341.7 x 395.6 .. 437.4, its solid -346.3 .. -341.7 x 434.9 .. 437.3 (39.28 m off) |
| a5 deco 101 | deco `templo_campeon_c` | -331.0, 418.4 (z -9.4 .. 0.4) | drawn -335.1 .. -326.9 x 395.6 .. 441.1, its solid -333.8 .. -328.3 x 438.8 .. 441.1 (43.20 m off) |
| a5 deco 117 | deco `templo_engranaje_riel` | -337.6, 452.2 (z -3.4 .. -1.3) | drawn -362.4 .. -312.8 x 451.4 .. 452.9, its solid -362.4 .. -312.8 x 452.2 .. 452.6 (0.80 m off) |
| a5 deco 180 | deco `templo_chain_boss` | -303.0, 493.4 (z -0.7 .. 0.2) | drawn -303.6 .. -302.4 x 492.8 .. 494.0, its solid -303.6 .. -302.4 x 493.2 .. 494.0 (0.45 m off) |
| a5 deco 181 | deco `templo_chain_boss` | -297.1, 493.4 (z -0.7 .. 0.2) | drawn -297.7 .. -296.4 x 492.8 .. 494.0, its solid -297.7 .. -296.4 x 493.2 .. 494.0 (0.45 m off) |

## a6 La Chimenea

### SKIN (9)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a6 deco 19 | deco `forja_east_wall` | -234.2, 521.1 (z -1.2 .. 1.2) | drawn -236.0 .. -232.3 x 476.1 .. 566.0, its solid -236.0 .. -233.0 x 476.2 .. 566.0 (0.68 m off) |
| a6 deco 20 | deco `forja_crack_east` | -233.7, 572.3 (z -1.2 .. 1.1) | drawn -237.2 .. -230.2 x 565.3 .. 579.4, its solid -237.2 .. -231.0 x 565.3 .. 579.4 (0.80 m off) |
| a6 deco 74 | deco `forja_hopper_front` | -262.5, 501.1 (z -3.6 .. 1.2) | drawn -266.4 .. -258.6 x 498.8 .. 503.5, its solid -265.9 .. -258.6 x 500.6 .. 503.5 (1.85 m off) |
| a6 deco 84 | deco `forja_bellows_deck` | -283.6, 518.9 (z -1.2 .. 1.2) | drawn -288.0 .. -279.2 x 518.3 .. 519.5, its solid -288.0 .. -279.2 x 518.9 .. 519.5 (0.65 m off) |
| a6 deco 175 | deco `forja_pillar` | -241.5, 562.8 (z -3.0 .. 1.2) | drawn -244.4 .. -238.6 x 549.6 .. 576.1, its solid -243.6 .. -239.8 x 553.3 .. 572.5 (3.73 m off) |
| a6 deco 188 | deco `forja_crack_steps` | -240.9, 574.5 (z -1.2 .. 1.0) | drawn -241.7 .. -240.0 x 573.5 .. 575.5, its solid -241.7 .. -240.0 x 575.0 .. 575.5 (1.49 m off) |
| a6 mover balsa1 | mover `slag_raft_forja` | -278.8, 524.6 (z -0.9 .. 0.8) | model -1.2 .. 1.1 x -0.9 .. 0.2 against its shapes -1.1 .. 1.1 x -0.2 .. 0.2 (0.67 m off) |
| a6 mover balsa2 | mover `slag_raft_forja` | -273.2, 523.8 (z -0.9 .. 0.8) | model -1.2 .. 1.1 x -0.9 .. 0.2 against its shapes -1.1 .. 1.1 x -0.2 .. 0.2 (0.67 m off) |
| a6 mover balsa3 | mover `slag_raft_forja` | -267.2, 523.0 (z -0.9 .. 0.8) | model -1.2 .. 1.1 x -0.9 .. 0.2 against its shapes -1.1 .. 1.1 x -0.2 .. 0.2 (0.67 m off) |

### CARD (3)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a6 card 0 | card `back2` | -262.9, 531.0 (z -6.0 .. -6.0) | a flat card of one tone, 7944 m2, at z -6.0 |
| a6 card 2 | card `#99B6C8` | -244.3, 566.1 (z -5.0 .. -5.0) | a flat card of one tone, 31 m2, at z -5.0 |
| a6 card 3 | card `back3` | -263.5, 508.0 (z -3.7 .. -3.7) | a flat card of one tone, 66 m2, at z -3.7 |

## a7 Los Riscos del Viento

### SKIN (24)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a7 deco 162 | deco `riscos_shelf` | -219.6, 582.8 (z -5.0 .. 1.2) | drawn -235.8 .. -203.4 x 569.3 .. 596.2, its solid -232.9 .. -203.5 x 569.4 .. 578.2 (18.00 m off) |
| a7 deco 163 | deco `riscos_face_low` | -247.2, 608.0 (z -3.2 .. 1.2) | drawn -265.9 .. -228.6 x 568.2 .. 647.9, its solid -265.9 .. -230.1 x 568.2 .. 647.9 (1.48 m off) |
| a7 deco 164 | deco `riscos_face_high` | -262.5, 642.0 (z -3.4 .. 1.2) | drawn -292.4 .. -232.5 x 589.4 .. 694.6, its solid -266.7 .. -243.5 x 646.0 .. 688.0 (56.60 m off) |
| a7 deco 165 | deco `riscos_stack_low` | -203.8, 583.3 (z -3.6 .. 1.2) | drawn -218.2 .. -189.3 x 539.8 .. 626.9, its solid -212.0 .. -204.0 x 577.4 .. 624.1 (37.65 m off) |
| a7 deco 166 | deco `riscos_stack_mid` | -205.7, 639.0 (z -3.6 .. 1.2) | drawn -216.3 .. -195.0 x 623.9 .. 654.1, its solid -216.3 .. -203.8 x 626.2 .. 654.1 (8.82 m off) |
| a7 deco 167 | deco `riscos_stack_top` | -206.3, 663.8 (z -3.6 .. 1.2) | drawn -217.4 .. -195.3 x 644.1 .. 683.6, its solid -212.3 .. -202.5 x 656.8 .. 677.2 (12.67 m off) |
| a7 deco 58 | deco `riscos_dead_tree` | -236.3, 608.8 (z -1.7 .. 1.1) | drawn -244.1 .. -228.4 x 598.5 .. 619.1, its solid -243.4 .. -228.4 x 599.2 .. 619.1 (0.76 m off) |
| a7 deco 10 | deco `riscos_branch_break_b` | -225.9, 622.1 (z -1.5 .. 0.1) | drawn -227.1 .. -224.8 x 621.1 .. 623.1, its solid -226.3 .. -224.6 x 621.2 .. 623.1 (0.78 m off) |
| a7 deco 168 | deco `riscos_keyfin` | -222.3, 622.7 (z -3.0 .. 1.5) | drawn -225.5 .. -219.0 x 615.6 .. 629.9, its solid -225.4 .. -219.8 x 615.6 .. 624.0 (5.90 m off) |
| a7 deco 169 | deco `riscos_brim` | -199.4, 633.6 (z -3.0 .. 1.2) | drawn -205.1 .. -193.8 x 625.2 .. 641.9, its solid -204.0 .. -194.0 x 626.1 .. 637.1 (4.79 m off) |
| a7 deco 170 | deco `riscos_arch_west` | -236.6, 638.5 (z -3.6 .. 1.5) | drawn -245.9 .. -227.3 x 625.2 .. 651.7, its solid -245.0 .. -227.9 x 625.6 .. 647.6 (4.10 m off) |
| a7 deco 171 | deco `riscos_arch_east` | -217.0, 635.6 (z -3.1 .. 1.4) | drawn -224.6 .. -209.5 x 627.5 .. 643.7, its solid -224.3 .. -210.0 x 627.5 .. 639.6 (4.15 m off) |
| a7 deco 84 | deco `riscos_fence_rail_a` | -213.8, 639.7 (z -1.9 .. 0.2) | drawn -217.3 .. -210.2 x 637.6 .. 641.9, its solid -216.6 .. -210.3 x 638.1 .. 641.4 (0.76 m off) |
| a7 deco 85 | deco `riscos_fence_rail_b` | -220.3, 635.8 (z -1.9 .. 0.2) | drawn -223.5 .. -217.1 x 633.3 .. 638.3, its solid -222.7 .. -217.8 x 633.8 .. 637.1 (1.16 m off) |
| a7 deco 86 | deco `riscos_fence_rail_c` | -226.2, 633.8 (z -1.7 .. 0.2) | drawn -229.3 .. -223.2 x 632.8 .. 634.9, its solid -228.7 .. -224.0 x 633.4 .. 634.0 (0.85 m off) |
| a7 deco 172 | deco `riscos_needles` | -228.6, 642.9 (z -3.3 .. 1.3) | drawn -237.9 .. -219.3 x 633.0 .. 652.7, its solid -236.2 .. -222.4 x 646.3 .. 652.2 (13.21 m off) |
| a7 deco 173 | deco `riscos_spire` | -177.8, 599.4 (z -5.0 .. 1.2) | drawn -187.4 .. -168.2 x 544.8 .. 654.1, its solid -186.8 .. -179.8 x 641.2 .. 654.1 (96.45 m off) |
| a7 deco 148 | deco `riscos_brace_foot` | -230.0, 678.8 (z -1.2 .. 1.3) | drawn -231.5 .. -228.6 x 676.8 .. 680.9, its solid -231.5 .. -228.9 x 677.2 .. 680.9 (0.42 m off) |
| a7 mover vulture1 | mover `vulture_flying` | -211.0, 592.2 (z -0.2 .. 0.4) | model -1.4 .. 1.4 x -0.5 .. 1.0 against its shapes -0.6 .. 0.6 x -0.5 .. 0.7 (0.89 m off) |
| a7 mover vulture2 | mover `vulture_flying` | -211.0, 592.2 (z -0.2 .. 0.4) | model -1.4 .. 1.4 x -0.5 .. 1.0 against its shapes -0.6 .. 0.6 x -0.5 .. 0.7 (0.89 m off) |
| a7 mover burro1 | mover `burro` | -247.6, 648.3 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x -0.0 .. 1.5 against its shapes -1.1 .. 0.7 x 0.0 .. 1.2 (0.30 m off) |
| a7 mover burro2 | mover `burro` | -233.3, 650.7 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x -0.0 .. 1.5 against its shapes -1.1 .. 0.7 x 0.0 .. 1.2 (0.30 m off) |
| a7 mover burro3 | mover `burro` | -223.3, 652.9 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x -0.0 .. 1.5 against its shapes -1.1 .. 0.7 x 0.0 .. 1.2 (0.30 m off) |
| a7 mover vulture3 | mover `vulture_flying` | -203.2, 656.2 (z -0.2 .. 0.4) | model -1.4 .. 1.4 x -0.5 .. 1.0 against its shapes -0.6 .. 0.6 x -0.5 .. 0.7 (0.89 m off) |

### STANDIN (7)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a7 deco 37 | deco `riscos_shoulder_a` | -250.7, 567.3 (z -18.4 .. -11.0) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a7 deco 38 | deco `riscos_shoulder_b` | -259.4, 617.0 (z -18.4 .. -11.4) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a7 deco 39 | deco `riscos_shoulder_c` | -262.9, 651.1 (z -18.4 .. -11.4) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a7 deco 40 | deco `riscos_shoulder_d` | -267.0, 687.2 (z -18.4 .. -10.7) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a7 deco 83 | deco `riscos_fence_frame` | -223.2, 635.6 (z -2.0 .. -0.7) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a7 deco 174 | deco `riscos_horn_saddle` | -185.6, 651.3 (z -3.3 .. -2.0) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a7 deco 175 | deco `riscos_knob_root` | -238.2, 643.9 (z -0.9 .. -0.1) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |

## a8 El Teleférico

### DEPTH (13)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a8 deco 7 | deco `glove_frozen` with deco `tele_station_house_high` (a8 deco 332) | -279.0, 786.1 (z -0.7 .. -0.5) | 0.84 m apart in depth, overlapping on screen |
| a8 deco 25 | deco `tele_cable_short` with deco `tele_lattice_bay_v1` (a8 deco 71) | -228.4, 697.7 (z -2.1 .. -1.9) | 0.42 m apart in depth, overlapping on screen |
| a8 deco 28 | deco `tele_cable_short` with deco `tele_belt` (a8 deco 39) | -231.4, 699.9 (z -2.1 .. -1.9) | 0.47 m apart in depth, overlapping on screen |
| a8 deco 103 | deco `tele_cable_short` with deco `tele_lattice_bay_v5` (a8 deco 95) | -210.4, 699.1 (z -2.1 .. -1.9) | 0.42 m apart in depth, overlapping on screen |
| a8 deco 106 | deco `tele_cable_short` with deco `tele_belt_crossed` (a8 deco 116) | -213.4, 701.3 (z -2.1 .. -1.9) | 0.24 m apart in depth, overlapping on screen |
| a8 deco 122 | deco `tele_cable_snapped` with deco `tele_span_arm` (a8 deco 121) | -207.1, 710.3 (z -2.2 .. -2.0) | 0.13 m apart in depth, overlapping on screen |
| a8 deco 141 | deco `tele_landing` with deco `tele_lattice_bay_v5` (a8 deco 132) | -193.3, 702.9 (z -1.8 .. 1.2) | 0.72 m apart in depth, overlapping on screen |
| a8 deco 142 | deco `oil_can` with deco `tele_lattice_bay_v5` (a8 deco 132) | -191.6, 703.2 (z -1.5 .. -1.3) | 0.97 m apart in depth, overlapping on screen |
| a8 deco 143 | deco `tele_grease_pot` with deco `tele_lattice_bay_v5` (a8 deco 132) | -192.2, 703.2 (z -1.7 .. -1.3) | 0.87 m apart in depth, overlapping on screen |
| a8 deco 198 | deco `tele_cable` with deco `tele_belt` (a8 deco 149) | -188.5, 723.9 (z -2.1 .. -1.9) | 0.33 m apart in depth, overlapping on screen |
| a8 deco 200 | deco `tele_maint_deck` with deco `tele_belt` (a8 deco 150) | -193.0, 719.8 (z -2.3 .. 1.2) | 0.13 m apart in depth, overlapping on screen |
| a8 deco 217 | deco `tele_cable` with deco `tele_lattice_bay` (a8 deco 206) | -197.1, 730.8 (z -2.1 .. -1.9) | 0.39 m apart in depth, overlapping on screen |
| a8 deco 218 | deco `tele_cable` with deco `tele_lattice_bay` (a8 deco 209) | -197.1, 741.4 (z -2.1 .. -1.9) | 0.39 m apart in depth, overlapping on screen |

### SKIN (16)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a8 deco 14 | deco `tele_face` | -279.6, 732.5 (z -3.8 .. 1.3) | drawn -309.6 .. -249.5 x 679.5 .. 785.5, its solid -289.0 .. -251.0 x 681.8 .. 785.4 (20.62 m off) |
| a8 deco 15 | deco `tele_gangway` | -238.0, 688.9 (z -1.2 .. 1.2) | drawn -240.0 .. -236.0 x 688.0 .. 689.9, its solid -240.0 .. -236.7 x 688.0 .. 689.9 (0.70 m off) |
| a8 deco 16 | deco `tele_roof_low` | -244.3, 692.9 (z -5.6 .. 1.2) | drawn -251.0 .. -237.6 x 691.5 .. 694.3, its solid -251.0 .. -237.6 x 692.5 .. 692.8 (1.55 m off) |
| a8 deco 185 | deco `tele_fang_anchor` | -165.3, 726.2 (z -2.2 .. 1.3) | drawn -166.6 .. -164.0 x 724.2 .. 728.2, its solid -166.6 .. -164.0 x 725.0 .. 728.1 (0.80 m off) |
| a8 deco 187 | deco `tele_fang_house` | -159.7, 724.9 (z -1.6 .. 1.7) | drawn -164.4 .. -154.9 x 720.0 .. 729.9, its solid -164.0 .. -155.0 x 725.1 .. 725.4 (5.15 m off) |
| a8 deco 289 | deco `tele_grate` | -220.2, 745.8 (z -2.6 .. 1.2) | drawn -221.0 .. -219.4 x 745.0 .. 746.5, its solid -221.0 .. -219.4 x 746.2 .. 746.5 (1.24 m off) |
| a8 deco 331 | deco `tele_roof_high` | -274.7, 790.9 (z -5.6 .. 1.3) | drawn -281.4 .. -268.0 x 789.5 .. 792.3, its solid -281.4 .. -268.0 x 790.5 .. 791.0 (1.40 m off) |
| a8 mover chair1 | mover `chair_tele` | -188.5, 714.9 (z -2.2 .. 0.3) | model -0.6 .. 0.6 x -3.3 .. 0.1 against its shapes -0.6 .. 0.6 x -3.3 .. -3.1 (3.20 m off) |
| a8 mover chair2 | mover `chair_tele` | -184.6, 712.3 (z -2.2 .. 0.3) | model -0.6 .. 0.6 x -3.3 .. 0.1 against its shapes -0.6 .. 0.6 x -3.3 .. -3.1 (3.20 m off) |
| a8 mover chair3 | mover `chair_tele` | -180.7, 709.7 (z -2.2 .. 0.3) | model -0.6 .. 0.6 x -3.3 .. 0.1 against its shapes -0.6 .. 0.6 x -3.3 .. -3.1 (3.20 m off) |
| a8 mover chair4 | mover `chair_tele` | -176.8, 707.1 (z -2.2 .. 0.3) | model -0.6 .. 0.6 x -3.3 .. 0.1 against its shapes -0.6 .. 0.6 x -3.3 .. -3.1 (3.20 m off) |
| a8 mover zip | mover `zip_trolley_tele` | -166.2, 727.8 (z -2.1 .. 0.1) | model -0.3 .. 0.3 x -1.0 .. 0.4 against its shapes -0.3 .. 0.3 x -1.0 .. 0.0 (0.38 m off) |
| a8 mover cw_a1 | mover `counterweight_hung_tele` | -197.1, 720.3 (z -2.1 .. 0.5) | model -0.8 .. 0.8 x -1.2 .. 0.9 against its shapes -0.8 .. 0.8 x -1.2 .. 0.5 (0.40 m off) |
| a8 mover cw_b1 | mover `counterweight_hung_tele` | -200.3, 734.3 (z -2.1 .. 0.5) | model -0.8 .. 0.8 x -1.2 .. 0.9 against its shapes -0.8 .. 0.8 x -1.2 .. 0.5 (0.40 m off) |
| a8 mover cw_a2 | mover `counterweight_hung_tele` | -197.1, 734.3 (z -2.1 .. 0.5) | model -0.8 .. 0.8 x -1.2 .. 0.9 against its shapes -0.8 .. 0.8 x -1.2 .. 0.5 (0.40 m off) |
| a8 mover cw_b2 | mover `counterweight_hung_tele` | -200.3, 748.3 (z -2.1 .. 0.5) | model -0.8 .. 0.8 x -1.2 .. 0.9 against its shapes -0.8 .. 0.8 x -1.2 .. 0.5 (0.40 m off) |

## a9 El Glaciar

### DEPTH (2)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a9 deco 91 | deco `ice_axe` with deco `glaciar_wall_high` (a9 deco 29) | -326.9, 832.3 (z -1.5 .. -1.5) | 0.77 m apart in depth, overlapping on screen |
| a9 deco 92 | deco `rope_coil_frozen` with deco `glaciar_wall_high` (a9 deco 29) | -326.2, 832.1 (z -1.9 .. -1.3) | 0.43 m apart in depth, overlapping on screen |

### SKIN (31)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a9 deco 1 | deco `glaciar_bed_mass` | -308.2, 761.2 (z -2.4 .. 1.9) | drawn -334.5 .. -281.9 x 736.4 .. 786.0, its solid -331.0 .. -282.0 x 780.0 .. 786.0 (43.60 m off) |
| a9 deco 0 | deco `glaciar_west_mass` | -350.0, 826.9 (z -2.3 .. 0.9) | drawn -369.0 .. -331.0 x 767.9 .. 886.0, its solid -341.0 .. -331.0 x 780.0 .. 886.0 (28.00 m off) |
| a9 deco 5 | deco `glaciar_cave_mass` | -288.6, 810.0 (z -2.4 .. 1.4) | drawn -305.6 .. -271.5 x 790.0 .. 829.9, its solid -305.5 .. -271.5 x 790.8 .. 829.9 (0.77 m off) |
| a9 deco 4 | deco `glaciar_roof_mass` | -317.2, 809.9 (z -2.4 .. 1.4) | drawn -331.5 .. -302.9 x 807.8 .. 812.0, its solid -331.0 .. -303.0 x 808.5 .. 812.0 (0.75 m off) |
| a9 deco 6 | deco `glaciar_brink_mass` | -324.5, 823.9 (z -2.4 .. 1.3) | drawn -327.5 .. -321.4 x 815.8 .. 832.0, its solid -327.5 .. -321.4 x 817.0 .. 832.0 (1.18 m off) |
| a9 deco 7 | deco `glaciar_tobogan_mass` | -311.5, 825.3 (z -2.4 .. 1.3) | drawn -318.8 .. -304.2 x 816.1 .. 834.5, its solid -318.8 .. -304.2 x 817.2 .. 834.5 (1.08 m off) |
| a9 deco 8 | deco `glaciar_upper_body` | -308.3, 858.9 (z -2.4 .. 2.0) | drawn -337.8 .. -278.8 x 833.2 .. 884.6, its solid -331.0 .. -278.8 x 834.5 .. 884.6 (6.80 m off) |
| a9 deco 140 | deco `glaciar_glaze_nose` | -302.6, 885.4 (z -1.2 .. 1.5) | drawn -303.5 .. -301.7 x 884.1 .. 886.8, its solid -302.9 .. -301.8 x 884.6 .. 886.8 (0.60 m off) |
| a9 deco 14 | deco `glaciar_landing` | -306.9, 784.6 (z -3.3 .. 1.3) | drawn -308.9 .. -304.9 x 783.3 .. 786.0, its solid -308.4 .. -305.3 x 785.5 .. 786.0 (2.20 m off) |
| a9 deco 2 | deco `glaciar_corner_ledge` | -329.5, 797.2 (z -2.4 .. 1.3) | drawn -331.5 .. -327.4 x 796.0 .. 798.5, its solid -331.0 .. -327.5 x 796.1 .. 798.5 (0.50 m off) |
| a9 deco 3 | deco `glaciar_shelf_mass` | -325.2, 803.2 (z -2.4 .. 1.4) | drawn -331.4 .. -318.9 x 802.4 .. 804.0, its solid -331.0 .. -319.0 x 802.4 .. 804.0 (0.40 m off) |
| a9 deco 51 | deco `glaciar_fang_a` | -327.0, 801.4 (z -0.4 .. 0.6) | drawn -327.5 .. -326.5 x 800.0 .. 802.9, its solid -327.2 .. -326.6 x 800.0 .. 802.6 (0.33 m off) |
| a9 deco 11 | deco `glaciar_flake` | -301.4, 820.4 (z -3.9 .. 1.7) | drawn -305.0 .. -297.8 x 814.6 .. 826.2, its solid -303.1 .. -301.4 x 821.8 .. 825.2 (7.20 m off) |
| a9 deco 10 | deco `glaciar_sill_mass` | -283.8, 829.5 (z -2.5 .. 1.4) | drawn -286.6 .. -281.0 x 828.9 .. 830.2, its solid -286.6 .. -281.0 x 829.4 .. 830.2 (0.53 m off) |
| a9 deco 99 | deco `glaciar_fang_tusk` | -280.6, 833.3 (z -0.5 .. 0.7) | drawn -281.2 .. -279.9 x 831.6 .. 835.0, its solid -280.9 .. -280.3 x 831.6 .. 834.7 (0.37 m off) |
| a9 deco 103 | deco `glaciar_knob_side` | -282.4, 837.8 (z -0.4 .. 0.3) | drawn -282.8 .. -282.0 x 837.6 .. 838.1, its solid -282.5 .. -282.0 x 837.6 .. 838.0 (0.34 m off) |
| a9 deco 104 | deco `glaciar_knob_side` | -282.4, 839.3 (z -0.4 .. 0.3) | drawn -282.8 .. -282.0 x 839.1 .. 839.6, its solid -282.5 .. -282.0 x 839.1 .. 839.5 (0.34 m off) |
| a9 deco 106 | deco `glaciar_knob_side` | -282.4, 842.3 (z -0.4 .. 0.3) | drawn -282.8 .. -282.0 x 842.1 .. 842.6, its solid -282.5 .. -282.0 x 842.1 .. 842.5 (0.34 m off) |
| a9 deco 107 | deco `glaciar_knob_side` | -282.4, 843.8 (z -0.4 .. 0.3) | drawn -282.8 .. -282.0 x 843.6 .. 844.1, its solid -282.5 .. -282.0 x 843.6 .. 844.0 (0.34 m off) |
| a9 deco 108 | deco `glaciar_knob_side` | -282.4, 845.2 (z -0.4 .. 0.3) | drawn -282.8 .. -282.0 x 845.0 .. 845.5, its solid -282.5 .. -282.0 x 845.0 .. 845.4 (0.34 m off) |
| a9 deco 114 | deco `glaciar_knob_side` | -278.8, 850.4 (z -0.4 .. 0.3) | drawn -279.1 .. -278.4 x 850.2 .. 850.6, its solid -278.8 .. -278.4 x 850.2 .. 850.6 (0.31 m off) |
| a9 deco 133 | deco `glaciar_knob_side` | -296.0, 872.6 (z -0.5 .. 0.4) | drawn -296.4 .. -295.6 x 872.4 .. 872.9, its solid -296.4 .. -296.0 x 872.4 .. 872.9 (0.36 m off) |
| a9 deco 136 | deco `glaciar_knob_side` | -296.0, 878.6 (z -0.4 .. 0.3) | drawn -296.4 .. -295.7 x 878.4 .. 878.8, its solid -296.4 .. -296.0 x 878.4 .. 878.8 (0.33 m off) |
| a9 deco 137 | deco `glaciar_knob_side` | -296.0, 879.9 (z -0.4 .. 0.3) | drawn -296.4 .. -295.7 x 879.7 .. 880.1, its solid -296.4 .. -296.0 x 879.7 .. 880.1 (0.33 m off) |
| a9 deco 112 | deco `glaciar_knob_roof` | -280.7, 850.0 (z -0.4 .. 0.3) | drawn -281.0 .. -280.4 x 849.6 .. 850.4, its solid -280.9 .. -280.5 x 849.6 .. 850.1 (0.35 m off) |
| a9 deco 113 | deco `glaciar_knob_roof` | -279.6, 850.1 (z -0.4 .. 0.3) | drawn -279.9 .. -279.3 x 849.7 .. 850.5, its solid -279.8 .. -279.4 x 849.7 .. 850.2 (0.35 m off) |
| a9 deco 128 | deco `glaciar_knob_roof` | -288.5, 871.7 (z -0.5 .. 0.3) | drawn -288.9 .. -288.1 x 871.2 .. 872.1, its solid -288.7 .. -288.3 x 871.2 .. 871.8 (0.40 m off) |
| a9 deco 129 | deco `glaciar_knob_roof` | -290.2, 871.7 (z -0.5 .. 0.3) | drawn -290.6 .. -289.8 x 871.2 .. 872.1, its solid -290.4 .. -290.0 x 871.2 .. 871.8 (0.40 m off) |
| a9 deco 130 | deco `glaciar_knob_roof` | -291.9, 871.7 (z -0.5 .. 0.3) | drawn -292.3 .. -291.5 x 871.2 .. 872.1, its solid -292.1 .. -291.7 x 871.2 .. 871.8 (0.40 m off) |
| a9 deco 131 | deco `glaciar_knob_roof` | -293.6, 871.7 (z -0.5 .. 0.3) | drawn -294.0 .. -293.2 x 871.2 .. 872.1, its solid -293.8 .. -293.4 x 871.2 .. 871.8 (0.40 m off) |
| a9 deco 132 | deco `glaciar_knob_roof` | -295.2, 871.7 (z -0.5 .. 0.3) | drawn -295.6 .. -294.8 x 871.2 .. 872.1, its solid -295.4 .. -295.0 x 871.2 .. 871.8 (0.40 m off) |

### STANDIN (6)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a9 deco 70 | deco `glaciar_climber_ice` | -302.4, 807.1 (z -3.3 .. -1.3) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a9 deco 71 | deco `glaciar_climber_ice` | -302.4, 810.0 (z -3.5 .. -1.5) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a9 deco 72 | deco `glaciar_climber_ice` | -329.9, 814.6 (z -3.3 .. -1.3) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a9 deco 73 | deco `glaciar_climber_ice` | -328.7, 820.4 (z -3.5 .. -1.5) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a9 deco 74 | deco `glaciar_climber_ice` | -329.9, 826.2 (z -3.3 .. -1.3) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a9 deco 75 | deco `glaciar_climber_ice` | -328.2, 830.8 (z -3.5 .. -1.5) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |

### SEAM (4)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a9 deco 1 | deco `glaciar_bed_mass` with deco `tele_high_deck_back` (a8 deco 333) | -308.2, 761.2 (z -2.4 .. 1.9) | tops both at y 786.00, overlapping 0.03 m2 |
| a9 deco 1 | deco `glaciar_bed_mass` with deco `tele_deck_plank_14` (a8 deco 5) | -308.2, 761.2 (z -2.4 .. 1.9) | tops both at y 786.00, overlapping 0.24 m2 |
| a9 deco 5 | deco `glaciar_cave_mass` with deco `tele_roof_high` (a8 deco 331) | -288.6, 810.0 (z -2.4 .. 1.4) | east ends both at x -271.50, overlapping 0.11 m2 |
| a9 deco 30 | deco `glaciar_flank_mass` with deco `tele_roof_high` (a8 deco 331) | -279.6, 827.1 (z -8.3 .. -1.1) | undersides both at y 790.90, overlapping 0.19 m2 |

## a10 La Cresta de la Tormenta

### SKIN (19)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a10 deco 0 | deco `tormenta_ridge_mass` | -331.5, 904.7 (z -3.3 .. 1.6) | drawn -363.0 .. -300.0 x 882.6 .. 926.9, its solid -362.0 .. -300.0 x 880.0 .. 923.0 (3.83 m off) |
| a10 deco 1 | deco `tormenta_ridge_high` | -344.9, 941.2 (z -2.5 .. 1.9) | drawn -369.5 .. -320.2 x 920.5 .. 961.9, its solid -362.0 .. -320.5 x 920.4 .. 962.0 (7.51 m off) |
| a10 deco 18 | deco `tormenta_quartz_knob_c` | -295.5, 893.2 (z -1.5 .. 0.3) | drawn -296.1 .. -294.9 x 892.8 .. 893.6, its solid -295.8 .. -295.3 x 893.0 .. 893.4 (0.44 m off) |
| a10 deco 20 | deco `tormenta_quartz_knob_c` | -295.5, 895.6 (z -1.5 .. 0.3) | drawn -296.1 .. -294.9 x 895.2 .. 896.0, its solid -295.8 .. -295.3 x 895.4 .. 895.8 (0.44 m off) |
| a10 deco 22 | deco `tormenta_quartz_knob_c` | -295.5, 898.0 (z -1.5 .. 0.3) | drawn -296.1 .. -294.9 x 897.6 .. 898.4, its solid -295.8 .. -295.3 x 897.8 .. 898.2 (0.44 m off) |
| a10 deco 24 | deco `tormenta_quartz_knob_c` | -295.5, 900.4 (z -1.5 .. 0.3) | drawn -296.1 .. -294.9 x 900.0 .. 900.8, its solid -295.8 .. -295.3 x 900.2 .. 900.6 (0.44 m off) |
| a10 deco 72 | deco `tormenta_quartz_knob_c` | -287.6, 942.7 (z -1.5 .. 0.3) | drawn -288.2 .. -287.0 x 942.3 .. 943.1, its solid -287.9 .. -287.4 x 942.5 .. 942.9 (0.44 m off) |
| a10 deco 92 | deco `tormenta_quartz_knob_c` | -323.5, 949.0 (z -1.7 .. 0.3) | drawn -324.2 .. -322.8 x 948.5 .. 949.5, its solid -323.8 .. -323.4 x 948.7 .. 949.3 (0.51 m off) |
| a10 deco 93 | deco `tormenta_quartz_knob_c` | -323.8, 950.6 (z -1.7 .. 0.3) | drawn -324.5 .. -323.1 x 950.1 .. 951.1, its solid -324.1 .. -323.7 x 950.3 .. 950.9 (0.51 m off) |
| a10 deco 19 | deco `tormenta_quartz_knob_b` | -296.8, 894.4 (z -1.5 .. 0.3) | drawn -297.3 .. -296.2 x 894.0 .. 894.8, its solid -297.1 .. -296.6 x 894.2 .. 894.6 (0.41 m off) |
| a10 deco 21 | deco `tormenta_quartz_knob_b` | -296.8, 896.8 (z -1.5 .. 0.3) | drawn -297.3 .. -296.2 x 896.4 .. 897.2, its solid -297.1 .. -296.6 x 896.6 .. 897.0 (0.41 m off) |
| a10 deco 23 | deco `tormenta_quartz_knob_b` | -296.8, 899.2 (z -1.5 .. 0.3) | drawn -297.3 .. -296.2 x 898.8 .. 899.6, its solid -297.1 .. -296.6 x 899.0 .. 899.4 (0.41 m off) |
| a10 deco 25 | deco `tormenta_quartz_knob_b` | -296.8, 901.5 (z -1.5 .. 0.3) | drawn -297.4 .. -296.3 x 901.2 .. 901.9, its solid -297.1 .. -296.7 x 901.3 .. 901.8 (0.41 m off) |
| a10 deco 91 | deco `tormenta_quartz_knob_b` | -324.5, 948.0 (z -1.7 .. 0.3) | drawn -325.1 .. -323.9 x 947.5 .. 948.4, its solid -324.8 .. -324.4 x 947.7 .. 948.3 (0.48 m off) |
| a10 deco 37 | deco `tormenta_aguja` | -304.2, 901.4 (z -3.1 .. 1.1) | drawn -307.0 .. -301.5 x 895.4 .. 907.3, its solid -306.7 .. -303.6 x 900.1 .. 907.3 (4.70 m off) |
| a10 deco 71 | deco `tormenta_quartz_knob` | -287.5, 941.7 (z -1.5 .. 0.3) | drawn -288.0 .. -287.1 x 941.2 .. 942.1, its solid -287.9 .. -287.4 x 941.4 .. 941.8 (0.37 m off) |
| a10 deco 90 | deco `tormenta_quartz_knob` | -325.5, 947.1 (z -1.7 .. 0.3) | drawn -326.0 .. -324.9 x 946.6 .. 947.6, its solid -325.8 .. -325.4 x 946.7 .. 947.3 (0.43 m off) |
| a10 deco 94 | deco `tormenta_quartz_knob` | -322.8, 951.7 (z -1.7 .. 0.3) | drawn -323.3 .. -322.2 x 951.2 .. 952.2, its solid -323.1 .. -322.7 x 951.3 .. 951.9 (0.43 m off) |
| a10 deco 5 | deco `tormenta_porch` | -307.7, 885.1 (z -3.4 .. 1.4) | drawn -313.5 .. -302.0 x 884.3 .. 886.0, its solid -312.0 .. -302.0 x 884.6 .. 886.0 (1.50 m off) |

## a11 La Cumbre

### ZFIGHT (2)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a11 deco 11 | deco `cumbre_rock_west` with deco `cumbre_rock_saddle` (a11 deco 10) | -438.7, 982.1 (z -3.0 .. 1.2) | front faces both at z 0.54, overlapping 0.55 m2 |
| a11 deco 10 | deco `cumbre_rock_saddle` with deco `cumbre_rock_face` (a11 deco 9) | -395.2, 983.0 (z -2.9 .. 1.2) | front faces both at z -0.09, overlapping 2.24 m2 |

### DEPTH (2)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a11 deco 66 | deco `cumbre_weight_stack` with deco `cumbre_gym_back_lo` (a11 deco 60) | -366.5, 1012.5 (z -0.7 .. 1.0) | 0.55 m apart in depth, overlapping on screen |
| a11 deco 67 | deco `cumbre_weight_stack` with deco `cumbre_gym_back_lo` (a11 deco 60) | -364.5, 1012.5 (z -0.7 .. 1.0) | 0.55 m apart in depth, overlapping on screen |

### SKIN (53)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a11 deco 33 | deco `cumbre_lift_landing` | -344.3, 979.8 (z -2.5 .. 1.1) | drawn -349.1 .. -339.5 x 977.1 .. 982.4, its solid -347.6 .. -339.6 x 980.0 .. 980.3 (2.85 m off) |
| a11 deco 38 | deco `cumbre_letter_s` | -349.2, 987.0 (z -1.1 .. 1.2) | drawn -350.3 .. -348.2 x 985.8 .. 988.2, its solid -350.2 .. -348.3 x 986.2 .. 987.9 (0.38 m off) |
| a11 deco 47 | deco `cumbre_ramp_slab` | -337.7, 987.7 (z -1.2 .. 1.2) | drawn -340.4 .. -335.0 x 985.5 .. 990.0, its solid -340.2 .. -335.7 x 986.0 .. 987.6 (2.33 m off) |
| a11 deco 48 | deco `cumbre_ramp_slab` | -344.2, 994.3 (z -1.2 .. 1.2) | drawn -346.8 .. -341.6 x 992.2 .. 996.4, its solid -346.3 .. -341.7 x 992.7 .. 994.1 (2.37 m off) |
| a11 deco 49 | deco `cumbre_ramp_slab` | -337.5, 1002.1 (z -1.2 .. 1.2) | drawn -340.0 .. -335.0 x 1000.2 .. 1004.0, its solid -339.9 .. -335.3 x 1000.6 .. 1001.6 (2.41 m off) |
| a11 deco 57 | deco `cumbre_ticket_booth` | -337.7, 1014.0 (z -1.2 .. 1.2) | drawn -339.2 .. -336.2 x 1012.0 .. 1016.1, its solid -339.2 .. -336.2 x 1012.0 .. 1014.7 (1.35 m off) |
| a11 deco 3 | deco `cumbre_ladder_booth` | -341.3, 1009.4 (z -1.6 .. 0.3) | drawn -342.3 .. -340.2 x 1007.1 .. 1011.6, its solid -341.6 .. -340.8 x 1007.2 .. 1011.1 (0.74 m off) |
| a11 deco 70 | deco `cumbre_rope_beam` | -369.6, 1017.6 (z -1.3 .. 0.5) | drawn -371.0 .. -368.2 x 1016.4 .. 1018.9, its solid -371.0 .. -368.2 x 1018.4 .. 1018.6 (1.99 m off) |
| a11 deco 4 | deco `cumbre_ladder_floor3` | -347.1, 1021.2 (z -0.9 .. 0.3) | drawn -348.8 .. -345.4 x 1020.0 .. 1022.5, its solid -346.7 .. -345.7 x 1020.2 .. 1022.4 (2.15 m off) |
| a11 deco 71 | deco `cumbre_practice_ring` | -366.3, 1022.8 (z -1.2 .. 1.2) | drawn -369.6 .. -363.0 x 1022.0 .. 1023.7, its solid -369.6 .. -363.0 x 1022.0 .. 1022.5 (1.19 m off) |
| a11 deco 72 | deco `cumbre_gym_argolla` | -365.5, 1029.9 (z -0.2 .. 0.2) | drawn -365.8 .. -365.2 x 1028.3 .. 1031.5, its solid -365.8 .. -365.2 x 1028.3 .. 1028.9 (2.64 m off) |
| a11 deco 73 | deco `cumbre_gym_argolla` | -360.5, 1029.9 (z -0.2 .. 0.2) | drawn -360.8 .. -360.2 x 1028.3 .. 1031.5, its solid -360.8 .. -360.2 x 1028.3 .. 1028.9 (2.64 m off) |
| a11 deco 74 | deco `cumbre_gym_argolla` | -355.5, 1029.9 (z -0.2 .. 0.2) | drawn -355.8 .. -355.2 x 1028.3 .. 1031.5, its solid -355.8 .. -355.2 x 1028.3 .. 1028.9 (2.64 m off) |
| a11 deco 75 | deco `cumbre_gym_argolla` | -350.5, 1029.9 (z -0.2 .. 0.2) | drawn -350.8 .. -350.2 x 1028.3 .. 1031.5, its solid -350.8 .. -350.2 x 1028.3 .. 1028.9 (2.64 m off) |
| a11 deco 5 | deco `cumbre_ladder_hatch` | -346.4, 1029.4 (z -0.2 .. 0.3) | drawn -347.2 .. -345.6 x 1026.9 .. 1031.8, its solid -346.8 .. -346.0 x 1027.0 .. 1030.9 (0.92 m off) |
| a11 deco 76 | deco `cumbre_arena_floor` | -357.8, 1032.3 (z -6.0 .. 1.2) | drawn -372.2 .. -343.3 x 1031.4 .. 1033.1, its solid -372.2 .. -343.3 x 1031.4 .. 1032.0 (1.12 m off) |
| a11 deco 77 | deco `cumbre_arena_ring` | -357.8, 1033.2 (z -4.3 .. 1.2) | drawn -363.3 .. -352.2 x 1032.0 .. 1034.5, its solid -363.4 .. -352.1 x 1032.0 .. 1034.1 (0.40 m off) |
| a11 deco 79 | deco `cumbre_stands_west` | -368.9, 1034.5 (z -3.1 .. 1.2) | drawn -372.3 .. -365.6 x 1031.9 .. 1037.2, its solid -372.2 .. -365.6 x 1033.9 .. 1036.9 (2.02 m off) |
| a11 deco 84 | deco `cumbre_bridge_stub` | -376.3, 1031.8 (z -1.2 .. 1.2) | drawn -380.5 .. -372.1 x 1029.4 .. 1034.3, its solid -380.2 .. -372.2 x 1030.9 .. 1032.1 (2.20 m off) |
| a11 deco 6 | deco `cumbre_bridge_hang` | -400.3, 1027.1 (z -1.2 .. 0.5) | drawn -401.1 .. -399.5 x 1021.0 .. 1033.2, its solid -401.0 .. -399.9 x 1021.4 .. 1030.5 (2.69 m off) |
| a11 deco 85 | deco `cumbre_tower_base` | -406.0, 1025.0 (z -2.6 .. 1.3) | drawn -411.1 .. -400.9 x 1019.0 .. 1031.0, its solid -411.0 .. -401.0 x 1021.4 .. 1031.0 (2.40 m off) |
| a11 deco 88 | deco `cumbre_tower_niche` | -409.4, 1035.1 (z -1.2 .. 1.2) | drawn -410.0 .. -408.7 x 1033.5 .. 1036.8, its solid -410.0 .. -408.7 x 1034.1 .. 1036.8 (0.62 m off) |
| a11 deco 89 | deco `cumbre_tower_niche` | -402.6, 1039.1 (z -1.2 .. 1.2) | drawn -403.3 .. -402.0 x 1037.5 .. 1040.8, its solid -403.3 .. -402.0 x 1038.1 .. 1040.8 (0.62 m off) |
| a11 deco 90 | deco `cumbre_tower_niche` | -409.4, 1043.1 (z -1.2 .. 1.2) | drawn -410.0 .. -408.7 x 1041.5 .. 1044.8, its solid -410.0 .. -408.7 x 1042.1 .. 1044.8 (0.62 m off) |
| a11 deco 91 | deco `cumbre_tower_niche` | -402.6, 1047.1 (z -1.2 .. 1.2) | drawn -403.3 .. -402.0 x 1045.5 .. 1048.8, its solid -403.3 .. -402.0 x 1046.1 .. 1048.8 (0.62 m off) |
| a11 deco 92 | deco `cumbre_tower_niche` | -409.4, 1051.1 (z -1.2 .. 1.2) | drawn -410.0 .. -408.7 x 1049.5 .. 1052.8, its solid -410.0 .. -408.7 x 1050.1 .. 1052.8 (0.62 m off) |
| a11 deco 93 | deco `cumbre_tower_niche` | -402.6, 1055.1 (z -1.2 .. 1.2) | drawn -403.3 .. -402.0 x 1053.5 .. 1056.8, its solid -403.3 .. -402.0 x 1054.1 .. 1056.8 (0.62 m off) |
| a11 deco 97 | deco `cumbre_case_top` | -405.1, 1032.2 (z -1.3 .. 1.2) | drawn -405.4 .. -404.8 x 1031.9 .. 1032.5, its solid -405.4 .. -404.8 x 1032.3 .. 1032.5 (0.42 m off) |
| a11 deco 98 | deco `cumbre_case_top` | -406.9, 1033.4 (z -1.3 .. 1.2) | drawn -407.2 .. -406.6 x 1033.1 .. 1033.7, its solid -407.2 .. -406.6 x 1033.5 .. 1033.7 (0.42 m off) |
| a11 deco 99 | deco `cumbre_case_top` | -406.9, 1036.0 (z -1.3 .. 1.2) | drawn -407.2 .. -406.6 x 1035.7 .. 1036.3, its solid -407.2 .. -406.6 x 1036.1 .. 1036.3 (0.42 m off) |
| a11 deco 100 | deco `cumbre_case_top` | -405.1, 1037.2 (z -1.3 .. 1.2) | drawn -405.4 .. -404.8 x 1036.9 .. 1037.5, its solid -405.4 .. -404.8 x 1037.3 .. 1037.5 (0.42 m off) |
| a11 deco 101 | deco `cumbre_case_top` | -405.1, 1040.0 (z -1.3 .. 1.2) | drawn -405.4 .. -404.8 x 1039.7 .. 1040.3, its solid -405.4 .. -404.8 x 1040.1 .. 1040.3 (0.42 m off) |
| a11 deco 102 | deco `cumbre_case_top` | -406.9, 1041.2 (z -1.3 .. 1.2) | drawn -407.2 .. -406.6 x 1040.9 .. 1041.5, its solid -407.2 .. -406.6 x 1041.3 .. 1041.5 (0.42 m off) |
| a11 deco 103 | deco `cumbre_case_top` | -406.9, 1044.0 (z -1.3 .. 1.2) | drawn -407.2 .. -406.6 x 1043.7 .. 1044.3, its solid -407.2 .. -406.6 x 1044.1 .. 1044.3 (0.42 m off) |
| a11 deco 104 | deco `cumbre_case_top` | -405.1, 1045.2 (z -1.3 .. 1.2) | drawn -405.4 .. -404.8 x 1044.9 .. 1045.5, its solid -405.4 .. -404.8 x 1045.3 .. 1045.5 (0.42 m off) |
| a11 deco 105 | deco `cumbre_case_top` | -405.1, 1048.0 (z -1.3 .. 1.2) | drawn -405.4 .. -404.8 x 1047.7 .. 1048.3, its solid -405.4 .. -404.8 x 1048.1 .. 1048.3 (0.42 m off) |
| a11 deco 106 | deco `cumbre_case_top` | -406.9, 1049.2 (z -1.3 .. 1.2) | drawn -407.2 .. -406.6 x 1048.9 .. 1049.5, its solid -407.2 .. -406.6 x 1049.3 .. 1049.5 (0.42 m off) |
| a11 deco 107 | deco `cumbre_case_top` | -406.9, 1052.0 (z -1.3 .. 1.2) | drawn -407.2 .. -406.6 x 1051.7 .. 1052.3, its solid -407.2 .. -406.6 x 1052.1 .. 1052.3 (0.42 m off) |
| a11 deco 108 | deco `cumbre_case_top` | -405.1, 1053.2 (z -1.3 .. 1.2) | drawn -405.4 .. -404.8 x 1052.9 .. 1053.5, its solid -405.4 .. -404.8 x 1053.3 .. 1053.5 (0.42 m off) |
| a11 deco 109 | deco `cumbre_case_top` | -405.1, 1055.8 (z -1.3 .. 1.2) | drawn -405.4 .. -404.8 x 1055.5 .. 1056.1, its solid -405.4 .. -404.8 x 1055.9 .. 1056.1 (0.42 m off) |
| a11 deco 110 | deco `cumbre_case_top` | -406.9, 1056.9 (z -1.3 .. 1.2) | drawn -407.2 .. -406.6 x 1056.6 .. 1057.2, its solid -407.2 .. -406.6 x 1057.0 .. 1057.2 (0.42 m off) |
| a11 deco 94 | deco `cumbre_tower_shelf` | -409.4, 1058.5 (z -1.2 .. 1.2) | drawn -410.0 .. -408.7 x 1057.0 .. 1060.0, its solid -410.0 .. -408.7 x 1057.6 .. 1058.0 (2.02 m off) |
| a11 deco 111 | deco `cumbre_tower_top_cases` | -405.8, 1059.9 (z -1.3 .. 1.2) | drawn -409.5 .. -402.0 x 1058.8 .. 1061.0, its solid -409.5 .. -408.5 x 1059.5 .. 1059.8 (6.48 m off) |
| a11 deco 113 | deco `cumbre_palco` | -404.2, 1062.0 (z -2.3 .. 1.3) | drawn -411.6 .. -396.8 x 1058.1 .. 1065.8, its solid -411.6 .. -396.8 x 1061.0 .. 1065.8 (2.85 m off) |
| a11 deco 114 | deco `cumbre_winners_deck` | -406.6, 1069.1 (z -3.1 .. 1.2) | drawn -412.4 .. -400.8 x 1065.8 .. 1072.4, its solid -412.4 .. -400.8 x 1065.8 .. 1066.3 (6.05 m off) |
| a11 deco 7 | deco `cumbre_ladder_stand` | -400.5, 1064.1 (z -0.2 .. 0.3) | drawn -401.2 .. -399.8 x 1061.6 .. 1066.6, its solid -400.5 .. -399.8 x 1061.9 .. 1065.8 (0.83 m off) |
| a11 deco 115 | deco `podium` | -406.0, 1067.1 (z -0.9 .. 0.9) | drawn -406.7 .. -405.3 x 1066.3 .. 1067.9, its solid -408.1 .. -403.9 x 1066.3 .. 1067.9 (1.33 m off) |
| a11 deco 119 | deco `cumbre_bath_pool` | -428.6, 1007.4 (z -2.4 .. 1.3) | drawn -439.5 .. -417.7 x 1005.2 .. 1009.6, its solid -436.0 .. -418.0 x 1006.0 .. 1008.4 (3.51 m off) |
| a11 deco 11 | deco `cumbre_rock_west` | -438.7, 982.1 (z -3.0 .. 1.2) | drawn -465.0 .. -412.4 x 941.0 .. 1023.1, its solid -464.0 .. -418.0 x 957.0 .. 1023.0 (16.00 m off) |
| a11 deco 10 | deco `cumbre_rock_saddle` | -395.2, 983.0 (z -2.9 .. 1.2) | drawn -419.4 .. -371.0 x 944.3 .. 1021.6, its solid -418.0 .. -372.0 x 962.0 .. 1021.6 (17.78 m off) |
| a11 deco 9 | deco `cumbre_rock_face` | -352.5, 981.1 (z -4.9 .. 1.5) | drawn -376.8 .. -328.2 x 953.2 .. 1009.0, its solid -372.0 .. -330.0 x 962.0 .. 1008.5 (8.86 m off) |
| a11 mover carrito | mover `cumbre_trolley` | -404.4, 981.2 (z -1.3 .. 0.4) | model -0.8 .. 0.8 x -1.2 .. 1.0 against its shapes -0.7 .. 0.7 x -1.2 .. 0.2 (0.71 m off) |
| a11 mover cable_trolley | mover `cumbre_cable_trolley` | -412.8, 1065.0 (z -0.3 .. 0.1) | model -0.4 .. 0.4 x -0.8 .. 0.3 against its shapes -0.5 .. 0.5 x -0.8 .. -0.1 (0.33 m off) |

### STANDIN (34)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a11 deco 12 | deco `cumbre_rock_foot` | -415.5, 937.4 (z -2.5 .. -1.3) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 13 | deco `cumbre_cloud_bank_far` | -478.0, 943.0 (z -22.5 .. -22.3) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 14 | deco `cumbre_cloud_bank_mid` | -473.0, 942.5 (z -10.5 .. -10.3) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 15 | deco `cumbre_cloud_bank_near` | -468.0, 931.5 (z -5.2 .. -5.0) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 16 | deco `cumbre_cloud_seam` | -312.2, 961.0 (z -10.4 .. -10.1) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 18 | deco `cumbre_station_hall` | -351.3, 967.1 (z -4.0 .. -1.2) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 19 | deco `cumbre_station_gate` | -338.1, 966.9 (z -1.4 .. -0.6) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 21 | deco `cumbre_machine_back` | -385.0, 971.4 (z -3.9 .. -0.1) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 22 | deco `cumbre_void` | -387.2, 953.3 (z -4.2 .. -1.5) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 23 | deco `cumbre_bull_pier` | -372.5, 956.6 (z -1.7 .. -0.4) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 24 | deco `cumbre_gear_hanger` | -381.4, 975.6 (z -1.7 .. -0.4) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 25 | deco `cumbre_gear_hanger` | -385.9, 976.7 (z -1.7 .. -0.4) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 26 | deco `cumbre_gear_hanger` | -390.7, 977.7 (z -1.7 .. -0.4) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 31 | deco `cumbre_service_back` | -355.7, 981.2 (z -2.5 .. -1.2) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 34 | deco `cumbre_lift_shaft` | -342.4, 996.0 (z -2.6 .. -1.3) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 44 | deco `cumbre_letter_a` | -355.1, 990.4 (z -3.0 .. -0.7) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 45 | deco `cumbre_letter_d` | -358.2, 994.2 (z -3.0 .. -0.7) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 46 | deco `cumbre_sign_beam` | -350.1, 990.1 (z -1.6 .. -0.7) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 56 | deco `cumbre_chain_beam` | -346.1, 1011.1 (z -1.9 .. -0.4) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 59 | deco `cumbre_old_stairs` | -339.7, 1022.5 (z -3.8 .. -1.7) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 60 | deco `cumbre_gym_back_lo` | -357.2, 1016.6 (z -3.1 .. -1.2) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 61 | deco `cumbre_gym_back_hi` | -357.8, 1026.9 (z -3.1 .. -1.3) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 65 | deco `cumbre_gym_stilts` | -358.8, 996.6 (z -2.0 .. -1.0) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 68 | deco `cumbre_gym_rack` | -367.0, 1013.1 (z -2.2 .. -1.3) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 69 | deco `cumbre_gym_rack` | -351.0, 1013.1 (z -2.2 .. -1.3) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 80 | deco `cumbre_stands_back` | -357.8, 1033.2 (z -10.8 .. -5.6) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 81 | deco `cumbre_floodlight` | -344.0, 1040.4 (z -1.4 .. -0.4) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 82 | deco `cumbre_floodlight` | -371.5, 1040.4 (z -1.4 .. -0.4) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 95 | deco `cumbre_tower_back_lo` | -405.7, 1038.5 (z -2.7 .. -1.2) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 96 | deco `cumbre_tower_back_hi` | -406.0, 1053.8 (z -2.6 .. -1.2) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 112 | deco `cumbre_trophy_heap` | -406.6, 1031.7 (z -1.4 .. -0.4) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 116 | deco `cumbre_spring_cable` | -417.7, 1047.3 (z -0.4 .. -0.0) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 117 | deco `cumbre_cable_post` | -425.2, 1024.4 (z -1.5 .. -0.1) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |
| a11 deco 118 | deco `cumbre_bath_grotto` | -427.0, 1012.6 (z -4.2 .. -0.9) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |

### CARD (8)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a11 card 0 | card `#07050A` | -387.2, 951.0 (z -4.3 .. -4.3) | a flat card of one tone, 873 m2, at z -4.3 |
| a11 card 1 | card `#3A2A22` | -406.0, 1046.0 (z -3.0 .. -3.0) | a flat card of one tone, 240 m2, at z -3.0 |
| a11 card 2 | card `#3A2A22` | -349.8, 967.0 (z -4.2 .. -4.2) | a flat card of one tone, 194 m2, at z -4.2 |
| a11 card 3 | card `#241C26` | -385.5, 972.5 (z -4.2 .. -4.2) | a flat card of one tone, 922 m2, at z -4.2 |
| a11 card 4 | card `#2E2420` | -356.0, 981.2 (z -4.2 .. -4.2) | a flat card of one tone, 58 m2, at z -4.2 |
| a11 card 5 | card `#2C2A30` | -427.0, 1012.2 (z -4.2 .. -4.2) | a flat card of one tone, 270 m2, at z -4.2 |
| a11 card 6 | card `#1B1719` | -368.7, 972.4 (z -4.6 .. -4.6) | a flat card of one tone, 1236 m2, at z -4.6 |
| a11 card 7 | card `#1B1719` | -431.8, 1009.0 (z -4.6 .. -4.6) | a flat card of one tone, 244 m2, at z -4.6 |

### SEAM (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a11 deco 17 | deco `cumbre_station_platform` with deco `tormenta_exit_slab` (a10 deco 110) | -353.8, 963.5 (z -1.2 .. 1.3) | tops both at y 964.00, overlapping 0.09 m2 |

