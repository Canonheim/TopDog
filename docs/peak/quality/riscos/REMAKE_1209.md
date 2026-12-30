# Los Riscos del Viento (a7): THE REMAKE (12-09)

Parker, 12-06 (note 269): "remember that art can change geometry, that is totally fine and expected and should happen.
General game shape will stay the same anyway. Also the art can completely rework this area's look, only the general ideas
need to stay. We have gotten way better at art since the time we did the test in this area, so disregard it and do what we
can to make this place beautiful." He okayed the remake for 12-09. The brief is `docs/peak/playtest/CHANGE_PASS_1205.md`
step 4b. The old pass (the 12-03 to 12-05 `RISCOS_*` rules, `RESUME.md`, `W1..W7_SHEET.jpg`) is history, not the base.

**This thread owns:** `tools/peak/areas/a7.py`, `a7_dress.py`, `tests/peak_a7_*`, a7's section of
`docs/peak/playtest/NEVER_BUILT_1208.md`, and this folder. Other threads work at the same time: touch nothing else.

## Where it stands (resume from here)

| Step | State |
|---|---|
| 1. The design sheet | **PASSED at 9 (r9).** r1 5, r2 6, r3 6.5, r4 7.5, r5 8, r6 8, r7 8.5, r8 8.75, r9 9. |
| 2. The geometry | **DONE.** `a7.py` run (the course file written): the route check 8/8 on the built course; ZFIGHT 0, FLOAT 0, SEAM 0 (DEPTH 1: the west deck stub's skin; SKIN 14, the old pass's 18); lint 419 scripts 0 failed; `--peak --peakrules` 33 PASS, RESULT fails=0; the boulder probe (`tests/peak_a7_boulders.tscn`) true. |
| 3. The models | **DONE.** All twelve rock models landed at 8.5 (table below), synced stem by stem and wired (`a7_dress.REMAKE_SKINS`, one skin deco each at its origin); the never-built models landed too (`riscos_vulture_shadow` 8.5 AGAIN on two engine-side holders, `riscos_haul_tag`, `riscos_rope_tail`, `riscos_deck_stub` and `riscos_bridge_post` re-landed without their baked ends, `burro` with rig nodes). |
| 4. The dressing | **DONE but the fence frame.** Every parked prop placed again on the landed rock (`a7_dress.RESEAT`, each seat found by `tests/peak_a7_seat.py`); the 18 never-built rows built (`never_built()`: 16 built, 2 wait, see `docs/peak/playtest/NEVER_BUILT_1208.md`); note 270's flags checked (R4's flag moved into its wind). Still parked: `riscos_fence_frame` (fitted to the old counter-slope: it floats 0.4 to 1.1 m over the remade one; needs a refit by a maker) and the two boards in the brim's crown. Sweeps: ZFIGHT 0, FLOAT 0, SEAM 0 (a7 and a8; the low and high faces sit 1.5 cm back for the seams). |
| 5. The scenes to 8.5 | **DONE 12-16 in draft (the look pass below).** Before it, 12-09: `tests/peak_a7_look.tscn` shot all 87 frames with steps 3 and 4 in (contact sheet `REMAKE_FRAMES_1209.jpg`); no reviewer has scored them yet. |

