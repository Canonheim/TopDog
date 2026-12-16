# The sweeps

Written by `python tools/peak/sweeps.py` (the five sweeps of QUALITY_TO_9_PLAN part 4) over the course as built. A hit is a place to look; the frame decides. The tool's docstring says what each sweep means.

| Biome | ZFIGHT | DEPTH | SKIN | STANDIN | CARD | FLOAT | SEAM |
|---|---|---|---|---|---|---|---|
| a0 La Estación | 0 | 0 | 4 | 0 | 0 | 0 | 0 |
| a1 La Mina Vieja | 0 | 19 | 21 | 0 | 1 | 0 | 0 |
| a2 Las Aguas Negras | 0 | 19 | 5 | 0 | 1 | 0 | 0 |
| a3 La Gruta de Cristal | 0 | 0 | 27 | 0 | 0 | 0 | 1 |
| a4 El Jardín de Hongos | 0 | 0 | 18 | 0 | 0 | 0 | 0 |
| a5 El Templo del Primer Perro | 0 | 19 | 12 | 0 | 3 | 0 | 0 |
| a6 La Chimenea | 0 | 0 | 10 | 0 | 2 | 0 | 0 |
| a7 Los Riscos del Viento | 0 | 0 | 24 | 0 | 0 | 0 | 0 |
| a8 El Teleférico | 0 | 14 | 19 | 0 | 0 | 0 | 0 |
| a9 El Glaciar | 0 | 8 | 0 | 0 | 0 | 0 | 2 |
| a10 La Cresta de la Tormenta | 0 | 1 | 0 | 0 | 0 | 0 | 0 |
| a11 La Cumbre | 0 | 0 | 0 | 9 | 10 | 0 | 0 |

## a0 La Estación

### SKIN (4)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a0 deco 180 | deco `mina_ride_bed_brow` | -152.9, -14.2 (z -2.0 .. 1.9) | drawn -158.0 .. -147.8 x -17.0 .. -11.4, its solid -158.0 .. -148.1 x -17.1 .. -12.0 (0.59 m off) |
| a0 deco 185 | deco `mina_ride_roof_foot` | -199.5, -20.9 (z -2.0 .. 1.9) | drawn -211.1 .. -188.0 x -24.5 .. -17.3, its solid -211.1 .. -188.0 x -24.0 .. -17.3 (0.52 m off) |
| a0 deco 278 | deco `dsc_buffer_stop` | -209.8, -28.6 (z -1.7 .. 1.7) | drawn -210.7 .. -209.0 x -29.1 .. -28.2, its solid -209.6 .. -209.0 x -29.0 .. -28.2 (1.10 m off) |
| a0 mover burro_town | mover `burro` | 17.4, 0.7 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x -0.0 .. 1.5 against its shapes -0.7 .. 1.1 x 0.0 .. 1.2 (0.30 m off) |

## a1 La Mina Vieja

