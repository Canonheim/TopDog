# La Cumbre (a11): the first art pass (12-16), where it stands

The brief: `docs/peak/playtest/AREA_PASS_1209.md` "THE LOOK FIRST". The look: `CUMBRE_RULES.md`. The models, in nine sets: `CUMBRE_MODELS.md`.
`contract.py <stem>` prints what a skin must match. **Everything is placed in the draft already** (`a11_dress.py`, skins named in
`a11.py`): when a model lands in the kit it appears, and the block-out's plain shape under it goes.

**Draft:** `PEAK_DRAFT="../Top Dog Viewer/drafts" python tools/peak/areas/a11.py`.
**Shoot:** `python "../Top Dog Viewer/view.py" --area a11 --set all --tag _rN`, plus the stands with no challenge:
11.2b:-372.5,973.9 11.2c:-390.67,974.3 11.2d:-404.4,978.6 11.2e:-355,980.3 11.4b:-340.9,1001.4 11.5b:-368.6,1016.6 11.5c:-350,1022
11.5d:-366,1022.5 11.6b:-357.75,1032.9 11.7b:-400.45,1027.1 11.8b:-402.7,1046.5 11.8c:-409.3,1058 11.9b:-398.5,1061.6 11.10b:-409.5,1066.3
11.11a:-420,1040 11.11b:-452,997.2 11.mz:-388,1017 11.mf:-361,997 (each as `--stand name:x,y`).

## THE OASIS, 12-16 (11.11 made new: CHUTES_1216.md section 1)
Parker: "design the frog oasis now and do the art pass on it. It should be a good looking place, not just a box." The old bath house is gone (its
frog, arch and tiles live on in the new one). **The models are landed in the kit and placed in the draft; nothing is wired or tested.**

**The design.** One focal point: the great frog in its red arch, in the daylight that falls from the crack. Warm (lanterns, stone, green) against the cold navy
rock, with ice and snow at the crack's lip and green just under it. Three depths: the rim, the banks and hanging green (z -1.3 .. 1.2); the terraces, the frog and the two palms (z -1.9 .. -6);
a pale hazy garden behind (to z -8). West: the waterslide under its lantern arch. East: the hammock and the champions' trunk. The layout drawing: `OASIS_1216_LAYOUT.jpg`.

