# The sweeps

Written by `python tools/peak/sweeps.py` (the five sweeps of QUALITY_TO_9_PLAN part 4) over the course as built. A hit is a place to look; the frame decides. The tool's docstring says what each sweep means.

| Biome | ZFIGHT | DEPTH | SKIN | STANDIN | CARD |
|---|---|---|---|---|---|
| a0 La Estación | 0 | 2 | 4 | 0 | 1 |
| a1 La Mina Vieja | 0 | 38 | 20 | 0 | 1 |
| a2 Las Aguas Negras | 0 | 18 | 17 | 0 | 1 |
| a3 La Gruta de Cristal | 0 | 0 | 25 | 1 | 0 |
| a4 El Jardín de Hongos | 0 | 0 | 13 | 0 | 0 |
| a5 El Templo del Primer Perro | 1 | 37 | 26 | 0 | 2 |
| a6 La Chimenea | 0 | 11 | 5 | 0 | 5 |
| a7 Los Riscos del Viento | 2 | 8 | 22 | 0 | 0 |
| a8 El Teleférico | 2 | 16 | 13 | 0 | 0 |
| a9 El Glaciar | 0 | 12 | 45 | 0 | 0 |
| a10 La Cresta de la Tormenta | 3 | 1 | 22 | 1 | 0 |
| a11 La Cumbre | 0 | 0 | 0 | 0 | 15 |

## a0 La Estación

### DEPTH (2)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a0 deco 259 | deco `dsc_trough` with deco `dsc_back_wall_d` (a0 deco 170) | -139.0, -11.2 (z -1.6 .. -1.4) | 0.32 m apart in depth, overlapping on screen |
| a0 deco 263 | deco `dsc_trough_spout` with deco `dsc_back_wall_d` (a0 deco 170) | -146.9, -11.3 (z -1.6 .. -1.4) | 0.32 m apart in depth, overlapping on screen |

### SKIN (4)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a0 deco 179 | deco `mina_ride_bed_brow` | -152.9, -14.2 (z -2.0 .. 1.9) | drawn -158.0 .. -147.8 x -17.0 .. -11.4, its solid -158.0 .. -148.1 x -17.1 .. -12.0 (0.59 m off) |
| a0 deco 184 | deco `mina_ride_roof_foot` | -199.5, -20.9 (z -2.0 .. 1.9) | drawn -211.1 .. -188.0 x -24.5 .. -17.3, its solid -211.1 .. -188.0 x -24.0 .. -17.3 (0.52 m off) |
| a0 deco 275 | deco `dsc_buffer_stop` | -209.8, -28.6 (z -1.7 .. 1.7) | drawn -210.7 .. -209.0 x -29.1 .. -28.2, its solid -209.6 .. -209.0 x -29.0 .. -28.2 (1.10 m off) |
| a0 mover burro_town | mover `burro` | 17.4, 0.8 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x 0.0 .. 1.5 against its shapes -0.7 .. 1.1 x 0.0 .. 1.2 (0.30 m off) |

### CARD (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a0 card 0 | card `#3B383F` | -180.0, -8.5 (z -10.5 .. -10.5) | a flat card of one tone, 4288 m2, at z -10.5 |

## a1 La Mina Vieja