### DEPTH (19)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a1 deco 55 | deco `stalactite_a` with deco `mine_chamber_roof` (a1 deco 65) | -249.0, 32.4 (z -2.1 .. -1.3) | 0.10 m apart in depth, overlapping on screen |
| a1 deco 57 | deco `stalactite_a` with deco `mine_chamber_roof` (a1 deco 65) | -219.0, 15.5 (z -2.1 .. -1.3) | 0.10 m apart in depth, overlapping on screen |
| a1 deco 79 | deco `mine_fern_pale` with deco `mine_cave_rock` (a1 deco 76) | -313.2, -38.4 (z -1.4 .. -1.4) | 0.13 m apart in depth, overlapping on screen |
| a1 deco 99 | deco `mine_pile_twin` with solid `wood` (a1 solid 42) | -287.0, -47.2 (z -1.8 .. -1.4) | 0.20 m apart in depth, overlapping on screen |
| a1 deco 182 | deco `lantern_mine` with deco `mine_east_mass` (a1 deco 64) | -228.0, -17.2 (z -1.7 .. -1.5) | 0.26 m apart in depth, overlapping on screen |
| a1 deco 184 | deco `mine_post` with deco `mine_east_mass` (a1 deco 64) | -226.8, -9.8 (z -1.7 .. -1.3) | 0.14 m apart in depth, overlapping on screen |
| a1 deco 186 | deco `sign_pug_arrow_west` with deco `mine_east_mass` (a1 deco 64) | -233.2, -10.2 (z -1.4 .. -1.3) | 0.06 m apart in depth, overlapping on screen |
| a1 deco 220 | deco `sign_pug_skull` with deco `mine_east_mass` (a1 deco 64) | -250.4, -9.9 (z -1.4 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a1 deco 297 | deco `mine_bolt_plate` with deco `mine_upper_works_mass` (a1 deco 66) | -285.3, 38.1 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 299 | deco `mine_bolt_plate` with deco `mine_upper_works_mass` (a1 deco 66) | -289.8, 38.1 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 305 | deco `mine_post_tall` with deco `mine_upper_works_mass` (a1 deco 66) | -295.9, 37.7 (z -1.7 .. -1.3) | 0.11 m apart in depth, overlapping on screen |
| a1 deco 310 | deco `mine_lantern_bracket` with deco `mine_upper_works_mass` (a1 deco 66) | -288.5, 43.9 (z -1.4 .. -1.4) | 0.16 m apart in depth, overlapping on screen |
| a1 deco 311 | deco `lantern_hang` with deco `mine_upper_works_mass` (a1 deco 66) | -288.3, 43.6 (z -1.6 .. -1.3) | 0.08 m apart in depth, overlapping on screen |
| a1 deco 312 | deco `crate_ore` with deco `mine_upper_works_mass` (a1 deco 66) | -289.9, 40.9 (z -2.4 .. -1.4) | 0.17 m apart in depth, overlapping on screen |
| a1 deco 329 | deco `mine_ladder_snapped` with deco `mine_lining_derrumbe` (a1 deco 318) | -278.0, 51.9 (z -2.1 .. -2.1) | 0.27 m apart in depth, overlapping on screen |
| a1 deco 330 | deco `mine_ladder_snapped` with deco `mine_lining_derrumbe` (a1 deco 318) | -280.6, 54.3 (z -2.1 .. -2.1) | 0.26 m apart in depth, overlapping on screen |
| a1 deco 331 | deco `lantern_mine` with deco `mine_upper_works_mass` (a1 deco 66) | -280.8, 50.8 (z -1.9 .. -1.6) | 0.41 m apart in depth, overlapping on screen |
| a1 deco 357 | deco `cold_lantern` with deco `mine_upper_works_body` (a1 deco 69) | -285.2, 55.2 (z -2.0 .. -1.8) | 0.48 m apart in depth, overlapping on screen |
| a1 deco 369 | deco `mina_iron_ladder_1_12` with deco `esclusa_crane` (a1 deco 389) | -295.4, 76.2 (z -0.3 .. 0.0) | 0.91 m apart in depth, overlapping on screen |

### SKIN (21)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a1 deco 67 | deco `mine_throat_west` | -307.0, 9.5 (z -1.2 .. 1.2) | drawn -311.0 .. -303.0 x -54.0 .. 73.0, its solid -312.4 .. -303.0 x -54.0 .. 73.0 (1.40 m off) |
| a1 deco 65 | deco `mine_chamber_roof` | -240.2, 23.2 (z -1.2 .. 1.2) | drawn -273.5 .. -207.0 x 4.3 .. 42.0, its solid -273.5 .. -211.0 x 13.0 .. 42.0 (8.70 m off) |
| a1 deco 63 | deco `mine_el_diente` | -262.4, -12.9 (z -3.2 .. 1.2) | drawn -268.7 .. -256.1 x -50.0 .. 24.2, its solid -267.9 .. -256.9 x -42.5 .. 22.7 (7.50 m off) |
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
| a1 deco 369 | deco `mina_iron_ladder_1_12` | -295.4, 76.2 (z -0.3 .. 0.0) | drawn -295.8 .. -295.0 x 73.0 .. 79.4, its solid -295.7 .. -295.1 x 73.4 .. 79.3 (0.39 m off) |
| a1 deco 366 | deco `esclusa_coping_quay` | -251.5, 78.7 (z -2.3 .. 1.3) | drawn -260.4 .. -242.6 x 78.0 .. 79.4, its solid -260.4 .. -242.6 x 78.7 .. 79.4 (0.65 m off) |
| a1 deco 370 | deco `esclusa_lower_gate` | -244.9, 82.4 (z -2.2 .. 1.2) | drawn -245.9 .. -244.0 x 75.7 .. 89.0, its solid -245.0 .. -244.0 x 75.7 .. 89.0 (0.86 m off) |
| a1 deco 367 | deco `esclusa_coping_l1` | -238.9, 82.1 (z -2.1 .. 1.3) | drawn -239.6 .. -238.2 x 81.3 .. 83.0, its solid -239.6 .. -238.2 x 82.5 .. 83.0 (1.15 m off) |
| a1 deco 368 | deco `esclusa_coping_l2` | -228.8, 80.1 (z -2.1 .. 1.3) | drawn -229.6 .. -228.0 x 79.3 .. 81.0, its solid -229.6 .. -228.0 x 80.5 .. 81.0 (1.15 m off) |
| a1 deco 391 | deco `mina_rock_over_roof` | -240.1, 57.5 (z -1.2 .. 1.1) | drawn -275.2 .. -205.0 x 42.0 .. 73.0, its solid -273.5 .. -205.0 x 42.0 .. 73.0 (1.70 m off) |
| a1 deco 392 | deco `mina_rock_west` | -328.2, 16.2 (z -1.2 .. 1.2) | drawn -351.0 .. -305.4 x -53.0 .. 85.3, its solid -351.0 .. -307.0 x -53.0 .. 83.0 (2.30 m off) |

### CARD (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a1 card 3 | card `back3` | -329.2, 77.5 (z -8.8 .. -8.8) | a flat card of one tone, 455 m2, at z -8.8 |

## a2 Las Aguas Negras

### DEPTH (19)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a2 deco 67 | deco `aguas_flume_landing` with deco `flume_pillar` (a2 deco 179) | -322.8, 117.6 (z -1.2 .. 1.1) | 0.09 m apart in depth, overlapping on screen |
| a2 deco 68 | deco `aguas_cascada_landing` with deco `aguas_steam_pipe` (a2 deco 204) | -381.5, 137.6 (z -1.2 .. 1.1) | 0.50 m apart in depth, overlapping on screen |
| a2 deco 81 | deco `aguas_fern_wet` with deco `aguas_borde_back_wall` (a2 deco 69) | -262.5, 93.8 (z -2.4 .. -2.4) | 0.10 m apart in depth, overlapping on screen |
| a2 deco 83 | deco `aguas_weed_tuft` with deco `aguas_borde_back_wall` (a2 deco 69) | -243.2, 95.5 (z -2.4 .. -2.4) | 0.10 m apart in depth, overlapping on screen |
| a2 deco 147 | deco `aguas_crane_beam` with deco `aguas_desague_mass` (a2 deco 52) | -263.8, 127.9 (z -1.7 .. -1.3) | 0.15 m apart in depth, overlapping on screen |
| a2 deco 148 | deco `aguas_hoist_block` with deco `aguas_works_roof` (a2 deco 49) | -258.9, 127.2 (z -1.7 .. -1.3) | 0.12 m apart in depth, overlapping on screen |
| a2 deco 149 | deco `aguas_hoist_block` with deco `aguas_desague_mass` (a2 deco 52) | -265.3, 127.2 (z -1.7 .. -1.3) | 0.12 m apart in depth, overlapping on screen |
| a2 deco 150 | deco `aguas_hoist_block` with deco `aguas_desague_mass` (a2 deco 52) | -269.3, 127.2 (z -1.7 .. -1.3) | 0.12 m apart in depth, overlapping on screen |
| a2 deco 190 | deco `mine_lantern_bracket` with deco `aguas_flume_back_wall` (a2 deco 178) | -334.8, 121.2 (z -1.8 .. -1.7) | 0.25 m apart in depth, overlapping on screen |
| a2 deco 191 | deco `aguas_works_lantern` with deco `aguas_flume_back_wall` (a2 deco 178) | -334.6, 120.8 (z -2.0 .. -1.6) | 0.08 m apart in depth, overlapping on screen |
| a2 deco 192 | deco `mine_lantern_bracket` with deco `aguas_flume_back_wall` (a2 deco 178) | -323.8, 121.5 (z -1.8 .. -1.7) | 0.25 m apart in depth, overlapping on screen |
| a2 deco 193 | deco `aguas_works_lantern` with deco `aguas_flume_back_wall` (a2 deco 178) | -323.6, 121.1 (z -2.0 .. -1.6) | 0.08 m apart in depth, overlapping on screen |
| a2 deco 203 | deco `aguas_flue` with solid `iron` (a2 solid 48) | -347.2, 119.2 (z -2.1 .. -1.5) | 0.25 m apart in depth, overlapping on screen |
| a2 deco 241 | deco `aguas_fern_wet` with deco `aguas_cascada_back_wall` (a2 deco 226) | -390.9, 147.0 (z -2.4 .. -2.4) | 0.18 m apart in depth, overlapping on screen |
| a2 deco 243 | deco `aguas_weed_tuft` with deco `aguas_cascada_back_wall` (a2 deco 226) | -383.2, 147.8 (z -2.4 .. -2.4) | 0.18 m apart in depth, overlapping on screen |
| a2 deco 246 | deco `aguas_catwalk_bracket` with deco `aguas_cascada_back_wall` (a2 deco 226) | -391.8, 152.3 (z -2.2 .. -1.3) | 0.40 m apart in depth, overlapping on screen |
| a2 deco 272 | deco `aguas_fern_wet` with deco `aguas_reach_back_wall` (a2 deco 244) | -419.6, 155.8 (z -2.0 .. -2.0) | 0.10 m apart in depth, overlapping on screen |
| a2 deco 291 | deco `aguas_crystal_point_small` with deco `aguas_presa_roof` (a2 deco 64) | -443.9, 172.8 (z -2.4 .. -1.5) | 0.29 m apart in depth, overlapping on screen |
| a2 deco 293 | deco `aguas_crystal_point_bright` with deco `aguas_presa_roof` (a2 deco 64) | -442.0, 172.8 (z -2.3 .. -1.5) | 0.28 m apart in depth, overlapping on screen |

### SKIN (5)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a2 deco 43 | deco `aguas_borde_pier` | -237.0, 90.6 (z -1.2 .. 1.1) | drawn -238.0 .. -236.0 x 89.0 .. 92.2, its solid -238.0 .. -236.0 x 89.4 .. 92.2 (0.40 m off) |
| a2 deco 8 | deco `rung_iron_rusted` | -246.5, 108.5 (z 0.0 .. 0.3) | drawn -246.9 .. -246.0 x 108.2 .. 108.8, its solid -246.6 .. -246.3 x 108.6 .. 108.7 (0.38 m off) |
| a2 deco 12 | deco `aguas_launch_ledge` | -293.7, 114.9 (z -5.8 .. 1.3) | drawn -303.4 .. -284.0 x 112.5 .. 117.4, its solid -303.4 .. -284.0 x 113.0 .. 117.4 (0.50 m off) |
| a2 deco 13 | deco `aguas_valve_hold` | -349.3, 120.2 (z -2.0 .. 0.1) | drawn -349.7 .. -348.9 x 119.8 .. 120.6, its solid -349.5 .. -349.1 x 119.8 .. 120.2 (0.41 m off) |
| a2 deco 14 | deco `aguas_valve_hold` | -377.6, 136.8 (z -2.0 .. 0.1) | drawn -378.0 .. -377.2 x 136.4 .. 137.2, its solid -377.8 .. -377.4 x 136.4 .. 136.8 (0.41 m off) |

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

### SEAM (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a2 deco 55 | deco `aguas_charco_roof` with deco `gruta_well_wall_west` (a3 deco 191) | -313.2, 152.0 (z -1.2 .. 1.2) | east ends both at x -306.00, overlapping 0.03 m2 |

## a4 El Jardín de Hongos

### SKIN (18)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a4 deco 9 | deco `jardin_pocket_wall` | -213.7, 303.7 (z -1.2 .. 1.3) | drawn -216.2 .. -211.2 x 289.4 .. 318.0, its solid -215.2 .. -212.2 x 289.5 .. 318.0 (0.95 m off) |
| a4 deco 10 | deco `jardin_floor_garden` | -202.6, 316.2 (z -1.4 .. 1.2) | drawn -215.3 .. -190.0 x 314.5 .. 318.0, its solid -215.2 .. -190.0 x 315.0 .. 318.0 (0.55 m off) |
| a4 deco 11 | deco `jardin_east_wall` | -188.4, 330.5 (z -1.2 .. 1.2) | drawn -190.5 .. -186.2 x 315.0 .. 346.0, its solid -190.0 .. -187.0 x 315.0 .. 346.0 (0.84 m off) |
| a4 deco 14 | deco `jardin_roof_bridge` | -250.4, 378.8 (z -6.4 .. 1.2) | drawn -277.1 .. -223.8 x 369.1 .. 388.4, its solid -262.9 .. -226.4 x 369.1 .. 376.8 (14.16 m off) |
| a4 deco 15 | deco `jardin_roof_ojos` | -271.6, 371.1 (z -1.6 .. 1.4) | drawn -281.6 .. -261.7 x 364.2 .. 378.0, its solid -281.6 .. -261.7 x 365.0 .. 378.0 (0.77 m off) |
| a4 deco 16 | deco `jardin_roof_west` | -282.7, 382.8 (z -6.4 .. 1.2) | drawn -291.3 .. -274.2 x 377.4 .. 388.3, its solid -291.0 .. -277.0 x 377.4 .. 382.6 (5.66 m off) |
| a4 deco 43 | deco `jardin_entry_sill` | -291.5, 262.4 (z -1.2 .. 1.2) | drawn -295.0 .. -288.0 x 260.8 .. 264.0, its solid -295.0 .. -288.0 x 262.0 .. 264.0 (1.15 m off) |
| a4 deco 42 | deco `jardin_root_stump` | -287.4, 265.4 (z -2.4 .. 1.2) | drawn -290.5 .. -284.2 x 263.5 .. 267.2, its solid -289.6 .. -285.4 x 264.0 .. 267.2 (1.16 m off) |
| a4 deco 49 | deco `jardin_moss_mound` | -278.6, 264.9 (z -1.2 .. 1.2) | drawn -280.4 .. -276.8 x 264.0 .. 265.8, its solid -280.4 .. -276.8 x 264.0 .. 265.4 (0.42 m off) |
| a4 deco 22 | deco `jardin_island` | -246.0, 310.1 (z -1.2 .. 1.1) | drawn -266.9 .. -225.0 x 287.1 .. 333.0, its solid -266.9 .. -225.0 x 288.0 .. 333.0 (0.85 m off) |
| a4 deco 23 | deco `jardin_terrace` | -245.3, 332.6 (z -3.6 .. 1.2) | drawn -266.0 .. -224.6 x 331.5 .. 333.6, its solid -266.0 .. -224.6 x 332.7 .. 333.6 (1.18 m off) |
| a4 deco 151 | deco `jardin_giant_crown` | -232.0, 345.9 (z -1.3 .. 0.8) | drawn -234.3 .. -229.7 x 345.2 .. 346.7, its solid -234.0 .. -230.0 x 346.2 .. 346.5 (0.97 m off) |
| a4 deco 165 | deco `jardin_root_end_b` | -234.0, 349.8 (z -0.5 .. 0.1) | drawn -234.2 .. -233.7 x 348.7 .. 350.9, its solid -234.0 .. -233.8 x 348.9 .. 350.6 (0.31 m off) |
| a4 deco 166 | deco `jardin_root_end_c` | -235.2, 350.0 (z -0.4 .. 0.1) | drawn -235.3 .. -235.0 x 349.1 .. 350.9, its solid -235.3 .. -235.1 x 349.4 .. 350.6 (0.30 m off) |
| a4 deco 184 | deco `jardin_pit_climb_root` | -249.3, 357.4 (z -0.7 .. 1.2) | drawn -250.4 .. -248.2 x 353.5 .. 361.3, its solid -250.4 .. -249.0 x 353.9 .. 361.3 (0.78 m off) |
| a4 deco 183 | deco `jardin_pit_sling` | -257.8, 356.3 (z -2.5 .. 1.3) | drawn -266.9 .. -248.6 x 352.0 .. 360.6, its solid -267.0 .. -249.0 x 352.3 .. 355.6 (4.98 m off) |
| a4 deco 186 | deco `jardin_ledge_l8` | -264.8, 360.5 (z -3.0 .. 1.2) | drawn -266.6 .. -263.0 x 359.9 .. 361.1, its solid -266.0 .. -263.0 x 360.4 .. 361.0 (0.64 m off) |
| a4 deco 202 | deco `jardin_diving_board` | -288.6, 366.2 (z -6.1 .. 1.3) | drawn -294.0 .. -283.2 x 361.9 .. 370.5, its solid -294.0 .. -283.2 x 363.2 .. 370.5 (1.25 m off) |

## a5 El Templo del Primer Perro

### DEPTH (19)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a5 deco 41 | deco `templo_chain_boss` with deco `temple_banner` (a5 deco 0) | -303.0, 379.3 (z -0.5 .. 0.1) | 0.71 m apart in depth, overlapping on screen |
| a5 deco 42 | deco `templo_chain_boss` with deco `temple_banner` (a5 deco 0) | -301.5, 379.3 (z -0.5 .. 0.1) | 0.71 m apart in depth, overlapping on screen |
| a5 deco 111 | deco `templo_serpent_bed` with deco `templo_upper_back_wall` (a5 deco 95) | -353.4, 458.2 (z -2.2 .. -1.3) | 0.41 m apart in depth, overlapping on screen |
| a5 deco 112 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 95) | -360.6, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 113 | deco `templo_ram_slot_c` with deco `templo_upper_back_wall` (a5 deco 95) | -358.6, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 114 | deco `templo_ram_slot_b` with deco `templo_upper_back_wall` (a5 deco 95) | -356.7, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 115 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 95) | -354.7, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 116 | deco `templo_ram_slot_b` with deco `templo_upper_back_wall` (a5 deco 95) | -352.8, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 117 | deco `templo_ram_slot_c` with deco `templo_upper_back_wall` (a5 deco 95) | -350.8, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 118 | deco `templo_ram_slot_b` with deco `templo_upper_back_wall` (a5 deco 95) | -348.9, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 119 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 95) | -346.9, 461.1 (z -2.4 .. -1.4) | 0.26 m apart in depth, overlapping on screen |
| a5 deco 126 | deco `templo_serpent_tail` with deco `templo_serpent_bed` (a5 deco 111) | -363.4, 457.5 (z -0.7 .. 0.7) | 0.56 m apart in depth, overlapping on screen |
| a5 deco 137 | deco `templo_ledge_block` with deco `templo_upper_back_wall` (a5 deco 95) | -338.6, 470.2 (z -2.4 .. -2.0) | 0.21 m apart in depth, overlapping on screen |
| a5 deco 138 | deco `templo_offering_sprig` with deco `templo_upper_back_wall` (a5 deco 95) | -338.6, 470.7 (z -2.4 .. -2.3) | 0.24 m apart in depth, overlapping on screen |
| a5 deco 141 | deco `templo_axle_cheeks` with deco `templo_sun_stone` (a5 deco 140) | -318.0, 474.4 (z -2.5 .. -1.3) | 0.07 m apart in depth, overlapping on screen |
| a5 deco 144 | deco `templo_column` with deco `templo_upper_back_wall` (a5 deco 95) | -331.0, 470.9 (z -2.5 .. -1.4) | 0.11 m apart in depth, overlapping on screen |
| a5 deco 145 | deco `templo_column_b` with deco `templo_upper_back_wall` (a5 deco 95) | -324.2, 470.9 (z -2.5 .. -1.4) | 0.11 m apart in depth, overlapping on screen |
| a5 deco 165 | deco `templo_chain_boss` with deco `templo_well_back` (a5 deco 162) | -303.0, 493.4 (z -0.7 .. 0.2) | 0.58 m apart in depth, overlapping on screen |
| a5 deco 166 | deco `templo_chain_boss` with deco `templo_well_back` (a5 deco 162) | -297.1, 493.4 (z -0.7 .. 0.2) | 0.58 m apart in depth, overlapping on screen |

