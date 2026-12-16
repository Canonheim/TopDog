# Las Aguas Negras (a2): where the art passes stand

Every scene passed at 9 at the FIXED camera on 11-21 (`AGUAS_AT_9.jpg`, REVIEW_LOG 8288273a). Rules:
`Top Dog Kit\docs\AGUAS_MASONRY_RULES.md`.

## THE LOOK FIRST (12-16): DONE, every place at 8.5 or more (draft only: not wired, not tested)

Shot and judged in the Top Dog Viewer from the draft layout, three scene reviews by fresh reviewers (r5, r7, r8). This
replaces every "next" below. Contact sheet: `LOOK_1216_r11.jpg` (this folder).

| Place | r5 | r7 | r8 | | Place | r5 | r7 | r8 |
|---|---|---|---|---|---|---|---|---|
| 2.1 | 7.9 | 8.2 | 8.5 | | 2.8 | 7.0 | 8.0 | 8.5 |
| 2.2 | 8.3 | 8.6 | 8.6 | | 2.9 | 7.2 | 8.2 | 8.5 |
| 2.3 | 8.4 | 8.6 | 8.6 | | 2.10 | 8.2 | 8.6 | 8.6 |
| 2.4 | 7.8 | 8.3 | 8.5 | | 2.11 | 8.0 | 8.2 | 8.5 |
| 2.5 | 8.2 | 8.6 | 8.6 | | z4 | 7.5 | 8.4 | 8.6 |
| 2.6 | 7.3 | 8.3 | 8.6 | | z10 | 8.2 | 8.1 | 8.5 |
| 2.7 | 7.2 | 8.3 | 8.5 | | | | | |

**Models landed in the kit (each 8.5 at its maker's gate; NOT in `kit/models`):** the roofs `aguas_flume_roof`,
`aguas_charco_roof`, `aguas_desague_mass`, `aguas_presa_roof`, `aguas_lake_vault`, `aguas_works_roof`, `aguas_tuberia_roof`,
`aguas_reach_roof`; the beds `aguas_borde_bed`, `aguas_race_bed`, `aguas_tail_bed`, `aguas_charco_bed`; `aguas_presa_dam`,
`aguas_well_back`, `aguas_well_collar`, `aguas_lift_shaft`, `aguas_exit_shaft_lining`, `aguas_pipe_mouth`,
`aguas_cadenas_back_wall`; new: `aguas_east_deep_wall`, `aguas_charco_landing_pier`, `aguas_riser_elbow`, `aguas_floor_teeth`.
Generators: `Top Dog Kit\source\aguas_roofs_design.py`, `aguas_deep_design.py`.

**Course:** the four new stems placed; the pipes' loose ends closed (two elbows; the tank pipes run on behind the roof); the
three hopper plates out (modelled inside out, never seen; turned round they read as books).

**To check in the game after the wiring:** the pier under 2.8's west deck (drawn only, z -1.2 .. -0.4: a swimmer passes in front of
it); `cut_below` on 2.1's pier and east wall (the viewer draws their feet, the tub's water and the cut hide them); the falls
past the well's collar.

**Touches left (hold nothing):** `aguas_charco_bed` x -305 .. -297, y 109 .. 113, three smooth facets in a V (2.7's zoom, low
left); `aguas_reach_bed`'s west end below y 137, old flat bedrock; a navy panel right of 2.7's pool. (The
two small red ends at (-314.2, 115.45) and (-314.2, 116.25) are the iron rungs up to the deck: holds, they stay red.)

## Look-around pass (12-09)

The area pass of `docs/peak/playtest/AREA_PASS_1209.md` (note 245): a2 has no never-built rows, so this is the look-around
only. Reviewer brief: `Top Dog Kit\docs\CHANGE_PASS_1205_REVIEWER.md` plus the pass's law (judge close, zoom and the four
looks: no card edges against the void, no backs of walls, no gaps between areas, no stand-ins, no empty slabs, nothing
floating) and the house law (no stripes, no strata, no ruled rows).

**The frames:** `tests/peak_a2_look.tscn` (on `tests/peak_a1_look.gd`): each challenge at its anchor and each camera zone
no anchor lies in (z4 the climb between 2.5 and 2.6, z10 the reach before La Presa): close, zoom, left, right, up, down.
`bash gdl.sh 900 --path . --audio-driver Dummy res://tests/peak_a2_look.tscn -- --no-steam --out=DIR`, APPDATA pointed
at a scratch folder.

### Round 1 (scene review, 12-09): no set at 9

