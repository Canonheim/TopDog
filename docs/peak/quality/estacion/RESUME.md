# La Estación (a0, the ride): the art-pass record

Biome 0: the station plaza (0.1 El Primer Paso, 0.2 Súbete) and the cart ride into the mountain (0.3 El Descenso: 0.3a
the mouth, 0.3b the dip and the crest, 0.3c the wet tunnel and the gap, the join to the mine, the mine's new stretch down
the 20 degree incline to the door at x -211). The course is `tools/peak/areas/a0.py`, the station's dressing
`a0_station.py` (the 11-13 diorama test), the tunnel's `a0_dress.py`. The standard is the station plaza's own look, the
9.5 diorama. No biome reviewer brief of its own: the reviewer works from `Top Dog Kit\docs\CHANGE_PASS_1205_REVIEWER.md`.

## Look-around pass (12-09)

The brief: `docs/peak/playtest/AREA_PASS_1209.md` (note 291: build the never-built rows; note 245: the art pass at the
zoom-out and the stick's look-around). One visit: the never-built rows, the sweep's course-side fixes and the frames, then
a scene review to 9.

**State: DONE (12-09).** Ten of the eleven sets pass at 9; t_end is at 8.5, and its one holder is a1's (below).
Contact sheet of the final sets: `ESTACION_AT_9.jpg` (this folder; each row labelled with its score and the round it
was shot in).

### The frames

`tests/peak_a0_look.gd` (+ `.tscn`), on `tests/peak_watch.gd`'s pattern: the climber stood at each challenge's start and
at each stretch of the tunnel's one camera zone (no challenge starts inside it), and six frames shot by hand at the
game's numbers (`game/main.gd` `_peak_camera`): close, zoom, and the four looks at the stick's reach while zoomed.

    APPDATA=<scratch> bash gdl.sh 600 --path . --audio-driver Dummy res://tests/peak_a0_look.tscn -- --no-steam --out=DIR [--sets=0_1,t_gap]

Sets: `0_1`, `0_2`, `0_3` (the station: no camera zone, half 4.2, zoom 8.4), `t_mouth` (x -42), `t_dip` (-72), `t_drop`
(-96), `t_wet` (-113), `t_gap` (-128), `t_join` (-145), `t_incline` (-172), `t_end` (-204) (the tunnel zone: half 4.6,
zoom 9.2).

### The never-built rows (NEVER_BUILT_1208 a0)

- 0.3c cold light at the gap: BUILT (9ee2e02a; tuned brighter and in front of the play plane after r1's frames).
- 0.3c mist at the gap: BUILT (9ee2e02a; puffs made 1.1 m after r1: `size` is a multiple of 0.12 m).
- 0.3 drips past the wet wall: BUILT (9ee2e02a): the drop's wet patches and the black seep.
- join, water over the door's sill: SKIPPED, the spot is gone (the sill went in the mine pass, F-C10; the trough ends
  at the seam, x -147.85, 63 m short of the door); it also needed engine E11, not landed.

### Rounds

**r1 (12-09, scene reviewer): every set AGAIN.** 0_1 4, 0_2 4, 0_3 4, t_mouth 3, t_dip 3, t_drop 3, t_wet 3, t_gap 3,
t_join 2.5, t_incline 3, t_end 2.5. The close frames held near house standard; the zoom and the looks did not:
- under the plaza (every down look): the camera goes 5.6 m under the ground and sees the slab's underside, the road
  solid's ruled face and sky (model: `stn_ground_section`);
- over and under the station tunnel: the mountain's flat body card (model: `dsc_rock_mass`, with the flank over the
  mouth); the hard rib at the crest read as a translucent slab out of a box on the roof (carried into the mass as a vein);
- over and under the mine's stretch: the flat violet stand-in cards (model: `mina_ride_rock`);
- course: the far hills and the plaza slab ending square at the right look's reach; the seam's slit between two cards;
  the bed's square ends at the seam and the mouth; the ruled solid under the bed at x -148 .. -136.
- Not a0's (for the Director / a1's thread): at t_end the coal heaps and a red hose lying on nothing and the banded violet
  field are a1's pieces west of x -207 (mine_rubble_lip etc.).

**Makers (12-09), all landed at 8.5:** `dsc_rock_mass_over` / `_under` (r3), `mina_ride_rock_over` / `_under` (r5),
`stn_ground_section` (r2). Synced to kit/models (those five glb only) and wired: the rock masses in a0_dress.py and
a0.py (the two stand-in cards gone), the earth in a0_station.py; the hills and the plaza slab carried east by a mirrored
second piece each.

