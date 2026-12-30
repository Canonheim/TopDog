# El Teleférico (a8) art pass: where it stands (12-16 night)


> **12-16, by the a7 thread (the Director's word):** `tele_colmillo` and `tele_fang_horn` re-made (8.5), `tele_face`'s foot re-drawn
> (`st_rock_gen.py`, `FOOT_SEED`), the haul rope dark, the backboard out, the pylon's east foot on rock (`riscos_horn_saddle`). a8.py and
> a8_dress.py are untouched. 8.1, 8.2, 8.3, 8.5, 8.6 and 8.7: 8.5, no holders (8.11 compared: unchanged). The table is in `../riscos/REMAKE_1209.md`, "THE LOOK PASS".

## The look first (12-16): DONE in draft, not wired, not tested

The way of working is `AREA_PASS_1209.md`, "12-16: THE LOOK FIRST": Sculta, the Top Dog Viewer, the draft layout, no game runs. The
sheet of the final looks is `LOOK_1216_SHEET.jpg` here; the full sheets are `Top Dog Kit\previews\view\a8\*_r10.jpg` (8.10 and 8.11: `_r11`).

| Place | As it stands | a8's own work | What holds it |
|---|---|---|---|
| 8.1 | 7.5 | 8.5 | a7's: the white haul rope, the white chalk lip, the bull wheel's board, `riscos_shoulder_d`'s kraft edge |
| 8.2 | 8 | 8.5 | a7's: the same kraft edge and rope |
| 8.3 | 8 | 8.5 | a7's: the same |
| 8.4 | 9 | 9 | |
| 8.5 | 9 | 9 | |
| z3 | 9 | 9 | |
| 8.6 | 8.5 | 8.5 | |
| 8.7 | 8.5 | 8.5 | |
| 8.8 | 8.5 | 8.5 | |
| 8.9 | 8.5 | 8.5 | |
| 8.10 | 8.5 | 8.5 | |
| 8.11 | 8.5 | 8.5 |  |

The Director re-shoots 8.1 to 8.3 when a7's four pieces land. Reviews: REVIEW_LOG "a8 look r5", "r9", "r11" (12-16).

**What was done, from the first look to the last:**
1. **8.11:** the six high-deck skins wired; `tele_dock_ice` re-made as a frozen fall (tips at every height, no level underside);
   `tele_deck_blackice` and `tele_snow_lip` re-made to match it; the deck's lattice brackets brought forward, half sunk in the ice.
2. **The pennants:** `pennant_line` in parts (a true drop-in), the follows on every line. Three high lines ran east to west and hung
   upside down: `pennants()` now sorts its ends.
3. **The wheels (notes 261, 298; `SPINNERS_1216.md`):** `tele_bull_wheel_frosted` re-made, no snow cap, rime painted all round;
   `tele_top_wheel`'s follower turns the wheel alone (`node=`); both have a visible bearing (`tele_top_wheel_bearing`,
   `tele_bull_wheel_bearing`); the express cable goes round the high wheel (`tele_bull_wheel_cable`, still).
4. **Things that floated:** rust flakes in the air round `tele_bull_wheel_grey` and `tele_end_frame` (now on the metal only); weight B beside
   its leaning cable (the cable is plumb, the span arm reaches out to its foot); pylon 3's engine mast (its foot is behind the girder);
   open tower tops (a strut across, `cap()`); the belt at pylon 1 (on its wheel).
5. **The fang:** the thirteen chalk holds no longer read as hex nuts (`tele_chalk_block_v1..v4`); three scooped "bites" out of
   `tele_colmillo`; the frayed cable ends no longer a rake (`tele_cable_snapped`).