| Set | r1 | Holders (owner) |
|---|---|---|
| 2.1 | 8 | the east dark card's flat field and the body's tan past it (course); aguas_borde_bed's flat slab and level ledge |
| 2.2 | 7.5 | aguas_race_bed's black end box; aguas_borde_bed; the first cascade a thin pale line (course); aguas_charco_bed strata |
| 2.3 | 8 | aguas_race_bed; aguas_borde_bed |
| 2.4 | 8 | aguas_works_roof's hole onto a flat field; the east card (course) |
| 2.5 | 8.5 | aguas_works_roof's hole |
| 2.6 | 7.5 | aguas_works_roof's hole; aguas_desague_mass strata |
| 2.7 | 7 | strata (aguas_desague_mass, aguas_charco_roof, aguas_charco_bed); aguas_well_back's flat slabs and see-through foot |
| 2.8 | 6.5 | strata (aguas_flume_roof, aguas_tail_bed); aguas_well_back |
| 2.9 | 6.5 | strata (aguas_flume_roof, aguas_tail_bed, aguas_weir_pool_mass); the pipe hall's spill a thin line (course) |
| 2.10 | 6.5 | strata (aguas_reach_bed, aguas_weir_pool_mass); the thin spill (course); aguas_tuberia_roof a ruled box |
| 2.11 | 7 | the dam's leak with no source (course); aguas_presa_dam's flat face; aguas_reach_bed strata; aguas_presa_roof's violet band |
| z4 | 7.5 | aguas_works_roof's hole; aguas_desague_mass strata |
| z10 | 7.5 | aguas_reach_bed strata; aguas_reach_roof a ruled box |

### Done

- **Course (a2.py):** the east dark card (z -8.8) carried east to x -178 (the body's tan strip at 2.1's and 2.4's right);
  the first cascade keeps 0.9 m of body and the pipe hall's spill 0.7 m (thin pale lines in the looks); the dam's leak
  falls from the roof's soffit (170), not from mid-air (166).

- **Models (a maker, 12-09, note 245; all landed and synced to kit/models, wiring unchanged):** `aguas_tail_bed` (r1 8.5),
  `aguas_reach_bed` (r1 8.5), `aguas_weir_pool_mass` (r2 8.5), `aguas_charco_bed` (r4 8.5): the level bands under the river
  gone, coursed masonry in bays on benches over broken bedrock (one designer: `Top Dog Kit\source\aguas_tail_bed_design.py`).
  Judged on predicted frames only. Its maker also found: `aguas_presa_dam`'s foot below 145.5 one flat field (2.11
  down); `aguas_borde_bed`'s old bands where it meets the charco's lip (z13 left, 1.12 up); `aguas_flume_weir_lip` a
  plain near-black block in front of the tail bed (2.8 down x 780-808).

### WHERE THE PASS STOPPED (Parker's pause, 12-09, usage at 90%)

Round 2's frames (`scratchpad look/a2_r2`: the course fixes in, before the four beds) were shot but not reviewed. Every set
is still at its round 1 score.

### Next (in order)

1. `bash gdl.sh 600 --headless --path . --import` (the four beds are synced, not imported), shoot round 3
   (`tests/peak_a2_look.tscn -- --no-steam --out=DIR`, APPDATA at a scratch folder), a fresh scene review.
2. The makers still owed (two at a time, `CHANGE_PASS_1205_MAKERS.md`, note 245, "seen at the zoom-out and the stick's
   reach too"), by how many sets they hold: the masses above the river (`aguas_flume_roof`, `aguas_desague_mass`,
   `aguas_charco_roof`; 2.6 to 2.9, z4), `aguas_works_roof` (its hole onto a flat field: 2.4, 2.5, 2.6, z4),
   `aguas_borde_bed` (flat slab, 30 m level ledge: 2.1, 2.2, 2.3), `aguas_race_bed` (black end box: 2.2, 2.3),
   `aguas_well_back` (2.7, 2.8), the roofs drawn as ruled boxes (`aguas_tuberia_roof`, `aguas_reach_roof`),
   `aguas_presa_dam`, `aguas_presa_roof`, `aguas_flume_weir_lip`, and past `aguas_east_far_wall`'s east end the area's
   dark card reads as a flat field (2.1 right, 2.4 right: carry the far wall or rock east to about x -190).
3. Then lint, `--peak --peakrules`, the sweeps, and the contact sheet of the final sets here.

### (the plan as written before the pause)

- Makers (two at a time, `CHANGE_PASS_1205_MAKERS.md`, note 245, "seen at the zoom-out and the stick's reach too"): the
  strata masses (`aguas_flume_roof`, `aguas_tail_bed`, `aguas_desague_mass`, `aguas_charco_bed`, `aguas_charco_roof`,
  `aguas_weir_pool_mass`, `aguas_reach_bed`), `aguas_works_roof` (the hole), `aguas_borde_bed`, `aguas_race_bed`,
  `aguas_well_back`, `aguas_tuberia_roof` / `aguas_reach_roof`, `aguas_presa_dam`, `aguas_presa_roof`.
- Round 2 frames and review after the course fixes and whatever lands.

Contact sheet of the last frames shot (round 2, before the four beds): `LOOK_1209_r2.jpg` (this folder).
