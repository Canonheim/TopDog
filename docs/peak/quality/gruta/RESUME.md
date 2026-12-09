# La Gruta de Cristal (a3): the art-pass record

The crystal cave's earlier passes (w1 to w35, 11-13 to 12-08) are recorded in the commits, in `docs/peak/rating/REVIEW_LOG.md`
and in `frames/`. Its rules are `Top Dog Kit\docs\GRUTA_ROCK_RULES.md` and `GRUTA_LEDGE_RULES.md`. The scene reviewer's brief
is `Top Dog Kit\docs\CHANGE_PASS_1205_REVIEWER.md`.

## Look-around pass (12-09)

The brief is `docs/peak/playtest/AREA_PASS_1209.md`: note 291 (build every never-built row) and note 245 (judge every
challenge at the zoom-out and the stick's full reach), in one visit.

### How the frames are made

- **The test:** `tests/peak_a3_look.gd` (+ `.tscn`), run through the one-Godot lock (`gdl.sh`) with APPDATA pointed at a
  scratch folder:
  `--path . --audio-driver Dummy res://tests/peak_a3_look.tscn -- --no-steam --out=DIR [--sets=3.1,3.2] [--horn]`.
- **The sets:** eleven (3.0, the hole's zone, and 3.1 to 3.10). For each one it stands the climber at the challenge's
  start and shoots six frames by main.gd's own sums (`_peak_camera`):
  - close: half capped at 5.5, the bias cut in proportion, the lean down at most 1;
  - zoom: `wide_half` at the zone's whole bias;
  - the four looks: the zoom slid by 0.85 of half x 16/9 across, and 0.85 of half up or down.
- **`--horn`:** holds the course clock at three moments of the west horn's cycle (0.4 m out of its socket, 0.4 m short of
  full out, and full out). It shoots 3.9's and 3.10's close cameras and a close look at R9's west end (note 224).
- **The sheet:** `LOOK_1209_SHEET.jpg` here (the final sets, one row a set; the horn in `LOOK_1209_HORN.jpg`), made by a scratch `sheet.py` (PIL: 400 x 225 thumbs, a row a set: close, zoom, left, right, up, down).

### What was done

1. **The never-built rows** (all five *course*), in 6a1027c7 and bf1ab29d. Each verdict is in `NEVER_BUILT_1208.md`'s a3 section.
   - The cave's breath: glitter jets, timed to the pendulum.
   - 3.1: the crack's drip.
   - 3.3: the chandeliers' drops.
   - 3.4: the nest's quiet trickle.
   - 3.6: the Prism's rainbow, painted into `gruta_agujas_back_wall`.
2. **3.6's camera zone** now starts at -386, where 3.5's ends. 3.6's start on R5 was in no zone, so its camera fell to the
   default and jumped.
3. **Scene review r1** (all eleven sets AGAIN, the horn PASS 9):
   - past the roof, the west end and under La Rampa, the looks found the far wall's plain top and the backstop card;
   - empty mirror niches;
   - the rainbow cards read as a sticker;
   - plumb seams between walls;
   - the mirror giant's ribs read as rungs.
4. **Makers** (each with a fresh reviewer at 8.5, landed with `land.sh`):

   | Stem | Status | What changed |
   |---|---|---|
   | `gruta_roof_mass` | new, r6 8.5 | the rock over the roof and west of the west mass; its foot hangs over the roof skins' faces (the Director's call) |
   | `gruta_rampa_mass` | new, r6 8.5 | the rock under La Rampa, and La Rampa carried back for the giants, the column and the spire |
   | `gruta_agujas_back_wall` | r2 8.5 | the rainbow painted in; its seam with the geoda wall broken |
   | `gruta_pendulo_back_wall` | r1 8.5 | its seam with the columna wall broken |
   | `gruta_mirror_giant` | r1 8.5 | the five ribs (the rungs) became stubs under the slab and clusters of points |

   A sixth maker, briefed for `gruta_nub_mirror`, found the rungs weren't the nubs and built nothing.