### SKIN (12)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a5 deco 11 | deco `templo_dock_face` | -340.5, 354.0 (z -1.2 .. 1.2) | drawn -342.0 .. -339.0 x 345.0 .. 363.0, its solid -342.0 .. -339.0 x 345.0 .. 366.0 (3.02 m off) |
| a5 deco 12 | deco `templo_salon_wall_west` | -433.5, 376.0 (z -1.2 .. 1.2) | drawn -435.0 .. -432.0 x 345.0 .. 407.0, its solid -435.0 .. -432.0 x 348.0 .. 404.0 (2.99 m off) |
| a5 deco 10 | deco `templo_shaft_wall_low` | -374.6, 405.6 (z -1.2 .. 1.4) | drawn -377.3 .. -371.9 x 399.6 .. 411.6, its solid -377.3 .. -372.0 x 399.6 .. 412.8 (1.17 m off) |
| a5 deco 14 | deco `templo_gear_wall_west` | -374.8, 422.5 (z -1.2 .. 1.2) | drawn -377.5 .. -372.0 x 411.0 .. 434.0, its solid -377.5 .. -372.0 x 409.2 .. 434.0 (1.78 m off) |
| a5 deco 18 | deco `templo_stair_roof` | -333.7, 472.8 (z -1.2 .. 1.2) | drawn -344.0 .. -323.5 x 469.5 .. 476.0, its solid -344.0 .. -323.5 x 466.5 .. 476.0 (3.02 m off) |
| a5 deco 19 | deco `templo_altar_roof` | -317.7, 481.5 (z -1.2 .. 1.2) | drawn -326.5 .. -309.0 x 476.0 .. 487.0, its solid -326.5 .. -309.0 x 473.0 .. 487.0 (3.02 m off) |
| a5 deco 81 | deco `templo_campeon_a` | -354.4, 433.1 (z -2.8 .. 0.4) | drawn -357.5 .. -351.3 x 429.9 .. 436.3, its solid -357.1 .. -351.3 x 431.8 .. 433.9 (2.45 m off) |
| a5 deco 82 | deco `templo_campeon_b` | -344.7, 416.5 (z -9.4 .. 0.4) | drawn -347.7 .. -341.7 x 395.6 .. 437.4, its solid -346.3 .. -341.7 x 434.9 .. 437.3 (39.28 m off) |
| a5 deco 83 | deco `templo_campeon_c` | -331.0, 418.4 (z -9.4 .. 0.4) | drawn -335.1 .. -326.9 x 395.6 .. 441.1, its solid -333.8 .. -328.3 x 438.8 .. 441.1 (43.20 m off) |
| a5 deco 99 | deco `templo_engranaje_riel` | -337.6, 452.2 (z -3.4 .. -1.3) | drawn -362.4 .. -312.8 x 451.4 .. 452.9, its solid -362.4 .. -312.8 x 452.2 .. 452.6 (0.80 m off) |
| a5 deco 165 | deco `templo_chain_boss` | -303.0, 493.4 (z -0.7 .. 0.2) | drawn -303.6 .. -302.4 x 492.8 .. 494.0, its solid -303.6 .. -302.4 x 493.2 .. 494.0 (0.42 m off) |
| a5 deco 166 | deco `templo_chain_boss` | -297.1, 493.4 (z -0.7 .. 0.2) | drawn -297.7 .. -296.4 x 492.8 .. 494.0, its solid -297.7 .. -296.4 x 493.2 .. 494.0 (0.42 m off) |

