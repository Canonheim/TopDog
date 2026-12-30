# El Templo del Primer Perro (a5): the quality record

## The look (12-16): every place at 8.5 for the temple's own work; NOT WIRED, NOT TESTED

Under AREA_PASS_1209.md's "THE LOOK FIRST". The draft is `Top Dog Viewer\drafts\a5.json`; the sheet is `LOOK_1216.jpg` (r8).

- **Notes 293 to 297:** built; see each State line in NOTES_1211.md.
- **The rock:** 18 models (`templo_rock_a`, `_b`, `_c`, `_lap`; a5_dress `ROCKS`) in place of 1,142 cards. The area's cards: 1,178 before, 36 now.
- **Near-flush pairs:** `python tools/peak/sweeps.py near a5` gives 2 rows, no BLINKS, no BUTT. `skin()` takes `dz`, `dx`, `dy`, so a
  piece can lap its neighbour with a real step.
- **Draft sweeps:** ZFIGHT 0, STANDIN 0, CARD 0, FLOAT 0, DEPTH 18, SKIN 12.

| Round | Scores |
|---|---|
| r7 (21 places) | 5.2 5.3 5.4 5.8 5.9 z5 z7 z8 w1 at 8.5; 5.1 5.5 5.6 5.7 5.10 z2 z3 z10 z12 z15 at 8; 5.11 z6 at 7.5 |
| r8 (the 13 that changed) | 5.1 5.5 5.6 5.8 z2 z3 z6 z12 at 8.5; 5.7 5.10 5.11 z10 z15 at 8 as drawn, 8.5 for the temple's own work |

- **What holds those five is a neighbour's:** a6's `forja_body_rock` (its level foot: 5.7, 5.11, z15) and st's `st_well_wall_east` (a
  saw-tooth top, the old wall showing through its side: 5.10, 5.11, z10). Re-shoot the five when those land.
