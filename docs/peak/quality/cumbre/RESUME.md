# La Cumbre (a11): the first art pass (12-16), where it stands

The brief: `docs/peak/playtest/AREA_PASS_1209.md` "THE LOOK FIRST". The look: `CUMBRE_RULES.md`. The models, in nine sets: `CUMBRE_MODELS.md`.
`contract.py <stem>` prints what a skin must match. **Everything is placed in the draft already** (`a11_dress.py`, skins named in
`a11.py`): when a model lands in the kit it appears, and the block-out's plain shape under it goes.

**Draft:** `PEAK_DRAFT="../Top Dog Viewer/drafts" python tools/peak/areas/a11.py`.
**Shoot:** `python "../Top Dog Viewer/view.py" --area a11 --set all --tag _rN`, plus the stands with no challenge:
11.2b:-372.5,973.9 11.2c:-390.67,974.3 11.2d:-404.4,978.6 11.2e:-355,980.3 11.4b:-340.9,1001.4 11.5b:-368.6,1016.6 11.5c:-350,1022
11.5d:-366,1022.5 11.6b:-357.75,1032.9 11.7b:-400.45,1027.1 11.8b:-402.7,1046.5 11.8c:-409.3,1058 11.9b:-398.5,1061.6 11.10b:-409.5,1066.3
11.11a:-420,1040 11.11b:-452,997.2 11.mz:-388,1017 11.mf:-361,997 (each as `--stand name:x,y`).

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
| 11.11 the cable, the baths, the slide | 8 (rock only) | **8.5** (the baths 9) |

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