### CARD (3)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a5 card 670 | card `#3F3226` | -447.4, 387.1 (z -8.7 .. -8.7) | a flat card of one tone, 7 m2, at z -8.7 |
| a5 card 686 | card `#3F3226` | -445.6, 352.9 (z -8.6 .. -8.6) | a flat card of one tone, 7 m2, at z -8.6 |
| a5 card 700 | card `#382C23` | -445.5, 379.5 (z -8.6 .. -8.6) | a flat card of one tone, 6 m2, at z -8.6 |

## a6 La Chimenea

### SKIN (10)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a6 deco 19 | deco `forja_east_wall` | -234.2, 521.1 (z -1.2 .. 1.2) | drawn -236.0 .. -232.3 x 476.2 .. 566.0, its solid -236.0 .. -233.0 x 476.2 .. 566.0 (0.68 m off) |
| a6 deco 20 | deco `forja_crack_east` | -233.7, 572.3 (z -1.2 .. 1.1) | drawn -237.2 .. -230.2 x 565.3 .. 579.4, its solid -237.2 .. -231.0 x 565.3 .. 579.4 (0.80 m off) |
| a6 deco 74 | deco `forja_hopper_front` | -262.5, 501.1 (z -3.6 .. 1.2) | drawn -266.4 .. -258.6 x 498.8 .. 503.5, its solid -265.9 .. -258.6 x 500.6 .. 503.5 (1.85 m off) |
| a6 deco 84 | deco `forja_bellows_deck` | -283.6, 518.9 (z -1.2 .. 1.2) | drawn -288.0 .. -279.2 x 518.3 .. 519.5, its solid -288.0 .. -279.2 x 518.9 .. 519.5 (0.65 m off) |
| a6 deco 175 | deco `forja_pillar` | -241.7, 562.3 (z -3.0 .. 1.1) | drawn -244.4 .. -238.9 x 549.6 .. 575.0, its solid -243.4 .. -240.0 x 554.0 .. 575.0 (4.43 m off) |
| a6 deco 189 | deco `forja_crack_steps` | -240.9, 574.5 (z -1.2 .. 1.0) | drawn -241.7 .. -240.0 x 573.5 .. 575.5, its solid -241.7 .. -240.0 x 575.0 .. 575.5 (1.49 m off) |
| a6 deco 190 | deco `forja_crack_steps` | -237.9, 577.4 (z -1.2 .. 1.0) | drawn -238.8 .. -237.1 x 576.4 .. 578.4, its solid -238.8 .. -237.2 x 577.9 .. 578.4 (1.50 m off) |
| a6 mover balsa1 | mover `slag_raft_forja` | -278.8, 524.6 (z -0.9 .. 0.8) | model -1.2 .. 1.1 x -0.9 .. 0.2 against its shapes -1.1 .. 1.1 x -0.2 .. 0.2 (0.67 m off) |
| a6 mover balsa2 | mover `slag_raft_forja` | -273.2, 523.8 (z -0.9 .. 0.8) | model -1.2 .. 1.1 x -0.9 .. 0.2 against its shapes -1.1 .. 1.1 x -0.2 .. 0.2 (0.67 m off) |
| a6 mover balsa3 | mover `slag_raft_forja` | -267.2, 523.0 (z -0.9 .. 0.8) | model -1.2 .. 1.1 x -0.9 .. 0.2 against its shapes -1.1 .. 1.1 x -0.2 .. 0.2 (0.67 m off) |

