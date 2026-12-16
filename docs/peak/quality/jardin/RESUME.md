# El Jardín de Hongos (a4, the mushroom garden): the art-pass record

Biome 4: the mushroom garden, from the entry door off El Pozo (y 264) to the exit door into the temple (y 378): 4.0 the
frog's hut in the east garden, 4.1 Sombreros to 4.10 El Salto del Pozo II. The course is `tools/peak/areas/a4.py`, its
scenery `a4_dress.py`. The rules: `Top Dog Kit\docs\JARDIN_WALL_RULES.md` (the garden's walls, one language; the far wall
is the worked example). No biome reviewer brief of its own: the reviewer works from
`Top Dog Kit\docs\CHANGE_PASS_1205_REVIEWER.md`. The 11-26 quality pass's sheet is `JARDIN_AT_9.jpg` (this folder).

## The look (12-16): the models landed in the kit, the layout in the draft; NOT wired, NOT tested

The way: `docs/peak/playtest/AREA_PASS_1209.md`, "12-16: THE LOOK FIRST". Pictures from the Top Dog Viewer
(`Top Dog Kit\previews\view\a4\`, tags `_r3` the start, `_r6`, `_r8` the last round, `_r11` 4.0 and 4.6 after it). The sixteen places: the ten challenges
(`--set all`) and six stands: 4.e -293.6,264; 4.0 -208.6,318; 4.2z -256,280.6; 4.4z -221,301; 4.7z -237.4,352.6; 4.9z -276.4,363.

**Scores** (a fresh reviewer each round, rows in REVIEW_LOG under "a4 look"): r3 6.5 to 8; r6 nine places at 8.5, seven at 8; r8, the last:
4.e, 4.1, 4.2, 4.2z, 4.3, 4.4, 4.4z, 4.5, 4.6, 4.7, 4.7z, 4.8, 4.9, 4.9z, 4.10 all 8.5 PASS; 4.0 8 AGAIN (a ruled line across the lawn), answered: r11 8.5 PASS.
The sheet: `LOOK_1216_SHEET.jpg` (this folder).

**A trap met at the end:** the sweep parts two coplanar tops by 12 mm, and the game inks that step as a ruled line across a lawn. A
`fast` draft (no sweeps) doesn't show it: shoot the last round from the swept draft. `jardin_garden_back`'s underside went up 8 cm for
this; `jardin_terrace` with `jardin_island_back` is in sweeps.py's PAIR_OK.

**Landed 12-16 (all 8.5 at a fresh reviewer's gate, z-fight 0):**
- re-made in Sculta: `jardin_brow`, `jardin_root_arm`, `jardin_root_end`, `_b`, `_c`, `jardin_pocket_wall`,
  `jardin_under_floor_back`, `jardin_well_wall_east` (its top ragged at y 393 .. 397; st's `st_well_wall_east` stands over it);
- new: `jardin_root_beam` (the entry's beam), `jardin_under_floor_west` (the bank under 4.1's floor);
- edited: `jardin_roof_ojos` (the black underside, the dome's back), `jardin_door_back_wall`, `jardin_pocket_back_wall`,
  `jardin_floor_garden`, `jardin_garden_back`, `jardin_ramp`, `jardin_creeper_mass`, `jardin_giant_cap`, `jardin_giant_cap_back`,
  `jardin_stalactite_mass`, `jardin_spur`, `jardin_island`, `jardin_floor_hall`, and by the area thread `jardin_far_wall` (the hanging
  roots come out of the rock, the loose leaf clumps out, the wall carried 9 m west behind the well's rock).

**Judged in the scene only, not at a piece's own gate:** `jardin_far_wall`'s edit, and the two small seam fixes to `jardin_garden_back`
and `jardin_island_back`. Several makers also made small touches after their piece passed; the scene rounds saw all of them.

**The layout** (`a4.py`, `a4_dress.py`): decos for the beam, the bank and the well wall; `jardin_well_back` (it was inside out; st's
`st_well_back` is there), `jardin_root_flat`, the dome's `jardin_root_knot_roof` and 4.6's two hanging foreground cards are out.

**Play changes to test after the wiring:** ONE: the root arm over the garden's west lip (4.5's way back; `A.solid` with the bowed
outline in a4.py). The hold line (y 321.32 .. 321.68) and the tip (x -218.6) are the old ones; only the square elbow is a bow now. Every
other held outline is as it was (4.8's long throw, the ceiling, the caps, the gills, the knots).

**To look at in the game after the wiring** (the viewer doesn't draw it): the three entry vines meeting the beam's knots; the four
lianas, the lift's vines and 4.9's against the new models; 4.9's underside under the puffballs' light (it was painted #000414 for them);
the waterfall against the well's wall; the ten never-built effects in motion (below); frame time (the far wall is 78k triangles,
`jardin_under_floor_back` 59k, the garden's floor 35k, the well wall 33k).

**cover_check.py a4:** `jardin_roof_east`, 21 m2, is a FALSE ROW: its drawing hangs 0.3 to 1.3 m under its solid at y 346 .. 370, and
nothing held is within 10 m under it (the garden's floor is y 318, the giant mushroom's crown 345 at x -232; seen in
`roofeast_r6.jpg`). `jardin_island` (a drape's lower edge), `jardin_giant_cap` (its gills), `jardin_east_wall` (12 cm of moss),
`jardin_pit_sling` (its strands) and `jardin_well_wall_east` (counted by whole triangles; nothing past the solid is nearer than
z -0.5) are slivers: none hides a climber.

**Scripts to know:** `jardin_roof_back_east`'s design still reads the old `jardin_under_floor_back_shapes.json`; if
`jardin_floor_garden` is rebuilt, rebuild `jardin_garden_back` after it. Open touches, not holders: a thin turf line near the garden's front edge in 4.0's zoom and look right; `jardin_ramp`'s foot block beside
the hall floor (4.1 look right); `jardin_stalactite_mass`'s level
top in front of the roof (4.8 look up), one planed root end right of the cove (4.5 close).

## Look-around pass (12-09)

The brief: `docs/peak/playtest/AREA_PASS_1209.md` (note 291: build the never-built rows; note 245: the art pass at the
zoom-out and the stick's look-around). One visit: the never-built rows, note 235's `jardin_roof_ojos` wiring, the frames,
then a scene review to 9.

**(History from here on: 12-16's section above is the state.) PAUSED 12-09 13:30 on Parker's word** (usage at 90 %, the rest of the week saved). Round 1's review is done
(every set AGAIN, 4 to 7); round 1's holders are mostly answered by eleven re-made models, wired and committed, and two
of st's seams; round 2's frames were shot with the first nine of those models in, but NOT reviewed. Where it stopped and
what is next: "Where it stopped", below.

### Note 235: 4.9's ceiling and dome as one natural solid

`jardin_roof_ojos` re-landed 12-08 (r5 8.5). a4.py's `ROOF_OJOS` is the maker's held outline
(`Top Dog Kit\build\jardin_roof_ojos_held_outline.json`, 145 points); the SHELL's air runs along its air side (points 125
.. 1, from (-262.0, 370.0) inside the bridge roof's slab to (-281.60, 378.02) where the west roof's slab starts), those
edges open, so no slab reaches into the new air. The seven slabs and three fillers of the old edges 8 .. 14 are gone. (Since e35bd12a
the bridge roof and the west roof either side are grown solids too: their held outlines, the SHELL's air along them.) The skin deco is the maker's own placing (origin its foot, 364.98). The shell's skins
are named in the SHELL rows now (a4_dress's `SHELL_SKINS` went: its edge numbers no longer hold).

### The frames

`tests/peak_a4_look.gd` (+ `.tscn`), COURSE-a3's `peak_a3_look.gd` for a4: the climber stood at each challenge's start, at
the entry's zone (`4.e`, on the root sill at x -293.6) and in the frog's garden (`4.0`, no zone), and six frames shot by
hand at the game's numbers (`game/main.gd` `_peak_camera`): close, zoom, and the four looks at the stick's reach.

    APPDATA=<scratch> bash gdl.sh 600 --path . --audio-driver Dummy res://tests/peak_a4_look.tscn -- --no-steam --out=DIR [--sets=4.1,4.9]

Sets (16): `4.e`, `4.0`, `4.1`, `4.2`, `4.2z`, `4.3`, `4.4`, `4.4z`, `4.5`, `4.6`, `4.7`, `4.7z`, `4.8`, `4.9`, `4.9z`,
`4.10`. The four "z" sets stand the climber (pinned) inside the zones its starts don't reach (the game picks the smaller
zone): on 4.2's vines, 4.4's vine, 4.7's third cap and 4.9's knots. The contact sheets are made by
`scratchpad\a4pass\sheet.py` (the Director's scratchpad); the last whole-pass sheet is `LOOK_1209_SHEET.jpg` (this
folder): round 2's frames, before ramp_back, island_back, cove and st's seams went in.

### The probes (note 235's held edges)

- `tests/peak_a4_eyes_probe` (4.8's long 9.8 m throw, Parker's call of 12-09: keep it with two vines): PASS 7 of 7 with the
  new ceiling, and again with the bridge roof re-cut.
- `tests/peak_a4_ojos_probe` (new: 4.9's eyes A and B, a limp climber let go under ojo_ra and ojo_rb at -0.15, -0.08, 0,
  +0.08): 6 of 8 as worked; the old box ceiling gave 4 of 8 (its corner at (-268.9, 365) stopped eye A's throws). Eye B
  is the same on both; the two misses are 0.15 m west of the vines on both ceilings (the body re-takes the vine it fell
  from), so they are the probe's window, not the ceiling.
- The reach checker (A.check at generation): no errors. Lint 423 scripts, 0 failed. Battery `--peak --peakrules`: fails=0.

### The never-built rows (NEVER_BUILT_1208 a4): all ten BUILT

The verdicts are in `docs/peak/playtest/NEVER_BUILT_1208.md`, a4's section: 4.0 croak, 4.2 creeper leaves, 4.3 column
leaves and rushing loop, 4.5 snail-foot drips, 4.7 the knots breathing (as light pulses: the knots are painted on the slot
back), 4.9 lit spores, 4.10 lit well drips (8fec5182); 4.6 the sheen and 4.9 the pore (e35bd12a). Not yet looked at in
motion (frames are stills): the pulse, the slide, the trails, the gated column leaves and sound are owed a watch.

### Round 1 (12-09, two fresh reviewers, 16 sets x 6 frames; rows in REVIEW_LOG under a4 look r1)

| Set | r1 | The holders, by owner (short) |
|---|---|---|
| 4.e | 5 | st: well card flat with a plumb edge at -288 (fixed 29c2ba34, unseen); course/st: the seam under the floor (olive strip, flat backstop, st's banded dark rock below 257.5); st: void slit at the timber's east edge |
| 4.0 | 7 | model `jardin_cove` (re-made); model `jardin_island` (re-made); model `jardin_root_arm`: a grey bent pipe (OPEN) |
| 4.1 | 5 | st: slit; the seam under the floor (as 4.e); st: flat well card (fixed, unseen) |
| 4.2 | 6 | model `jardin_island` (re-made); st: slit; model `jardin_ramp_back` (re-made) |
| 4.2z | 5 | `jardin_ramp_back` (re-made); `jardin_island` (re-made); st slit |
| 4.3 | 4.5 | model `jardin_pocket_back_wall` one tone (OPEN: its maker stopped at r6 8.5 AGAIN, not landed); `jardin_ramp_back`, `jardin_island` (re-made) |
| 4.4 | 4.5 | `jardin_island` and its notch (re-made, solid re-cut); the lintel bars (island re-made; pocket back wall's band at 301.5 OPEN) |
| 4.4z | 5 | `jardin_island`, the notch, `jardin_ramp_back` (re-made) |
| 4.5 | 5 | `jardin_island`, `jardin_cove` (re-made); `jardin_root_arm` pipe (OPEN); the garden floor's front lip striped (OPEN, course or model? zf `jardin_floor_garden` against `jardin_garden_back`) |
| 4.6 | 5.5 | `jardin_spur`, `jardin_stalactite_mass`, `jardin_slot_back`, `jardin_moss_stalactite`, `jardin_cove`, `jardin_island` (all re-made); `jardin_giant_cap`'s west underside a flat board with knob stubs (OPEN) |
| 4.7 | 4.5 | the masses, slot back, stalactites (re-made); the root ends as dowels with sawn tips (`jardin_root_end`, `_b`, `_c`: OPEN) |
| 4.7z | 4 | the masses, slot back, `jardin_roof_bridge` (re-made); st's bands and pale strip over the roof (fixed 29c2ba34, unseen) |
| 4.8 | 4.5 | spur, slot back, mass, roof_bridge, stalactites (re-made) |
| 4.9 | 5 | `jardin_roof_ojos`'s underside a pure-black ribbon (OPEN: model, or its normals); `jardin_brow`'s card edges (OPEN); the bridge roof's west end (re-made); st: the black strip by the waterfall, the boards (the well wall skin landed, NOT wired) |
| 4.9z | 5 | `jardin_brow` (OPEN); roof_ojos underside (OPEN); st's field over the roof (fixed, unseen); `jardin_roof_west` (re-made); st's well wall and strip |
| 4.10 | 5 | st: the black strip and the plain planes by the well (well wall skin landed, NOT wired; the strip is st's card 135, see below); st's field over the roof (fixed, unseen); `jardin_roof_west` (re-made); the stalactite (re-made); st's boards |

### Wired since round 1 (each at 8.5 at its maker's gate; commits e35bd12a, 1054f29f)

`jardin_island` (r3, solid re-cut to its 141-point outline), `jardin_spur` + `jardin_stalactite_mass` (r4, solids re-cut),
`jardin_roof_bridge` (r5) + `jardin_roof_west` (r4, the shell re-cut, tops carried back to a crest at 385.3 .. 388.4),
`jardin_slot_back` (r3), `jardin_moss_stalactite` (r4), `jardin_ramp_back` (r5), `jardin_island_back` (r6),
`jardin_cove` (r6); with `jardin_giant_sheen` and the re-made `puffball` (note 291). st (29c2ba34, the Director gave
COURSE-a4 these seams only): the dark rock over the garden's roof without bands and from 384; the well's cards cut out
of the garden from 258.

### Where it stopped on 12-09 (all answered 12-16)

1. **Wire `jardin_well_wall_east`** (landed 12-09, r4 8.5; st's third seam, the Director's leave): in st.py
   `A.deco("jardin_well_wall_east", -292.0, 176.0, z=0.0, size=(4.0, 298.0, 2.4), tone="slick", skin=True)`, and
   `skin="jardin_well_wall_east"` on the three east-wall solids of the walls table (x0 -294.0, the spans from 176, 280
   and 380), and in a4.py on the notch filler `A.solid([(-294.0, 378.0), (-291.0, 378.0), (-291.0, 380.0), (-294.0,
   380.0)], "wet")`. Sync it alone (`python tools/sync_kit.py jardin_well_wall_east`; never bare), `--import`.
   Its maker: the black strip beside the waterfall is st's card (z -5, #0B0A10, x -306 .. -294) and the -4.1 / -3.2
   cards west of -294, in front of `jardin_well_back`'s deep middle: the fix is one more cut in `_well_card`,
   `box(-306, 290, -294, 390)`, so the well back's paint shows (it is near-black itself at x -297 .. -295.2). Ask the
   Director: it is outside the three seams given.
2. **`jardin_under_floor_west`** (the bank under 4.1's floor, a new stem): its maker stopped at six rounds, r6 8 AGAIN
   (small ink and sliver faults on its face, listed in its r6 row); not landed. A seventh round is Parker's or the
   Director's call. Its wiring when it lands: `back("jardin_under_floor_west", -290.50, -233.17, 242.0, 262.43, -1.25,
   -8.45, tone="back2")` after the ramp back's line, and the 4.1 foreground's `fern(-265.8, 260.0)` to (-260.4, 261.3)
   and `bell_card(-263.1, 260.0)` to (-263.6, 261.55) (they hang in the air under the floor's lip today).
3. **`jardin_pocket_back_wall`**: its maker stopped at six rounds, r6 8.5 AGAIN, one holder (a mycelium window cut square
   behind the climber at 4.3 close, x 548-607 y 316-362); `Top Dog Kit\build\jardin_pocket_back_wall.glb` holds r6,
   `models\` the 11-26 one. Likely one round.
4. **Makers not yet briefed** (round 1's open model holders): `jardin_root_arm` (a grey pipe: bow it, taper it, root
   brown; 4.0, 4.5); `jardin_brow` (its card's plumb west edge and level bottom; 4.9, 4.9z); `jardin_roof_ojos`'s
   underside (a pure-black ribbon at the game camera: paint or normals; 4.9, 4.9z); `jardin_giant_cap`'s west underside
   (a flat board with knob stubs; 4.6); `jardin_root_end`, `_b`, `_c` (sawn dowel tips; 4.7); `jardin_ramp`'s straight
   underside and `jardin_pocket_wall`'s crazy paving (the ramp_back maker's finds); `jardin_floor_back`'s warm olive
   underside (the under-floor maker's find). And the garden floor's striped front lip at 4.5 (course or model? run zf).
5. **st's dark rock under the garden** (`_dark_rock(-289.0, 188.5, -232.0, 257.5, 24)`): its level bands show in the 4.e
   and 4.1 down looks under the floor; not among the three seams given (ask the Director, or the under-floor bank hides
   them once it lands).
6. **Then round 2's frames again** (all 16 sets: everything above changes most of them), `--import` first, a fresh review
   of every set, and on to 9.