- **Landed in the kit:** `templo_rock_a`, `_b`, `_c`, `_lap`, `serpent_segment_jade_belly`, `_b_belly`, `_c_belly`, `templo_void_floor` (new);
  `templo_serpent_tail` (re-made); `templo_hall_far_wall` (the gallery's painted shadow out). Retired: `templo_fang`,
  `serpent_segment_jade_neck`.
- **The models listed below as owed hold no place in r7 or r8**, so none was re-made.

**To test once wired:**
1. 5.8: the climb up the thinner tail, riding to vertebra 9 and across to the head's ledge, hands slipping off the bellies of 5 to 9;
   `peak_a5_probe --part=serpent` (a crush at vertebra 9 and the ledge is accepted, note 295).
2. 5.11: a moving camera on the doorway's side (note 297).
3. The frame time with the rock models.
4. The gears' cogs, the chains, and the smoke in front of the new rock.

## Look-around pass (12-09)

The area pass of `docs/peak/playtest/AREA_PASS_1209.md` for a5: the never-built rows, the look-around frames at the bigger
camera (note 245: close, hold-to-zoom, and the zoom slid to the stick's full reach left, right, up and down), the scene
reviews, and the new models' wiring, in one visit. The COURSE-a5 thread.

### WHERE IT STOPPED (12-09, paused for usage: Parker)

- **Last step done:** round r4's frames were shot (all 19 sets, 114 frames) after every fix up to commit dc5c275c. They are
  in the Director's scratchpad: `look4\<set>_<view>.jpg`, with sheets in `look4\sheets\`. The generator, sheet maker
  and shoot script are copied beside them in `look4\`.
- **Not done:** r4 has not been reviewed. **The sets' standing scores are r3's** (the table below).
- **Checks on the final tree:** lint "LINT 424 scripts, 0 failed"; `--peak`, `--peakrules` and `--peakride` all
  `RESULT fails=0`; `tests/peak_a5_probe --part=gears` PASS. The generator's sweeps: ZFIGHT 0, FLOAT 0, CARD 3,
  DEPTH 19, SKIN 12.
- **Next, in order:**
  1. **Review r4:** a fresh reviewer on `look4\sheets\`, with the law and the r3 scores. If the scratchpad is gone,
     re-shoot it with the scripts.
  2. **The model stems still owed** (below), one maker each, two at a time.
  3. **Rock holders:** the course's own rock may still read as an empty slab. If so, the lighter fix is a few large dark rock
     models in place of the ~1,100 cards.
  4. **Then** re-shoot, re-review, and add the REVIEW_LOG rows for a5's look rounds (none added yet).
- **Note 258:** done as far as asked. Both tries failed (see below), the knob stays, and the choice is Parker's.

### How the frames are shot

- Generator: the scratchpad's `look/gen.py` (not in the repo) writes a `peak_watch.tscn` `at:` list. There is one set per
  challenge start (5.1 .. 5.11) and one per camera zone with no start (z2 z3 z5 z6 z7 z10 z12 z15): 19 sets, 6 frames each.
- The camera's numbers are the game's (`game/main.gd` `_peak_camera`):
  - **close:** the zone's half capped at 5.5, its bias scaled by that cap and never aimed more than 1 m below the climber
    (`PEAK_CAM_DOWN_MAX`);
  - **zoom:** max(half, 2 x close);
  - **the looks:** the zoom slid 0.85 x half x 16/9 across and 0.85 x half up and down.
- Contact sheets: `look/sheet.py`, one 3 x 2 sheet per set.

### Rounds

| Round | What changed before it | Scores (5.1 .. 5.11; z2 z3 z5 z6 z7 z10 z12 z15) |
|---|---|---|
| r1 | the never-built rows and the first models wired (ea6ef74b) | 6.5 6 5.5 5.5 6 7 6.5 4 5 5.5 4.5; 8 7 7.5 5 5.5 5.5 6.5 6.5 |
| r2 | the rock mass round the temple, five roofs and walls re-made, brackets, columns, sun stone, upper wall, niche, banner beam, salon back wall | (14 sets) 6.5 7 7 7 6 6 6.5; 8 7.5 7.5 6 6 6 7 |
| r3 | torches on stones, the far wall and the altar wall, dock, sill, salon walls and roof re-made; rock laps | 7 6.5 6 6.5 6.5 7.5 7.5 6 6.5 7 6; 7.5 7.5 7.5 6 7 7 6.5 7 |
| r4 | the neck-post and the upper wall's foot re-made; the rock's laps ragged, slabs stepped in depth, tones wider | SHOT, NOT REVIEWED (paused 12-09) |

### Models re-made or new in this pass (all LANDED at 8.5 or more, synced stem by stem)

- **New:** `temple_gear_jade_disc`, `temple_gear_jade_disc_b`, `temple_gear_cog`, `_b`, `_c`, `serpent_segment_jade_neck`,
  `templo_bracket_b`, `_c`, `templo_column_b`.
- **Re-made:** `templo_banner_beam` (re-cut to end at -301.0, then re-carved), `templo_gear_wall_west`, `templo_gear_roof`,
  `templo_serpent_roof`, `templo_stair_roof`, `templo_altar_roof`, `templo_bracket`, `templo_salon_back_wall`,
  `templo_column`, `templo_upper_back_wall` (twice: the band and top, then the foot), `templo_sun_stone`,
  `templo_altar_niche`, `templo_entry_floor`, `templo_door_sill`, `templo_salon_wall_west`, `templo_salon_roof`,
  `templo_hall_far_wall`, `templo_altar_back_wall`.

### Course work (a5_dress.py)

**THE ROCK AROUND THE TEMPLE (`rock_mass`):**
- What it is: a mosaic of big irregular dark slabs on a jittered lattice (shared corners: no gaps, no ruled lines), in
  four close dark browns, each slab stepped a little in depth so its joints ink.
- Where: at z -11.3, behind everything west of the temple, over its roofs and under the dock, keeping out of the void's
  pit and the back walls' rectangles.
- **Carried on in front of the mountain's card** (z -8.8) where that card shows past the temple's window: west of -440,
  and over 499.
- **Laps over the temple's west seams** in front of the play space (z 1.32), never past the walls' room faces. Their edges
  are ragged, with no straight run.
- **A return** at the far wall's west end.

**The rest:**
- torches on dressed mounting stones;
- the upper torch row staggered, three of them;
- corbels under the balcony's free end;
- the bridge corbels dealt three ways and nudged off an even comb;
- the clipped garden root and three sprig blocks (read as trays) removed.

### Still owed (holders the reviews named that are not the course's, or not done yet)

**Models:**
- `templo_campeon_b` and `_c`: the piers read as brick stacks;
- `templo_salon_roof` with `templo_salon_back_wall`'s top: a three-band entablature at 5.2's up-look;
- `templo_door_side`: level two-block courses (z12);
- `templo_balustrade`: one dark bar (5.1, z12);
- `templo_bridge_slab*`: the crack comb;
- `templo_keeper_alcove`: a plain west jamb;
- `templo_carriles`: the wheel's lone hub;
- `templo_pier`: a black slab and a drip at 5.4;
- `templo_stair_ramp`: the soffit bar;
- `templo_peg_wall` and `templo_west_wall`: bare side faces;
- `templo_frog_shrine` and `templo_pug_shelves`: touches.

**Other owners:**
- st.py's `_dark_rock` banded card over 498 (x -345..-306, z -6.6) stands in front of a5's rock at 5.11's up-look;
- the well's timber walls and the strip east of the well (x -291..-250) are a6's and the shared structure's;
- a lit sliver and dark slot at x -313..-309.6, y 486-496: the exit lintel's top or st's timber, to be found.

**Performance:** the rock is about 1,100 cards (each its own MeshInstance). Watch a5's frame time; a few large rock models
in place of the cards would be lighter.

### Note 258 (the cross alone to the sill)

`tests/peak_a5_probe --part=fling` let a limp climber go from an arm's head at every 5 degrees from -40 to +45:
- **6.4 rpm** (today's speed): the chest leaves at no more than 2.8 m/s and its middle never rises above 478.7.
- **9.6 rpm:** at most 4.4 m/s, and 479.1.
- **12.8 rpm:** at most 5.9 m/s, and 481.2, but moving west: the arm turns away from the sill as it rises.

No release landed on the sill (top 480, from x -312.5). The hang-and-reach ride (`--part=cross`) got the free hand no closer
than 1.29 m. The knob at 478.4 stays until Parker picks another way.