### DEPTH (38)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a1 deco 55 | deco `stalactite_a` with deco `mine_chamber_roof` (a1 deco 65) | -249.0, 32.4 (z -2.1 .. -1.3) | 0.10 m apart in depth, overlapping on screen |
| a1 deco 57 | deco `stalactite_a` with deco `mine_chamber_roof` (a1 deco 65) | -219.0, 15.5 (z -2.1 .. -1.3) | 0.10 m apart in depth, overlapping on screen |
| a1 deco 79 | deco `mine_fern_pale` with deco `mine_cave_rock` (a1 deco 76) | -313.2, -38.4 (z -1.4 .. -1.4) | 0.13 m apart in depth, overlapping on screen |
| a1 deco 100 | deco `mine_pile_twin` with solid `wood` (a1 solid 43) | -287.0, -47.2 (z -2.5 .. -2.1) | 0.90 m apart in depth, overlapping on screen |
| a1 deco 187 | deco `lantern_mine` with deco `mine_east_mass` (a1 deco 64) | -228.0, -17.2 (z -1.7 .. -1.5) | 0.26 m apart in depth, overlapping on screen |
| a1 deco 189 | deco `mine_post` with deco `mine_east_mass` (a1 deco 64) | -226.8, -9.8 (z -1.7 .. -1.3) | 0.14 m apart in depth, overlapping on screen |
| a1 deco 191 | deco `sign_pug_arrow_west` with deco `mine_east_mass` (a1 deco 64) | -233.2, -10.2 (z -1.4 .. -1.3) | 0.06 m apart in depth, overlapping on screen |
| a1 deco 225 | deco `sign_pug_skull` with deco `mine_east_mass` (a1 deco 64) | -250.4, -9.9 (z -1.4 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a1 deco 293 | deco `mine_bolt_plate` with deco `mine_upper_works_mass` (a1 deco 66) | -275.1, 38.1 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 295 | deco `mine_bolt_plate` with deco `mine_upper_works_mass` (a1 deco 66) | -280.8, 38.1 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 297 | deco `mine_bolt_plate` with deco `mine_upper_works_mass` (a1 deco 66) | -285.3, 38.1 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 299 | deco `mine_bolt_plate` with deco `mine_upper_works_mass` (a1 deco 66) | -289.8, 38.1 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 305 | deco `mine_post_tall` with deco `mine_upper_works_mass` (a1 deco 66) | -295.9, 37.7 (z -1.7 .. -1.3) | 0.11 m apart in depth, overlapping on screen |
| a1 deco 310 | deco `mine_lantern_bracket` with deco `mine_upper_works_mass` (a1 deco 66) | -288.5, 43.9 (z -1.4 .. -1.4) | 0.16 m apart in depth, overlapping on screen |
| a1 deco 311 | deco `lantern_hang` with deco `mine_upper_works_mass` (a1 deco 66) | -288.3, 43.6 (z -1.6 .. -1.3) | 0.08 m apart in depth, overlapping on screen |
| a1 deco 312 | deco `crate_ore` with deco `mine_upper_works_mass` (a1 deco 66) | -289.9, 40.9 (z -2.4 .. -1.4) | 0.17 m apart in depth, overlapping on screen |
| a1 deco 329 | deco `mine_ladder_snapped` with deco `mine_lining_derrumbe` (a1 deco 318) | -278.0, 51.9 (z -2.1 .. -2.1) | 0.27 m apart in depth, overlapping on screen |
| a1 deco 330 | deco `mine_ladder_snapped` with deco `mine_lining_derrumbe` (a1 deco 318) | -280.6, 54.3 (z -2.1 .. -2.1) | 0.26 m apart in depth, overlapping on screen |
| a1 deco 331 | deco `lantern_mine` with deco `mine_upper_works_mass` (a1 deco 66) | -280.8, 50.8 (z -1.9 .. -1.6) | 0.41 m apart in depth, overlapping on screen |
| a1 deco 344 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -276.9, 45.9 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 347 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -276.9, 47.1 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 350 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -281.7, 48.0 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 353 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -281.7, 49.4 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 356 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -281.7, 50.6 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 359 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -276.9, 51.5 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 362 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -276.9, 52.9 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 365 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -281.7, 53.8 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 368 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -276.9, 55.0 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 369 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -276.9, 56.4 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 370 | deco `sawn_end` with deco `mine_upper_works_mass` (a1 deco 66) | -276.9, 57.6 (z 1.2 .. 1.3) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 371 | deco `mine_socket_empty` with deco `mine_upper_works_mass` (a1 deco 66) | -281.4, 48.1 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 372 | deco `mine_socket_empty` with deco `mine_upper_works_mass` (a1 deco 66) | -277.2, 48.1 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 373 | deco `mine_socket_empty` with deco `mine_upper_works_mass` (a1 deco 66) | -281.4, 51.6 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 374 | deco `mine_socket_empty` with deco `mine_upper_works_mass` (a1 deco 66) | -277.2, 51.6 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 375 | deco `mine_socket_empty` with deco `mine_upper_works_mass` (a1 deco 66) | -281.4, 53.8 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 376 | deco `mine_socket_empty` with deco `mine_upper_works_mass` (a1 deco 66) | -277.2, 53.8 (z 1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a1 deco 386 | deco `cold_lantern` with deco `mine_upper_works_body` (a1 deco 69) | -285.2, 55.2 (z -2.0 .. -1.8) | 0.48 m apart in depth, overlapping on screen |
| a1 deco 399 | deco `mina_iron_ladder_1_12` with deco `esclusa_crane` (a1 deco 417) | -295.4, 76.2 (z -0.3 .. 0.0) | 0.91 m apart in depth, overlapping on screen |

### SKIN (20)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a1 deco 67 | deco `mine_throat_west` | -307.0, 9.5 (z -1.2 .. 1.2) | drawn -311.0 .. -303.0 x -54.0 .. 73.0, its solid -312.4 .. -303.0 x -54.0 .. 73.0 (1.40 m off) |
| a1 deco 65 | deco `mine_chamber_roof` | -240.2, 23.2 (z -1.2 .. 1.2) | drawn -273.5 .. -207.0 x 4.3 .. 42.0, its solid -273.5 .. -211.0 x 13.0 .. 42.0 (8.70 m off) |
| a1 deco 63 | deco `mine_el_diente` | -262.4, -12.9 (z -3.2 .. 1.2) | drawn -268.7 .. -256.1 x -50.0 .. 24.2, its solid -267.9 .. -256.9 x -42.5 .. 22.7 (7.50 m off) |
| a1 deco 64 | deco `mine_east_mass` | -229.0, -24.9 (z -1.2 .. 1.2) | drawn -251.0 .. -207.0 x -54.0 .. 4.3, its solid -251.0 .. -207.0 x -54.0 .. 17.5 (13.17 m off) |
| a1 deco 1 | deco `mina_gallery_beam_end` | -214.4, -26.4 (z -1.6 .. 1.2) | drawn -214.6 .. -214.2 x -27.9 .. -24.8, its solid -215.9 .. -214.2 x -27.8 .. -27.4 (2.58 m off) |
| a1 deco 2 | deco `mina_gallery_beam_end` | -215.7, -26.4 (z -1.6 .. 1.2) | drawn -215.9 .. -215.5 x -27.9 .. -24.8, its solid -217.2 .. -214.2 x -27.8 .. -27.4 (2.58 m off) |
| a1 deco 3 | deco `mina_gallery_beam_end` | -217.0, -26.4 (z -1.6 .. 1.2) | drawn -217.2 .. -216.8 x -27.9 .. -24.8, its solid -217.2 .. -215.5 x -27.8 .. -27.4 (2.58 m off) |
| a1 deco 4 | deco `mina_gallery_beam_end` | -223.6, -26.4 (z -1.6 .. 1.2) | drawn -223.8 .. -223.4 x -27.9 .. -24.8, its solid -225.1 .. -223.4 x -27.8 .. -27.4 (2.58 m off) |
| a1 deco 5 | deco `mina_gallery_beam_end` | -224.9, -26.4 (z -1.6 .. 1.2) | drawn -225.1 .. -224.7 x -27.9 .. -24.8, its solid -225.1 .. -223.4 x -27.8 .. -27.4 (2.58 m off) |
| a1 deco 10 | deco `mina_iron_ladder_1_2` | -230.5, -20.6 (z -1.5 .. 0.0) | drawn -231.1 .. -230.0 x -29.6 .. -11.5, its solid -231.1 .. -230.0 x -29.0 .. -11.6 (0.60 m off) |
| a1 deco 23 | deco `mina_derrumbe_foot` | -280.8, 42.7 (z -2.9 .. 1.4) | drawn -284.3 .. -277.3 x 39.9 .. 45.4, its solid -282.2 .. -277.4 x 40.4 .. 44.9 (2.09 m off) |
| a1 deco 346 | deco `mine_stub` | -277.8, 45.9 (z -1.2 .. 1.2) | drawn -278.2 .. -277.3 x 45.7 .. 46.0, its solid -278.2 .. -277.3 x 45.7 .. 47.3 (1.30 m off) |
| a1 deco 26 | deco `mine_staple_bound` | -294.5, 57.8 (z -1.4 .. 0.1) | drawn -294.8 .. -294.2 x 57.5 .. 58.2, its solid -294.7 .. -294.3 x 57.5 .. 57.6 (0.58 m off) |
| a1 deco 32 | deco `mine_staple_bound` | -293.8, 65.3 (z -1.4 .. 0.1) | drawn -294.1 .. -293.5 x 65.0 .. 65.7, its solid -294.0 .. -293.6 x 65.0 .. 65.1 (0.58 m off) |
| a1 deco 43 | deco `mine_staple_bound` | -292.9, 61.6 (z -1.4 .. 0.1) | drawn -293.1 .. -292.6 x 61.2 .. 61.9, its solid -293.1 .. -292.7 x 61.2 .. 61.4 (0.58 m off) |
| a1 deco 399 | deco `mina_iron_ladder_1_12` | -295.4, 76.2 (z -0.3 .. 0.0) | drawn -295.8 .. -295.0 x 73.0 .. 79.4, its solid -295.7 .. -295.1 x 73.4 .. 79.3 (0.39 m off) |
| a1 deco 396 | deco `esclusa_coping_quay` | -251.5, 78.7 (z -2.3 .. 1.3) | drawn -260.4 .. -242.6 x 78.0 .. 79.4, its solid -260.4 .. -242.6 x 78.7 .. 79.4 (0.65 m off) |
| a1 deco 400 | deco `esclusa_lower_gate` | -244.9, 82.4 (z -2.2 .. 1.2) | drawn -245.9 .. -244.0 x 75.7 .. 89.0, its solid -245.0 .. -244.0 x 75.7 .. 89.0 (0.86 m off) |
| a1 deco 397 | deco `esclusa_coping_l1` | -238.9, 82.1 (z -2.1 .. 1.3) | drawn -239.6 .. -238.2 x 81.3 .. 83.0, its solid -239.6 .. -238.2 x 82.5 .. 83.0 (1.15 m off) |
| a1 deco 398 | deco `esclusa_coping_l2` | -228.8, 80.1 (z -2.1 .. 1.3) | drawn -229.6 .. -228.0 x 79.3 .. 81.0, its solid -229.6 .. -228.0 x 80.5 .. 81.0 (1.15 m off) |

### CARD (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a1 card 0 | card `slick` | -232.0, 28.0 (z 3.0 .. 3.0) | a flat card of one tone, 842 m2, at z 3.0 |

## a2 Las Aguas Negras

### DEPTH (18)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a2 deco 64 | deco `aguas_fern_wet` with deco `aguas_borde_back_wall` (a2 deco 52) | -262.5, 93.8 (z -2.4 .. -2.4) | 0.10 m apart in depth, overlapping on screen |
| a2 deco 66 | deco `aguas_weed_tuft` with deco `aguas_borde_back_wall` (a2 deco 52) | -243.2, 95.5 (z -2.4 .. -2.4) | 0.10 m apart in depth, overlapping on screen |
| a2 deco 110 | deco `aguas_pipe_hanger` with deco `aguas_mill_core` (a2 deco 32) | -234.9, 113.9 (z -1.5 .. -1.3) | 0.07 m apart in depth, overlapping on screen |
| a2 deco 114 | deco `aguas_spout_face` with deco `aguas_mill_core` (a2 deco 32) | -236.8, 112.2 (z 1.2 .. 1.2) | 0.07 m apart in depth, overlapping on screen |
| a2 deco 132 | deco `aguas_crane_beam` with deco `aguas_desague_mass` (a2 deco 36) | -263.8, 127.9 (z -1.7 .. -1.3) | 0.15 m apart in depth, overlapping on screen |
| a2 deco 133 | deco `aguas_hoist_block` with deco `aguas_works_roof` (a2 deco 33) | -258.9, 127.2 (z -1.7 .. -1.3) | 0.12 m apart in depth, overlapping on screen |
| a2 deco 134 | deco `aguas_hoist_block` with deco `aguas_desague_mass` (a2 deco 36) | -265.3, 127.2 (z -1.7 .. -1.3) | 0.12 m apart in depth, overlapping on screen |
| a2 deco 135 | deco `aguas_hoist_block` with deco `aguas_desague_mass` (a2 deco 36) | -269.3, 127.2 (z -1.7 .. -1.3) | 0.12 m apart in depth, overlapping on screen |
| a2 deco 168 | deco `mine_lantern_bracket` with deco `aguas_flume_back_wall` (a2 deco 160) | -334.8, 121.2 (z -1.8 .. -1.7) | 0.25 m apart in depth, overlapping on screen |
| a2 deco 169 | deco `aguas_works_lantern` with deco `aguas_flume_back_wall` (a2 deco 160) | -334.6, 120.8 (z -2.0 .. -1.6) | 0.08 m apart in depth, overlapping on screen |
| a2 deco 170 | deco `mine_lantern_bracket` with deco `aguas_flume_back_wall` (a2 deco 160) | -323.8, 121.5 (z -1.8 .. -1.7) | 0.25 m apart in depth, overlapping on screen |
| a2 deco 171 | deco `aguas_works_lantern` with deco `aguas_flume_back_wall` (a2 deco 160) | -323.6, 121.1 (z -2.0 .. -1.6) | 0.08 m apart in depth, overlapping on screen |
| a2 deco 219 | deco `aguas_fern_wet` with deco `aguas_cascada_back_wall` (a2 deco 203) | -390.9, 147.0 (z -2.4 .. -2.4) | 0.18 m apart in depth, overlapping on screen |
| a2 deco 221 | deco `aguas_weed_tuft` with deco `aguas_cascada_back_wall` (a2 deco 203) | -383.2, 147.8 (z -2.4 .. -2.4) | 0.18 m apart in depth, overlapping on screen |
| a2 deco 224 | deco `aguas_catwalk_bracket` with deco `aguas_cascada_back_wall` (a2 deco 203) | -391.8, 152.3 (z -2.2 .. -1.3) | 0.40 m apart in depth, overlapping on screen |
| a2 deco 257 | deco `aguas_fern_wet` with deco `aguas_reach_back_wall` (a2 deco 222) | -419.6, 155.8 (z -2.0 .. -2.0) | 0.10 m apart in depth, overlapping on screen |
| a2 deco 276 | deco `aguas_crystal_point_small` with deco `aguas_presa_roof` (a2 deco 47) | -443.9, 172.8 (z -2.6 .. -1.7) | 0.50 m apart in depth, overlapping on screen |
| a2 deco 278 | deco `aguas_crystal_point_bright` with deco `aguas_presa_roof` (a2 deco 47) | -442.0, 172.8 (z -2.6 .. -1.7) | 0.55 m apart in depth, overlapping on screen |

### SKIN (17)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a2 deco 0 | deco `aguas_ring_eyebolt` | -245.8, 103.4 (z -1.3 .. 0.1) | drawn -246.0 .. -245.5 x 103.1 .. 103.7, its solid -245.9 .. -244.3 x 103.2 .. 103.9 (1.20 m off) |
| a2 deco 1 | deco `aguas_ring_eyebolt` | -244.5, 103.7 (z -1.3 .. 0.1) | drawn -244.7 .. -244.3 x 103.5 .. 104.0, its solid -245.9 .. -244.3 x 103.2 .. 103.9 (1.18 m off) |
| a2 deco 2 | deco `aguas_ring_eyebolt` | -239.8, 103.8 (z -1.3 .. 0.1) | drawn -240.0 .. -239.5 x 103.5 .. 104.1, its solid -239.9 .. -238.3 x 103.5 .. 104.3 (1.20 m off) |
| a2 deco 3 | deco `aguas_ring_eyebolt` | -238.5, 104.1 (z -1.3 .. 0.1) | drawn -238.7 .. -238.3 x 103.9 .. 104.4, its solid -239.9 .. -238.3 x 103.5 .. 104.3 (1.18 m off) |
| a2 deco 4 | deco `aguas_ring_eyebolt` | -233.2, 104.2 (z -1.3 .. 0.1) | drawn -233.5 .. -233.0 x 103.9 .. 104.5, its solid -233.4 .. -232.1 x 104.0 .. 104.7 (0.90 m off) |
| a2 deco 5 | deco `aguas_ring_eyebolt` | -232.3, 104.5 (z -1.3 .. 0.1) | drawn -232.5 .. -232.1 x 104.3 .. 104.8, its solid -233.4 .. -232.1 x 104.0 .. 104.7 (0.88 m off) |
| a2 deco 6 | deco `rung_iron_rusted` | -246.5, 109.3 (z 0.0 .. 0.3) | drawn -246.9 .. -246.0 x 109.0 .. 109.6, its solid -246.6 .. -246.3 x 108.6 .. 109.5 (0.42 m off) |
| a2 deco 7 | deco `rung_iron_rusted` | -246.5, 108.9 (z 0.0 .. 0.3) | drawn -246.9 .. -246.0 x 108.6 .. 109.2, its solid -246.6 .. -246.3 x 108.6 .. 109.5 (0.31 m off) |
| a2 deco 8 | deco `rung_iron_rusted` | -246.5, 108.5 (z 0.0 .. 0.3) | drawn -246.9 .. -246.0 x 108.2 .. 108.8, its solid -246.6 .. -246.3 x 108.6 .. 109.5 (0.71 m off) |
| a2 deco 12 | deco `aguas_launch_ledge` | -293.7, 114.9 (z -5.8 .. 1.3) | drawn -303.4 .. -284.0 x 112.5 .. 117.4, its solid -303.4 .. -284.0 x 113.0 .. 117.4 (0.50 m off) |
| a2 deco 13 | deco `aguas_tread_end` | -385.6, 139.4 (z -0.2 .. 0.2) | drawn -385.9 .. -385.3 x 139.2 .. 139.6, its solid -386.9 .. -385.4 x 139.2 .. 140.7 (1.14 m off) |
| a2 deco 14 | deco `aguas_tread_end` | -386.7, 140.5 (z -0.2 .. 0.2) | drawn -387.0 .. -386.4 x 140.3 .. 140.7, its solid -388.1 .. -385.4 x 139.2 .. 141.7 (1.14 m off) |
| a2 deco 15 | deco `aguas_tread_end` | -387.9, 141.5 (z -0.2 .. 0.2) | drawn -388.2 .. -387.6 x 141.3 .. 141.7, its solid -389.0 .. -386.5 x 140.3 .. 143.0 (1.34 m off) |
| a2 deco 16 | deco `aguas_tread_end` | -388.8, 142.8 (z -0.2 .. 0.2) | drawn -389.1 .. -388.5 x 142.6 .. 143.0, its solid -389.0 .. -387.7 x 141.3 .. 143.0 (1.34 m off) |
| a2 deco 17 | deco `aguas_tread_end` | -388.0, 150.0 (z -0.2 .. 0.2) | drawn -388.3 .. -387.7 x 149.8 .. 150.2, its solid -389.4 .. -387.8 x 149.8 .. 151.3 (1.14 m off) |
| a2 deco 18 | deco `aguas_tread_end` | -389.2, 151.1 (z -0.2 .. 0.2) | drawn -389.5 .. -388.9 x 150.9 .. 151.3, its solid -390.6 .. -387.8 x 149.8 .. 152.4 (1.14 m off) |
| a2 deco 19 | deco `aguas_tread_end` | -390.4, 152.2 (z -0.2 .. 0.2) | drawn -390.7 .. -390.1 x 152.0 .. 152.4, its solid -390.6 .. -389.0 x 150.9 .. 152.4 (1.14 m off) |

### CARD (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a2 card 1 | card `back3` | -217.3, 141.0 (z -8.8 .. -8.8) | a flat card of one tone, 1124 m2, at z -8.8 |

## a3 La Gruta de Cristal

### SKIN (25)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a3 deco 3 | deco `gruta_floor` | -429.6, 174.8 (z -5.3 .. 1.2) | drawn -449.0 .. -410.3 x 173.0 .. 176.6, its solid -449.0 .. -410.3 x 173.0 .. 176.0 (0.61 m off) |
| a3 deco 24 | deco `gruta_wall_point` | -411.3, 176.1 (z -2.8 .. 0.7) | drawn -414.2 .. -408.3 x 174.3 .. 177.9, its solid -414.2 .. -411.4 x 175.8 .. 177.9 (3.08 m off) |
| a3 deco 26 | deco `gruta_wall_point` | -416.3, 178.4 (z -2.8 .. 0.7) | drawn -419.2 .. -413.3 x 176.6 .. 180.1, its solid -419.2 .. -411.4 x 175.8 .. 180.1 (1.91 m off) |
| a3 deco 28 | deco `gruta_wall_point` | -421.3, 180.6 (z -2.8 .. 0.7) | drawn -424.2 .. -418.3 x 178.9 .. 182.4, its solid -424.2 .. -416.4 x 178.1 .. 182.4 (1.91 m off) |
| a3 deco 30 | deco `gruta_wall_point` | -426.2, 182.9 (z -2.8 .. 0.7) | drawn -429.2 .. -423.3 x 181.2 .. 184.7, its solid -429.2 .. -421.4 x 180.3 .. 184.7 (1.91 m off) |
| a3 deco 32 | deco `gruta_wall_point` | -431.2, 185.2 (z -2.8 .. 0.7) | drawn -434.2 .. -428.3 x 183.4 .. 187.0, its solid -434.2 .. -426.3 x 182.6 .. 187.0 (1.91 m off) |
| a3 deco 34 | deco `gruta_wall_point_snapped` | -434.5, 188.0 (z -2.8 .. 1.1) | drawn -439.3 .. -429.6 x 186.3 .. 189.6, its solid -439.3 .. -435.7 x 187.3 .. 189.6 (6.04 m off) |
| a3 deco 56 | deco `gruta_nub` | -441.6, 190.8 (z -1.2 .. 1.2) | drawn -441.7 .. -441.4 x 190.6 .. 191.0, its solid -441.7 .. -440.3 x 190.0 .. 191.0 (1.03 m off) |
| a3 deco 61 | deco `gruta_nub` | -440.5, 190.2 (z -1.2 .. 1.2) | drawn -440.7 .. -440.3 x 190.0 .. 190.4, its solid -441.7 .. -440.3 x 190.0 .. 191.0 (1.03 m off) |
| a3 deco 63 | deco `gruta_rest_r2` | -446.6, 197.3 (z -3.8 .. 1.2) | drawn -448.3 .. -444.9 x 195.8 .. 198.7, its solid -448.0 .. -444.9 x 196.3 .. 198.7 (0.47 m off) |
| a3 deco 88 | deco `gruta_rest_r4` | -415.2, 213.5 (z -3.8 .. 1.2) | drawn -417.0 .. -413.3 x 212.6 .. 214.4, its solid -417.0 .. -413.4 x 213.0 .. 214.4 (0.40 m off) |
| a3 deco 94 | deco `gruta_needle_first` | -414.1, 215.3 (z -0.5 .. 0.5) | drawn -414.9 .. -413.4 x 213.7 .. 217.0, its solid -414.9 .. -413.4 x 214.4 .. 217.0 (0.70 m off) |
| a3 deco 97 | deco `gruta_needle_last` | -387.0, 223.1 (z -0.5 .. 0.5) | drawn -387.6 .. -386.4 x 221.6 .. 224.5, its solid -387.6 .. -386.4 x 222.3 .. 224.5 (0.70 m off) |
| a3 deco 100 | deco `gruta_rest_r5` | -385.4, 221.3 (z -3.8 .. 1.2) | drawn -387.7 .. -383.1 x 220.2 .. 222.3, its solid -387.7 .. -383.1 x 220.7 .. 222.3 (0.47 m off) |
| a3 deco 111 | deco `gruta_crazed_plate` | -380.8, 226.2 (z -3.0 .. 1.0) | drawn -381.4 .. -380.1 x 226.0 .. 226.5, its solid -381.4 .. -380.4 x 226.3 .. 226.5 (0.30 m off) |
| a3 deco 119 | deco `gruta_rest_r6` | -373.2, 230.7 (z -3.8 .. 1.2) | drawn -377.3 .. -369.1 x 229.7 .. 231.8, its solid -377.3 .. -369.1 x 230.2 .. 231.8 (0.52 m off) |
| a3 deco 127 | deco `gruta_rest_r7` | -345.9, 230.7 (z -3.8 .. 1.2) | drawn -351.0 .. -340.7 x 229.6 .. 231.8, its solid -350.9 .. -340.7 x 230.2 .. 231.8 (0.57 m off) |
| a3 deco 124 | deco `gruta_roof_fin` | -349.0, 242.9 (z -1.2 .. 1.0) | drawn -349.7 .. -348.3 x 236.8 .. 249.0, its solid -349.3 .. -348.7 x 236.8 .. 249.0 (0.38 m off) |
| a3 deco 154 | deco `gruta_shelf_r9` | -318.9, 264.8 (z -3.8 .. 1.2) | drawn -324.3 .. -313.4 x 263.5 .. 266.0, its solid -324.3 .. -313.4 x 264.0 .. 266.0 (0.47 m off) |
| a3 deco 188 | deco `gruta_roof_prism_a` | -453.5, 202.6 (z -1.2 .. 1.0) | drawn -455.1 .. -451.9 x 199.0 .. 206.2, its solid -454.8 .. -452.2 x 199.0 .. 206.2 (0.32 m off) |
| a3 deco 190 | deco `gruta_roof_prism_b` | -425.9, 217.2 (z -1.2 .. 0.9) | drawn -427.4 .. -424.5 x 213.5 .. 220.9, its solid -427.2 .. -424.8 x 213.5 .. 220.9 (0.33 m off) |
| a3 deco 192 | deco `gruta_roof_prism_c` | -392.9, 234.0 (z -2.8 .. 1.0) | drawn -394.2 .. -391.6 x 232.0 .. 236.0, its solid -394.2 .. -391.8 x 232.0 .. 236.4 (0.42 m off) |
| a3 deco 193 | deco `gruta_roof_prism_d` | -368.5, 247.3 (z -2.8 .. 1.0) | drawn -369.8 .. -367.2 x 245.5 .. 249.0, its solid -369.6 .. -367.4 x 245.5 .. 249.7 (0.65 m off) |
| a3 deco 195 | deco `gruta_roof_prism_d` | -318.5, 276.8 (z -2.8 .. 1.0) | drawn -319.8 .. -317.2 x 275.0 .. 278.5, its solid -319.6 .. -317.4 x 275.0 .. 279.2 (0.65 m off) |
| a3 deco 194 | deco `gruta_roof_prism_e` | -353.4, 247.6 (z -2.8 .. 0.9) | drawn -354.5 .. -352.3 x 246.1 .. 249.1, its solid -354.5 .. -352.5 x 245.9 .. 249.7 (0.65 m off) |

### STANDIN (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a3 deco 176 | deco `gruta_well_wall_west` | -308.0, 220.0 (z -1.2 .. 1.2) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |

## a4 El Jardín de Hongos

### SKIN (13)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a4 deco 10 | deco `jardin_roof_ojos` | -270.9, 371.0 (z -1.2 .. 1.1) | drawn -279.9 .. -262.0 x 364.0 .. 378.0, its solid -279.9 .. -262.0 x 365.0 .. 378.0 (1.01 m off) |
| a4 deco 11 | deco `jardin_roof_west` | -285.4, 378.5 (z -1.2 .. 1.2) | drawn -293.9 .. -276.9 x 376.0 .. 381.0, its solid -291.0 .. -276.9 x 378.0 .. 381.0 (2.92 m off) |
| a4 deco 37 | deco `jardin_entry_sill` | -291.5, 262.4 (z -1.2 .. 1.2) | drawn -295.0 .. -288.0 x 260.8 .. 264.0, its solid -295.0 .. -288.0 x 262.0 .. 264.0 (1.15 m off) |
| a4 deco 36 | deco `jardin_root_stump` | -287.4, 265.4 (z -2.4 .. 1.2) | drawn -290.5 .. -284.2 x 263.5 .. 267.2, its solid -289.6 .. -285.4 x 264.0 .. 267.2 (1.16 m off) |
| a4 deco 43 | deco `jardin_moss_mound` | -278.6, 264.9 (z -1.2 .. 1.2) | drawn -280.4 .. -276.8 x 264.0 .. 265.8, its solid -280.4 .. -276.8 x 264.0 .. 265.4 (0.42 m off) |
| a4 deco 16 | deco `jardin_island` | -245.5, 310.0 (z -1.2 .. 1.2) | drawn -266.0 .. -225.0 x 287.1 .. 333.0, its solid -266.0 .. -225.0 x 288.0 .. 333.0 (0.93 m off) |
| a4 deco 17 | deco `jardin_terrace` | -245.3, 332.6 (z -3.6 .. 1.2) | drawn -266.0 .. -224.6 x 331.5 .. 333.6, its solid -266.0 .. -225.0 x 333.0 .. 333.6 (1.47 m off) |
| a4 deco 89 | deco `jardin_root_knot` | -221.1, 308.4 (z -0.8 .. 0.2) | drawn -221.5 .. -220.7 x 308.0 .. 308.8, its solid -221.5 .. -220.7 x 308.1 .. 308.4 (0.44 m off) |
| a4 deco 144 | deco `jardin_giant_crown` | -232.0, 345.9 (z -1.3 .. 0.8) | drawn -234.3 .. -229.7 x 345.2 .. 346.7, its solid -234.0 .. -230.0 x 346.2 .. 346.5 (0.97 m off) |
| a4 deco 158 | deco `jardin_root_end_b` | -234.0, 349.8 (z -0.5 .. 0.1) | drawn -234.2 .. -233.7 x 348.7 .. 350.9, its solid -234.0 .. -233.8 x 348.9 .. 350.6 (0.31 m off) |
| a4 deco 159 | deco `jardin_root_end_c` | -235.2, 350.0 (z -0.4 .. 0.1) | drawn -235.3 .. -235.0 x 349.1 .. 350.9, its solid -235.3 .. -235.1 x 349.4 .. 350.6 (0.30 m off) |
| a4 deco 185 | deco `jardin_ledge_l8` | -264.8, 360.5 (z -3.0 .. 1.2) | drawn -266.6 .. -263.0 x 359.9 .. 361.1, its solid -266.0 .. -263.0 x 360.4 .. 361.0 (0.64 m off) |
| a4 deco 214 | deco `jardin_diving_board` | -288.6, 366.2 (z -6.1 .. 1.2) | drawn -294.0 .. -283.2 x 361.9 .. 370.5, its solid -294.0 .. -283.2 x 363.2 .. 370.5 (1.25 m off) |

## a5 El Templo del Primer Perro

### ZFIGHT (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a5 deco 18 | deco `templo_gear_wall_west` with deco `templo_shaft_wall_west` (a5 deco 14) | -374.8, 422.5 (z -1.1 .. 1.2) | front faces both at z 1.15, overlapping 0.33 m2 |

### DEPTH (37)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a5 deco 51 | deco `templo_piston_track` with deco `templo_shaft_back_wall` (a5 deco 50) | -370.4, 400.8 (z -2.2 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a5 deco 52 | deco `templo_piston_track` with deco `templo_shaft_back_wall` (a5 deco 50) | -370.4, 403.1 (z -2.2 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a5 deco 53 | deco `templo_piston_track` with deco `templo_shaft_back_wall` (a5 deco 50) | -370.4, 405.6 (z -2.2 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a5 deco 54 | deco `templo_piston_track` with deco `templo_shaft_back_wall` (a5 deco 50) | -370.4, 407.9 (z -2.2 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a5 deco 55 | deco `templo_piston_track` with deco `templo_shaft_back_wall` (a5 deco 50) | -370.4, 410.4 (z -2.2 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a5 deco 56 | deco `templo_piston_track` with deco `templo_shaft_back_wall` (a5 deco 50) | -368.1, 401.9 (z -2.2 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a5 deco 57 | deco `templo_piston_track` with deco `templo_shaft_back_wall` (a5 deco 50) | -368.1, 404.4 (z -2.2 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a5 deco 58 | deco `templo_piston_track` with deco `templo_shaft_back_wall` (a5 deco 50) | -368.1, 406.8 (z -2.2 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a5 deco 59 | deco `templo_piston_track` with deco `templo_shaft_back_wall` (a5 deco 50) | -368.1, 409.1 (z -2.2 .. -1.3) | 0.09 m apart in depth, overlapping on screen |
| a5 deco 64 | deco `torch_wall` with deco `templo_gear_back_wall` (a5 deco 65) | -370.6, 413.3 (z -2.2 .. -1.8) | 0.57 m apart in depth, overlapping on screen |
| a5 deco 73 | deco `templo_grease_trough` with deco `templo_gear_back_wall` (a5 deco 65) | -372.1, 414.0 (z -2.5 .. -1.9) | 0.27 m apart in depth, overlapping on screen |
| a5 deco 77 | deco `templo_ledge_block` with deco `templo_gear_back_wall` (a5 deco 65) | -373.2, 419.2 (z -2.6 .. -2.2) | 0.17 m apart in depth, overlapping on screen |
| a5 deco 78 | deco `templo_offering_sprig` with deco `templo_gear_back_wall` (a5 deco 65) | -373.2, 419.7 (z -2.6 .. -2.5) | 0.20 m apart in depth, overlapping on screen |
| a5 deco 82 | deco `templo_balcony` with deco `templo_balcony_back` (a5 deco 81) | -359.0, 429.5 (z -1.2 .. 1.2) | 0.05 m apart in depth, overlapping on screen |
| a5 deco 135 | deco `templo_arch_door` with deco `templo_upper_back_wall` (a5 deco 120) | -346.0, 455.0 (z -2.2 .. -1.3) | 0.41 m apart in depth, overlapping on screen |
| a5 deco 136 | deco `templo_arch_door` with deco `templo_upper_back_wall` (a5 deco 120) | -339.9, 455.0 (z -2.2 .. -1.3) | 0.41 m apart in depth, overlapping on screen |
| a5 deco 137 | deco `templo_arch_door` with deco `templo_upper_back_wall` (a5 deco 120) | -328.8, 455.0 (z -2.2 .. -1.3) | 0.41 m apart in depth, overlapping on screen |
| a5 deco 159 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 120) | -362.0, 461.1 (z -2.4 .. -1.4) | 0.22 m apart in depth, overlapping on screen |
| a5 deco 160 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 120) | -360.0, 461.1 (z -2.4 .. -1.4) | 0.22 m apart in depth, overlapping on screen |
| a5 deco 161 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 120) | -358.0, 461.1 (z -2.4 .. -1.4) | 0.22 m apart in depth, overlapping on screen |
| a5 deco 162 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 120) | -356.0, 461.1 (z -2.4 .. -1.4) | 0.22 m apart in depth, overlapping on screen |
| a5 deco 163 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 120) | -354.0, 461.1 (z -2.4 .. -1.4) | 0.22 m apart in depth, overlapping on screen |
| a5 deco 164 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 120) | -352.0, 461.1 (z -2.4 .. -1.4) | 0.22 m apart in depth, overlapping on screen |
| a5 deco 165 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 120) | -350.0, 461.1 (z -2.4 .. -1.4) | 0.22 m apart in depth, overlapping on screen |
| a5 deco 166 | deco `templo_ram_slot` with deco `templo_upper_back_wall` (a5 deco 120) | -348.0, 461.1 (z -2.4 .. -1.4) | 0.22 m apart in depth, overlapping on screen |
| a5 deco 176 | deco `templo_chain_boss` with deco `templo_west_wall` (a5 deco 20) | -363.5, 460.1 (z -2.0 .. -1.5) | 0.28 m apart in depth, overlapping on screen |
| a5 deco 190 | deco `templo_ledge_block` with deco `templo_upper_back_wall` (a5 deco 120) | -338.6, 470.2 (z -2.4 .. -2.0) | 0.17 m apart in depth, overlapping on screen |
| a5 deco 191 | deco `templo_offering_sprig` with deco `templo_upper_back_wall` (a5 deco 120) | -338.6, 470.7 (z -2.4 .. -2.3) | 0.20 m apart in depth, overlapping on screen |
| a5 deco 194 | deco `templo_axle_cheeks` with deco `templo_sun_stone` (a5 deco 193) | -318.0, 474.4 (z -2.5 .. -1.3) | 0.07 m apart in depth, overlapping on screen |
| a5 deco 197 | deco `templo_column` with deco `templo_upper_back_wall` (a5 deco 120) | -331.0, 470.9 (z -2.5 .. -1.4) | 0.07 m apart in depth, overlapping on screen |
| a5 deco 198 | deco `templo_column` with deco `templo_upper_back_wall` (a5 deco 120) | -324.2, 470.9 (z -2.5 .. -1.4) | 0.07 m apart in depth, overlapping on screen |
| a5 deco 200 | deco `templo_bracket` with deco `templo_altar_back_wall` (a5 deco 192) | -322.0, 468.1 (z -2.4 .. -1.3) | 0.97 m apart in depth, overlapping on screen |
| a5 deco 201 | deco `templo_bracket` with deco `templo_altar_back_wall` (a5 deco 192) | -320.5, 468.1 (z -2.4 .. -1.3) | 0.97 m apart in depth, overlapping on screen |
| a5 deco 202 | deco `templo_bracket` with deco `templo_altar_back_wall` (a5 deco 192) | -318.9, 468.1 (z -2.4 .. -1.3) | 0.97 m apart in depth, overlapping on screen |
| a5 deco 203 | deco `templo_bracket` with deco `templo_altar_back_wall` (a5 deco 192) | -317.4, 468.1 (z -2.4 .. -1.3) | 0.97 m apart in depth, overlapping on screen |
| a5 deco 204 | deco `templo_bracket` with deco `templo_altar_back_wall` (a5 deco 192) | -315.9, 468.1 (z -2.4 .. -1.3) | 0.97 m apart in depth, overlapping on screen |
| a5 deco 205 | deco `templo_bracket` with deco `templo_altar_back_wall` (a5 deco 192) | -314.4, 468.1 (z -2.4 .. -1.3) | 0.97 m apart in depth, overlapping on screen |