### CARD (2)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a6 card 0 | card `back2` | -263.5, 531.0 (z -6.0 .. -6.0) | a flat card of one tone, 8090 m2, at z -6.0 |
| a6 card 2 | card `#99B6C8` | -244.3, 566.1 (z -5.0 .. -5.0) | a flat card of one tone, 31 m2, at z -5.0 |

## a7 Los Riscos del Viento

### SKIN (24)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a7 deco 156 | deco `riscos_shelf` | -219.6, 582.8 (z -5.0 .. 1.2) | drawn -235.8 .. -203.4 x 569.3 .. 596.2, its solid -232.9 .. -203.5 x 569.4 .. 578.2 (18.00 m off) |
| a7 deco 157 | deco `riscos_face_low` | -247.2, 608.0 (z -3.2 .. 1.2) | drawn -265.9 .. -228.6 x 568.2 .. 647.9, its solid -265.9 .. -230.1 x 568.2 .. 647.9 (1.49 m off) |
| a7 deco 158 | deco `riscos_face_high` | -262.5, 642.0 (z -3.4 .. 1.2) | drawn -292.4 .. -232.5 x 589.4 .. 694.6, its solid -266.7 .. -243.5 x 646.0 .. 688.0 (56.60 m off) |
| a7 deco 159 | deco `riscos_stack_low` | -203.8, 583.3 (z -3.6 .. 1.2) | drawn -218.2 .. -189.3 x 539.8 .. 626.9, its solid -212.0 .. -204.0 x 577.4 .. 624.1 (37.65 m off) |
| a7 deco 160 | deco `riscos_stack_mid` | -205.7, 639.0 (z -3.6 .. 1.2) | drawn -216.3 .. -195.0 x 623.9 .. 654.1, its solid -216.3 .. -203.8 x 626.2 .. 654.1 (8.82 m off) |
| a7 deco 161 | deco `riscos_stack_top` | -206.3, 663.8 (z -3.6 .. 1.2) | drawn -217.4 .. -195.3 x 644.1 .. 683.6, its solid -212.3 .. -202.5 x 656.8 .. 677.2 (12.67 m off) |
| a7 deco 58 | deco `riscos_dead_tree` | -236.3, 608.8 (z -1.7 .. 1.1) | drawn -244.1 .. -228.4 x 598.5 .. 619.1, its solid -243.4 .. -228.4 x 599.2 .. 619.1 (0.76 m off) |
| a7 deco 10 | deco `riscos_branch_break_b` | -225.9, 622.1 (z -1.5 .. 0.1) | drawn -227.1 .. -224.8 x 621.1 .. 623.1, its solid -226.3 .. -224.6 x 621.2 .. 623.1 (0.78 m off) |
| a7 deco 162 | deco `riscos_keyfin` | -222.3, 622.7 (z -3.0 .. 1.5) | drawn -225.5 .. -219.0 x 615.6 .. 629.9, its solid -225.4 .. -219.8 x 615.6 .. 624.0 (5.90 m off) |
| a7 deco 163 | deco `riscos_brim` | -199.4, 633.6 (z -3.0 .. 1.2) | drawn -205.1 .. -193.8 x 625.2 .. 641.9, its solid -204.0 .. -194.0 x 626.1 .. 637.1 (4.79 m off) |
| a7 deco 164 | deco `riscos_arch_west` | -236.6, 638.5 (z -3.6 .. 1.5) | drawn -245.9 .. -227.3 x 625.2 .. 651.7, its solid -245.0 .. -227.9 x 625.6 .. 647.6 (4.10 m off) |
| a7 deco 165 | deco `riscos_arch_east` | -217.0, 635.6 (z -3.1 .. 1.4) | drawn -224.6 .. -209.5 x 627.5 .. 643.7, its solid -224.3 .. -210.0 x 627.5 .. 639.6 (4.15 m off) |
| a7 deco 83 | deco `riscos_fence_rail_a` | -213.8, 639.7 (z -1.9 .. 0.2) | drawn -217.3 .. -210.2 x 637.6 .. 641.9, its solid -216.6 .. -210.3 x 638.1 .. 641.4 (0.76 m off) |
| a7 deco 84 | deco `riscos_fence_rail_b` | -220.3, 635.8 (z -1.9 .. 0.2) | drawn -223.5 .. -217.1 x 633.3 .. 638.3, its solid -222.7 .. -217.8 x 633.8 .. 637.1 (1.16 m off) |
| a7 deco 85 | deco `riscos_fence_rail_c` | -226.2, 633.8 (z -1.7 .. 0.2) | drawn -229.3 .. -223.2 x 632.8 .. 634.9, its solid -228.7 .. -224.0 x 633.4 .. 634.0 (0.85 m off) |
| a7 deco 166 | deco `riscos_needles` | -228.6, 642.9 (z -3.3 .. 1.3) | drawn -237.9 .. -219.3 x 633.0 .. 652.7, its solid -236.2 .. -222.4 x 646.3 .. 652.2 (13.21 m off) |
| a7 deco 167 | deco `riscos_spire` | -177.7, 599.4 (z -3.0 .. 1.2) | drawn -187.4 .. -168.1 x 544.8 .. 654.1, its solid -186.8 .. -179.8 x 641.2 .. 654.1 (96.45 m off) |
| a7 deco 142 | deco `riscos_brace_foot` | -230.0, 678.8 (z -1.2 .. 1.3) | drawn -231.5 .. -228.6 x 676.8 .. 680.9, its solid -231.5 .. -228.9 x 677.2 .. 680.9 (0.42 m off) |
| a7 mover vulture1 | mover `vulture_flying` | -211.0, 592.2 (z -0.2 .. 0.4) | model -1.4 .. 1.4 x -0.5 .. 1.0 against its shapes -0.6 .. 0.6 x -0.5 .. 0.7 (0.89 m off) |
| a7 mover vulture2 | mover `vulture_flying` | -211.0, 592.2 (z -0.2 .. 0.4) | model -1.4 .. 1.4 x -0.5 .. 1.0 against its shapes -0.6 .. 0.6 x -0.5 .. 0.7 (0.89 m off) |
| a7 mover burro1 | mover `burro` | -247.6, 648.3 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x -0.0 .. 1.5 against its shapes -1.1 .. 0.7 x 0.0 .. 1.2 (0.30 m off) |
| a7 mover burro2 | mover `burro` | -233.3, 650.7 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x -0.0 .. 1.5 against its shapes -1.1 .. 0.7 x 0.0 .. 1.2 (0.30 m off) |
| a7 mover burro3 | mover `burro` | -223.3, 652.9 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x -0.0 .. 1.5 against its shapes -1.1 .. 0.7 x 0.0 .. 1.2 (0.30 m off) |
| a7 mover vulture3 | mover `vulture_flying` | -203.2, 656.2 (z -0.2 .. 0.4) | model -1.4 .. 1.4 x -0.5 .. 1.0 against its shapes -0.6 .. 0.6 x -0.5 .. 0.7 (0.89 m off) |

