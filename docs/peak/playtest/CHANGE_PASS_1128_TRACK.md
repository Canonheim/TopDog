# The change pass's tracker (11-29)

The live state of the run of `CHANGE_PASS_1128.md`. Kept by the Second Director.

## THE CHANGE PASS IS DONE (12-01, morning)

Every scene of notes 149-221 is signed off at 9. The last two, in REVIEW_LOG's "change pass last" rows:
- **189 PASS 9.** What it took:
  - `jardin_pocket_wall` (83b6839d);
  - `jardin_under_floor_back`, carried east and risen (3278818c);
  - a4's banded 11-14 skins remade: `jardin_east_wall` (f4c99fe3), `jardin_roof_east` (cad93ae2), `jardin_roof_back_east` (63ed0e78);
  - El Tobogan's west wall in `tobogan_wall` (d85039d1, wired 07f5172d).
  Frames: `after\SHEET_189_186_final_1201.jpg` (70d889de).
- **186 PASS 9.** `gruta_well_wall_west` p3r5 (fea53a8c): both edges ragged; triangle budget 5,700.

Touches left (none holds a scene):
- the tube wall's straight edges at the upper east close;
- the pocket wall's busy facet lines;
- the cap bracket's pink gradient;
- 186's lilac lip along the crack at the close camera.

Still open: El Tobogan's other wall and the tube's segments above and below are banded at the ride cameras only, and through the tube's air at ride_350 st's body card shows. Both are outside the pass; they wait for Parker. The calls under "Open for Parker" below stand.

## The order of the day

1. Top Dog's grappling battery sweep ran first, on Parker's word (11-29: "Have it run first, then you go"). **It's done:** 25 batteries pass, and `--net` passes. `--wrestling` fails one check, the same as on the old grappling (37363e83). Top Dog committed 849dbe7b (climber.gd `_soft_space`), not pushed.
2. The machine is the run's. Every Godot run goes through the lock script (`CHANGE_PASS_1128_THREADS.md`).

## FULL SPEED AGAIN (11-29 evening: Parker, "ok computer is yours again, continue")

- The Director's hold is off. The five makers below were told GO, in order. CODE-THINGS' thread has ended: every note of its own is done.
- **Landed and wired (evening):**
  - 153 `mine_rubble_lip` r3 + `mine_rubble_lip_b` r4, 8.5 (506ed0fd). a1_dress: the porch's east length is _b, unflipped at 1.06, 1.5 cm down and back off A's planes (67e5666e; sweeps ZFIGHT 0, FLOAT 0).
  - 212 `templo_east_wall` r5 8.5 (2e1ba262): the stretch 439.9 .. 458 by the keeper's alcove is the temple's dark wet body. Placement unchanged.
  - a2 `aguas_east_far_wall` r2 8.5 (a404cb1c), placed (3a826d1a). a2's -8.8 dark card now runs down to 76 and east to -200, under its foot and past its end (sweeps ZFIGHT 0, FLOAT 0).
  - 189 `jardin_floor_garden` r2 8.5 (f6b2c166; three r2 touches fixed after the pass, not re-reviewed: the scene review gates it). a4: the corner ledge is at 318.02 (was 318.08: the climber stood 8 cm over the drawn top), and the pocket wall's skin is 4 cm down, under the floor's green (d45c0171; sweeps all 0).
- **186** `gruta_well_wall_west` p2: r2 scored 8. The Director accepted the narrower dark strip over y 241.5-254, where the lamp lights the side's front metre. If frames show it as the band again, the next step is the lamp's cull mask. r3 is building.
- **FRAMES** went out for 153, 212, the a2 wall (plus a1's last cam), 189 and 179's re-shoot. 186 goes once it lands. Then the scene review.
- PARTS.md lines are written for all of these, plus `fit_shroom_cap_a`.
- **186** `gruta_well_wall_west` p2r4 8.5 landed (08f8e626).
- **FRAMES evening round** (f1948df6, `after\SHEET_evening_1129.jpg`) found four things wrong. All four went to fixers:
  - 186's navy slab was the foreground crystal `gruta_dark_point_tall`, standing on nothing. It's removed (a9c00f31). That commit also fixes a false sweep hit: st's shared solids now count under an area's skin.
  - 212's balcony join at 439.9 shows as a hard line over a flat panel. Its maker is carrying the coursing down.
  - a1's last camera saw a flat dark panel under the a2 far wall, reading as a hole. Its maker is carrying the wall down to y 67.
  - 179's west ledge `gruta_floor_west` is the old 90-tri piece, reading as a flat black block. A new maker is remaking it.
- **Scene review r4 (11-29 evening):** 153 PASS 9, 212 PASS 9 (the three n212 views), a2 far east wall PASS 9, 179 PASS 9, 186 PASS 9 (the wall's strip). 189 got 8.5 AGAIN:
  - the floor face's dead-straight foot at 315.0, plus the straight west end, with the climber hanging there: back to the floor's maker, along with the underside's ruled flat tones;
  - the tan flat root arm at the corner: `jardin_root_arm` remake, a new maker.
  - Touches, not acted on: 153's red riveted plate in the porch rubble (n153_lips_wide), the gallery copy's straight bottom lines, 179's flat teal column at the frame's left edge, and 186's straight side edges and the black gap before the falls.
- **11-30, small hours:**
  - 212 `templo_east_wall` r6 8.5 (c4bc6361): the whole face, from its foot at 381.98 to the top, is now the temple's wet body (the 11-14 piece is gone). The early frames (81351bea, `after\SHEET_early_1130.jpg`) show the 439.9 join gone.
  - The early frames also found:
    - a near-black column at the hall's east end (x -312..-309, 414..443): st's well cards in front of the hall's far wall. Cut there (1bf13849).
    - `templo_hood` banded: an old 772-tri piece with pale runs. A maker is remaking it in the east wall's wet stone, which also covers the pale column seen above the banner beam from the entry.
  - The a2 far east wall was carried down to 67 (725c1040, r3 8.5) and rewired (04a72563; sweeps ZFIGHT 0, FLOAT 0, SEAM 0).
  - 186: with the crystal gone, the early frames show purple rock top to bottom (n186_*_r2).
  - Makers running: `gruta_floor_west` (179), `jardin_floor_garden` (189 again), `jardin_root_arm` (189), `templo_hood`. Then the next frames round and the scene review.
  - Landed since: `gruta_floor_west` r1 8.5 (ce69e1f6); `jardin_root_arm` r2 8.5 (facf6f0d). a4 drops the old `jardin_root_knee`, and the arm sits 9 cm back (bc754f78, sweeps all 0). `jardin_floor_garden` r4 8.5 (cf782636): a broken foot, a turned west end, a cool-dark underside.
  - FRAMES round three (0fe5bcd8, `after\SHEET_round3_1130.jpg`):
    - Fixed: a1 cam 13 and 2.1 (masonry to the foot), 179's hole (purple rock), 189's foot and root arm.
    - Still wrong, and new makers sent:
      - a 1.7 m dark strip at the hall's east end (parallax past the east wall's edge): `templo_hall_east_return`, a new return wall at x -309, z -1.25 .. -9.5;
      - the frog's room (default camera) sees a2's dam roof box, far-wall top and the salon back wall's end: `gruta_west_mass`, a new rock mass west of x -462;
      - 189's flat underside band behind the floor: `jardin_garden_back`'s underside, a maker.
  - Makers running: `templo_hood`, `jardin_garden_back`, `templo_hall_east_return`, `gruta_west_mass`. Then the last frames round and the final scene review.
- **11-30, morning:**
  - Landed and wired:
    - `jardin_garden_back` r? 8.5 (0cffc5e4).
    - `templo_hall_east_return` r2 8.5 (61d4e321), wired in a5_dress (db4da965; sweeps ZFIGHT 0, FLOAT 0, SEAM 0).
  - FRAMES (c6820c7b, `after\SHEET_hall_return_1130.jpg`): the hall's east end, the hood, the balcony join and the 5.7 views are fixed. The balcony notch is under a pixel.
  - Scene review r5:
    - **212 is 8.5 AGAIN:**
      - (1) A ruled vertical joint runs the hood's full height where `templo_hood` meets `templo_east_wall` at x -309. The hood maker is bonding it from its side.
      - (2) `templo_door_side` reads as a bright cream column at dock level (luma 155/210), the colour of held things. Its maker is re-toning it to the pier ladder (55-63, quoins 68).
      - Not scored, already in hand: the dock's near-black column (st's cards, 366..384). `templo_hall_east_return` is being carried down to 366, and the st cut goes to (-313, 366, -309, 453) in the same commit.
    - **189 is 8 AGAIN:**
      - (1) `jardin_pocket_wall` is a flat teal column with ruled edges. Remake it in the floor's earth and roots (new maker).
      - (2) The void under the floor east of x -212.2 shows st's flat card. A new `jardin_under_floor_back` fills it and laps `jardin_pocket_back_wall`'s straight east end.
      - (3) The floor's straight west end: back to the `jardin_floor_garden` maker.
      - The pale grey shape at the top of the corner and west-end frames is the held `jardin_root_arm` (solid x -214.65..-214.15, 318..321.8). It's pale because it's held (the house law), so it's left as it is.
  - New a6 makers are on hold until these land; three a6 makers are already running. Weekly use is at 46% (resets 12-01).