### SKIN (26)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a5 deco 14 | deco `templo_shaft_wall_west` | -374.6, 412.5 (z -1.2 .. 1.2) | drawn -377.3 .. -372.0 x 399.6 .. 425.5, its solid -377.3 .. -372.0 x 399.6 .. 412.8 (12.76 m off) |
| a5 deco 18 | deco `templo_gear_wall_west` | -374.8, 422.5 (z -1.1 .. 1.2) | drawn -377.5 .. -372.0 x 411.0 .. 434.0, its solid -377.5 .. -372.0 x 409.2 .. 434.0 (1.78 m off) |
| a5 deco 20 | deco `templo_west_wall` | -367.4, 451.7 (z -1.2 .. 1.1) | drawn -371.8 .. -363.0 x 434.0 .. 469.5, its solid -371.8 .. -366.0 x 434.0 .. 469.5 (2.98 m off) |
| a5 deco 2 | deco `templo_bridge_slab` | -322.7, 468.6 (z -1.2 .. 1.2) | drawn -323.5 .. -322.0 x 468.4 .. 468.9, its solid -323.5 .. -320.5 x 468.4 .. 468.9 (1.52 m off) |
| a5 deco 3 | deco `templo_bridge_slab` | -321.2, 468.6 (z -1.2 .. 1.2) | drawn -322.0 .. -320.5 x 468.4 .. 468.9, its solid -323.5 .. -318.9 x 468.4 .. 468.9 (1.52 m off) |
| a5 deco 4 | deco `templo_bridge_slab` | -319.7, 468.6 (z -1.2 .. 1.2) | drawn -320.5 .. -318.9 x 468.4 .. 468.9, its solid -322.0 .. -317.4 x 468.4 .. 468.9 (1.52 m off) |
| a5 deco 5 | deco `templo_bridge_slab` | -318.2, 468.6 (z -1.2 .. 1.2) | drawn -319.0 .. -317.4 x 468.4 .. 468.9, its solid -320.5 .. -315.9 x 468.4 .. 468.9 (1.52 m off) |
| a5 deco 6 | deco `templo_bridge_slab` | -316.7, 468.6 (z -1.2 .. 1.2) | drawn -317.4 .. -315.9 x 468.4 .. 468.9, its solid -318.9 .. -314.4 x 468.4 .. 468.9 (1.52 m off) |
| a5 deco 7 | deco `templo_bridge_slab` | -315.2, 468.6 (z -1.2 .. 1.2) | drawn -315.9 .. -314.4 x 468.4 .. 468.9, its solid -317.4 .. -314.4 x 468.4 .. 468.9 (1.52 m off) |
| a5 deco 207 | deco `templo_peg` | -312.7, 469.4 (z -1.3 .. 1.1) | drawn -312.9 .. -312.5 x 469.1 .. 469.6, its solid -312.9 .. -312.5 x 469.1 .. 471.1 (1.40 m off) |
| a5 deco 208 | deco `templo_peg` | -312.7, 470.8 (z -1.3 .. 1.1) | drawn -312.9 .. -312.5 x 470.6 .. 471.1, its solid -312.9 .. -312.5 x 469.1 .. 472.4 (1.40 m off) |
| a5 deco 209 | deco `templo_peg` | -312.7, 472.2 (z -1.3 .. 1.1) | drawn -312.9 .. -312.5 x 471.9 .. 472.4, its solid -312.9 .. -312.5 x 470.6 .. 472.4 (1.40 m off) |
| a5 deco 8 | deco `templo_peg_cracked` | -312.7, 473.6 (z -1.2 .. 1.2) | drawn -312.9 .. -312.5 x 473.4 .. 473.8, its solid -312.9 .. -312.5 x 473.4 .. 475.1 (1.30 m off) |
| a5 deco 9 | deco `templo_peg_cracked` | -312.7, 474.9 (z -1.2 .. 1.2) | drawn -312.9 .. -312.5 x 474.7 .. 475.1, its solid -312.9 .. -312.5 x 473.4 .. 476.4 (1.30 m off) |
| a5 deco 10 | deco `templo_peg_cracked` | -312.7, 476.2 (z -1.2 .. 1.2) | drawn -312.9 .. -312.5 x 476.0 .. 476.4, its solid -312.9 .. -312.5 x 474.7 .. 477.7 (1.30 m off) |
| a5 deco 11 | deco `templo_peg_cracked` | -312.7, 477.5 (z -1.2 .. 1.2) | drawn -312.9 .. -312.5 x 477.3 .. 477.7, its solid -312.9 .. -312.5 x 476.0 .. 479.0 (1.30 m off) |
| a5 deco 12 | deco `templo_peg_cracked` | -312.7, 478.8 (z -1.2 .. 1.2) | drawn -312.9 .. -312.5 x 478.6 .. 479.0, its solid -312.9 .. -312.5 x 477.3 .. 479.0 (1.30 m off) |
| a5 mover vertebra1 | mover `serpent_segment_jade` | -362.0, 459.8 (z -0.8 .. 0.8) | model -1.0 .. 1.0 x -0.6 .. 1.0 against its shapes -0.9 .. 0.9 x -0.6 .. 0.6 (0.39 m off) |
| a5 mover vertebra2 | mover `serpent_segment_jade` | -360.0, 459.8 (z -0.8 .. 0.8) | model -1.0 .. 1.0 x -0.6 .. 1.0 against its shapes -0.9 .. 0.9 x -0.6 .. 0.6 (0.39 m off) |
| a5 mover vertebra3 | mover `serpent_segment_jade` | -358.0, 459.8 (z -0.8 .. 0.8) | model -1.0 .. 1.0 x -0.6 .. 1.0 against its shapes -0.9 .. 0.9 x -0.6 .. 0.6 (0.39 m off) |
| a5 mover vertebra4 | mover `serpent_segment_jade` | -356.0, 459.8 (z -0.8 .. 0.8) | model -1.0 .. 1.0 x -0.6 .. 1.0 against its shapes -0.9 .. 0.9 x -0.6 .. 0.6 (0.39 m off) |
| a5 mover vertebra5 | mover `serpent_segment_jade` | -354.0, 459.8 (z -0.8 .. 0.8) | model -1.0 .. 1.0 x -0.6 .. 1.0 against its shapes -0.9 .. 0.9 x -0.6 .. 0.6 (0.39 m off) |
| a5 mover vertebra6 | mover `serpent_segment_jade` | -352.0, 459.8 (z -0.8 .. 0.8) | model -1.0 .. 1.0 x -0.6 .. 1.0 against its shapes -0.9 .. 0.9 x -0.6 .. 0.6 (0.39 m off) |
| a5 mover vertebra7 | mover `serpent_segment_jade` | -350.0, 459.8 (z -0.8 .. 0.8) | model -1.0 .. 1.0 x -0.6 .. 1.0 against its shapes -0.9 .. 0.9 x -0.6 .. 0.6 (0.39 m off) |
| a5 mover vertebra8 | mover `serpent_segment_jade` | -348.0, 459.8 (z -0.8 .. 0.8) | model -1.0 .. 1.0 x -0.6 .. 1.0 against its shapes -0.9 .. 0.9 x -0.6 .. 0.6 (0.39 m off) |
| a5 mover vertebra9 | mover `serpent_segment_jade` | -346.0, 459.8 (z -0.8 .. 0.8) | model -1.0 .. 1.0 x -0.6 .. 1.0 against its shapes -0.9 .. 0.9 x -0.6 .. 0.6 (0.39 m off) |