**r2 (12-09, the same reviewer, scale kept):** 0_1 **9 PASS**, 0_2 **9 PASS**, 0_3 8.5, t_mouth 8, t_dip 8, t_drop 8,
t_wet 8, t_gap 8, t_join 8, t_incline 8.5, t_end 8.5 (its one holder a1's). The rock, the earth and the stand-ins are
answered. What holds the tunnel now is the tube's own skins:
- model: `dsc_roof_a..d` and `dsc_bed_a..d` are wavy bands (strata, banned) beside the masses' inked blocks; the roof's
  limewash at the mouth in stair-stepped bands; the slabs' cut ends square at the mouth (x -36) and the seam (x -148.4,
  where a0.py's `cut_west` cuts dsc_bed_d and dsc_roof_d); the mouth's east end face of dsc_roof_a a blank cream strip
  (0_3's one holder);
- model: the hard rib's middle on `dsc_roof_b` (a flat blue box with a slot) and `dsc_back_wall_b` (a flat see-through
  slab), between the vein's ends in the masses;
- a1's (t_end, west of x -207): the coal heaps and a bent rail end lying on nothing (mine_rubble_lip, mine_rail_bent_end).
- touches: the gap's mist puffs read as soft balls (made smaller and thinner, course); the climber hidden behind the earth's
  cut in the plaza's down looks (only his grip markers show: the Director's call).

**Makers, round 2 (12-09):** the roof set (`dsc_roof_a..d` + `dsc_back_wall_b`'s rib) and the bed set (`dsc_bed_a..d`),
remade in the masses' language with broken ends at the mouth and the seam.

Landed (all 8.5): the roof set r2 (`dsc_roof_a..d`, `dsc_back_wall_b`'s rib as the vein's blocks; roof_d now ends at
the seam: 12.42 x 3.09, origin kept) and the bed set r2 (`dsc_bed_a..d`; bed_d ends at the seam: 12.58 x 3.05, origin
kept; bed_a's east end broken back under the mouth's sill). Wired in a73c15b5 (a0.py's `cut_west` on bed_d and roof_d
dropped; the filler under x -104 is bed_c's). **The game loads a changed glb only after `--import`** (gdl.sh 900
--headless --path . --import): the first r3 shoot showed the old skins.

The cream strip at the mouth (0_3's holder) was not a0's skin: it is st.py's unskinned slick scree wall's foot (x -34 ..
-37.5, y 5.5 .. 9.6). st.py isn't a0's, so `dsc_rock_mass_over` r4 (8.5) carries the flank down the face line over it
to (-33.95, 5.39) (width 115.35, origin kept); the hill foot's two flat plants (dsc_ledge_agave, dsc_ledge_grass) are
dropped, the flank carries its own.

**r3 (tunnel sets only):** t_dip **9 PASS**, t_drop **9 PASS**, t_wet **9 PASS**, t_incline **9 PASS**; t_gap 8.5 and
t_join 8.5, held by one model holder: the wet rock behind the lining on `dsc_back_wall_c` and `_d` in wavy bands (and
two flat grey rectangles on _d). Remade (r1, 8.5: the rock behind the lining in blocks, holes broken board by board,
_d's rectangles now board runs; stems, origins, sizes kept; _d's cut at -148.4 kept).

**r4:** 0_2 **9**, 0_3 **9** (its strip answered), t_wet **9**, t_gap **9**, t_join **9**; t_mouth 8.5, held by
`dsc_hill_foot`'s wavy bands behind the hopper (model). Remade in the flank's rock (r1, 8.5; stem, origin, size, outline
kept): 78b66c5f.

**r5:** t_mouth **9**, 0_2 **9**, 0_3 **9**.

**FINAL (12-09):** 0_1 9 (r2), 0_2 9 (r5), 0_3 9 (r5), t_mouth 9 (r5), t_dip 9 (r3), t_drop 9 (r3), t_wet 9 (r4),
t_gap 9 (r4), t_join 9 (r4), t_incline 9 (r3), **t_end 8.5 (r2): its one holder is a1's** (west of x -207: the coal
heaps, mine_rubble_lip, lying on a line mid-face with nothing under them, and a bent rail end, mine_rail_bent_end,
curling into the air; give them a ledge or spoil slope). Checks: sweeps ZFIGHT 0, FLOAT 0, SEAM 0 (DEPTH 0, CARD 0;
SKIN 4, the same four as before the pass); lint 422 scripts, 0 failed; `--peak` fails=0, `--peakrules` fails=0. Nothing
held moved, no rope or ride touched.

Touches left (none holds a set): the far cavern card (dsc_cavern_far) behind the gap in wavy violet bands; the gap's
mist puffs still soft round blobs (the engine's billboard puffs); the dock's underside a plain dark plane in t_mouth's
down look; in the plaza's down looks the climber is behind the earth's cut, only his grip markers show (the Director's
call: or clamp the look-down at the ground in that zone).

The pass's new and remade pieces (all 8.5 at their makers' gates, landed in Top Dog Kit, synced stem by stem):
dsc_rock_mass_over (r4) / _under, mina_ride_rock_over / _under, stn_ground_section, dsc_roof_a..d, dsc_bed_a..d,
dsc_back_wall_b (the rib), dsc_back_wall_c / _d, dsc_hill_foot. Their PARTS.md lines are in the makers' reports (the
makers may not write PARTS.md): owed to the Director.