## a8 El Teleférico

### DEPTH (14)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a8 deco 0 | deco `glove_frozen` with deco `tele_station_house_high` (a8 deco 324) | -279.0, 786.1 (z -0.7 .. -0.5) | 0.84 m apart in depth, overlapping on screen |
| a8 deco 21 | deco `tele_cable_short` with deco `tele_lattice_bay_v1` (a8 deco 66) | -228.4, 697.7 (z -2.1 .. -1.9) | 0.42 m apart in depth, overlapping on screen |
| a8 deco 24 | deco `tele_cable_short` with deco `tele_belt` (a8 deco 35) | -231.4, 699.9 (z -2.1 .. -1.9) | 0.47 m apart in depth, overlapping on screen |
| a8 deco 98 | deco `tele_cable_short` with deco `tele_lattice_bay_v5` (a8 deco 90) | -210.4, 699.1 (z -2.1 .. -1.9) | 0.42 m apart in depth, overlapping on screen |
| a8 deco 101 | deco `tele_cable_short` with deco `tele_belt_crossed` (a8 deco 111) | -213.4, 701.3 (z -2.1 .. -1.9) | 0.24 m apart in depth, overlapping on screen |
| a8 deco 117 | deco `tele_cable_snapped` with deco `tele_span_arm` (a8 deco 116) | -207.1, 710.3 (z -2.2 .. -2.0) | 0.15 m apart in depth, overlapping on screen |
| a8 deco 136 | deco `tele_landing` with deco `tele_lattice_bay_v5` (a8 deco 127) | -193.3, 702.9 (z -1.8 .. 1.2) | 0.72 m apart in depth, overlapping on screen |
| a8 deco 137 | deco `oil_can` with deco `tele_lattice_bay_v5` (a8 deco 127) | -191.6, 703.2 (z -1.5 .. -1.3) | 0.97 m apart in depth, overlapping on screen |
| a8 deco 138 | deco `tele_grease_pot` with deco `tele_lattice_bay_v5` (a8 deco 127) | -192.2, 703.2 (z -1.7 .. -1.3) | 0.87 m apart in depth, overlapping on screen |
| a8 deco 193 | deco `tele_cable` with deco `tele_belt` (a8 deco 144) | -188.5, 723.9 (z -2.1 .. -1.9) | 0.33 m apart in depth, overlapping on screen |
| a8 deco 195 | deco `tele_maint_deck` with deco `tele_belt` (a8 deco 145) | -193.0, 719.8 (z -2.3 .. 1.2) | 0.13 m apart in depth, overlapping on screen |
| a8 deco 211 | deco `tele_cable` with deco `tele_lattice_bay` (a8 deco 201) | -197.1, 730.8 (z -2.1 .. -1.9) | 0.39 m apart in depth, overlapping on screen |
| a8 deco 212 | deco `tele_cable` with deco `tele_lattice_bay` (a8 deco 204) | -197.1, 741.4 (z -2.1 .. -1.9) | 0.39 m apart in depth, overlapping on screen |
| a8 deco 214 | deco `tele_cable` with deco `wind_sock` (a8 deco 142) | -199.2, 720.6 (z -2.1 .. -1.9) | 0.12 m apart in depth, overlapping on screen |