6. **Sweeps:** ZFIGHT 0, BUTT 0, FLOAT 1 (the dead car's door, which FLOAT_OK covers).

**Play changes (solids, movers, holds): none moved.** The deck's, the black ice's and the holds' solids are where they were; only skins
changed. The chalk lumps are within 4 cm of the held hexagon, the black ice within 0.15 m of its slick solids.

**To test once wired (with the area's batteries):** the skinned ice ledges still let go after 2 s and read as ice; the chalk holds still take a
hand; lint's skin rows.

**To look at in the game once wired (the viewer can't show them):**
- the pennants streaming, on the sloped lines too: their tops on the cord, their tails east;
- `tele_top_wheel` turning under its still cable, `tele_bull_wheel_frosted` turning inside `tele_bull_wheel_cable`, both on their bearings;
- the two `tele_cable_snapped` still swaying about their tops; weight B riding its plumb cable the whole way;
- the first flakes and the frost puff at 8.11 over the new ice; the dock ice under the deck's cool light;
- the mountain shoulder's joins at y 702 and 770 (a strip behind them now): no blinking line.

**Touches left (not holders):** `tele_face_body_a`'s lit plane is one flat field (8.1 left); the fang's top and lowest blocks are big flat planes;
the black ice on the high roof is a ruled box; the snow drift on the high house ends plumb at its west; weight B hangs by its corner
strap. `st_colmillo_low` and `tele_colmillo` overlap 14 mm apart at y 684 (told to the Director).

## Look-around pass (12-09): HISTORY, closed by the section above

The brief is `docs/peak/playtest/AREA_PASS_1209.md`: note 291 (build every never-built row) and note 245 (judge every set at
the zoom-out and the stick's full reach), in one visit. It folds in what the w4 pass (12-05, below) left open where the
look-around shows it: the face and the shoulder's strata, the level plates, the counterweight cables, the platform post, pylon
2's legs and the far line.

### How the frames are made

- **The test:** `tests/peak_a8_look.gd` (+ `.tscn`), run through the one-Godot lock (`gdl.sh`) with APPDATA pointed at a
  scratch folder: `--path . --audio-driver Dummy res://tests/peak_a8_look.tscn -- --no-steam --out=DIR [--sets=8.1,z3] [--detail] [--nosets]`.
- **The sets:** twelve: 8.1 to 8.11, and z3, the chairs' camera zone (no challenge starts there). For z3 the climber is held
  still in the air at the zone's middle (-183.7, 707.5). Each set is six frames by main.gd's own sums (`_peak_camera`):
  close, zoom, and the four looks.
- **`--detail`:** close looks at the wired pieces: the fang house's frog six times 0.7 s apart, the dead car's door at rest
  and swinging after a push, the two socks, a frayed end, pylon 1's streamer.
- **Frames:** `frames/look1` (r1), `frames/look2` (r2) and on; a sheet a set (`sheet_a8_<set>.jpg`, made with the a0 thread's
  scratch `a0_sheet.py`).

### What was done

1. **The never-built rows** (19), in a3f694be: each verdict is in `NEVER_BUILT_1208.md`'s a8 section. 17 are built, the
   pennant lines are FLAGGED (a model with each pennant as its own node is owed) and the car shadow is FLAGGED (the
   Director's call).
2. **The models wired:** `gondola_dead_tele` (re-landed with an open doorway) with `gondola_dead_tele_door` (`lag` 0.6,
   limit 10), and `frog_cheer_tele` in parts (`rig`: the head to the zip trolley, amp 28; the lids' blink every 4 s).
   The frames show the door sitting in its doorway at rest and swinging inside it, and the frog's eyes open between blinks.
3. **Scene review r1** (look1, REVIEW_LOG "a8 look r1"): every set AGAIN, 5.5 to 8. The holders: the face's ruled stripes and
   the body's wood-grain card, the shoulder's kraft-edged steps, pylon 2's legs read as ladders, the far line's towers in
   the voids, the level plates jutting into the air, the counterweight cables ending in the air, the platform post's foot,
   8.11's teal shade, the high deck's game-drawn kinds, the dock ice's level underside; and the neighbours' (a7's rock and
   wheel board, a9's glacier).
4. **Makers** (each at its own fresh reviewer's 8.5 gate, landed with `land.sh`, synced stem by stem): `tele_pylon2_leg`
   (lr1 8.5), `tele_far_line` (r3 8.5; size now 70.083 x 33.139), `tele_shoulder_a/_b/_c` (lr1 8.5; a's east end -245.53),
   `tele_face_a/_b/_c/_d` and `tele_face_body_a/_b` (8.5, b and c at r5). Course, in 1d82be80: the level plates are seated on
   the frame's leg at 0.4 size, the counterweight cables are anchored at their feet, the platform post is out, and the
   deck's shade is softer.
5. **Scene review r2** (look2, REVIEW_LOG "a8 look r2"; the sheet `LOOK_1209_SHEET.jpg` here): seven sets at 9 (8.4, 8.5,
   z3, 8.7, 8.8, 8.9, 8.10) and the detail frames at 9 (the blink caught shut in frog_1; the door in its doorway).

### Where it stands (12-09, STOPPED on Parker's pause at 90% weekly usage)

| Set | r1 | r2 | What holds it |
|---|---|---|---|
| 8.1 | 6.5 | 8.5 | a7's: the chalk lip at the deck's west end, a flat clipped white blob (left x 600-715, y 440-515); `riscos_wheel_backboard`, a flat honey board (down x 955-1265, y 405-690) |
| 8.2 | 7 | 8.5 | a7's: `riscos_shoulder_d`'s cut edge and kraft line below 702 (zoom x 180-196, y 312-528) |
| 8.3 | 7 | 8.5 | a7's: the same (down x 155-170, y 90-260) |
| 8.4 | 7.5 | **9** | |
| 8.5 | 7.5 | **9** | |
| z3 | 7.5 | **9** | |
| 8.6 | 7.5 | 8.5 | a7's (with the course at the fang's foot): the fang ends square at 684 on a white line over a7's game-drawn ruled courses (down x 780-1260, y 668-700) |
| 8.7 | 7.5 | **9** | |
| 8.8 | 7.5 | **9** | |
| 8.9 | 8 | **9** | |
| 8.10 | 7.5 | **9** | |
| 8.11 | 5.5 | 6.5 | mine: the high deck's game-drawn kinds (cyan ice with ruled ticks, the black ice's blue edge bar, honey planks); `tele_dock_ice`'s level underside (down x 330-600, y 425-440). a9's: `glaciar_cave_slab` / `glaciar_tongue_low` (a navy mass in ruled bands), `glaciar_far_side` (a flat banded blue rectangle in the sky), the navy tile grid under the tunnel's mouth |

**Next, in this order (none of it started; the frames and the review are r3):**
1. **Wire the high deck skins** (LANDED in the kit, 12-09, r3 8.5, NOT synced into `kit/models`): sync
   `python tools/sync_kit.py tele_deck_ice_3 tele_deck_ice_38 tele_deck_plank_16 tele_deck_plank_12 tele_deck_plank_14 tele_deck_blackice`,
   then in a8.py's 8.11 block give each ledge its skin and place the skin decos, exactly as the maker wrote:
   ```python
   for x0, x1, kind, sk in ((-271.0, -268.0, "ice", "tele_deck_ice_3"), (-272.6, -271.0, "plank", "tele_deck_plank_16"),
                            (-276.4, -272.6, "ice", "tele_deck_ice_38"), (-277.6, -276.4, "plank", "tele_deck_plank_12"),
                            (-280.6, -277.6, "ice", "tele_deck_ice_3"), (-282.0, -280.6, "plank", "tele_deck_plank_14")):
       A.ledge(x0, x1, 786.0, kind, t=0.6, skin=sk)
   A.solid([(-268.0, 785.4), (-268.0, 782.9), (-269.9, 785.4)], "blackice", skin="tele_deck_blackice")
   A.box(-267.93, 784.44, 0.14, 3.08, "blackice", skin="tele_deck_blackice")
   A.deco("tele_deck_ice_3", -269.5, 785.4, z=0.0, size=(3.0, 0.6, 2.4), tone="ice", skin=True)
   A.deco("tele_deck_plank_16", -271.8, 785.4, z=0.0, size=(1.6, 0.6, 2.4), tone="wood", skin=True)
   A.deco("tele_deck_ice_38", -274.5, 785.4, z=0.0, size=(3.8, 0.6, 2.4), tone="ice", skin=True)
   A.deco("tele_deck_plank_12", -277.0, 785.4, z=0.0, size=(1.2, 0.6, 2.4), tone="wood", skin=True)
   A.deco("tele_deck_ice_3", -279.1, 785.4, z=0.0, size=(3.0, 0.6, 2.4), tone="ice", skin=True, flip=True)
   A.deco("tele_deck_plank_14", -281.3, 785.4, z=0.0, size=(1.4, 0.6, 2.4), tone="wood", skin=True)
   A.deco("tele_deck_blackice", -268.88, 782.9, z=0.0, size=(2.04, 3.08, 2.4), tone="#3A4A62", skin=True)
   ```
   (the ice ledges are timed holds: check in a frame that a skinned ice sheet still reads as ice, and drop the flip if a
   skin misbehaves flipped). The maker's touches for the neighbours: `tele_high_deck_back` shows as a thin orange
   alternating line behind the deck and its three painted ice sheets don't line up with the ledges (one is behind plank_16).
2. **A maker for `tele_dock_ice`:** its underside is dead level over the void (8.11 down x 330-600, y 425-440); its east
   face is one flat plane beside the black ice.
3. **Then** `--import`, re-shoot 8.11 (`--sets=8.11`), and review r3 of 8.11. a9's three pieces hold 8.11 until a9's pass.
4. **a7's holders** (8.1, 8.2, 8.3, 8.6) are for the a7 remake (4b): when it lands, re-shoot those four and review.
5. **The checks still to run** (not run yet): the peak batteries `--peak --peakrules` (no ropes or rides were touched).
   Lint is 424/0 and the a8 sweeps are ZFIGHT 0, FLOAT 0, SEAM 0 (`python tools/peak/sweeps.py a8`; a8.py's own printout
   says FLOAT 1 for the door, which FLOAT_OK covers in sweeps.py).
6. **Touches** (not holders): the frayed ends' fray reads as a rake (`tele_cable_snapped`); the streamer pole is pale
   cream on scenery; the frog's shut lids carry two dark green bands; column B's cable lands on the span arm's tip where
   the snapped end hangs (move the snapped end along the arm); the express middle tower's top ends bare; two yellow
   pennants without their cord at 8.1 right; `tele_face_body_a`'s lit plane is one flat field at 8.1 left.
7. **Models owed:** the pennant lines streaming (a `pennant_line` with each pennant its own node); `tele_dock_ice`.
8. **Sounds not yet heard:** `tin_boom_01/02` and `frog_croak_01..03` (none of them listened to; frog_croak isn't used in
   a8). The cars' hum, the clacks and the creaks are untuned by ear.

### PARTS.md lines for the stems landed in the 12-09 pass (all added to PARTS.md 12-16)

| Stem | Size (w x h x d m) | Origin | What it is | Tris | Status |
|---|---|---|---|---|---|
| `tele_pylon2_leg` | 0.3 x 32.8 x 2.415 | skin (each leg; one leg), the foot's middle | one matte black angle iron 0.3 square, heel-on, in the solid (z -0.15..0.15), toned by facing; one splice at 13.8 m; the head a bearer under the landing on a Y of braces; the foot a sole, post (the knee's fish plates) and pugged gusset; five grease drips at joints; no battens, no rungs | 1,528 | LANDED 12-09, a8 look-around (lr1 8.5) |
| `tele_far_line` | 70.083 x 33.139 x 0.1 | (-201.381, 669.651, z -40), unchanged | the dead second line, low and hazed: two open-lattice towers (heads 701.3 / 702.5) in the ranges' lavender, one sagging span with the stopped chair and a car, the lower span drooping west with the second car; the east tower down (nothing east of x -211.05), no engine | 2,866 | LANDED 12-09, a8 look-around (r3 8.5) |
| `tele_shoulder_a` | 64.47 x 34 x 0.5 | foot middle (x -277.765, y 702), z -13 | the shoulder's first far card: hazed blue-grey blocks, its east edge the mountain's broken ridge (buttresses, crags, gullies, snow on shelves), meeting a7's `riscos_shoulder_d` at (-245.53, 702); a 3 cm painted skin over a core 2.2 m in, no kraft edge shows | 2,182 | LANDED 12-09, a8 look-around (lr1 8.5) |
| `tele_shoulder_b` | 49.83 x 34 x 0.5 | foot middle (x -285.085, y 736), z -13 | the same ridge carried on, more snow | 1,848 | LANDED 12-09, a8 look-around (lr1 8.5) |
| `tele_shoulder_c` | 39.46 x 34 x 0.5 | foot middle (x -290.27, y 770), z -13 | the same, the glacier's blue edge over its top | 1,501 | LANDED 12-09, a8 look-around (lr1 8.5) |
| `tele_face_a` | 13.883 x 18.16 x 2.3 | skin, origin (-257.65, 681.84), deco z 0.045 | the face's slab 686-704: slick blocks on leaning planes with real risers, toned by facing in three browns, stepped west outline | 1,076 | LANDED 12-09, a8 look-around (r2 8.5) |
| `tele_face_b` | 15.487 x 23.209 x 2.3 | skin, origin (-263.925, 701.67), deco z 0.03 | the same, 704-727 | 1,622 | LANDED 12-09, a8 look-around (r5 8.5) |
| `tele_face_c` | 17.707 x 27.739 x 2.3 | skin, origin (-271.045, 724.79), deco z 0.015 | the same, 727-752 | 1,950 | LANDED 12-09, a8 look-around (r5 8.5) |
| `tele_face_d` | 17.796 x 33.363 x 2.3 | skin, origin (-279.9, 749.57), deco z 0.0 | the same, 752-785.4 with the plug; no paint above 783 | 1,982 | LANDED 12-09, a8 look-around (r1 8.5) |
| `tele_face_body_a` | 48.8 x 62.764 x 1.64 | foot (x -275.25, y 690), z -2.125 | grey-tan masses and planes, no line inside a plane; the foot broken, sinking to 677.7-681 | 3,670 | LANDED 12-09, a8 look-around (r2 8.5) |
| `tele_face_body_b` | 45.042 x 49.112 x 1.635 | foot (x -287.9, y 738), z -2.125 | the same, 736.9-786; 0.3 m inside the face line from 777 up | 2,464 | LANDED 12-09, a8 look-around (r1 8.5) |
| `tele_deck_ice_3` | 3.0 x 0.6 x 2.4 | middle of x span, foot, mid depth | glacier ice on the high deck: pale blue-white matte facets, chipped frosted lip, frost on top | 420 | LANDED 12-09, a8 look-around (r3 8.5), NOT wired |
| `tele_deck_ice_38` | 3.8 x 0.6 x 2.4 | same | the same at 3.8 m | 540 | LANDED 12-09, NOT wired |
| `tele_deck_plank_16` / `_12` / `_14` | 1.6 / 1.2 / 1.4 x 0.6 x 2.4 | same | pale dry boards across on a bolted fascia, dark gaps, nail pairs, worn patches | 1,940 / 1,988 / 1,956 | LANDED 12-09, NOT wired |
| `tele_deck_blackice` | 2.04 x 3.08 x 2.4 | foot (x -268.88, y 782.9), mid depth | black ice under the deck's east end, faceted, no edge bar; outline exactly the two blackice solids | 120 | LANDED 12-09, NOT wired |
| `gondola_dead_tele_door`, `gondola_dead_tele`, `frog_cheer_tele` | as PARTS.md (12-09 rows) | | wired in a3f694be | | WIRED |


Begun 12-03 on Parker's "do the next 2 areas". It follows the a6 and a7 method:
- the makers' brief is `Top Dog Kit\docs\TELEFERICO_MAKERS.md`;
- the reviewer's brief is `TELEFERICO_REVIEWER.md`;
- the law is `TELEFERICO_RULES.md`;
- the queue is in the Director's scratchpad `teleferico_makers.md` (it is regenerable from the REVIEW_LOG "a8 w1" rows);
- the frames are `frames\w1..w3`, with sheets `W1..W3_SHEET.jpg`.

## Scenes (w3)

| Scene | Score |
|---|---|
| 8.1 | 8.5 |
| 8.2 | 7.5 |
| 8.3 | 7.5 |
| 8.4 | 6.5 |
| 8.5 | 8 |
| 8.6 | 8 |
| 8.7 | 7.5 |
| 8.8 | 8 |
| 8.9 | 7 |
| 8.10 | 7 |
| 8.11 | 7 |
| zone 3 | 7.5 |
| way in | 8.5 |
| way out | 7 |
| wides (lower, middle, upper) | 6.5, 7, 7 |
| fang house | 7.5 |

w1 was 4 to 6.

## Parker's calls (12-03)
- **Stripes** may exist but must look good.
- **Geometry** may change to make things look better.
- **The void** at zone 3 and 8.10 stays empty: it is the drama.
- **The far line** is pushed back (z -40, hazed).
- **The fang's holds** keep the play.
- **A whole little house on the fang's top:** zip zone left, walk-through station, balcony over the void with a frog cheering on the railing. Done: `tele_fang_house` and `frog_cheer_tele`. The floor is a8.py's ledge -164..-155 at 725.4, and the anchor post is a ghost.

## Landed (all 8.5)
- **Cables:** cables (matte); the glossy family (14 stems).
- **Towers:** lattice bays (6 variants each, placed by bays()).
- **The fang:** the fang, its horn, and 4 chalk variants.
- **Backdrop:** the far line; the shoulder cards.
- **Buildings:** the low and high roofs (real roofs); the high station house; the fang house and frog; the chair shed and tar roof.
- **Held and moving:**
  - the gangway (worn warning plate);
  - the counterweight (worn red bands kept);
  - the gondola cars;
  - the maintenance, head and p3 decks;
  - the dock ice;
  - the wind engines.
- **Course:**
  - towers on a7's deck;
  - cable lengths alternate their flip;
  - the chalk holds' solids wear their variants;
  - the house wired;
  - the chair shed's crest and line.

## Next, worst first (w3 review)
1. **The wides:** the lattice still reads as a forest. Check what `bays()` actually draws per bay in game (it does pick a variant per bay in a8_dress), and weigh the tower count.
2. **Not on the queue:** `tele_gondola_parked` and `tele_perch` (8.2, 8.3).
3. **Not started:** `tele_landing` and `tele_grate` (grating), `gondola_dead_tele`, `tele_fang_anchor`, `chair_tele`, `tele_platform_post`, `tele_face_c` and `_d`.
4. **Course-side:**
   - `tele_level_plate` floats (a8_dress, about line 733);
   - the counterweight columns' cable ends hang at 721 and 728;
   - pylon 2's leg ends in the air (a7 7.9);
   - pylon 1's engine mast sits 0.55 m behind its frame;
   - the high deck's game-drawn ice and planks;
   - two black blobs in the sky by 8.1's hanger.
5. **a9's** (for its pass): icicle rows float at 790.5; `glaciar_tunnel_back_wall` runs 3 m into the high house.

## 12-05: where it stands (w4, `W4_SHEET.jpg`)

| Scene | Score |
|---|---|
| 8.1 | 8.5 |
| 8.2 | 8 |
| 8.3 | 8 |
| 8.4 | 8 |
| 8.5 | 8.5 |
| 8.6 | 8 |
| 8.7 | 8 |
| 8.8 | 8 |
| 8.9 | 8 |
| 8.10 | 8 |
| 8.11 | 7 |
| zone 3 | 8.5 |
| way in | 8.5 |
| way out | 7 |
| wides (lower, middle, upper) | 6.5, 7, 7 |
| fang house | 8.5 |

Landed since w3, all 8.5:
- pylon 2's foot and knees;
- the landing and grate;
- the parked gondola and perch;
- the dead gondola (its head tilts with the swinging body: hold the `*_head` child level in code, or make it a static deco);
- the fang anchor (its post is set back; the zip cable ends on its beam);
- the chairs.

Next, worst first:
1. **The wides' lattice forest:** look at the tower count with fresh eyes. `bays()` already picks a variant per bay, so check what the game draws.
2. **The high deck's game-drawn kinds:** the ice is cyan with ruled ticks, the black ice a blue bar, the planks saturated honey. Skin them or re-tone those kinds (8.11, way out).
3. **`tele_platform_post`:** a plain orange bar (way out). Not started.
4. **`tele_face_c` / `_d`:** still strata (upper wide). Not started.
5. **`tele_level_plate`:** hangs off its leg into the air (a8_dress about line 733). It wants a narrower plate on the leg, or a bracket.
6. **The counterweight columns' cable ends** hang at 721 and 728. Pylon 1's engine mast sits 0.55 m behind its frame.
