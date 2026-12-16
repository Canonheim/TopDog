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
| 9 frogs' baths, the rope's beam | a11-baths | being made |

## Play changes made with the art (to test after the wiring)
1. **The ring's bounces (11.6)** are upright lines just inside each post (they were slanted): the ropes drawn are the ropes that throw.
2. **The ring's corner posts** are 0.7 m deep (z -0.35..0.35), not 2.4.
3. **The podium (11.10)** is the kit's, at 1.6: steps 1.12 / 1.6 / 0.8 high and 1.4 wide (were 1.0 / 1.6 / 0.6 and 1.8 wide).
4. **The mountain's outline** broken into planes (FACE, TOP in a11.py), still downhill all the way: limp slides off the saddle, the face
   and the gym's bay must end at the balloon (note 287's probe).
5. **The sign's beam** ends on its own legs on the face (the block-out ran it on up to the tower's door). Drawn only.
6. **The frogs' cave** has a ragged roof and walls (its pool, banks, hole, crack and slide where they were).
7. **The trophies** fall as the spawner kind `trophy` (engine 7b051484), same lanes, times and size.

## To check in the game after the wiring
- the double door's leaves (`cumbre_door_leaf`, follower `hinge`), the veil over the machine room, the trolley, the counterweights' chains (`ride`);
- the bell in its new yoke; the side ropes' squash; the heavy bags and the climbing rope (the viewer draws no ropes);
- the lever in front of the new wall; the lights' warmth on the new colours.

## For the Director
- a10's ask done: no white cloud below y 955 east of the face; the seam's own `cumbre_cloud_seam`.