### CARD (2)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a5 card 0 | card `#07040A` | -387.0, 355.7 (z -1.0 .. -1.0) | a flat card of one tone, 1386 m2, at z -1.0 |
| a5 card 1 | card `#140C1C` | -387.0, 364.5 (z -1.1 .. -1.1) | a flat card of one tone, 198 m2, at z -1.1 |

## a6 La Chimenea

### DEPTH (11)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a6 deco 12 | deco `iron_ring_pin_long` with deco `forja_grille_bar` (a6 deco 151) | -237.6, 548.2 (z -1.6 .. 0.1) | 0.19 m apart in depth, overlapping on screen |
| a6 deco 13 | deco `iron_ring_pin_long` with deco `forja_grille_bar` (a6 deco 151) | -240.1, 549.3 (z -1.6 .. 0.1) | 0.19 m apart in depth, overlapping on screen |
| a6 deco 60 | deco `forja_quench_trough` with deco `forja_floor` (a6 deco 21) | -243.2, 479.2 (z -2.2 .. -1.5) | 0.30 m apart in depth, overlapping on screen |
| a6 deco 61 | deco `forja_coal_heap` with deco `forja_floor` (a6 deco 21) | -248.7, 479.1 (z -2.4 .. -1.4) | 0.20 m apart in depth, overlapping on screen |
| a6 deco 68 | deco `forja_mask_tongue` with deco `forja_great_mask` (a6 deco 67) | -278.4, 485.8 (z -1.2 .. 1.2) | 0.10 m apart in depth, overlapping on screen |
| a6 deco 72 | deco `anvil_forja` with deco `forja_floor` (a6 deco 21) | -286.5, 480.1 (z -1.9 .. -1.3) | 0.10 m apart in depth, overlapping on screen |
| a6 deco 103 | deco `forja_drive_rod` with deco `forja_cam_wheel` (a6 deco 100) | -272.9, 512.3 (z -1.5 .. -1.4) | 0.10 m apart in depth, overlapping on screen |
| a6 deco 133 | deco `forja_pier_landing` with deco `forja_hammer_pier` (a6 deco 129) | -257.7, 522.7 (z -1.2 .. 1.1) | 0.51 m apart in depth, overlapping on screen |
| a6 deco 148 | deco `forja_flap` with deco `forja_baffle` (a6 deco 147) | -242.0, 544.9 (z -2.2 .. -1.3) | 0.10 m apart in depth, overlapping on screen |
| a6 deco 158 | deco `steam_grate` with deco `forja_flue_pipe` (a6 deco 157) | -246.6, 557.1 (z -0.4 .. 0.4) | 0.94 m apart in depth, overlapping on screen |
| a6 deco 159 | deco `steam_grate` with deco `forja_flue_pipe` (a6 deco 157) | -248.4, 565.3 (z -0.4 .. 0.4) | 0.94 m apart in depth, overlapping on screen |