### SKIN (19)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a8 deco 5 | deco `tele_face_a` | -259.0, 695.1 (z -1.2 .. 1.1) | drawn -266.0 .. -252.1 x 686.0 .. 704.1, its solid -264.3 .. -251.0 x 681.8 .. 704.0 (4.15 m off) |
| a8 deco 6 | deco `tele_face_b` | -264.4, 715.5 (z -1.2 .. 1.1) | drawn -272.1 .. -256.6 x 703.9 .. 727.1, its solid -271.3 .. -256.6 x 701.7 .. 727.0 (2.21 m off) |
| a8 deco 7 | deco `tele_face_c` | -272.3, 740.2 (z -1.2 .. 1.1) | drawn -281.1 .. -263.4 x 726.3 .. 754.1, its solid -278.5 .. -263.6 x 724.8 .. 752.0 (2.62 m off) |
| a8 deco 8 | deco `tele_face_d` | -280.1, 768.7 (z -1.1 .. 1.1) | drawn -289.0 .. -271.2 x 752.0 .. 785.4, its solid -289.0 .. -270.8 x 749.6 .. 785.4 (2.49 m off) |
| a8 deco 11 | deco `tele_gangway` | -238.0, 688.9 (z -1.2 .. 1.2) | drawn -240.0 .. -236.0 x 688.0 .. 689.9, its solid -240.0 .. -236.7 x 688.0 .. 689.9 (0.70 m off) |
| a8 deco 12 | deco `tele_roof_low` | -244.3, 692.9 (z -5.6 .. 1.2) | drawn -251.0 .. -237.6 x 691.5 .. 694.3, its solid -251.0 .. -237.6 x 692.5 .. 692.8 (1.55 m off) |
| a8 deco 180 | deco `tele_fang_anchor` | -165.3, 726.2 (z -2.2 .. 1.3) | drawn -166.6 .. -164.0 x 724.2 .. 728.2, its solid -166.6 .. -164.0 x 725.0 .. 728.1 (0.80 m off) |
| a8 deco 182 | deco `tele_fang_house` | -159.7, 724.9 (z -1.6 .. 1.7) | drawn -164.4 .. -154.9 x 720.0 .. 729.9, its solid -164.0 .. -155.0 x 725.1 .. 725.4 (5.15 m off) |
| a8 deco 281 | deco `tele_grate` | -220.2, 745.8 (z -2.6 .. 1.2) | drawn -221.0 .. -219.4 x 745.0 .. 746.5, its solid -221.0 .. -219.4 x 746.2 .. 746.5 (1.24 m off) |
| a8 deco 323 | deco `tele_roof_high` | -274.7, 790.9 (z -5.6 .. 1.3) | drawn -281.4 .. -268.0 x 789.5 .. 792.3, its solid -281.4 .. -268.0 x 790.5 .. 791.0 (1.40 m off) |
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