- **11-30, midday:**
  - 212's dock: `templo_hall_east_return` r3 8.5 (25f790ca), carried down to 365.5 behind `templo_door_side`. st's cards are cut with it to 366 (b9c8b5ff). Its dock frames come in the next a5 round.
  - 179: `gruta_west_mass` r4 8.5 (24d94e4c), wired (a788824d; `gruta_floor_west` moved 6 mm west).
    - FRAMES 6d8de695 (`after\SHEET_179_mass_1130.jpg`): the frog's room is FIXED (no dam roof box, far-wall top or salon end), the hole's teal column is gone, and the join and floor corner are clean.
    - Holders in a2 that the mass exposed:
      - `aguas_presa_lake` (an old, never-remade skin) is a flat slate field with soft bands at the lake-west camera, and inks a straight line at x -465 against the mass.
      - St's dark card shows through its air-pocket cut.
    - A maker is remaking it.
  - a6 (the art pass; see `docs\peak\quality\chimenea\W2_EARLY_SHEET.jpg`):
    - Landed and wired:
      - `forja_flue_far_wall` (b8eab780, 5cd9907e: its slit's sky card, the column card cut, the stair doors seated).
      - `forja_hall_wall_low` (9f8f7be8, 04064eb6: st's cards cut off its west end).
    - Early w2: the low wall and the flue wall read well.
      - The mouths' red stayed outside the recesses, so the lights moved inside them (z -4.1).
      - The coal's painted hot flecks read as paint: back to its maker, dark matte coal.
      - The slit's sky read as a flat saturated cut-out: a6's SKY is now a hazy pale #A6C8DA (a4cda873).
- **11-30, evening:**
  - Landed:
    - `aguas_presa_lake` (1ac0d277: wet dark slate in tilted slabs).
    - `jardin_under_floor_back` (8e9ebf2d, new; wired adbba606).
    - `jardin_floor_garden`'s west end (7bdd5f20).
    - `jardin_pocket_wall` r5 8.5 (83b6839d: real earth and roots, every side turned back through the play plane; no wiring).
  - FRAMES 36b1251e (`after\SHEET_189_a2_1130.jpg`):
    - The lake's rectangle is gone.
    - The pocket's hinge lines are 37-84 rows (r7: 372/342).
    - The level line and the teal panel are gone.
    - The root arch enters the wall.
  - **The final scene review:**
    - **212 r6: PASS 9.** The corbel is pale by law (held). Touches: the pale chip at x -310..-309, y 361.7..362.3 overhangs the sill's solid; the corbel's top has no cap.
    - **179 + the a2 lake: PASS 9.** Touches: one straight seam in n179_floor_corner; the lake's water reads as a glass tank, which is the game's water look.
    - **a1 cam 13 + 2.1: PASS 9.**
    - **189: 8.5 AGAIN (one holder).** Real cameras see past the bank's east end at -190 to st's flat shell card (held zoom in the pocket reaches about -181, on the east garden floor about -171). `jardin_under_floor_back`'s maker is carrying it east to about -170 and up under `jardin_east_wall`'s foot. Touch: `jardin_garden_back`'s west end face, a flat band seen only with the climber west of -218.5.
    - **186: 8.5 AGAIN (one holder).** With the crystal gone, `gruta_well_wall_west`'s west edge is a full-height ruled ink line at R8's east end, and its east edge is a second one before the falls. Its maker is ragging both.
  - a6 landed: `forja_great_mask` r3 8.5 (e3c99331; its depth 0.6 -> 2.31 wired 637403e9).
  - a6 makers running: `forja_hammer_pier`, `forja_furnace`, `forja_mask_tongue` (to meet the mask's cast tongue).
  - Weekly 67%.
- **11-30, late:**
  - Landed:
    - 189 `jardin_under_floor_back`, carried east to -165.7 (00f27c59) and then risen east of the east wall to 362.6 (3278818c, wired e12c773c).
    - 186 `gruta_well_wall_west` p3r5 8.5 (fea53a8c, both edges ragged; triangle budget 5,700).
    - a3 `gruta_west_mass` moved 1.5 cm forward (fc93ce57: a 0.06 m² seam with the a2 lake).
  - FRAMES ab8fc46a (`after\SHEET_189_186_close_1130.jpg`):
    - **186 fixed by the numbers:** the old west line is 26 rows (363 before), the east edge 33/20 (367/190), the outer edge 44 (343), and there is no zipper.
    - **189:** no flat st card is left east of the wall or past the bank (0.00-0.03%). New holder: the El Tobogan tube's west wall (st solids 91 and 92, x -182.5..-173.5, y 279.7..379.9). The fitted kit draws it as one banded column, seen from the east garden's held zoom and the upper east. A maker is making `tobogan_wall`, one skin for both.
  - Then a last frames round (189's east views) and the scene review for 189 and 186.
  - a6:
    - Landed and wired: `forja_furnace` r2 8.5 (8c908311; the scorch card is cut and the rake re-seated, 4188b865), `forja_hammer_pier` r3 8.5 (15d1401a), `forja_mask_tongue` r2 8.5 (9af375f0), and `forja_hall_wall_low` re-landed (5e9dccc6, the soot under the pier's brackets).
    - w3 frames (fea1376e, `docs\peak\quality\chimenea\W3_SHEET.jpg`): the burnt line, the mask, the tongue joint, the anvils and the pier foot all read.
    - The furnace's mouth read cold, so its light moved in to z -2.3 (fbb0a341).
    - L5's dot row stays for the held-ledge maker.
  - Weekly 76%. No new makers until the weekly reset (12-01 23:59 UTC), so Parker keeps headroom.

## (was) STOPPED (11-29 17:18: Parker, "ok pause I need my computer")

- The Director holds the Godot lock (owner `director-hold`). Godot and Blender are swept: none running. Every maker has been told STOP.
- **To redo on resume, in this order:**
  - `templo_east_wall` (the pale band at y 440-458): r4 built. Review it, land, sync, commit.
  - `jardin_floor_garden` (189's west end): r0 built. The last design run failed with "outline touches itself" on mass8_1_0; it needs a prism() retry fix, then round r1, then the reviewer loop.
  - `gruta_well_wall_west` (186, the paint-only restart): p2r1 scored 8. The Director chose option A (one chamfer at about 40°, lamp-safe side paint), not built yet.
  - `mine_rubble_lip` + `mine_rubble_lip_b` (153): A is landed (not synced); B passed r4, built, not landed. On resume the maker lands B, syncs and commits both. Then the Director rewires a1_dress line 677 to `mine_rubble_lip_b` at (-216.95, 54.4), scale 1.06, UNFLIPPED (the position its review passed at).
  - `aguas_east_far_wall` (new, past a2's x -223): built (11,987 tris), not reviewed. On resume: re-run the z-fight check that was killed mid-run, the bench, round.sh r1, peak_views, the sheet, then reviewer r1. The deco is wired (8bf382b4).
  - Then FRAMES for all of the above, then the scene review.
- **Known, left:** the dev warp to 5.7 (F4 `[` `]`) stands the climber in the chain, which heaps. A real player never lands there.
- **Kept at 0.7:** the keeper's doorway (d76edf1e); going back to 0.9 would need an alcove opening or a shallower arch model.

## (was) FULL SPEED AGAIN (11-29 afternoon: Parker, "ok computer is yours again, continue")

- The Director's hold is off. Resumed in order: the two land.sh reruns, the a2 drips maker's lands and the reach roof, then FRAMES round two (import first), then the scene review.

## (was) STOPPED (11-29: Parker, "pause everything", he needs the machine)

- The Director holds the Godot lock. Every Godot and Blender process has been killed, and all agents are told to start none.
- **To redo on resume:**
  - land.sh for `aguas_crystal_point` (normals a1-a3; the other 21 are landed);
  - land.sh for `aguas_tread_end`, `_b`, `_c` (the stair's r15 passed; the flights and the root are landed in Top Dog Kit, not synced);
  - the FRAMES round two (nothing shot yet; start with the import);
  - the a2 drips maker: the drips set and the mill core passed at r2 8.5 and are built; land.sh for `aguas_mill_core`, `aguas_desague_mass`, `aguas_borde_pier` and `aguas_launch_ledge`; then build, review and land `aguas_reach_roof` (budget 16000).

## (was) FULL SPEED AGAIN (11-29: Parker, "ok im done playing, take the frames")

- FRAMES round two: a1 and a3 in full, plus the AGAIN notes in a2, a4 and a5 re-shot after round two.

## (was) RESUMED LIGHTLY (11-29: Parker, "work on what you can while i play")

- Python edits, Blender lands one at a time, and headless Godot through the lock only. No windowed runs (no frames) until he's done.

## (was) PAUSED (11-29)

- **The pause:** Parker is hosting an online test with Dan, so every Godot and Blender run is on hold. The Director holds the Godot lock (`godot_change_pass.lock`, owner `director-hold`).
- **Before:** the agents were cut off on the monthly spend limit and resumed. Round two (the scene review's holders) is part-way through.
- **To resume:** remove the lock, then resume each thread and maker.
- **The grapple removal is done (merge aadda1f8, Top Dog):** local main has GitHub's removal plus the whole pass. `--peakrules`, `--peakride` and `--peakrope` pass and the torn probe passes; peak_things_probe timed out at 420 s with Parker's game open (every line it printed passed). Dan has since pushed 0.3.159 (GitHub main 90b6da71, not merged here), so **the pass's build must be 0.3.160 or later**, made after merging origin/main.
- **(Done) Was on hold (Top Dog, Parker's call):** the grappling's soft bodies (62c02195 + 849dbe7b) are coming out of main for Dan's version; the ropes stay. Until Top Dog says "done", no thread edits climber/climber.gd, data/feel.gd, game/game.gd, tests/battery.gd or docs/BOOK.md. Top Dog was told what of the pass sits in those files: 219's guard, 177's battery stance, and the peakrules guard block.

## Threads

| Thread | Notes | State |
|---|---|---|
| CODE-THINGS | **DONE:** 8f9a0535, 429cc668, 62e82c30, 4b56678e, 0ea05b20 (every note) | done: 88b7d281 checks the frog and bug against the real models (all PASS). Camera faults left: a5 cam 15 (COURSE-a5) and a11 cams 7, 9, 11, 12 (the sweep thread) |
| CODE-ZONES | **DONE:** cc61835c, 44191a3f, 28bd930c, 68c307a0, 6eb1eaa0, 5f63f751, 75154ddb, 33423fc8, 42cd22cc, 3f3973ab, 516a2128, 4e66bde1. Lint 394/0; `--peakrules` 9, `--peak` 22, `--peakrope` 8 and `--peakride` 10 all PASS. The gurgle and the rush reuse existing sounds pitched low | done |
| COURSE-a1 | **DONE: 968f3b42, f7505169, 366634dc.** Notes 150, 152 to 161 and the sweeps (ZFIGHT 0, FLOAT 0, SEAM 0, leak 0, lint 394/0) | done |
| COURSE-a2 | **011b166e**: 162, 163, 166 (the lip), 167, 167b, 168, 169, 171, 172, 173, 174 and the sweeps (ZFIGHT 0, SEAM 0, FLOAT 0, leak 0, lint 393/0). The 171 bracket is the flume chain's shackle, moved into Q9's underside; Parker still has to confirm the spot from a frame ; **61b9af58:** 164 (the gates: fast, random, seeded, a floor of 0.5, warned) and 161's curl out ; **1adfcf2a:** 176, the frogs (peak_drop: no climber stays on the steps; one is thrown onto the catwalk's west end, worth a frame) ; **32b48798:** 175, the catwalk wired (the bent hand rails gone over the rotten stretches) ; **8f7c978c:** 166's ceiling gap (15 walls and roofs at their new sizes; sweeps all 0, leak 0, lint 395/0) | **done** (177 needs no course change; 161's sheet is a1's, done) |
| COURSE-a3 | **3dbf41cb:** 179, 180, 181, 184, 185, 187 (re-laid; holds at the hand-offs), 188 and the sweeps (ZFIGHT 0, FLOAT 0, SEAM 0, lint 394/0; the leak's 1420 cells go out through st's well, the same as before) ; **af3424b9:** the far wall moved back; **c1e67bf1:** 187's turning spike discs wired, the pua movers gone (sweeps all 0, lint 394/0, every route reach under 1.9) | done |
| COURSE-a4 | **163a5793 + bf529734:** 189, 191, 192, 193, 194, 195, 196/198, 199 and the sweeps (ZFIGHT 0, FLOAT 0, SEAM 0, lint 394/0; the eyes probe 12/12). The leak's 1260 cells are the shared well's west wall, as before ; **c32842e0:** 198's pit sling and climb root, a pit light, the far ledge lowered 1 m (a guess, for the frames) | **done** |
| FRAMES | **58221b7b:** 121 frames and three contact sheets (`after/SHEET_a2/a4/a5.jpg`). Fixed since: 197's spores are soft round green-gold motes (c896385b); 194's snail stops 0.3 m sooner, its stalks 0.40 m clear (074d4ac3; the lip under the terrace skin is now grip, so the last reach is 1.82 m). 192's rug strip is gone (0164f84e); 218's black well was st's card covering the well, since a hole cut in a card doesn't show (fixed and well back re-landed: see git log); 190's mist motes have soft round edges (4cb8ed5e). The scene reviewer is scoring at 9 | a1 and a3 once their back-face fixes land |
| SWEEP | **d013944f, 0b7cff13, 53453e4b, a5cef7fe, a097ece8, 539111b5:** a0 and a6 to a11 all at FLOAT 0, ZFIGHT 0, SEAM 0 (they were 45 / 26 / 3); a11's cams fixed (CAMS: 0 faults); a0's lever draws from the cart's middle (`--peakride` 0 fails); lint 394/0 | done. a10's exit ledge was never drawn twice: a11_dress isn't called, and the ledge draws itself as plain rock |
| COURSE-a5 | **88a6b7b0 + 8b1810d7:** 179, 200, 201, 202/203, 204, 205, 206, 209, 211, 212, 213, 214, 215, 216, 217, 218 (statues out, cracked pegs), 221 and the sweeps (ZFIGHT 0, FLOAT 0, SEAM 0, leak 0, lint 394/0; pipe probe 30/30). ; **914c5d47** 210; **91edf550** 218's three; **fe8ca3fd** 219/220's cross (the torn probe: 100 runs, torn 0) and the east wall; **6efefb26** 218's pegs probe. A brisk move takes 1.0-1.1 s and the cracked pegs broke at 0.8 s, so the Director set 1.15 s | **done** (f73112fb: the pegs at 1.15 s, for Parker to tune) |

## Step 0: the sweeps (tools only)

- **`sweep_float`:** added to `tools/peak/sweeps.py` (FLOAT).
  - It flags a rope's or chain's top with nothing holding it, a swing's pivot with nothing holding it, a hanging deco with nothing at its top, and a deco that touches nothing.
  - The exceptions are in `FLOAT_OK`.
  - First count, a1 to a5: 44. It finds 215 (the tail chain), 221 (both censer pivots) and 168 (both west-pool chains).
- **ZFIGHT widened:**
  - two solids of *different* kinds are no longer skipped (153, 169);
  - the east and west ends of models and of solids are now compared;
  - `resolve` moves an end 1.2 cm into what it meets.
- **SEAM:** a new sweep for z-fights across the seam with the area before (158).
- **The four z-fights Parker reported are all named now** (a1's numbers in the JSON are 59 m west and 17 m lower than a1.py's):
  - **153:** a1 solids 162 (plank) and 163 (rock), the tops both at y 40.40;
  - **158:** a1 solid 213 (rock2) and 216 (wet), the undersides both at y 89.00, at x -237;
  - **169:** a2 solid 46 (stone) and the deco `aguas_flume_landing`, the east ends both at x -320.5;
  - **207:** the deco `templo_pier` and the four piston sockets, the west ends both at x -366.5, at y 414.5.

## The sweeps over the whole mountain, before the pass (`docs/peak/quality/SWEEPS.md`, 11-29)

| Area | ZFIGHT | SEAM | FLOAT |
|---|---|---|---|
| a0 | 0 | 0 | 4 |
| a1 | 14 | 0 | 7 |
| a2 | 18 | 1 | 13 |
| a3 | 4 | 4 | 4 |
| a4 | 2 | 0 | 13 |
| a5 | 14 | 0 | 7 |
| a6 | 4 | 0 | 9 |
| a7 | 4 | 1 | 7 |
| a8 | 3 | 0 | 7 |
| a9 | 7 | 0 | 6 |
| a10 | 3 | 2 | 5 |
| a11 | 5 | 0 | 7 |

**After the pass (11-29): every area, a0 to a11, sweeps at ZFIGHT 0, SEAM 0 and FLOAT 0.**

a1 to a5 are swept to 0 by their course threads. Parker's "anywhere" means a0 and a6 to a11 too: those get a sweep-only thread once a1 to a5 are done. It also takes a11's camera faults (cams 7, 9, 11, 12, at the screen's edge) and a0's cart lever (6 cm short at the cart's middle).

## Landed in the code

- **219, the torn-body guard (cc61835c, CODE-ZONES):** on for the whole Peak. The probe made 100 runs at the 5.10 hub corner: "torn 0; the guard put the body back together in 6". The cross's own fix (a filleted hub, arms stopping short of it) is still a5's.

- **159/202/203, the pipes and the void over a second (44191a3f, CODE-ZONES):** caught to out in 1.01 s, with a swirl for the waterworks and a dark gulp for the void. The jaw hook defaults to the `mask_jaw` node in `mask_first_dog`. The probe passes 24 drops into 3 pipes, each landing within 0.13 m of its mouth.

- **166, the waterfall `ribbon: false` and the water bodies' `foam_ends` (42cd22cc, CODE-ZONES).**
- **170, the still-water rings cut from the water shader (68c307a0, CODE-ZONES):** off everywhere.
- **190, every mote fades in and out (6eb1eaa0, CODE-ZONES):** in over the first 20%, out over the last 30%; the big ones swell in and thin out.

- **157, the metaball water drips (33423fc8, CODE-ZONES):** a drop gathers as a bead under a staple, pinches off and splats on the next bar; a1 sets `stops`. The probe passes.

- **197, the puffballs pop in 0.2 s and grow back over 1.2 s (5f63f751, CODE-ZONES):** the probe passes. The eye's shut is a flat blink of the whole ball for now. A real lid needs `puffball` split into a ball and a lid: a maker, queued.

- **178, the HUD's mountain and odometer fade to 25% while you're behind them; 183, the zoom tip shows the bound button's picture from the device you're using, for 5 s (75154ddb, CODE-ZONES):** the probe passes. Parker's fullscreen hunk in main.gd is untouched.

- **CODE-THINGS:**
  - **8f9a0535:**
    - **208, the crunch read from contacts.**
    - **177, the winch and levers weld the hand to the grip;** it lets go at 0.35 m (GRIP_TEAR), before the torn guard. a0's cart lever, standing at the cart's middle, falls 6 cm short of the handle. Fix it in the a0 sweep thread: move the lever 0.1 m west.
  - **429cc668:**
    - **159, the barrels drain;**
    - **164, the gates' jitter and warning;**
    - **180, the beetle;**
    - **187, a waiting wrap mover isn't solid;**
    - **191, `A.breathe`;**
    - **209, `A.look_at_climber`;**
    - **211, the pendulum's bob outline;**
    - **213, rolls home.**
  - **The other once-movers, for Parker's call:** a0 cart0, a1 cart1, a11 cable_trolley, a8 zip.
  - **62e82c30:** 176, the frog holes' ambush (`A.frog_hole`); 193, the big bug (`A.big_bug`).
  - **4b56678e:** 201, the pitched slams and the grind; 172, every hot hold hisses while held; 157, two or three beads on going wet.
  - **0ea05b20:** 179, the lint flags camera zones under the HUD or at the edge (`peaklib.py cams`). It lists a5's cam 15 and a11's cams 7, 9, 11 and 12.
  - **c42d4daa:** 187, `A.spike_disc`: the turning disc and its spike holds run off one clock. The probe puts every hold on its spike's tip, 0.0000 m off; carries a climber 6.25 m and lets go cleanly; worst joint 0.17 m.
  - **69c206a7:** 175, no crack strokes on the skinned rusty holds; a2's chunks wear `aguas_catwalk_shard`.
  - **Batteries:** `--peakrules` 0 fails, `--peakride` 0 fails, lint 394/0. **Every CODE-THINGS note is committed.**

## Makers (Top Dog Kit; briefs `docs/CHANGE_PASS_1128_MAKERS.md`, reviewer `docs/CHANGE_PASS_1128_REVIEWER.md`)

| Note | What | State |
|---|---|---|
| 150 | the hoistway pulley and its lines | **LANDED** r4 8.5: a set of five (`mina_hoist_sheave` r 1.25, its hanger, `mina_hoist_cable` x2 on the hang follow, a socket, the bucket's yoke). Gone to COURSE-a1 |
| 154 | the Derrumbe shaft: stubs, lining | **LANDED**: `mine_stub` and `mine_stub_short` r2 8.5. The wall clutter (sawn ends, empty sockets, splinter cards, floating posts) has gone to COURSE-a1 to remove. The lining `mine_lining_derrumbe` is LANDED too, at r5 8.5: no stripes, no bands, with scattered wear (sync only) |
| 155 | the chute: taller, rocks seen falling out | **LANDED**: `mine_dark_hole` r3 8.5, `mine_chimney_mouth` r1 8.5. The rock mass `mine_upper_works_mass` re-cut is LANDED too, at r2 8.5. Gone to COURSE-a1 with the chute polygon, a carve() fix and the spawner move |
| 162 | gate 1's ram: `aguas_ram_head_short` (a 4.35 m rod) and `aguas_ram_housing_tall` (2.25 m). Down, the 5.6 m ram hung into the mill's ceiling | **LANDED** r1 8.5 (gone to COURSE-a2) |
| 163 | the pipe's elbow and spout | **LANDED**: `aguas_filler_elbow` r2 8.5, `aguas_filler_spout` r6 8.5 (new stems; wiring in the a2 list) |
| 167 | El Charco's flanks without the relieving arches | **LANDED** both at r1 8.5 (no placement change; sync) |
| 167b | Parker's second screenshot: `aguas_flume_back_wall` | **LANDED** r1 8.5: the three relieving arches, and the piers they sprang from, are gone (sync only; the west pier is kept). The far wall's and the flank pair's benches read TopYourPals again |
| 168 | the west pool's gantry | **LANDED**: `aguas_salto_gantry` r2 8.5 (new; hung from the roof; wiring in the a2 list) |
| 174 | the valve's ring on its spindle | **LANDED**: `aguas_valve_hold` r2 8.5 (a new skin; wiring in the a2 list) |
| 172 | the hot-hand sign (the hiss is the code thread's) | **LANDED** r4 8.5: 1.0 m, clamped round the flue (it floated 0.35 m west of it before) |
| 173 | 2.10's stair string and treads | **LANDED** r6 8.5 (six stems, two of them new). Gone to COURSE-a2 (the wet holds need `look: water`) |
| 175 | the catwalk's rotten and sound pieces | **LANDED** r13 8.5 (12 stems). Gone to COURSE-a2; the crack strokes and the chunks' shard are with CODE-THINGS |
| 166 | the weir lip and the ceiling gap | **LANDED**: `aguas_flume_weir_lip` r2 8.5 (it's the flume's spill at -320.5). The waterfall ribbon flag and the end foam are with CODE-ZONES; the ceiling gap is **LANDED** too: 15 stems at r5 8.5 (twelve walls grown and carried on behind the seams, three roof undersides repainted). Gone to COURSE-a2 with new sizes |
| 176 | the dam's frog holes and the punching frog | **LANDED** r3 8.5: three holes (two in the dam, one in the shaft wall, since the shaft took the fourth step) and `aguas_presa_frog` (a masked boxer). Waiting on CODE-THINGS' ambush helper, then COURSE-a2 |
| 181 | the geode, revamped | **LANDED** r10 8.5: closed and wound outward, clean at every 30 degrees, its axle now reaching the nest's socket. Gone to COURSE-a3 |
| 185 | 3.8's tooth as a crystal growth | **LANDED** r2 8.5 (its held solid changes: in the a3 list) |
| 187 | La Columna's collars as turning discs carrying their spikes | **LANDED:** `gruta_collar_disc` r2 8.5, `gruta_nub_reach` r2 8.5, `gruta_columna_back_wall` r3 8.5. The engine call that turns the discs and drives their spike holds from one clock is with CODE-THINGS, then COURSE-a3 wires it |
| 188 | the horn grown out of the ground | **LANDED** r4 8.5 (a root crown up through R9). Its beam is lengthened with it, so the 0.45 m step at its foot is gone. Gone to COURSE-a3 |
| 189 | every cap fitted to its stalk | **DONE**: the stalks re-placed, each ring sunk 3.4-4.5 cm under its cap (r2 8.5); the wall cap's striped bracket `jardin_wall_cap_elbow` remade at r3 8.5. The table is for COURSE-a4 |
| 191 | the pod bed's pods filling and blowing | **LANDED** r2 8.5 (11 nodes). The fill-and-blow loop is CODE-THINGS' |
| 192 | the frog house's art pass | **LANDED** r3 8.5 (three stems). Gone to COURSE-a4: the stove, the stool and the frog move |
| 193 | the garden's big bug (head on a neck pivot) | **LANDED** r4 8.5 (a masked rhino beetle). Its contract has gone to CODE-THINGS' headbutt helper, then COURSE-a4 |
| 198 | the eyes' school: the pit's moss sling and the climb-back root | **LANDED** r5 8.5 (both). Gone to COURSE-a4 |
| 199 | the great cap as a real mushroom, on the same three bounce lines | **LANDED** r2 8.5 (its own stalk inside the model; the solid's new points are for COURSE-a4) |
| 200 | the slabs' roads in the back wall | **LANDED** `templo_carriles` r2 8.5 (one model). Gone to COURSE-a5 |
| 203 | the mask's jaw opens to spit you out (the closed pose must stay the 9 anchor) | **LANDED** r3 8.5: 18 degrees plus a 0.95 m drop, the shut pose pixel-identical at the play cameras. Gone to COURSE-a5 (the jaw key, the gullet out, DOG_MOUTH raised) |
| 210 | the champions' consoles: square corbels under each statue, a pilaster brought forward behind (the statues byte-identical) | **LANDED** b r1 8.5, c r2 8.5. The piers grow out of the wall at 395.6: there's a pit under El Alto and the gate under El Gigante. Gone to COURSE-a5 |
| 218 | the well room's art pass (and the well back/vault z-fight) | **LANDED**: `templo_well_back`, `templo_peg_wall`, `templo_exit_door`, `templo_east_wall` (from 458 up). st's well cards are cut over the well (c62d77f8); the floating column base is out (91edf550) |
| 220 (+219) | the altar cross: carved arms, a filleted round hub, arm roots where the solids stop | **LANDED** r4 8.5. Its new solids (no inside corner under 135 degrees) have gone to COURSE-a5. Open: a jade band on each head? The reviewers suggested it twice; the temple's law allows it, since the cross moves |
| 214 | La Serpiente's fangs become rattles growing out of the ceiling; the heads between them | **LANDED** r2 8.5. Gone to COURSE-a5 (the new solid outline, the heads at -363/-357/-351, the torches lowered) |
| 216 | El Fantasma's drum as a carved drummer beating the beat | **LANDED** r1 8.5 (four stems). Gone to COURSE-a5 |
| 215 (+212, 221) | a pug boss holding each chain's top or pivot in its teeth, at the play plane | **LANDED** `templo_chain_boss_long` r3 8.5 (tail and gallery). The censers keep the old boss re-placed at the pivot (no wall behind them). Wiring in the a5 list |
| 205 | the piston walls with pug heads (and 207's sockets z-fight) | **LANDED** r2 8.5: nine pug heads in the two walls, the sockets retired. Gone to COURSE-a5 |
| 206 | the gear teeth, both variants | **LANDED** both at r1 8.5 (the teeth's outer ends were folded inside out; no placement change). Its report: `gruta_geode`'s rind is wound inward (to the 181 maker), `gruta_frog_geode`'s lower band too, and a collar on `aguas_sluice_wheel_crusted`. A mesh check of every Peak model is running |

Waiting: none in the plan. **Follow-up makers, done:** `aguas_spillway_back` + `aguas_presa_back_wall` (the culvert walled up and the relieving arch removed, r1 8.5, committed 3272790f); `puffball` split into a ball and an eyelid (r3 8.5; CODE-ZONES is wiring the lid). Effects: the sounds (172 hiss, 201 slams).

## The back-face audit (11-29; the game's cel material culls back faces)

- **What it did:** rendered 193 flagged models as the game draws them. The report is in the session scratchpad, `backface_audit\REPORT.md`.
- **What it found:** about 23 show inside-out or missing faces from the front. The worst:
  - `aguas_well_lining` and `aguas_hatch_lining`: never drawn at all;
  - `mine_cart_road`: both rails inside out;
  - `mina_drift_floor` and `mina_gallery_floor`: see-through skirts;
  - `jardin_moss_stalactite`: inside out;
  - the bunting cords.
- **Being fixed by two makers:** one for a1 to a3, one for a0, a4, a5 and the upper biomes.
- **a0, a4, a5 and the upper biomes:** done. 24 models are wound outward and landed (committed). Several of them score low on their old looks, which the winding now shows correctly. These are remakes for later, Parker's call: `dsc_front_post*` 4.5 (plain bars), `snow_cornice` 4 (a slab), `templo_forearm_broken` 4 (a stick in a crate), `jardin_moss_stalactite` 4 (a banded cone), `tele_long_girder` 5, `tormenta_wind_sock` 5, `tormenta_cabin_bunk` 7, `wind_sock` 7.5. Also, `jardin_giant_family.py`'s `orient_out()` does nothing, so its other stems may be inside out too.
- **For Parker:** the audit left an empty folder at `C:\tiles` (two empty subfolders). The safety check wouldn't let a session remove it, so it's yours to delete.

## Round five (11-29 late)

- **Passed at 9 since round four:**
  - a1: 149, 154, 156, 160, 161 (plus its lock-rim touch, 1c8bfc74);
  - a2: 162, 163, 164, 166, 170, 172, 173 (the stone and the wet look: cb902ec0 + c87b70ed, stone_wet #5A5546), 175, 176, and the well and hatch linings (0ba3bcc2; the hatch moved forward, b1f46f30);
  - a3: 178 (and its reel clip, 1811a9a3);
  - a4: 192, 198 (the twisted vine look, c1df8599), 199 (the board's sill grip, cf4c3359);
  - a5: 203, 205, 209, 214.
- **Parker's ask, done and framed:** the four torches on the gear room's back wall are 1 m lower (f83ac031; a5_torch_close.jpg).
- **Still open:**
  - 153: `mine_rubble_lip` is remade as stacked stones, with a second seed `mine_rubble_lip_b` for the east copy so no mirror shows at the join. The Director rewires a1_dress line 677 when it lands.
  - 171: the props draw in the held pale tone; COURSE-a2 is swapping in a dark post.
  - 177: `aguas_winch_cage` (maker).
  - 186: `gruta_well_wall_west`. A paint-only restart from the landed model, because the chunked approach stalled at 8 over seven rounds.
  - 189: the pocket wall and the stalk are landed. The flat planes are `jardin_floor_garden`'s west end (maker).
  - 212: `templo_keeper_alcove` (maker).
  - The works' blank slabs: `aguas_tuberia_roof`, `aguas_brazo_pier`, `aguas_east_wall` (the drips maker).
  - 213: Parker's call.
- **Sweeps (mine):**
  - a skinned solid counts the neighbouring areas' skin decos as cover (10ce2983);
  - a cut_notch piece's ends east of the notch keep only the part above it (344e94ad).

## Round four (11-29 night)

- **Scene review r3:**
  - Passed: 192, 203, 205, 209, 214 and 178.
  - AGAIN:
    - 189: the pocket wall's two-tone bands and painted zigzag; the wall cap's stalk bark is stair-stepped.
    - 198: the vines read as gold cane poles.
    - 199: the wall block's lit top shows under the board's west end.
    - 212: the alcove's flat shaft wall still bands.
    - 213: Parker's design (see Open for Parker).
- **Landed (not framed):**
  - a1:
    - 2c642373 + cddb211f: `mine_upper_works_mass` as broken rock (154/153) and its seam retoned;
    - 924f3ad4: `mine_chamber_roof` as broken rock;
    - a6766ebb: `mina_drift_floor`'s strip matches the mass;
    - 195dda57: the cortina wall's east top closed and 156's rust softened;
    - aeb8ec47: the rubble lip's repeat broken;
    - 10ce2983: the borde pier drawn to 89.0 over a1's pier foot. sweeps.py now counts the neighbouring areas' skin decos as cover.
  - a2:
    - 75276b86: the drips, the coursed mill core and reach roof, and the borde pier (160);
    - 700928db: the weir lip stone (161).
  - a3:
    - c6b0ef8c: `gruta_west_wall` remade (179);
    - b0a2e08b: `gruta_crust` and `gruta_ceiling_slab` closed.
  - a4:
    - da2fc656: thicker roots and wider vine spacing (198);
    - 501eab2a: st solid 68's top cut into short edges, so no pale cap.
  - CODE: 1811a9a3, each reel clipped to its window (178 touch).
- **With makers:**
  - `gruta_well_wall_west` (186);
  - `templo_keeper_alcove` (212);
  - `jardin_diving_board` (199: its sill to cover the wall's top);
  - `jardin_pocket_wall` (189);
  - `jardin_wall_cap_elbow` (189).
- **With CODE-THINGS:** a pale "vine" rope look for 198.
- **FRAMES:** a2 r2 (the AGAIN subset, 164's motion, 173's wet/dry), a1 r2 (149, 153, 154, 156, 160, 161), and 178's reel clip.
- **Not yet sent:** `mine_east_mass` still has slanting bands below y 21.3, flagged by the chamber roof's reviewer. It waits on a1 r2 to show whether it is visible.

## Round three, landed (11-29 evening; none framed yet)

- **CODE:**
  - 178's faded odometer draws only its window digits (a1111f69). The HUD tip probe was fixed (95e0e756): it was a probe fault, not a HUD bug.
  - 209: the eyes slide across and up separately, with a scale (e2149dd8).
- **a3:**
  - 179: the a3 floor draws west of the hole (0161c9c4); st's cave window widened to -495 (3cd7dd09).
  - Makers: 179's `gruta_west_wall` (the rind rings and white L) and 186's `gruta_well_wall_west` (its flat near-black west side is the R8 band, proved by `tests/peak_a3_band_probe`).
- **a4:**
  - 198: bent roots hold the vines, at uneven spacing (a775950a).
  - 189: every bounce cap is a smooth domed cap with round warts (b2836860).
  - Still open: 199's white line (st solid 68 is already at 363.2, so the cause is elsewhere; COURSE-a4 is probing) and 192's cyan ring (the hut's maker).
- **a5:**
  - 7b9d0ea0:
    - 212: the hall torch light that burnt the shaft into bands is removed;
    - 214: the heads vary and one torch is gone;
    - 209 is wired.
  - 870c02cf: 203's teeth are carved one by one.
  - Still open: 205's heads (maker).
  - **213 is left as Parker's design:** the teeth pop up on the top 180 degrees and sink on the bottom. Teeth all the way round would make the bottom ones holds, so that is his call.

## Scene review r2, a4 and a5 (11-29 afternoon; SHEET_a4_r2 79ef1c29, SHEET_a5_r2 ecd9bedf, motion rows 7c5d0642)

- **Passed at 9:**
  - a4: 190, 192, 193, 194, 197;
  - a5: 200, 202, 206, 208, 218, 220, 221.
- **Round three:**
  - **COURSE-a4:** 198 (straight, evenly spaced vines), 199 (the white line at the sill), and 192's cyan ring (a touch).
  - **COURSE-a5:**
    - 212 (the banded lit shaft);
    - 213 (the teeth don't turn with the disc);
    - 214 (identical heads, tails and torches).
  - **Makers:** 189 cap A; 203 the mask's teeth (which also covers 209's teeth); 205 the shaft wall's identical pug heads.
  - **CODE-THINGS:** 209 (the eyes' travel is too small), 178 (the faded HUD shows the reel digits).
- **216:** the drummer still reads only up close. Its size stays Parker's call (unchanged).

## Scene review r1, a3 (11-29 afternoon; SHEET_a3, FRAMES 36c62254)

- **Passed at 9:** 180, 181, 184, 185, 187, 188.
- **Not judged:** 182 (superseded by 184), 183 (not on the sheet).
- **AGAIN:**
  - 178: the HUD's reel digits (CODE-THINGS);
  - 179: a banded navy block and slab by the frog geode (COURSE-a3 is diagnosing);
  - 186: the band is still there (COURSE-a3 is diagnosing).

## Scene review r1, a1 (11-29 afternoon; SHEET_a1, FRAMES 4a30e66e)

- **Signed off at 9:** 150, 152, 153, 155, 156, 157, 158, 159.
- **Motion:** 149. **Not shot:** 151.
- **COURSE-a1 round two (3c077ad6, not yet framed):**
  - 161: the fall curls off the river's end at x -244; the gated sheet picks up at the curl's foot, with rings where it lands.
  - 149: the bunting (`papel_tatters`) is tied at both ends to eye-bolt plates.
- **Went to makers:**
  - 154 and 153: `mine_upper_works_mass`'s ore band, painted beds and bolt-plate row (new maker);
  - 160: `aguas_borde_pier` must read as brick and reach 89.0 (the a2 drips maker; then a2's cut_below moves to 89.0 and the a1 foot wears it);
  - 161's spout: `aguas_weir_lip_back` (new maker);
  - 156's rust runs: `mine_cortina_wall` (the normals maker).
- **155:** the teal arrow is `sign_pug_arrow` on a post hidden by the HUD box. It is a HUD-placement matter, left as is.
- **A known sweep limit:** FLOAT tests a hanging deco's points against holders' bounding boxes, so a line in front of a wall passes even when its ends hang free. Catching that needs a mesh-level test.
- **AGAIN (sent to COURSE-a1):**
  - 154: a yellow light band ending at the shaft, and mauve strata bands;
  - 160: a black box stand-in at the handles and the lock top;
  - 161: the river doesn't curl over its lip, the fall has no foam, and the spout is a tan block;
  - 149: the bunting's free end.
- **Since the resume:**
  - the stair (38127bc0);
  - back-face a1-a3 (936d9b97, 792a5613, 6bf4dde8);
  - the stair's `stone_wet` look (b2b9e9a7), to be judged in the a2 re-shoot.

## Scene review r1 (a2, a4, a5; 11-29): 12 signed off at 9, the rest AGAIN

- **Signed off:** 167, 168, 169, 174, 191, 195, 204, 207, 210, 211, 215, 217.
- **Not judgeable from stills:** 165 and 219; the motion of 164, 190, 202 and 213.
- **Round two (in progress):**
  - **COURSE-a2:**
    - 162 and 166: the pale tick rows;
    - 164: the banded pillar and the pipe ends in the air;
    - 171: the deck not tied to the back wall;
    - 172: the pipe ending in the air;
    - 175: the grey box on the water;
    - 176: the banded slab.
  - **COURSE-a4:**
    - 194: the sprig floating on a stick;
    - 198: the green bar under the sling, and the eyes all one size and height;
    - 192: the ruled row of teal mushrooms.
  - **COURSE-a5:**
    - 206 and 208: the gear teeth clipping at the mesh;
    - 216: the drummer scaled up 1.3x;
    - 221: a pale flat card;
    - 200: is the r2 roads model synced?
    - 209: the eyes' travel;
    - 214: the even repeats.
  - **Makers:**
    - 173: the stair string's masonry;
    - 177: the cage deck and the crank;
    - 189 and 199: round raised warts and spots, and a matte cap;
    - 192: the door's blue face, the bark's blotches, the white cut edges, and the rug (being fixed);
    - 193: the horn tapered;
    - 203: the mask's teeth varied;
    - 205: the pug heads varied;
    - 212 and 213: the lit shaft's banded gradient;
    - 220: a spine on the cross's arms.
  - **CODE:** 190, the puffs' soft edges; 198, the vines varied.
- **Round two committed:**
  - a2: 2d6ac539;
  - a4: a602f8bb (the eyes' sizes and heights varied; the vines can't bend in data);
  - a5: 40e23d48 (the gears 0.15 m further apart; 221's card, 5eff53c8);
  - models: the great cap r3 (0adc00ed), the frog hut r4 (e938e0e0), the big bug's horn (ae7941de), the slab roads r3 (55b88d5a), the diving board, and st's wall under the sill (30f58003).
- **Still in round two:** the 173 stair; the a2 drips and painted courses; the a1-a3 back-face fixes. Then frames for every AGAIN note, and for a1 and a3.
- **Dismissed:** 213's "teeth only on the top arc" is the design (they sink into their sockets below the middle).

## Open for Parker

- **213:** the gear's teeth pop up on the top 180 degrees and sink on the bottom (his 11-28 words). The scene reviewer reads it as the disc turning under a crown that holds still (8.5). Two ways to fix it: teeth all the way round (the bottom ones become holds), or hold the disc's face upright as it rolls. Left as he designed it., found by the pass

- 216: the drummer reads small at the game's distance, and it can't grow. There's 2.3 m between its shelf (464.2) and the serpent roof (466.5), so 1.3x would put his head into the roof. The options are moving the set 3 m east, over the stair's foot, or re-posing him lower.

- **The right-stick look-around and the backdrops (11-30, from 189's bank).** The scene reviews measure reach with the zoom, the zone cameras and a fast fall, but not the right-stick look-around. In main.gd that slides the view up to 0.85 of the way to the screen edge. Pushed fully right by a4's east wall with the zoom held, it reaches about x -158 to -150 at the bank's depth. There st's flat body card shows past the bank's end: 5-16% of the frame, about 2% at the pocket zoom. Every area's backdrop edges would need the same check. Two ways: count the look-around in the reach, which carries every backdrop further out; or leave it out, which is what the passes do now.
- a6's pan chains stand in their cradles, but their tops rise into the open slot behind the roof skin (y 541, z -2.6). Closing it needs a new piece: a joist or a short iron beam out of the back wall for each chain.

## Frames owed (step 4, the Director's, once each area is in)

- **a1:** 161's flap sheet through a full 14 s cycle; 152's arc; 160's handles; the snapped ladders, 0.26 m off the lining; La Cortina's metaball drips (157); the top drift with a rock coming out of the chute (155); the hoist's lines on the hang follow (150); the Derrumbe shaft (154).
- **a2:** the catwalk breaking and coming back (175); gate 1 going up and down, seen from the mill (162); the Q8/Q7 seam (169); Q9's chain (171); the pipe's elbow, spout and hangers (163); 2.7/2.8 (167, 166's lip and the ceiling gap); 2.9's start with the new hot sign (172); a wet tread at 2.10 (173); the gantry over the swim (168).
- **a3:** 179 coming out of the hole; 186 at R8; 3.9's new rhythm (Parker may want the turn faster, now that it's easier); 3.4 La Geoda: does the rim at z +0.45 hide a hand? (181).
- **a4:** the eyes' school (do the roots read too heavy beside the eyes?); the great cap; the stalks; the breathing pods; the bug; the frog hut (and the white rug strip at its door: `jardin_floor_garden`'s 'myc' colour); the curtain's loose bottom edge.
- **a5:** the champions' new piers (one is a step paler than the wall for 30 m: is it the brightest thing behind a climber?); 5.4's gears turning (206); the void's exit with the jaw opening (203).

## Calls taken on the recommended side (none blocks; Parker may overturn any of them)

- **218:** the cracked pegs break at 1.15 s, up from 0.8 (f73112fb). It's untested. The probe's climber uses only its hands and can't make even the 1.4 m step between unbreakable pegs, so it can't tell whether the cracked pegs are beatable. Parker's own try decides; a pause on a peg falls safely, 5 of 5.

- **198:** the eyes' school has a vine root hanging over each eye, so a bounce is repeatable: you slide down a root, drop onto the eye, and the throw carries you to the next root. Pure eye-to-eye chains cleared all four eyes only once in 28 simulated runs. The name is still his to pick (La Escuela de los Ojos).

- **188:** the horn's collision is lengthened to match its new drawing, so the 0.45 m step at its foot is gone: you walk from R9 straight onto the horn.

- **187:** La Columna's collars are re-laid so rigid spiked discs clear each other (Parker's "part of the rotating disk"). Today's 1 m hand-offs can't take fixed spikes.

- **199:** the great cap becomes a real mushroom.
- **205:** the piston walls get pug heads.
- **214:** the fangs become rattles.