### SKIN (5)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a6 deco 5 | deco `forja_staple_long` | -286.0, 520.9 (z -1.4 .. -0.0) | drawn -286.4 .. -285.6 x 520.8 .. 521.0, its solid -286.4 .. -285.6 x 520.8 .. 522.1 (1.16 m off) |
| a6 deco 6 | deco `forja_staple_long` | -286.0, 522.0 (z -1.4 .. -0.0) | drawn -286.4 .. -285.6 x 521.9 .. 522.1, its solid -286.4 .. -285.6 x 520.8 .. 522.1 (1.16 m off) |
| a6 deco 18 | deco `forja_flint_knob` | -239.5, 577.2 (z -0.2 .. 0.2) | drawn -239.7 .. -239.3 x 577.0 .. 577.4, its solid -239.7 .. -238.2 x 577.0 .. 578.3 (1.07 m off) |
| a6 deco 19 | deco `forja_flint_knob` | -238.4, 578.1 (z -0.2 .. 0.2) | drawn -238.6 .. -238.2 x 577.9 .. 578.3, its solid -239.7 .. -237.3 x 577.0 .. 579.1 (1.07 m off) |
| a6 deco 20 | deco `forja_flint_knob` | -237.4, 578.9 (z -0.2 .. 0.2) | drawn -237.7 .. -237.2 x 578.7 .. 579.1, its solid -238.6 .. -237.3 x 577.9 .. 579.1 (0.92 m off) |

### CARD (5)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a6 card 0 | card `#2B1512` | -274.2, 492.2 (z -1.4 .. -1.4) | a flat card of one tone, 33 m2, at z -1.4 |
| a6 card 1 | card `back2` | -263.5, 531.0 (z -6.0 .. -6.0) | a flat card of one tone, 8148 m2, at z -6.0 |
| a6 card 3 | card `#58A8F0` | -240.8, 576.0 (z -5.0 .. -5.0) | a flat card of one tone, 10 m2, at z -5.0 |
| a6 card 4 | card `#58A8F0` | -237.2, 582.5 (z -5.0 .. -5.0) | a flat card of one tone, 32 m2, at z -5.0 |
| a6 card 5 | card `#CFC6B4` | -238.2, 557.6 (z -3.1 .. -3.1) | a flat card of one tone, 57 m2, at z -3.1 |

## a7 Los Riscos del Viento

### ZFIGHT (2)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a7 deco 133 | deco `riscos_face_body` with deco `riscos_arch_body` (a7 deco 134) | -249.8, 650.5 (z -3.0 .. -1.2) | front faces both at z -1.58, overlapping 0.45 m2 |
| a7 deco 134 | deco `riscos_arch_body` with deco `rock_fence_frame` (a7 deco 139) | -227.8, 638.1 (z -3.0 .. -1.2) | front faces both at z -1.66, overlapping 0.03 m2 |

### DEPTH (8)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a7 deco 80 | deco `dead_tree_crown` with deco `riscos_dead_tree` (a7 deco 79) | -228.5, 621.0 (z -1.7 .. -1.6) | 0.38 m apart in depth, overlapping on screen |
| a7 deco 85 | deco `riscos_far_bough` with deco `riscos_dead_tree` (a7 deco 79) | -234.9, 612.2 (z -1.9 .. -1.7) | 0.51 m apart in depth, overlapping on screen |
| a7 deco 86 | deco `riscos_far_bough` with deco `riscos_dead_tree` (a7 deco 79) | -232.0, 612.1 (z -2.0 .. -1.6) | 0.44 m apart in depth, overlapping on screen |
| a7 deco 87 | deco `riscos_far_bough` with deco `riscos_dead_tree` (a7 deco 79) | -233.3, 614.7 (z -1.9 .. -1.7) | 0.48 m apart in depth, overlapping on screen |
| a7 deco 88 | deco `riscos_far_bough` with deco `riscos_dead_tree` (a7 deco 79) | -230.4, 614.4 (z -1.9 .. -1.7) | 0.46 m apart in depth, overlapping on screen |
| a7 deco 91 | deco `riscos_deck_stub` with deco `riscos_bearer_strut` (a7 deco 95) | -219.2, 623.7 (z -0.5 .. 0.5) | 0.75 m apart in depth, overlapping on screen |
| a7 deco 190 | deco `riscos_snag` with deco `streamer_pole` (a7 deco 205) | -183.6, 656.9 (z -1.2 .. 1.1) | 0.16 m apart in depth, overlapping on screen |
| a7 deco 205 | deco `streamer_pole` with deco `riscos_snag` (a7 deco 190) | -185.1, 654.8 (z -1.4 .. -1.4) | 0.16 m apart in depth, overlapping on screen |

### SKIN (22)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a7 deco 208 | deco `ex_riscos_tower_top` | -206.8, 667.2 (z -3.6 .. 1.2) | drawn -211.8 .. -201.9 x 656.0 .. 678.4, its solid -210.0 .. -202.5 x 658.0 .. 676.5 (2.00 m off) |
| a7 deco 91 | deco `riscos_deck_stub` | -219.2, 623.7 (z -0.5 .. 0.5) | drawn -220.0 .. -218.5 x 623.4 .. 624.0, its solid -220.0 .. -218.5 x 623.8 .. 624.0 (0.30 m off) |
| a7 deco 92 | deco `riscos_deck_stub` | -210.8, 623.7 (z -0.5 .. 0.5) | drawn -211.5 .. -210.0 x 623.4 .. 624.0, its solid -211.5 .. -210.0 x 623.8 .. 624.0 (0.30 m off) |
| a7 deco 16 | deco `forja_flint_knob` | -196.8, 627.2 (z -0.2 .. 0.2) | drawn -197.0 .. -196.6 x 627.0 .. 627.4, its solid -197.0 .. -195.4 x 627.0 .. 627.6 (1.19 m off) |
| a7 deco 17 | deco `forja_flint_knob` | -195.6, 627.3 (z -0.2 .. 0.2) | drawn -195.8 .. -195.4 x 627.1 .. 627.5, its solid -197.0 .. -195.4 x 627.0 .. 627.6 (1.19 m off) |
| a7 deco 24 | deco `forja_flint_knob` | -233.3, 637.1 (z -0.2 .. 0.2) | drawn -233.5 .. -233.1 x 636.9 .. 637.3, its solid -234.7 .. -233.1 x 636.9 .. 638.7 (1.36 m off) |
| a7 deco 25 | deco `forja_flint_knob` | -238.6, 643.5 (z -0.2 .. 0.2) | drawn -238.8 .. -238.4 x 643.3 .. 643.7, its solid -240.1 .. -238.4 x 643.3 .. 645.0 (1.36 m off) |
| a7 deco 26 | deco `forja_flint_knob` | -229.2, 632.1 (z -0.2 .. 0.2) | drawn -229.4 .. -229.0 x 631.9 .. 632.3, its solid -230.7 .. -229.0 x 631.9 .. 633.3 (1.29 m off) |
| a7 deco 27 | deco `forja_flint_knob` | -230.5, 633.0 (z -0.2 .. 0.2) | drawn -230.7 .. -230.3 x 632.8 .. 633.2, its solid -232.0 .. -229.0 x 631.9 .. 634.2 (1.29 m off) |
| a7 deco 28 | deco `forja_flint_knob` | -231.8, 633.9 (z -0.2 .. 0.2) | drawn -232.0 .. -231.6 x 633.7 .. 634.1, its solid -232.0 .. -230.3 x 632.8 .. 634.2 (1.29 m off) |
| a7 deco 29 | deco `forja_flint_knob` | -234.5, 638.5 (z -0.2 .. 0.2) | drawn -234.7 .. -234.3 x 638.3 .. 638.7, its solid -236.0 .. -233.1 x 636.9 .. 639.6 (1.32 m off) |
| a7 deco 30 | deco `forja_flint_knob` | -235.8, 639.4 (z -0.2 .. 0.2) | drawn -236.0 .. -235.6 x 639.2 .. 639.6, its solid -237.3 .. -234.3 x 638.3 .. 640.5 (1.29 m off) |
| a7 deco 31 | deco `forja_flint_knob` | -237.1, 640.3 (z -0.2 .. 0.2) | drawn -237.3 .. -236.9 x 640.1 .. 640.5, its solid -237.3 .. -235.6 x 639.2 .. 640.5 (1.29 m off) |
| a7 deco 32 | deco `forja_flint_knob` | -239.9, 644.8 (z -0.2 .. 0.2) | drawn -240.1 .. -239.7 x 644.6 .. 645.0, its solid -241.4 .. -238.4 x 643.3 .. 645.9 (1.32 m off) |
| a7 deco 33 | deco `forja_flint_knob` | -241.2, 645.7 (z -0.2 .. 0.2) | drawn -241.4 .. -241.0 x 645.5 .. 645.9, its solid -242.7 .. -239.7 x 644.6 .. 646.8 (1.29 m off) |
| a7 deco 34 | deco `forja_flint_knob` | -242.5, 646.6 (z -0.2 .. 0.2) | drawn -242.7 .. -242.3 x 646.4 .. 646.8, its solid -242.7 .. -241.0 x 645.5 .. 646.8 (1.29 m off) |
| a7 mover vulture1 | mover `vulture_flying` | -211.0, 592.2 (z -0.2 .. 0.4) | model -1.4 .. 1.4 x -0.5 .. 1.0 against its shapes -0.6 .. 0.6 x -0.5 .. 0.7 (0.89 m off) |
| a7 mover vulture2 | mover `vulture_flying` | -211.0, 592.2 (z -0.2 .. 0.4) | model -1.4 .. 1.4 x -0.5 .. 1.0 against its shapes -0.6 .. 0.6 x -0.5 .. 0.7 (0.89 m off) |
| a7 mover burro1 | mover `burro` | -247.6, 648.4 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x 0.0 .. 1.5 against its shapes -1.1 .. 0.7 x 0.0 .. 1.2 (0.30 m off) |
| a7 mover burro2 | mover `burro` | -233.3, 650.8 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x 0.0 .. 1.5 against its shapes -1.1 .. 0.7 x 0.0 .. 1.2 (0.30 m off) |
| a7 mover burro3 | mover `burro` | -223.3, 653.0 (z -0.3 .. 0.3) | model -0.9 .. 0.9 x 0.0 .. 1.5 against its shapes -1.1 .. 0.7 x 0.0 .. 1.2 (0.30 m off) |
| a7 mover vulture3 | mover `vulture_flying` | -203.2, 656.2 (z -0.2 .. 0.4) | model -1.4 .. 1.4 x -0.5 .. 1.0 against its shapes -0.6 .. 0.6 x -0.5 .. 0.7 (0.89 m off) |

