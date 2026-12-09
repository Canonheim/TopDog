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

**State:** in progress (see the rounds below).

### The frames

`tests/peak_a0_look.gd` (+ `.tscn`), on `tests/peak_watch.gd`'s pattern: the climber stood at each challenge's start and
at each stretch of the tunnel's one camera zone (no challenge starts inside it), and six frames shot by hand at the
game's numbers (`game/main.gd` `_peak_camera`): close, zoom, and the four looks at the stick's reach while zoomed.

    APPDATA=<scratch> bash gdl.sh 600 --path . --audio-driver Dummy res://tests/peak_a0_look.tscn -- --no-steam --out=DIR [--sets=0_1,t_gap]

Sets: `0_1`, `0_2`, `0_3` (the station: no camera zone, half 4.2, zoom 8.4), `t_mouth` (x -42), `t_dip` (-72), `t_drop`
(-96), `t_wet` (-113), `t_gap` (-128), `t_join` (-145), `t_incline` (-172), `t_end` (-204) (the tunnel zone: half 4.6,
zoom 9.2).

### The never-built rows (NEVER_BUILT_1208 a0)

(below, as they land)

### Rounds

(below, as they run)