5. **Course:**
   - two small giants in each of the six empty mirror niches (`a3_dress.mirror`);
   - the backstop card to x -525 and y 300.

6. **Round 2 makers** (the r2 holders):
   - `gruta_roof_pendulo`, r1 8.5: the cave's ragged roof lip over the pendulum;
   - `gruta_west_mass`, r4 8.5: its east seam with the west wall broken;
   - `gruta_roof_mass` touch: its foot's even teeth along `gruta_roof_east` and over the glass ceiling.
7. **A trap found:** a glb synced into `kit/models` shows in the game only after `--headless --import`. The w3 shoot ran
   before the import and showed the old mirror giant and pendulo wall. Always import before shooting.

### Where it stands

| Set | r1 | r2 | r3 (w5, final) |
|---|---|---|---|
| 3.0 the hole's zone | 7.5 | 8 | **9** |
| 3.1 Primer Destello | 5.5 | **9** | **9** |
| 3.2 El Espejo | 7.5 | 8 | **9** |
| 3.3 Candelabros | 5 | 8 | **9** |
| 3.4 La Geoda | 6 | **9** | **9** |
| 3.5 Agujas | 6 | **9** | **9** |
| 3.6 El Prisma | 6.5 | **9** | **9** |
| 3.7 Pendulo de Cuarzo | 6 | 8.5 | **9** |
| 3.8 Techo de Vidrio | 4.5 | 8.5 | **9** |
| 3.9 La Columna | 5.5 | 8.5 | **9** |
| 3.10 El Salto del Pozo I | 5 | 8.5 | **9** |
| the west horn (note 224) | **9** | **9** | **9** |

r2's scores for 3.0, 3.2, 3.3, 3.8 and 3.9 were taken on the un-imported mirror giant and pendulo wall (above).

**r3 (12-09): every set and the horn PASS at 9, no holders.** The final sets: `LOOK_1209_SHEET.jpg`. The horn at three
moments: `LOOK_1209_HORN.jpg`. It shows no wedge at R9's end and no dark cap at any moment. The REVIEW_LOG rows are
`a3 look r1` to `r3`.

**Touches left** (r3, none a holder; for a later round):
- `gruta_roof_east`: under the roof mass's raised foot, a plain dark wedge of its top and its ruled blue stripe (3.10's up look);
- `gruta_roof_pendulo`: the solid's level underside, a thin straight line under the new teeth;
- `gruta_west_mass`: its east face is nearly plumb with blocky notches (3.2's left look);
- `gruta_agujas_back_wall`: the rainbow's east ends step in square blocks at plate edges, and the olive band is a touch bright;
- `gruta_rampa_mass`: single loose points on its faces;
- `gruta_roof_mass`: its upper slabs are large and plain (3.5's up look);
- course:
  - the start floor's front block ends square on a2's brick (3.1's right look);
  - a crisp white tuft under the roof at 3.7's up look (check what it is);
  - the chandeliers' thread anchors read as screw-eyes;
  - a clipped pink spot on R9's frost (the horn frames);
- not a3's: the well's timber post ends square on the roof's corner (st), a2's flat slab at 3.1's right look, and a4's grey void line under its garden floor.

**To resume:**
- sync any newly landed stem (`sync_kit.patch` per stem: never the whole kit, since `reward_card.glb` is Parker's);
- `--import`, then shoot the changed sets into a new `scratchpad/a3look/wN`;
- re-review only those sets.

**Checks at the end (12-09):** sweeps on generation ZFIGHT 0, DEPTH 0, STANDIN 0, CARD 0, FLOAT 0; lint 417 scripts, 0 failed; batteries `--peak` RESULT fails=0 and `--peakrules` RESULT fails=0 (after the last model). No solid, rope or ride moved, so `--peakrope` / `--peakride` and the probes weren't needed.