## a8 El Teleférico

### ZFIGHT (2)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a8 deco 6 | deco `tele_face_b` with deco `tele_face_a` (a8 deco 5) | -263.9, 714.3 (z -1.2 .. 1.2) | front faces both at z 1.15, overlapping 0.39 m2 |
| a8 deco 73 | deco `tele_lattice_bay` with deco `oil_can` (a8 deco 77) | -228.4, 702.0 (z -2.8 .. -2.5) | undersides both at y 700.00, overlapping 0.03 m2 |

### DEPTH (16)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a8 deco 21 | deco `tele_cable_short` with deco `tele_lattice_bay` (a8 deco 72) | -228.4, 697.7 (z -2.1 .. -1.9) | 0.43 m apart in depth, overlapping on screen |
| a8 deco 24 | deco `tele_cable_short` with deco `tele_belt` (a8 deco 35) | -231.4, 699.9 (z -2.1 .. -1.9) | 0.50 m apart in depth, overlapping on screen |
| a8 deco 36 | deco `tele_guide_wheel` with deco `tele_end_frame` (a8 deco 15) | -233.0, 688.6 (z -2.4 .. -2.2) | 0.14 m apart in depth, overlapping on screen |
| a8 deco 63 | deco `pennant_line` with deco `tele_lattice_bay` (a8 deco 40) | -239.2, 703.8 (z -2.3 .. -2.3) | 0.19 m apart in depth, overlapping on screen |
| a8 deco 116 | deco `tele_cable_short` with deco `tele_lattice_bay` (a8 deco 108) | -210.4, 699.1 (z -2.1 .. -1.9) | 0.43 m apart in depth, overlapping on screen |
| a8 deco 119 | deco `tele_cable_short` with deco `tele_belt_crossed` (a8 deco 129) | -213.4, 701.3 (z -2.1 .. -1.9) | 0.27 m apart in depth, overlapping on screen |
| a8 deco 135 | deco `tele_cable_snapped` with deco `tele_span_arm` (a8 deco 134) | -207.1, 710.3 (z -2.2 .. -2.0) | 0.15 m apart in depth, overlapping on screen |
| a8 deco 152 | deco `tele_landing` with deco `tele_lattice_bay` (a8 deco 145) | -193.3, 702.9 (z -1.8 .. 1.2) | 0.71 m apart in depth, overlapping on screen |
| a8 deco 153 | deco `oil_can` with deco `tele_lattice_bay` (a8 deco 145) | -191.6, 703.2 (z -1.5 .. -1.3) | 0.95 m apart in depth, overlapping on screen |
| a8 deco 154 | deco `tele_grease_pot` with deco `tele_lattice_bay` (a8 deco 145) | -192.2, 703.2 (z -1.7 .. -1.3) | 0.85 m apart in depth, overlapping on screen |
| a8 deco 160 | deco `tele_belt` with deco `tele_cable` (a8 deco 205) | -192.5, 725.9 (z -2.5 .. -2.4) | 0.36 m apart in depth, overlapping on screen |
| a8 deco 202 | deco `tele_cable_short` with deco `streamer_pole` (a8 deco 201) | -165.2, 728.1 (z -2.1 .. -1.9) | 0.36 m apart in depth, overlapping on screen |
| a8 deco 205 | deco `tele_cable` with deco `tele_belt` (a8 deco 160) | -188.5, 723.9 (z -2.1 .. -1.9) | 0.36 m apart in depth, overlapping on screen |
| a8 deco 222 | deco `tele_cable` with deco `tele_lattice_bay` (a8 deco 211) | -197.1, 725.5 (z -2.1 .. -1.9) | 0.44 m apart in depth, overlapping on screen |
| a8 deco 223 | deco `tele_cable` with deco `tele_lattice_bay` (a8 deco 213) | -197.1, 734.6 (z -2.1 .. -1.9) | 0.44 m apart in depth, overlapping on screen |
| a8 deco 224 | deco `tele_cable` with deco `tele_lattice_bay` (a8 deco 216) | -197.1, 743.8 (z -2.1 .. -1.9) | 0.44 m apart in depth, overlapping on screen |

### SKIN (13)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a8 deco 5 | deco `tele_face_a` | -257.7, 694.0 (z -1.2 .. 1.2) | drawn -264.3 .. -251.0 x 684.0 .. 704.0, its solid -264.3 .. -251.0 x 681.8 .. 704.0 (2.20 m off) |
| a8 deco 11 | deco `tele_gangway` | -238.0, 688.9 (z -1.2 .. 1.2) | drawn -240.0 .. -236.0 x 688.0 .. 689.9, its solid -240.0 .. -236.7 x 688.0 .. 689.9 (0.70 m off) |
| a8 deco 12 | deco `tele_roof_low` | -244.3, 693.4 (z -5.5 .. 1.2) | drawn -251.0 .. -237.6 x 692.5 .. 694.3, its solid -251.0 .. -237.6 x 692.5 .. 692.8 (1.50 m off) |
| a8 deco 186 | deco `tele_chalk_block` | -175.8, 713.7 (z -1.2 .. 1.2) | drawn -176.1 .. -175.6 x 713.5 .. 713.9, its solid -176.3 .. -175.7 x 713.5 .. 715.1 (1.27 m off) |
| a8 deco 187 | deco `tele_chalk_block` | -176.2, 715.0 (z -1.2 .. 1.2) | drawn -176.4 .. -175.9 x 714.8 .. 715.2, its solid -176.3 .. -175.7 x 713.5 .. 715.1 (1.27 m off) |
| a8 deco 194 | deco `tele_chalk_block` | -167.5, 723.5 (z -1.2 .. 1.2) | drawn -167.7 .. -167.3 x 723.3 .. 723.7, its solid -167.7 .. -166.1 x 723.3 .. 724.8 (1.28 m off) |
| a8 deco 195 | deco `tele_chalk_block` | -166.2, 724.6 (z -1.2 .. 1.2) | drawn -166.4 .. -166.0 x 724.4 .. 724.8, its solid -167.7 .. -166.1 x 723.3 .. 724.8 (1.28 m off) |
| a8 deco 333 | deco `tele_roof_high` | -274.7, 791.4 (z -5.5 .. 1.2) | drawn -281.4 .. -268.0 x 790.5 .. 792.3, its solid -281.4 .. -268.0 x 790.5 .. 791.0 (1.35 m off) |
| a8 mover chair1 | mover `chair_tele` | -188.5, 714.9 (z -2.1 .. 0.4) | model -0.6 .. 0.6 x -3.3 .. 0.1 against its shapes -0.6 .. 0.6 x -3.3 .. -3.1 (3.19 m off) |
| a8 mover chair2 | mover `chair_tele` | -184.6, 712.3 (z -2.1 .. 0.4) | model -0.6 .. 0.6 x -3.3 .. 0.1 against its shapes -0.6 .. 0.6 x -3.3 .. -3.1 (3.19 m off) |
| a8 mover chair3 | mover `chair_tele` | -180.7, 709.7 (z -2.1 .. 0.4) | model -0.6 .. 0.6 x -3.3 .. 0.1 against its shapes -0.6 .. 0.6 x -3.3 .. -3.1 (3.19 m off) |
| a8 mover chair4 | mover `chair_tele` | -176.8, 707.1 (z -2.1 .. 0.4) | model -0.6 .. 0.6 x -3.3 .. 0.1 against its shapes -0.6 .. 0.6 x -3.3 .. -3.1 (3.19 m off) |
| a8 mover zip | mover `zip_trolley_tele` | -166.2, 727.8 (z -2.1 .. 0.1) | model -0.3 .. 0.3 x -1.0 .. 0.4 against its shapes -0.3 .. 0.3 x -1.0 .. 0.0 (0.38 m off) |

## a9 El Glaciar

### DEPTH (12)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a9 deco 5 | deco `icicle_row` with deco `glaciar_tunnel_back_wall` (a9 deco 3) | -275.4, 789.9 (z -1.7 .. -1.4) | 0.67 m apart in depth, overlapping on screen |
| a9 deco 6 | deco `streamer_pole` with solid `snow` (a9 solid 3) | -283.9, 787.5 (z -1.7 .. -1.5) | 0.32 m apart in depth, overlapping on screen |
| a9 deco 7 | deco `glaciar_lantern_hook` with deco `glaciar_tunnel_back_wall` (a9 deco 3) | -286.1, 789.8 (z -1.9 .. -0.7) | 0.51 m apart in depth, overlapping on screen |
| a9 deco 37 | deco `sign_pug_arrow_east` with deco `glaciar_crack_back_wall` (a9 deco 20) | -330.0, 799.3 (z -1.6 .. -1.4) | 0.87 m apart in depth, overlapping on screen |
| a9 deco 63 | deco `glaciar_lantern_hook` with deco `glaciar_cave_back_wall` (a9 deco 64) | -301.3, 807.8 (z -1.9 .. -0.7) | 0.54 m apart in depth, overlapping on screen |
| a9 deco 79 | deco `glaciar_lantern_hook` with deco `glaciar_balcony_back_wall` (a9 deco 67) | -328.6, 814.7 (z -1.9 .. -0.7) | 0.53 m apart in depth, overlapping on screen |
| a9 deco 84 | deco `glove_frozen` with deco `glaciar_cave_back_wall` (a9 deco 64) | -300.3, 804.1 (z -1.5 .. -1.4) | 0.89 m apart in depth, overlapping on screen |
| a9 deco 98 | deco `glaciar_pit_funnel` with deco `glaciar_pit_jam` (a9 deco 100) | -322.1, 821.2 (z -1.2 .. 1.2) | 0.20 m apart in depth, overlapping on screen |
| a9 deco 101 | deco `ice_axe` with deco `glaciar_upper_back_wall` (a9 deco 94) | -326.9, 832.3 (z -1.5 .. -1.5) | 0.88 m apart in depth, overlapping on screen |
| a9 deco 102 | deco `rope_coil_frozen` with deco `glaciar_upper_back_wall` (a9 deco 94) | -326.2, 832.1 (z -1.9 .. -1.3) | 0.54 m apart in depth, overlapping on screen |
| a9 deco 109 | deco `ice_axe` with deco `glaciar_cave_back_wall` (a9 deco 64) | -285.8, 830.5 (z -1.5 .. -1.5) | 0.89 m apart in depth, overlapping on screen |
| a9 deco 110 | deco `rope_coil_frozen` with deco `glaciar_cave_back_wall` (a9 deco 64) | -285.1, 830.3 (z -1.9 .. -1.3) | 0.55 m apart in depth, overlapping on screen |