| Stem (zero at x -427, y 1006) | What | Triangles |
|---|---|---|
| `cumbre_bath_grotto` (z -1.25) | the deep hollow: wet rock, the far garden, the painted daylight, the green in the cable's hole | 7,900 |
| `cumbre_bath_terraces` (z 0) | ten travertine bowls running over, the great frog and its broken arch, the garden's ground | 24,900 |
| `cumbre_bath_pool` (z 0.05) | the two HELD banks (tops y 2.4), the HELD bowl of the bed, boulders, lilies, the rubber pug | 14,300 |
| `cumbre_bath_slide` (z 0) | the glazed chute to s 12.7 (then `chute_frog_flank`, the FROG thread's), the lantern arch, the frogs' sign | 10,900 |
| `cumbre_bath_rim` (z 0) | ice, icicles, hanging leaves, strands and flowers on the cave's own edge; the snow bank over the crack | 18,600 |
| `cumbre_bath_souvenirs`, `frog_wave`, `frog_dive`, `frog_coco`, `frog_towel`, `frog_hammock` | the champions' trunk; the frogs' life | 1,800 to 3,100 each |
| `cumbre_rock_west` | the same slabs, the cave, the bowl and the slide's broken roof cut out of it (`cumbre_rock_build.py` OASIS, BOWL, CHIPS) | 10,800 |

Sources: `Top Dog Kit\source\<stem>_design.py` (all on `cumbre_oasis_lib.py`; the frogs on `cumbre_oasis_frogs.py`); the old ones are kept as `*_landed1*`.
**The cave's outline is in three places and must match:** a11.py `OASIS`, `cumbre_rock_build.py` `OASIS`, `cumbre_oasis_lib.py` `OP` (the bed: a11.py `BED`, the pool's `BED`, the rock's `BOWL`).

**The gate: every view at 8.5 or more** (a fresh reviewer, r15; the sheet, `OASIS_1216_SHEET.jpg`, is r16: the same with the daylight run up to the crack and a box
corner off the crest, the review's two touches).

| View | Close | Zoom | Left | Right | Up | Down |
|---|---|---|---|---|---|---|
| on the west bank (11.11) | 8.8 | 8.6 | 8.5 | 8.5 | 8.5 | 8.5 |
| in the pool (11.11p) | 9.0 | 8.7 | 8.5 | 8.5 | 8.5 | 8.5 |
| over the cable's hole (11.11a) | 8.5 | 8.6 | 8.5 | 8.5 | 8.5 | 8.8 |
| on the slide (11.11b) | 8.5 | 8.6 | 8.5 | 8.5 | 8.5 | 8.5 |
| wide | 8.7 | 8.5 | 8.5 | 8.5 | 8.5 | 8.5 |

Touches left: the far palm right of the arch reads as bits of leaf; the east palm's bark bands are even (the kit's `palm_b`).
Sweeps: FLOAT 0; NEAR finds nothing of the oasis that blinks; z-fight 0 in all twelve models. To shoot it again: `--set 11.11 --stand 11.11p:-426.5,1008.2
--stand 11.11b:-440.5,1001.5 --stand 11.11a:-423,1023`, and `--at -430,1010 --half 18` for the wide one (the viewer draws no water).

**Play changes, to test after the wiring**
1. The cave's air is bigger: west over the slide's start (to x -440.6), up round the crack's foot. All slick rock, out of reach of the banks.
2. The pool's bed is a bowl: 1005.4 at its deepest (was flat at 1006.6), rising in the last metre at each end to 1007.5 (west) and 1007.3 (east). **The brief said
   1006.6 or lower all the way; it is higher within 0.6 m of each bank.** Test the drop from the cable's hole (x -424.3 .. -421.7) into the east end, and climbing out on both sides.
3. The oasis's camera sits 0.7 m higher (bias y 1.0 to 1.7). The room's dark is 0.12 (was 0.25). The drawn water runs back to z -3.3.
4. Unchanged: the cable, the hole, the crack's width, both banks' tops and edges, the water's level and reach, the slide's line.

**What the viewer can't show: look in the game**
- the pool's real water: over the lilies (y 1008.2), the rubber pug and the soaking frog; the tint on the bed; its back edge (z -3.3) under the bowls;
- the steam (pool, terraces, the hole), the gold motes in the daylight, the drips at the crack; the keeper frog's wave (`sway`), the second croak (x -436.7);
- the lights' warmth together: the crack, the great frog, the lanterns west and east, the glow up the cable's hole;
- the painted waterfalls stand still. If that reads as ice beside the moving pool, lay `waterfall` ribbons over them.

**For the FROG thread / the Director:** `chute_frog_flank` lies 11 mm off `cumbre_rock_west` at x -463 .. -451, y 959 .. 993, and will blink (sweeps.py near a11): move the flank's piece 3 cm.
The seam between the two threads: my chute's rim and gutter end at s 12.7 (about x -446.7, y 1000.2), theirs starts there; its painted back runs on behind theirs to the flank.

## The sets
| Set | Maker | State |
|---|---|---|
| 1 mountain | a11-rock | LANDED 12-16, all 8.5 (`source/cumbre_rock_build.py` writes all five) |
| 2 stadium | a11-stands, a11-ring | LANDED 12-16, all 8.5 |
| 3 winners' stand, announcer, bridge | a11-winners | LANDED 12-16, all 8.5 |
| 4 trophy tower | a11-tower | LANDED 12-16, all 13 at 8.5 |
| 5 station | a11-station | LANDED 12-16, all 9 at 8.5 (with `cumbre_exit_door`) |
| 6 machine room | a11-machine | LANDED 12-16, all 10 at 8.5 |
| 7 sign, turnstiles, booth | a11-sign | LANDED 12-16, all at 8.5 (with the frogs' cable, post and trolley) |
| 8 gym | a11-gym | LANDED 12-16, all 10 at 8.5, and the practice ring |
| 9 frogs' baths, the rope's beam | a11-baths | LANDED 12-16, all 3 at 8.5 |
| the four ladders, the chains' beam | a11-ladders | LANDED 12-16, all 5 at 8.5 |

## The places: DONE, every one at 8.5 or more
The sets: `LOOK_1216_SHEET.jpg` (a row a place: close, zoom, left, right, up, down). REVIEW_LOG rows `a11 11.x`, r5 and r6. Before: r0, the plain block-out, looked at but not scored.

| Place | r5 | r6 (final) |
|---|---|---|
| 11.1 the station | 8 | **8.5** |
| 11.2 the machine room and hallway | **9** | no worse |
| 11.3 the fallen sign | **8.5** | a little better |
| 11.4 the turnstiles | 8 | **8.5** |
| 11.5 the gym | 8 | **8.5** |
| 11.6 the stadium | **9** | a little better |
| 11.7 the broken bridge | **8.5** | a little better |
| the saddle | 8 | **8.5** |
| the face under the gym | **8.5** | a little better |
| 11.8 the trophy tower | **8.5** | the same |
| 11.9 the announcer's box | 8 | **9** |
| 11.10 the winners' stand | **9** | the same |
| 11.11 the cable, the baths, the slide | 8 (rock only) | **8.5** (the baths 9); made new since: "THE OASIS, 12-16" |

**Touches left** (none a holder): 5 m of level join with the ridge east of the last slab (11.1); the east ramp's chains have no ring plates at the deck, the
lift's sheave is a plain disc (11.4); twin weight stacks, the rope beam's end is pale (11.5); one square cut in the drift at the first stilt (the saddle); the
horn's neck passes behind the ladder (11.9); the pool's back coping is as pale as the held banks, the light patch on the cave's right is two ovals (11.11); two
matching boulders at the tower's foot; ST's spire has one ruled front corner.

**Sweeps on the last draft:** FLOAT 0. NEAR (what the camera sees) 11, none that blinks; BUTT 1 (the booth's deck and the booth: solid behind). ZFIGHT 2,
both where the rock skins lap: west with saddle (z 0.54, 0.55 m2) and saddle with face (z -0.09, 2.2 m2). NEAR finds those laps 26 mm or more
apart where they show. Four other depths for the saddle were tried: ZFIGHT never reached 0, and at the last one NEAR did find blinking, so it stays at
z 0. **Look at x -418 and x -372 in the game.** DEPTH 2 is the two weight stacks in front of the gym's wall.

**Cost:** 83 `cumbre_` stems plus 10 of the kit's, 143 placements, about 441,000 triangles and 540 meshes over the whole summit (a10: 65,000). Only what is near the
camera is drawn, but measure the frame time at the stadium and the gym first. The meshes of a file were split only to keep faces apart; they can be merged.

## Play changes made with the art (to test after the wiring)
1. **The ring's bounces (11.6)** are upright lines just inside each post (they were slanted): the ropes drawn are the ropes that throw.
2. **The ring's corner posts** are 0.7 m deep (z -0.35..0.35), not 2.4.
3. **The podium (11.10)** is the kit's, at 1.6: steps 1.12 / 1.6 / 0.8 high and 1.4 wide (were 1.0 / 1.6 / 0.6 and 1.8 wide).
4. **The mountain's outline** broken into planes (FACE, TOP in a11.py), still downhill all the way: limp slides off the saddle, the face
   and the gym's bay must end at the balloon (note 287's probe).
5. **The sign's beam** ends on its own legs on the face (the block-out ran it on up to the tower's door). Drawn only.
6. **The frogs' cave** has a ragged roof and walls (its pool, banks, hole, crack and slide where they were).
7. **The trophies** fall as the spawner kind `trophy` (engine 7b051484), same lanes, times and size.
8. **The slide's lip** at the frogs' west bank (x -436..-435.2) is slick, as it is painted (it was held).
9. **The winners' last step:** the reaches onto the podium were re-written for the new steps (0.8, then 1.6): lint them.

## To check in the game after the wiring
- the double door's leaves (`cumbre_door_leaf`, follower `hinge`), the veil over the machine room, the trolley, the counterweights' chains (`ride`);
- the gears: 22, 18 and 24 teeth, meshing only if all three start at angle 0 together;
- the double door SHUT (nobody has seen it: the viewer only shows it open);
- the steam on the pool and out of the hole, the pool's water against the painted spout's foam (y 1008.2), the croaks;
- the bell in its new yoke; the side ropes' squash; the heavy bags and the climbing rope (the viewer draws no ropes);
- the lever in front of the new wall; the lights' warmth on the new colours.

## For the Director
- a10's ask done: no white cloud below y 955 east of the face; the seam's own `cumbre_cloud_seam`.