**Step 2's findings (the boulder probe):** on the remade gully the boulders first stopped dead behind tread 1's first knob (they
drop off lip 1 nearly straight down onto it), then, with the knobs moved up the tread, flew flat across El Ojo under the
counter-slope's lip into 7.4's keyhole. Two fixes, both in a7.py: tread 1's knobs start 1.9 m up the tread (every reach still
under 1.9 m), and El Ojo's east lip hangs a tooth of flint to 627.4, so every boulder strikes it and falls through the hole. The old
course's boulders reached x -223.2 (the counter-slope's foot) and fell; the remade ones reach -224.7: the danger under rail c is
the same. Also: rail c is back at its old height (lowered 0.2 m it stood in the boulders' path).

## THE LOOK PASS (12-16): done in draft, NOT WIRED, NOT TESTED

Worked by `AREA_PASS_1209.md` "THE LOOK FIRST": the layout is `Top Dog Viewer\drafts\a7.json` (run `a7.py` with `PEAK_DRAFT`), the
models are landed in the kit only. Sheets: `Top Dog Kit\previews\view\a7\*_r1.jpg` (before), `*_r4.jpg` (after); 7.10, z10, zout and a8's in `*_r6.jpg`.

**Every place is at 8.5 or more, no holders.** So are a8's 8.1, 8.2, 8.3, 8.5, 8.6 and 8.7, scored with them (8.11 only compared: unchanged) (the upper fang and
`tele_face`'s foot were this thread's on the Director's word).

| Place | r1 | r3/r4 |
|---|---|---|
| 7.1 | 7 | 8.5 |
| 7.2 | 8 | 8.5 |
| 7.3 | 7 | 8.5 |
| 7.4 | 8 | 8.5 |
| 7.5 | 7.5 | 8.5 |
| 7.6 | 7.5 | 8.5 |
| 7.7 | 7.5 | 8.5 |
| 7.8 | 7 | 8.5 |
| 7.9 | 7.5 | 8.5 |
| 7.10 | 7 | 8.5 |
| z5 La Cornisa's nose (-195, 627) | 7 | 8.5 |
| z6 the lower pocket (-233.4, 635.1) | 7.5 | 8.5 |
| z8 the horn (-183.5, 654) | 7 | 8.5 |
| z10 the stage (-226, 677) | 7.5 | 8.5 (r6) |
| zout the deck (-240, 688) | 7.5 | 8.5 (r6) |
| ztree the dead tree (-231, 616) | 8 | 8.5 |
| zgully the upper pocket (-239.5, 642.7) | 7.5 | 8.5 |

**Landed (kit only):**

| Stem | Score | What changed |
|---|---|---|
| `riscos_shoulder_a` .. `_d` | 8.5 | one receding far cliff in Sculta (`riscos_shoulder_a_pieces.py` writes all four); a's foot goes down behind the stack to 533, d's head stands in front of `tele_shoulder_a`'s foot (702 .. 708). New sizes in a7_dress |
| `riscos_stack_mid`, `_top` | 8.5 | dug backs in the window, the stair tunnel, R7, the shaft, the chimney; the east bulge broken; the bands rough lumps; the straw stars out. Then every cave back pressed behind z -0.5 (cover_check: they stood in the climber's room) |
| `riscos_stack_low` | 8.5 | R1's back dug, the cracks vary; the same pressing |
| `riscos_face_low` | 8.5 | grey-tan cliff, R2 one carved block, the browns in real blocks, the cliff cut away west of x -234 under y 590 (a6's pale wedge: gone at 6.8 and 6.9) |
| `riscos_face_high` | 8.5 | the plug a carved block, the browns in real blocks (`riscos_face_high_relief.py` goes with both faces); a 1 cm bevel out (dotted ink at 7.7) |
| `riscos_brim`, `riscos_shelf` | 8.5 | the bodies grey-tan, nothing clipped |
| `riscos_arch_west` | 8.5 | no cream skirts; the pocket blocks and the tea floor re-drawn |
| `riscos_spire` | 8.5 | its drums turn; deeper (z -5.0) |
| `riscos_grass_tuft` | 8.5 | a real clump, 0.27 deep (Sculta) |
| `riscos_haul_cable` | in scene | dark, matte, tangent to its wheels (Sculta, written by `riscos_haul_cable_path.py`) |
| `riscos_fence_frame` | in scene | three posts refitted to the remade slope (Sculta); the rails are unchanged |
| `riscos_horn_saddle`, `riscos_knob_root` | in scene | new: the rock under a8's pylon foot on the horn; the rock round the gully's last flint |
| `tele_face` (a8's) | in scene | only its foot: a strip, a tongue and a chip out, two blocks with broken feet in (`st_rock_gen.py`, `FOOT_SEED`) |
| `tele_colmillo` (a8's) | 8.5 | the upper fang re-made: twelve big leaning slabs in `st_colmillo_low`'s tones, the same played outline, the 13 holds seated at their old depths (`tele_colmillo_design.py`) |
| `tele_fang_horn` (a8's) | 8.5 | its east side three leaning ranks, no card edge |

**Layout:** `riscos_wheel_backboard` is out (a flat ruled square); `pylon_head_low` at 0.75 on the platform, clear of the stack, its
sheaves in the rope's plane; the two middle scaffold legs stand on needle b's back (their shoes hung in the air); the short front post
runs up into the deck; six haul tags ride the rope; the pennants take `mode="pennants"`. The two boards parked in La Cornisa's crown
stay out for good: the remade crown is solid there.

**Play changes to test** (solids): the two `pocket_step` blocks (`a7.STEPS`; their held top stays at floor + 0.45, at F + 0.2) and the tea
cave's floor (its top uneven by 5 cm). `tests/peak_a7_route.py`: 0 failed. Sweeps: ZFIGHT 0, DEPTH 0, CARD 0, FLOAT 0 (STANDIN counts the
stems not synced yet).

**To check in the game after the wiring:** the six tags riding the rope round the drum and sheaves; the boulders past the new blocks
(`tests/peak_a7_boulders.tscn`); the five tufts leaning in the gust; the pennants; the vulture shadows showing only over the slab; the rails'
slings on the new posts; a8's far line (`tele_far_line`): its feet end in plain sky in the viewer at 7.8 to 7.10, so see that the ranges cover them.

**cover_check's rows that are fine:** `riscos_front_post`, `_short`, `riscos_trail_post` (thin posts in front on purpose),
`riscos_vulture_shadow` (shown only over the slab), `riscos_brim` (lumps between the knobs, z under -0.4), `riscos_stack_mid` (0.7 m2 of
crumbs at the cave jambs).

**Touches left (none holds a place):** the brim's white nose has a plumb west edge; needle a's neck has a few ink crumbs; the last
flint's hook is an even ring; the porch jamb's even strips.

## STOPPED HERE (12-09): history, all done above

1. **a6's seam ask: HALF LANDED.** `riscos_face_high` r6 8.5 PASS (12-09, synced and wired, size 59.89 x 105.2 x 4.6): its body's
   foot now runs at y 589.4 .. 591.2 west of the faces, so a6's dark back rock `forja_flue_back_west` shows again at 6.8 and
   6.9 (a6 asked for 593; at 593 sky showed between them from a6's low cameras, 4 m of depth apart). **Still open:** the pale tan
   wedge through `forja_roof_split` (x -240.1 .. -237.5, y 580.8 .. 584.2) is `riscos_face_low`'s colony cliff, not face_high:
   brief face_low's maker to keep nothing of the cliff visible through the split's throat (behind a6's split, darker or cut).
   (a6's "unskinned brown facets above the crack": every a7 rock solid wears a landed skin since 7a75ffde; their frames were
   most likely shot before the import.)
2. **The scene review (step 5):** a fresh reviewer (AREA_PASS_1209.md step 3's law, `Top Dog Kit\docs\CHANGE_PASS_1205_REVIEWER.md`)
   on `REMAKE_FRAMES_1209.jpg`'s sets (reshoot first: `gdl.sh 600 --path . --audio-driver Dummy res://tests/peak_a7_look.tscn --
   --no-steam --area=a7 --out=DIR` with APPDATA at a scratch folder). Already seen by me, for the first round: a flat dark-brown
   faceted slab east of El Cuerno at z7's zoom/right/up/down and z4's right look: the stage file's solid `st 75` (scree, no skin,
   x -174 .. -150, y 322 .. 684), not a7's: raise it to its owner. Fix holders, re-shoot the sets that changed, to 9.
3. **Step 4's leftovers:** `riscos_fence_frame` is parked (it floats 0.4 to 1.1 m over the remade counter-slope: a maker refits it
   to `riscos_arch_east`); the two boards in La Cornisa's crown are parked; arch_west's maker asks for flat or tilted tops on the
   two `pocket_step` solids and an uneven tea-floor top (they read as rolls / a board).
4. **Two never-built rows wait** (the burros' row is now SKIPPED, Parker 12-09: "dont add donkey animations yet since it will get a new model eventually"; no engine ask, no wiring): the burros' ear and stamp (`burro` has the nodes; ask the engine to let `rig` drive a mover's
   look, then `A.follow("burro", ..., "rig", parts=[{"node": "burro_ear", "do": "twitch", "axis": "z", "amp": 25, "per": 3},
   {"node": "burro_hoof_f", "do": "stamp", "r": 3}])`), and the haul cable's tags (`riscos_haul_tag` landed; `riscos_haul_cable`'s
   sheave arcs must be re-cut onto `pylon_head_low`'s sheaves at one z first, then an E5 belt of about six tags).
5. **Record when done:** the old pass's RESUME.md "Look-around pass (12-09)" with the final sets' contact sheet; REVIEW_LOG rows.

Checks at the pause (commit 7a75ffde and this one): `tests/peak_a7_route.py --built` 8/8; sweeps a7 and a8 ZFIGHT 0, FLOAT 0,
SEAM 0; lint 424 scripts 0 failed; `res://tests/battery.tscn -- --peak --peakrules` fails=0. (The boulder probe was last run
before the models: the rock models don't change collision, so it stands.)

**To resume the geometry work:** read this page, then run the sheet and the route check:
```
python docs/peak/quality/riscos/remake_sheet.py --old=<a copy of the 11-13 a7.json>
python tests/peak_a7_route.py --old=<the same copy>
```
The old course is git's `stages/peak/course/a7.json` at 127b596b (copy it out with `git show 127b596b:stages/peak/course/a7.json`).
The sheet's reviewer brief is the r4 prompt in the session; its verdicts are below.

## How the new rock is made (a7.py)

- **Every hold, rope, mover, wind and move end stays** (7.5's pegs and 7.6's knobs moved on purpose, every reach under 1.9 m:
  see the route check). The joins with a6 (the door, x -230, 578 .. 586) and a8 (the deck, 688, x -250 .. -236) are exact.
- **Each mass is a designed control outline** (`BALCON`, `FACE_LOW`, `FACE_HIGH`, `R6ROOF`, `TOWER` and its caves, the keyfin,
  `CORNICE`, the arch's two masses, the needles, the horn), tagged per edge: `K(x, y)` keeps the edge from that point exact
  (joins, hidden seams, cave mouths), `T(x, y)` makes it a walkable top, `S(x, y)` a soft one (headroom), bare points free.
- **`rag()`** breaks every free edge into facets 0.8 to 1.1 m long, each point set off as a block standing in or out
  (alternating), and cuts every corner (no right angles). It does not move near a hold (`PINS`).
- **`top_strip()`** lays every walkable grip top as worn beds 1.5 to 3.6 m long, stepping 6 to 10 cm and tilted up to 2.5
  degrees; a bed under an exact pin passes through it, a bed under a soft pin (`SOFT`: anchors, burros' feet, landings) sits
  1 to 6 cm low.
- **`road()`**: the boulders' roads (the treads, the counter-slope's facets, R6's roof) sag with one hop each.
- **The bodies** (`a7_dress.BODY_CTRL`): the big silhouettes behind the play space (the stack rising out of the throat, the arch's
  far walls, the spires, the horn's stalk, the shelf's back wall, the colony's cliff, the face's body), broken by `rag()` in
  `a7._bodies()`; the stack's is split into its three models along jagged seams. `CRACKS` is the plane map for the painters.

## The route check: `tests/peak_a7_route.py`

Eight checks: kept (everything but the declared moved holds), held (every move end on grip, every anchor on a top), clear (kick
arcs, still-air flings, the vultures' body boxes against rock), the east face (never east of x -204 under the cornice),
natural (no exposed straight rock edge over 1.5 m, no square corner) and no rulers (no 3 m of exposed rock within 0.1 m of its
chord; a top may stay level 4 m), and the bodies too (the same two rules where a body stands clear of the near rock). And no long leans (no 8 m within 0.4 m of its chord, near or body,
where seen; the boulders' road, the chimney's walls and the peg stair kept). All eight pass as of round 7.

## The model list (step 3; one maker per model, reviewer gate 8.5, `land.sh`; at most three at a time)

Each rock model is its near skin (the course's solids with that skin) and its body behind in ONE piece:

| Stem | What | Notes |
|---|---|---|
| `riscos_shelf` | El Balcon, its walk, its back wall (two leaning slabs) | |
| `riscos_face_low` | the lintel, the slab, R2, the buttresses, the colony's cliff | |
| `riscos_face_high` | R6, the boulders' roof, the high face's buttresses, the plug, the face's body | |
| `riscos_stack_low` | the tower to 624, the crack, R1; the stack's body to its first seam | |
| `riscos_stack_mid` | 624 .. 656: the window, the stair tunnel, R7, the corbel; the body to ~646 | |
| `riscos_stack_top` | the fins, the chimney, the porch, the crown; the body over ~646 | |
| `riscos_keyfin` | the blade and R3; its body as the keyhole's jambs | |
| `riscos_brim` | La Cornisa, its nose; its body (the root block, the pendant) | |
| `riscos_arch_west` | the gully, its pockets, the tea cave's floor; the far wall | the tea cave room (`riscos_tea_cave`) to be judged |
| `riscos_arch_east` | the counter-slope, the vault; its far wall | |
| `riscos_needles` | both needles' tops and bodies (the hoodoo, the blade) | |
| `riscos_spire` | El Cuerno, its top, its stalk | |
| `riscos_vulture_shadow` | never-built a7.2 (E8) | engine item E8 not landed |
| `riscos_haul_tag` | never-built a7.10 (E5 belt) | engine item E5 not landed |
| `riscos_rope_tail` | never-built a7.4 (E5 sway); `riscos_deck_stub`, `riscos_bridge_post` re-landed without their baked ends | |
| `burro` re-made | never-built a7.7: nodes `burro_ear`, `burro_hoof_f` (E10) | engine item E10 not landed |

Kept only if the reviewer passes them against the new sheet: `riscos_dead_tree` (its held outline is its model's), the bull
wheel (a solid disc, note 277), the flint knobs, the station's built pieces.

## Step 3's makers (12-09): every model's verdict

| Stem | Final | Notes for wiring (done) |
|---|---|---|
| `riscos_stack_low` | r6 8.5 PASS | seam 0 with stack_mid; size 28.86 x 87.18 x 4.8 |
| `riscos_shelf` | r4 8.5 PASS | the walk within 2.7 cm |
| `riscos_brim` | r4 8.5 PASS | two planks inside its crown (parked) |
| `riscos_stack_mid` | r2 8.5 PASS | |
| `riscos_arch_west` | r4 8.5 PASS | the tea floor's west tip added as a solid; asks: give the two `pocket_step` solids flat or tilted tops (they read as rolls), an uneven tea floor top (open) |
| `riscos_face_low` | r4 8.5 PASS | |
| `riscos_stack_top` | r3 8.5 PASS | |
| `riscos_face_high` | r3 8.5 PASS | `riscos_front_post_short` moved off its buttress |
| `riscos_arch_east` | r2 8.5 PASS | rail b lowered 0.4 m; the fence frame floats (parked) |
| `riscos_keyfin` | r3 8.5 PASS | |
| `riscos_needles` | r6 8.5 PASS | needle b's snapped corner made lower than the sheet (it read as a horn) |
| `riscos_spire` | r3 8.5 PASS | |
| `riscos_vulture_shadow` | r2 8.5 AGAIN | holders engine-side: E8 pops it on and off whole (no fade); vulture2's shadow is placed 1.2 m higher on the same plane |
| `riscos_haul_tag` | r2 8.5 PASS | not wired: the cable's sheave arcs miss the pylon's |
| `riscos_rope_tail` (+ deck stub, bridge post) | r3 / r1 / r1 8.5 PASS | six tails hung; a9 places the post twice: its two tassels are gone (a9's owner may hang tails at (-297.39, 787.192, -1.45) and (-304.91, 787.192, -1.45)) |
| `burro` | rig2 8.5 PASS | not wired: rig follows decos, the burros are movers |

## For other owners (not this thread's files)

- **a6 (COURSE-a6):** the r3 reviewer saw a6's own box rock (about x -244 .. -232, y 566 .. 582) in 7.1's frame, from the
  a7 side. a7's low face now comes down onto a6's crack roof and flue crown, so no sky shows under it.
- **a8 (COURSE-a8):** a rectangle of a8's at the top right of a7's upper frames.

## Sheet reviews

| Round | Score | Verdict | The holders, in short |
|---|---|---|---|
| r1 | 5 | AGAIN | the masses within a metre of the old outlines with wobble on top: the tower a column, the arch two wedges, the gully a staircase, box holes, the top two sausages, carrots, the horn a pole, straight west ends |
| r2 | 6 | AGAIN | rulers made of short segments; the tower a pole in a halo; five carrots; the stalk a tube; the cornice a wedge; R6's roof the old triangle; the shelf's back wall a staircase |
| r3 | 6.5 | AGAIN | the crack face plumb; the block over the tunnel a triangle; the window's box roof; the fins planks; the cornice a wedge; keyfin and horn carrots; bodies plumb ribbons; the face's flat foot over sky |
| r4 | 7.5 | AGAIN | the near rock passes; the bodies are offsets and stairs of the rock in front (the stack a tiered cake of plumb strips, the arch walls stairs, the colony parallel to the slab); the cornice back and counter-slope still read straight; the slab one diagonal; the low face's east edge plumb 606-626; two lines of control points were inside comments (fixed) |
| r5 | 8 | AGAIN | the a6 door framed by straight lines (the back wall's plumb end, the colony's flat foot, a gable on a6's roof); the stack's model seams level; a thin spike at the middle block's foot; R5's stair white boxes. Touches: the plug, needle b's cap, the horn's foot, the halo beside the low face, a second break in the counter-slope; the route check to walk the bodies too (added: check 7) |
| r6 | 8 | AGAIN | the bodies' silhouettes long straight leans with crinkle (the stack's west edge 38 m, its east runs, the stalk, needle b a plank); La Cornisa buried in the stack's body (no silhouette). Fixed in r7: the stack's east side cut back behind the brim as a fallen block's scar; blocks on both stack edges; the stalk's drums with offset joints; needle b tapered and kinked; check 8 (no 8 m lean within 0.4 m) |
| r7 | 8.5 | AGAIN | the near column 577-600 a post (both faces plumb); El Cuerno a club on a stick (a 2.5 m neck under an 8 m knuckle, the near rock a gourd). Touches: the brim body's lip under the roof; the stack's top block not leaning; the fins' feet; the keyfin body's tail; the scar's plumb strip; check 8 on the designed outlines too. All done in r8; the makers' rules written (REMAKE_RULES.md) |
| r8 | 8.75 | AGAIN | one holder: El Cuerno's stalk above 595 a plumb pole under a zigzag. Done in r9: drums set back or overhung 1.4 to 2.2 m by turns, a 2 m by 7 m flake, the joints in the plane map; the column's block faces lean; the chimney's east wall stands out as a rib; the keyfin's tip angular; the brim's lumps in the skin's back half, behind the hand's path |
| r9 | **9** | **PASS** | no holders. Touches done before building: El Cuerno's head hooked east 1.6 m with its west face leaning in; the east fin above the porch broken; La Cornisa's skin lumps drawn dashed (SKIN_HINTS). Left for the makers' briefs: the a6 boxes are COURSE-a6's |