### SKIN (45)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a9 deco 21 | deco `glaciar_knuckle` | -308.2, 787.5 (z -0.3 .. 0.3) | drawn -308.5 .. -307.8 x 787.3 .. 787.8, its solid -309.6 .. -307.8 x 787.3 .. 789.1 (1.34 m off) |
| a9 deco 22 | deco `glaciar_knuckle` | -309.2, 788.8 (z -0.3 .. 0.3) | drawn -309.6 .. -308.8 x 788.6 .. 789.1, its solid -309.6 .. -307.8 x 787.3 .. 789.1 (1.31 m off) |
| a9 deco 24 | deco `glaciar_knuckle` | -311.9, 790.3 (z -0.3 .. 0.3) | drawn -312.3 .. -311.5 x 790.1 .. 790.6, its solid -313.9 .. -311.5 x 790.1 .. 790.7 (1.67 m off) |
| a9 deco 25 | deco `glaciar_knuckle` | -313.6, 790.5 (z -0.3 .. 0.3) | drawn -313.9 .. -313.2 x 790.2 .. 790.7, its solid -315.0 .. -311.5 x 790.1 .. 792.1 (1.68 m off) |
| a9 deco 26 | deco `glaciar_knuckle` | -314.6, 791.8 (z -0.3 .. 0.3) | drawn -315.0 .. -314.2 x 791.5 .. 792.1, its solid -315.0 .. -313.2 x 790.2 .. 792.1 (1.31 m off) |
| a9 deco 28 | deco `glaciar_knuckle` | -317.3, 793.3 (z -0.3 .. 0.3) | drawn -317.7 .. -317.0 x 793.0 .. 793.6, its solid -319.4 .. -317.0 x 793.0 .. 793.7 (1.67 m off) |
| a9 deco 29 | deco `glaciar_knuckle` | -319.0, 793.5 (z -0.3 .. 0.3) | drawn -319.4 .. -318.6 x 793.2 .. 793.7, its solid -320.4 .. -317.0 x 793.0 .. 795.0 (1.68 m off) |
| a9 deco 30 | deco `glaciar_knuckle` | -320.0, 794.8 (z -0.3 .. 0.3) | drawn -320.4 .. -319.7 x 794.5 .. 795.0, its solid -322.1 .. -318.6 x 793.2 .. 795.2 (1.67 m off) |
| a9 deco 31 | deco `glaciar_knuckle` | -321.7, 794.9 (z -0.3 .. 0.3) | drawn -322.1 .. -321.3 x 794.7 .. 795.2, its solid -322.1 .. -319.7 x 794.5 .. 795.2 (1.68 m off) |
| a9 deco 33 | deco `glaciar_knuckle` | -324.4, 796.4 (z -0.3 .. 0.3) | drawn -324.8 .. -324.0 x 796.2 .. 796.7, its solid -325.8 .. -324.0 x 796.2 .. 798.0 (1.34 m off) |
| a9 deco 34 | deco `glaciar_knuckle` | -325.4, 797.7 (z -0.3 .. 0.3) | drawn -325.8 .. -325.1 x 797.5 .. 798.0, its solid -327.5 .. -324.0 x 796.2 .. 798.2 (1.67 m off) |
| a9 deco 35 | deco `glaciar_knuckle` | -327.1, 797.9 (z -0.3 .. 0.3) | drawn -327.5 .. -326.8 x 797.7 .. 798.2, its solid -327.5 .. -325.1 x 797.5 .. 798.2 (1.68 m off) |
| a9 deco 51 | deco `glaciar_snow_bridge` | -317.2, 803.8 (z -2.4 .. 1.2) | drawn -317.8 .. -316.7 x 803.5 .. 804.0, its solid -317.8 .. -315.6 x 803.4 .. 804.0 (1.14 m off) |
| a9 deco 52 | deco `glaciar_snow_bridge` | -316.1, 803.6 (z -2.4 .. 1.2) | drawn -316.6 .. -315.6 x 803.4 .. 803.8, its solid -317.8 .. -314.4 x 803.4 .. 804.0 (1.14 m off) |
| a9 deco 53 | deco `glaciar_snow_bridge` | -315.0, 803.8 (z -2.4 .. 1.2) | drawn -315.5 .. -314.4 x 803.5 .. 804.0, its solid -316.6 .. -314.4 x 803.4 .. 804.0 (1.14 m off) |
| a9 deco 54 | deco `glaciar_snow_bridge` | -312.8, 803.8 (z -2.4 .. 1.2) | drawn -313.3 .. -312.2 x 803.5 .. 804.0, its solid -313.3 .. -311.1 x 803.4 .. 804.0 (1.14 m off) |
| a9 deco 55 | deco `glaciar_snow_bridge` | -311.6, 803.6 (z -2.4 .. 1.2) | drawn -312.1 .. -311.1 x 803.4 .. 803.8, its solid -313.3 .. -309.9 x 803.4 .. 804.0 (1.14 m off) |
| a9 deco 56 | deco `glaciar_snow_bridge` | -310.5, 803.8 (z -2.4 .. 1.2) | drawn -311.0 .. -309.9 x 803.5 .. 804.0, its solid -312.1 .. -309.9 x 803.4 .. 804.0 (1.14 m off) |
| a9 deco 57 | deco `glaciar_snow_bridge` | -308.2, 803.8 (z -2.4 .. 1.2) | drawn -308.8 .. -307.7 x 803.5 .. 804.0, its solid -308.8 .. -306.6 x 803.4 .. 804.0 (1.14 m off) |
| a9 deco 58 | deco `glaciar_snow_bridge` | -307.1, 803.6 (z -2.4 .. 1.2) | drawn -307.6 .. -306.6 x 803.4 .. 803.8, its solid -308.8 .. -305.4 x 803.4 .. 804.0 (1.14 m off) |
| a9 deco 59 | deco `glaciar_snow_bridge` | -306.0, 803.8 (z -2.4 .. 1.2) | drawn -306.5 .. -305.4 x 803.5 .. 804.0, its solid -307.6 .. -305.4 x 803.4 .. 804.0 (1.14 m off) |
| a9 deco 74 | deco `glaciar_knuckle_short` | -328.7, 816.9 (z -0.3 .. 0.3) | drawn -329.0 .. -328.4 x 816.7 .. 817.1, its solid -330.2 .. -328.4 x 816.7 .. 818.4 (1.31 m off) |
| a9 deco 75 | deco `glaciar_knuckle_short` | -329.9, 818.2 (z -0.3 .. 0.3) | drawn -330.2 .. -329.6 x 818.0 .. 818.4, its solid -330.2 .. -328.4 x 816.7 .. 818.4 (1.29 m off) |
| a9 deco 126 | deco `glaciar_nub` | -282.2, 843.8 (z -0.3 .. 0.3) | drawn -282.5 .. -282.0 x 843.6 .. 844.0, its solid -282.5 .. -282.0 x 843.6 .. 845.4 (1.40 m off) |
| a9 deco 127 | deco `glaciar_nub` | -282.2, 845.2 (z -0.3 .. 0.3) | drawn -282.5 .. -282.0 x 845.0 .. 845.4, its solid -282.5 .. -282.0 x 843.6 .. 845.4 (1.40 m off) |
| a9 deco 133 | deco `glaciar_nub` | -280.7, 849.9 (z -0.3 .. 0.3) | drawn -280.9 .. -280.5 x 849.6 .. 850.1, its solid -280.9 .. -279.4 x 849.6 .. 850.2 (1.10 m off) |
| a9 deco 134 | deco `glaciar_nub` | -279.6, 850.0 (z -0.3 .. 0.3) | drawn -279.8 .. -279.4 x 849.7 .. 850.2, its solid -280.9 .. -278.4 x 849.6 .. 850.6 (1.10 m off) |
| a9 deco 135 | deco `glaciar_nub` | -278.6, 850.4 (z -0.3 .. 0.3) | drawn -278.8 .. -278.4 x 850.2 .. 850.6, its solid -279.8 .. -278.4 x 849.7 .. 850.6 (0.98 m off) |
| a9 deco 158 | deco `glaciar_nub` | -295.2, 871.5 (z -0.3 .. 0.3) | drawn -295.4 .. -295.0 x 871.2 .. 871.8, its solid -296.4 .. -295.0 x 871.2 .. 872.9 (1.10 m off) |
| a9 deco 159 | deco `glaciar_nub` | -296.2, 872.6 (z -0.3 .. 0.3) | drawn -296.4 .. -296.0 x 872.4 .. 872.9, its solid -296.4 .. -295.0 x 871.2 .. 872.9 (1.10 m off) |
| a9 deco 166 | deco `glaciar_nub` | -296.2, 878.6 (z -0.3 .. 0.3) | drawn -296.4 .. -296.0 x 878.4 .. 878.8, its solid -296.4 .. -296.0 x 878.4 .. 880.1 (1.30 m off) |
| a9 deco 167 | deco `glaciar_nub` | -296.2, 879.9 (z -0.3 .. 0.3) | drawn -296.4 .. -296.0 x 879.7 .. 880.1, its solid -296.4 .. -296.0 x 878.4 .. 880.1 (1.30 m off) |
| a9 deco 119 | deco `glaciar_plate` | -279.9, 835.0 (z -0.2 .. 0.2) | drawn -280.3 .. -279.5 x 834.7 .. 835.3, its solid -281.6 .. -279.5 x 834.7 .. 836.2 (1.29 m off) |
| a9 deco 120 | deco `glaciar_plate` | -281.2, 835.9 (z -0.2 .. 0.2) | drawn -281.6 .. -280.8 x 835.6 .. 836.2, its solid -282.6 .. -279.5 x 834.7 .. 836.9 (1.29 m off) |
| a9 deco 121 | deco `glaciar_plate` | -282.2, 836.6 (z -0.2 .. 0.2) | drawn -282.6 .. -281.8 x 836.3 .. 836.9, its solid -282.6 .. -280.8 x 835.6 .. 836.9 (0.99 m off) |
| a9 deco 136 | deco `glaciar_plate` | -279.6, 851.6 (z -0.2 .. 0.2) | drawn -279.9 .. -279.2 x 851.2 .. 851.9, its solid -280.6 .. -279.2 x 851.2 .. 852.8 (0.92 m off) |
| a9 deco 137 | deco `glaciar_plate` | -280.3, 852.5 (z -0.2 .. 0.2) | drawn -280.6 .. -280.0 x 852.1 .. 852.8, its solid -280.6 .. -279.2 x 851.2 .. 852.8 (0.92 m off) |
| a9 deco 138 | deco `glaciar_plate` | -281.0, 854.4 (z -0.2 .. 0.2) | drawn -281.3 .. -280.6 x 854.1 .. 854.7, its solid -282.5 .. -280.6 x 854.1 .. 855.6 (1.17 m off) |
| a9 deco 139 | deco `glaciar_plate` | -282.1, 855.3 (z -0.2 .. 0.2) | drawn -282.5 .. -281.8 x 855.0 .. 855.6, its solid -283.6 .. -280.6 x 854.1 .. 856.4 (1.17 m off) |
| a9 deco 140 | deco `glaciar_plate` | -283.3, 856.1 (z -0.2 .. 0.2) | drawn -283.7 .. -282.9 x 855.8 .. 856.4, its solid -283.6 .. -281.8 x 855.0 .. 856.4 (1.16 m off) |
| a9 deco 141 | deco `glaciar_plate` | -284.1, 858.1 (z -0.2 .. 0.2) | drawn -284.4 .. -283.7 x 857.8 .. 858.4, its solid -285.6 .. -283.7 x 857.8 .. 859.3 (1.17 m off) |
| a9 deco 142 | deco `glaciar_plate` | -285.2, 859.0 (z -0.2 .. 0.2) | drawn -285.6 .. -284.9 x 858.6 .. 859.3, its solid -286.7 .. -283.7 x 857.8 .. 860.1 (1.17 m off) |
| a9 deco 143 | deco `glaciar_plate` | -286.4, 859.8 (z -0.2 .. 0.2) | drawn -286.7 .. -286.0 x 859.5 .. 860.1, its solid -286.7 .. -284.9 x 858.6 .. 860.1 (1.16 m off) |
| a9 deco 130 | deco `glaciar_long_stone` | -281.7, 854.6 (z -1.2 .. 1.1) | drawn -283.5 .. -279.8 x 853.1 .. 856.2, its solid -286.6 .. -279.8 x 853.1 .. 859.8 (3.68 m off) |
| a9 deco 131 | deco `glaciar_long_stone` | -284.7, 858.3 (z -1.2 .. 1.1) | drawn -286.6 .. -282.9 x 856.7 .. 859.8, its solid -286.6 .. -279.8 x 853.1 .. 859.8 (3.68 m off) |