### DEPTH (8)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a9 deco 5 | deco `icicle_row` with deco `glaciar_tunnel_back_wall` (a9 deco 3) | -275.4, 789.9 (z -1.7 .. -1.4) | 0.67 m apart in depth, overlapping on screen |
| a9 deco 37 | deco `sign_pug_arrow_east` with deco `glaciar_crack_back_wall` (a9 deco 20) | -330.0, 799.3 (z -1.6 .. -1.4) | 0.87 m apart in depth, overlapping on screen |
| a9 deco 84 | deco `glove_frozen` with deco `glaciar_cave_back_wall` (a9 deco 64) | -300.3, 804.1 (z -1.5 .. -1.4) | 0.89 m apart in depth, overlapping on screen |
| a9 deco 98 | deco `glaciar_pit_funnel` with deco `glaciar_pit_jam` (a9 deco 100) | -322.1, 821.2 (z -1.2 .. 1.2) | 0.20 m apart in depth, overlapping on screen |
| a9 deco 101 | deco `ice_axe` with deco `glaciar_upper_back_wall` (a9 deco 94) | -326.9, 832.3 (z -1.5 .. -1.5) | 0.88 m apart in depth, overlapping on screen |
| a9 deco 102 | deco `rope_coil_frozen` with deco `glaciar_upper_back_wall` (a9 deco 94) | -326.2, 832.1 (z -1.9 .. -1.3) | 0.54 m apart in depth, overlapping on screen |
| a9 deco 109 | deco `ice_axe` with deco `glaciar_cave_back_wall` (a9 deco 64) | -285.8, 830.5 (z -1.5 .. -1.5) | 0.89 m apart in depth, overlapping on screen |
| a9 deco 110 | deco `rope_coil_frozen` with deco `glaciar_cave_back_wall` (a9 deco 64) | -285.1, 830.3 (z -1.9 .. -1.3) | 0.55 m apart in depth, overlapping on screen |

### SEAM (2)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a9 deco 3 | deco `glaciar_tunnel_back_wall` with deco `tele_station_house_high` (a8 deco 324) | -292.2, 788.4 (z -4.0 .. -2.4) | front faces both at z -2.51, overlapping 1.02 m2 |
| a9 deco 1 | deco `glaciar_tongue_low` with deco `tele_roof_high` (a8 deco 323) | -278.0, 810.3 (z -1.2 .. 1.2) | east ends both at x -271.50, overlapping 0.12 m2 |

## a10 La Cresta de la Tormenta

### DEPTH (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a10 deco 70 | deco `tormenta_nest_stage` with deco `tormenta_mast_timber` (a10 deco 53) | -310.0, 925.1 (z -2.5 .. -1.2) | 0.05 m apart in depth, overlapping on screen |

## a11 La Cumbre

### STANDIN (9)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a11 deco 0 | standin `cumbre_door_leaf` | -359.4, 965.0 (z 1.1 .. 1.2) | a plain stand-in card 1.2 x 1.9 m |
| a11 deco 1 | standin `cumbre_door_leaf` | -359.4, 967.0 (z 1.1 .. 1.2) | a plain stand-in card 1.2 x 0.4 m |
| a11 deco 2 | standin `cumbre_door_leaf` | -359.9, 966.3 (z 1.1 .. 1.2) | a plain stand-in card 0.3 x 0.9 m |
| a11 deco 3 | standin `cumbre_door_leaf` | -358.9, 966.3 (z 1.1 .. 1.2) | a plain stand-in card 0.3 x 0.9 m |
| a11 deco 4 | standin `cumbre_door_leaf` | -359.4, 965.0 (z -1.2 .. -1.1) | a plain stand-in card 1.2 x 1.9 m |
| a11 deco 5 | standin `cumbre_door_leaf` | -359.4, 967.0 (z -1.2 .. -1.1) | a plain stand-in card 1.2 x 0.4 m |
| a11 deco 6 | standin `cumbre_door_leaf` | -359.9, 966.3 (z -1.2 .. -1.1) | a plain stand-in card 0.3 x 0.9 m |
| a11 deco 7 | standin `cumbre_door_leaf` | -358.9, 966.3 (z -1.2 .. -1.1) | a plain stand-in card 0.3 x 0.9 m |
| a11 deco 8 | standin `cumbre_room_veil` | -385.5, 971.7 (z 1.1 .. 1.2) | a plain stand-in card 43.0 x 21.4 m |

### CARD (10)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a11 card 0 | card `#07050A` | -387.2, 951.0 (z -2.6 .. -2.6) | a flat card of one tone, 873 m2, at z -2.6 |
| a11 card 1 | card `#5A4030` | -357.8, 1026.8 (z -2.0 .. -2.0) | a flat card of one tone, 13 m2, at z -2.0 |
| a11 card 2 | card `#4A3A2C` | -357.8, 1022.0 (z -2.2 .. -2.2) | a flat card of one tone, 530 m2, at z -2.2 |
| a11 card 3 | card `#3A2A22` | -406.0, 1046.0 (z -1.2 .. -1.2) | a flat card of one tone, 240 m2, at z -1.2 |
| a11 card 4 | card `#3A2A22` | -349.8, 967.0 (z -2.2 .. -2.2) | a flat card of one tone, 194 m2, at z -2.2 |
| a11 card 5 | card `#241C26` | -385.5, 972.5 (z -2.2 .. -2.2) | a flat card of one tone, 922 m2, at z -2.2 |
| a11 card 6 | card `#2E2420` | -356.0, 981.2 (z -2.2 .. -2.2) | a flat card of one tone, 58 m2, at z -2.2 |
| a11 card 7 | card `#2C2A30` | -427.0, 1012.2 (z -2.2 .. -2.2) | a flat card of one tone, 270 m2, at z -2.2 |
| a11 card 8 | card `#1B1719` | -368.7, 972.4 (z -2.5 .. -2.5) | a flat card of one tone, 1235 m2, at z -2.5 |
| a11 card 9 | card `#1B1719` | -433.2, 1009.9 (z -2.5 .. -2.5) | a flat card of one tone, 294 m2, at z -2.5 |