## a10 La Cresta de la Tormenta

### ZFIGHT (3)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a10 deco 11 | deco `tormenta_cabin` with deco `tormenta_cabin_bunk` (a10 deco 19) | -305.3, 887.4 (z -3.4 .. -1.2) | undersides both at y 886.00, overlapping 0.04 m2 |
| a10 deco 11 | deco `tormenta_cabin` with deco `tormenta_cabin_table` (a10 deco 15) | -305.3, 887.4 (z -3.4 .. -1.2) | undersides both at y 886.00, overlapping 0.03 m2 |
| a10 deco 49 | deco `tormenta_vane_shoe` with deco `vane_mast` (a10 deco 50) | -302.8, 913.7 (z -2.9 .. -2.2) | undersides both at y 913.50, overlapping 0.25 m2 |

### DEPTH (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a10 deco 70 | deco `tormenta_nest_stage` with deco `tormenta_mast_timber` (a10 deco 53) | -310.0, 925.1 (z -2.5 .. -1.2) | 0.05 m apart in depth, overlapping on screen |

### SKIN (22)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a10 deco 23 | deco `tormenta_quartz_knob` | -295.6, 893.2 (z -0.3 .. 0.3) | drawn -295.8 .. -295.3 x 893.0 .. 893.4, its solid -297.1 .. -295.3 x 893.0 .. 894.6 (1.30 m off) |
| a10 deco 24 | deco `tormenta_quartz_knob` | -296.9, 894.4 (z -0.3 .. 0.3) | drawn -297.1 .. -296.6 x 894.2 .. 894.6, its solid -297.1 .. -295.3 x 893.0 .. 895.8 (1.30 m off) |
| a10 deco 25 | deco `tormenta_quartz_knob` | -295.6, 895.6 (z -0.3 .. 0.3) | drawn -295.8 .. -295.3 x 895.4 .. 895.8, its solid -297.1 .. -295.3 x 894.2 .. 897.0 (1.30 m off) |
| a10 deco 26 | deco `tormenta_quartz_knob` | -296.9, 896.8 (z -0.3 .. 0.3) | drawn -297.1 .. -296.6 x 896.6 .. 897.0, its solid -297.1 .. -295.3 x 895.4 .. 898.2 (1.30 m off) |
| a10 deco 27 | deco `tormenta_quartz_knob` | -295.6, 898.0 (z -0.3 .. 0.3) | drawn -295.8 .. -295.3 x 897.8 .. 898.2, its solid -297.1 .. -295.3 x 896.6 .. 899.4 (1.30 m off) |
| a10 deco 28 | deco `tormenta_quartz_knob` | -296.9, 899.2 (z -0.3 .. 0.3) | drawn -297.1 .. -296.6 x 899.0 .. 899.4, its solid -297.1 .. -295.3 x 897.8 .. 900.6 (1.30 m off) |
| a10 deco 29 | deco `tormenta_quartz_knob` | -295.6, 900.4 (z -0.3 .. 0.3) | drawn -295.8 .. -295.3 x 900.2 .. 900.6, its solid -297.1 .. -295.3 x 899.0 .. 901.8 (1.35 m off) |
| a10 deco 30 | deco `tormenta_quartz_knob` | -296.9, 901.5 (z -0.3 .. 0.3) | drawn -297.1 .. -296.7 x 901.3 .. 901.8, its solid -297.1 .. -295.3 x 900.2 .. 901.8 (1.35 m off) |
| a10 deco 83 | deco `tormenta_quartz_knob` | -287.6, 941.6 (z -0.3 .. 0.3) | drawn -287.9 .. -287.4 x 941.4 .. 941.8, its solid -287.9 .. -287.4 x 941.4 .. 942.9 (1.10 m off) |
| a10 deco 84 | deco `tormenta_quartz_knob` | -287.6, 942.7 (z -0.3 .. 0.3) | drawn -287.9 .. -287.4 x 942.5 .. 942.9, its solid -287.9 .. -287.4 x 941.4 .. 942.9 (1.10 m off) |
| a10 deco 111 | deco `tormenta_quartz_knob` | -325.6, 947.0 (z -0.4 .. 0.4) | drawn -325.8 .. -325.4 x 946.7 .. 947.3, its solid -325.8 .. -324.4 x 946.7 .. 948.3 (1.00 m off) |
| a10 deco 112 | deco `tormenta_quartz_knob` | -324.6, 948.0 (z -0.4 .. 0.4) | drawn -324.8 .. -324.4 x 947.7 .. 948.3, its solid -325.8 .. -323.4 x 946.7 .. 949.3 (1.00 m off) |
| a10 deco 113 | deco `tormenta_quartz_knob` | -323.6, 949.0 (z -0.4 .. 0.4) | drawn -323.8 .. -323.4 x 948.7 .. 949.3, its solid -324.8 .. -323.4 x 947.7 .. 949.3 (1.00 m off) |
| a10 deco 114 | deco `tormenta_quartz_knob` | -323.9, 950.6 (z -0.4 .. 0.4) | drawn -324.1 .. -323.7 x 950.3 .. 950.9, its solid -324.1 .. -322.7 x 950.3 .. 951.9 (1.00 m off) |
| a10 deco 115 | deco `tormenta_quartz_knob` | -322.9, 951.6 (z -0.4 .. 0.4) | drawn -323.1 .. -322.7 x 951.3 .. 951.9, its solid -324.1 .. -322.7 x 950.3 .. 951.9 (1.00 m off) |
| a10 deco 55 | deco `tormenta_mast_rung` | -310.0, 915.5 (z -0.2 .. 0.2) | drawn -310.8 .. -309.2 x 915.4 .. 915.6, its solid -310.8 .. -309.2 x 915.4 .. 916.7 (1.10 m off) |
| a10 deco 56 | deco `tormenta_mast_rung` | -310.0, 916.6 (z -0.2 .. 0.2) | drawn -310.8 .. -309.2 x 916.5 .. 916.7, its solid -310.8 .. -309.2 x 915.4 .. 916.7 (1.11 m off) |
| a10 deco 58 | deco `tormenta_mast_rung` | -310.0, 919.5 (z -0.2 .. 0.2) | drawn -310.8 .. -309.2 x 919.4 .. 919.6, its solid -310.8 .. -309.2 x 919.4 .. 920.7 (1.10 m off) |
| a10 deco 59 | deco `tormenta_mast_rung` | -310.0, 920.6 (z -0.2 .. 0.2) | drawn -310.8 .. -309.2 x 920.5 .. 920.7, its solid -310.8 .. -309.2 x 919.4 .. 920.7 (1.11 m off) |
| a10 deco 61 | deco `tormenta_mast_rung` | -310.0, 923.5 (z -0.2 .. 0.2) | drawn -310.8 .. -309.2 x 923.4 .. 923.6, its solid -310.8 .. -309.2 x 923.4 .. 924.7 (1.10 m off) |
| a10 deco 62 | deco `tormenta_mast_rung` | -310.0, 924.6 (z -0.2 .. 0.2) | drawn -310.8 .. -309.2 x 924.5 .. 924.7, its solid -310.8 .. -309.2 x 923.4 .. 924.7 (1.11 m off) |
| a10 deco 3 | deco `tormenta_ridge_mass` | -337.0, 921.0 (z -3.0 .. 0.6) | drawn -362.0 .. -312.0 x 880.0 .. 962.0, its solid -362.0 .. -314.0 x 880.0 .. 962.0 (2.00 m off) |

### STANDIN (1)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a10 deco 8 | deco `tormenta_porch` | -307.0, 885.3 (z -4.5 .. 0.0) | DRAWN, NOT SOLID: a skin with no solid of it under it (it looks like something to hold) |

## a11 La Cumbre

### CARD (15)

| Where | Pieces | Position | Why |
|---|---|---|---|
| a11 card 0 | card `#4A2E1C` | -402.5, 1021.4 (z -1.7 .. -1.7) | a flat card of one tone, 49 m2, at z -1.7 |
| a11 card 40 | card `#4A2E1C` | -399.5, 1021.4 (z -1.7 .. -1.7) | a flat card of one tone, 49 m2, at z -1.7 |
| a11 card 81 | card `#4A2E1C` | -396.5, 1021.4 (z -1.7 .. -1.7) | a flat card of one tone, 49 m2, at z -1.7 |
| a11 card 121 | card `#4A2E1C` | -393.5, 1021.4 (z -1.7 .. -1.7) | a flat card of one tone, 49 m2, at z -1.7 |
| a11 card 162 | card `#4A2E1C` | -390.5, 1021.4 (z -1.7 .. -1.7) | a flat card of one tone, 49 m2, at z -1.7 |
| a11 card 203 | card `#4A2E1C` | -387.5, 1021.4 (z -1.7 .. -1.7) | a flat card of one tone, 49 m2, at z -1.7 |
| a11 card 246 | card `#4A2E1C` | -384.5, 1021.4 (z -1.7 .. -1.7) | a flat card of one tone, 49 m2, at z -1.7 |
| a11 card 287 | card `#4A2E1C` | -381.5, 1021.4 (z -1.7 .. -1.7) | a flat card of one tone, 49 m2, at z -1.7 |
| a11 card 392 | card `#3A2A22` | -350.8, 967.0 (z -2.2 .. -2.2) | a flat card of one tone, 212 m2, at z -2.2 |
| a11 card 393 | card `#20160F` | -391.8, 1020.8 (z -2.2 .. -2.2) | a flat card of one tone, 625 m2, at z -2.2 |
| a11 card 394 | card `#2C2A30` | -461.0, 1012.2 (z -2.2 .. -2.2) | a flat card of one tone, 270 m2, at z -2.2 |
| a11 card 395 | card `#1B1719` | -346.2, 972.6 (z -2.5 .. -2.5) | a flat card of one tone, 315 m2, at z -2.5 |
| a11 card 396 | card `#1B1719` | -389.5, 1003.4 (z -2.5 .. -2.5) | a flat card of one tone, 214 m2, at z -2.5 |
| a11 card 397 | card `#1B1719` | -388.6, 1020.7 (z -2.5 .. -2.5) | a flat card of one tone, 606 m2, at z -2.5 |
| a11 card 398 | card `#1B1719` | -467.2, 1012.2 (z -2.5 .. -2.5) | a flat card of one tone, 320 m2, at z -2.5 |

