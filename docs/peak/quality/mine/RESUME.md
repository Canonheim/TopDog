# La Mina Vieja (a1): where the art passes stand

The quality pass and its method: `MINE_PASS.md` (this folder). Every scene passed at 9 at the FIXED camera on 11-20
(`MINE_AT_9.jpg`).

## THE LOOK FIRST (12-16): DONE, every place at 8.5 (draft only: not wired, not tested)

Shot and judged in the Top Dog Viewer from the draft layout, three scene reviews by fresh reviewers (r5, r7, r8). This
replaces every "next" below. Contact sheet: `LOOK_1216_r11.jpg` (this folder).

| Place | r5 | r7 | r8 | | Place | r5 | r7 | r8 |
|---|---|---|---|---|---|---|---|---|
| 1.1 | 8.2 | 8.5 | 8.5 | | 1.10 | 8.2 | 8.5 | 8.5 |
| 1.2 | 8.3 | 8.4 | 8.5 | | 1.11 | 8.2 | 8.2 | 8.5 |
| 1.3 | 8.0 | 8.3 | 8.5 | | 1.12 | 8.1 | 8.2 | 8.5 |
| 1.4 | 8.3 | 8.2 | 8.5 | | 1.13 | 8.2 | 8.5 | 8.5 |
| 1.5 | 7.7 | 8.3 | 8.5 | | z2 | 8.3 | 8.4 | 8.5 |
| 1.6 | 8.3 | 8.4 | 8.5 | | z9 | 7.9 | 8.5 | 8.5 |
| 1.7 | 7.9 | 8.3 | 8.5 | | z11 | 7.9 | 8.5 | 8.5 |
| 1.8 | 7.8 | 8.5 | 8.5 | | z13 | 8.2 | 8.5 | 8.5 |
| 1.9 | 8.5 | 8.4 | 8.5 | | a0 t_end | 8.5 | 8.5 | - |

**Models landed in the kit (each 8.5 at its maker's gate; NOT in `kit/models`):** `mine_el_diente` (made fresh in Sculta, then
its clay patch), `mine_chain_rib`, `mine_upper_works_mass`, `mina_rock_over_roof` (a larger outline: the two wedges too),
`mina_set_stopes_east`, `mine_dark_hole`, `mina_backdrop_cavern`, `mine_cavern_wall_low` / `_mid` / `_high`,
`mine_throat_west`, `mine_cortina_wall`, `mine_chamber_roof`, `esclusa_mass_low`, `esclusa_wall_flume`. The rock generator:
`Top Dog Kit\source\mine_el_diente_design.py`.

**Course:** `_OVER_ROOF` fills the voids over the chamber roof's slope and under La Esclusa's floor (new `wet` solids no climber
reaches); dark cards behind the spike pit and the ladder shaft; 1.3's doorway post goes down behind the rock; the wet stirrups
wear `mine_stirrup` (the wet one draws white); joints parted by 1 to 3 cm (the NEAR sweep); `sweeps.py near` and ZFIGHT are in
"The joints" below.

**To check in the game after the wiring:**
- the falling rocks at 1.10 / z9: each comes out from behind `mine_upper_works_mass`'s ragged cleft at about y 64.5 (the air is
  clear, x -280.05 .. -278.45);
- the Sump: swimming under El Diente's foot (its underside at y -42.5 is level and on the solid; teeth hang in front of it);
- El Diente's and the throat's free edges stand up to 0.75 m outside their solids (drawn only, nobody holds there);
- the great falls' cut edges in the roof over 1.12 (x -303 and -297): chip them if they show beside the water.

**Touches left (hold nothing):** `esclusa_mass_west` (x -307 .. -303, y 73 .. 83) still has soft slanting beds; two small brown
smears on El Diente by the ribs; the roof's underside at y 83 over 1.12 is one ruled line.

## Look-around pass (12-09)

The area pass of `docs/peak/playtest/AREA_PASS_1209.md` (note 245): a1 has no never-built rows, so this is the look-around
only. Rules: the mine has none of its own; `Top Dog Kit\docs\AGUAS_MASONRY_RULES.md` for the masonry, the house law (no
stripes, no strata, no ruled rows) for the rock. Reviewer brief: `Top Dog Kit\docs\CHANGE_PASS_1205_REVIEWER.md` plus the
pass's law (judge close, zoom and the four looks: no card edges against the void, no backs of walls, no gaps between
areas, no stand-ins, no empty slabs, nothing floating).

**The frames:** `tests/peak_a1_look.gd` (+ `.tscn`; a2 uses it too, `--area=a2`, or `tests/peak_a2_look.tscn`). For each
challenge (stood at its anchor) and each camera zone no anchor lies in (z2 the ladder shaft, z9 the cave-in shaft, z11
the Sump, z13 the flume): close, zoom, left, right, up, down, by `game/main.gd`'s numbers. Run with APPDATA pointed at a
scratch folder, through the one-Godot lock:
`bash gdl.sh 900 --path . --audio-driver Dummy res://tests/peak_a1_look.tscn -- --no-steam --area=a1 --out=DIR`.
The game's title banner and area cards are hidden in the frames.

### Round 1 (scene review, 12-09): no set at 9

| Set | r1 | Holders (owner) |
|---|---|---|
| 1.1 | 6 | gallery over banded void; east cut at the region's edge (a0's side); strata (mine_east_mass) |
| 1.2 | 6 | banded west wall with stuck shelves (mine_cavern_wall_low); empty-socket squares (course) |
| z2 | 5.5 | blank slab behind the ladder at the fixed camera (mine_east_mass); floating things on bands (sets) |
| 1.3 | 5.5 | blank slab (mine_east_mass); a floating lantern (course); striped stopes (mina_set_stopes_east) |
| 1.4 | 6 | bearers in air, stamp row (mine_cavern_wall_mid); El Diente's straight side; floating lanterns (course) |
| 1.5 | 6.5 | El Diente's straight sides (mine_el_diente); floating shelves (mine_cavern_wall_low); lantern (course) |
| 1.6 | 7.5 | El Diente's straight sides (mine_el_diente) |
| 1.7 | 8 | the hole over the roof (course) |
| 1.8 | 7.5 | the hole (course) |
| 1.9 | 7 | the hole; the dark panel west of the falls (course) |
| 1.10 | 7 | the hole (course) |
| z9 | 5 | the hole, in the fixed camera (course) |
| 1.11 | 6.5 | the hole; the west panel (course) |
| 1.12 | 6 | the st body card's tan strip west of the falls (course, done in r1's run); bands (mina_backdrop_cavern) |
| 1.13 | 7.5 | the hole under La Esclusa (course) |
| z13 | 7.5 | the hole (course) |
| z11 | 6.5 | El Diente's foot a box on stilts (mine_el_diente); banded wall (mine_cavern_wall_low) |

### Done

- **Course (a1.py, a1_dress.py):** the flat stalactite card in front (z 3) out; the Sump's ground row (z 4) to the
  biome's dark with a broken top; a dark card in front of st's tan body strip west of the falls (z -8.85); a dark card
  east of the backstop under the ride (the sky showed); the mountain's own rock (`_rock_fill`, unskinned `wet`, unreachable)
  in the hole over the chamber's roof (x -273.5 .. -205, y 42 .. 73) and west of the throat (x -351 .. -307); the two
  empty-socket squares out; the two lanterns on 0.1 m wall plates (1.3, 1.4) on strap brackets; the pale mushrooms onto
  the lower walk's stub.
- **Models (makers, 12-09, note 245, each 8.5 PASS, landed, synced to kit/models):** `mine_east_mass` (r2), 
  `mine_cavern_wall_mid` (r3b), `mine_cavern_wall_low` (r3): the banded beds gone, rock masses and joints instead.

- **After round 1 (12-09, commits ff6102e3, e6246b84):** `mine_cavern_wall_high` re-made in the same plate style (r3 8.5,
  landed, wired at its new size 32.4 x 38.2 x 3.12); the stopes' set 1 cm back (ZFIGHT 0). The rock fills' plain slabs
  drew as brown facets (the mine's `slick` tone): they now wear their own skins, `mina_rock_over_roof` (r7 8.5, landed,
  wired) and `mina_rock_west` (r7 8 AGAIN; r8 running). The foreground rubble lips and the bent rail under the gallery
  out (a0's t_end set, which a0's thread left at 8.5 for them). `mine_el_diente`: r7 8 AGAIN (one plumb seam leg); r8
  running. Lint 424 scripts 0 failed; `--peak` and `--peakrules` fails=0.

- **Last, before the pause (12-09):** `mina_rock_west` landed (r8 8.5 PASS) and wired (size 45.59 x 138.3 x 2.4).
  `mine_el_diente` STOPPED at r8 8 AGAIN, not landed (the game keeps the 11-19 model): its one holder, at the zoom the
  west face still reads as one plumb toothed crack (1.4 zoom/up x 70-100, game y +10 .. -33, 0.55-0.9 m inside the old
  outline); the maker's next step: find the line that actually inks there (likely where the shoulder's plane meets the
  buttress) and sweep its mean about 1 m per 6-9 m. Its r8 design is `Top Dog Kit\source\mine_el_diente_design.py`
  (r6, r7 kept), bench and frames in `build\mine_el_diente_look\`.

### WHERE THE PASS STOPPED (Parker's pause, 12-09, usage at 90%)

The last scene review is round 1 (table above): every set is still scored at its r1 number; nothing has been reviewed
since. Changed since round 1, and never seen in a game frame yet: the four cavern rock models and both rock skins (the
makers judged them on predicted frames), the course fixes. Round 3's frames (`scratchpad look/a1_r3`, before the rock
skins) were shot but not reviewed. a0's t_end set (a0's thread left it at 8.5 for the rubble lips and the bent rail, both
now out) was re-shot (`scratchpad look/a0_tend`; its zoom frame is clean) but not reviewed.

### Next (in order)

1. `bash gdl.sh 600 --headless --path . --import` (the synced glbs are not imported yet), then shoot round 4:
   `tests/peak_a1_look.tscn -- --no-steam --area=a1 --out=DIR` and a0's t_end set
   `tests/peak_a0_look.tscn -- --no-steam --out=DIR --sets=t_end`, APPDATA at a scratch folder.
2. A fresh scene review of all 17 sets and t_end (the brief's law, `CHANGE_PASS_1205_REVIEWER.md`).
3. Holders likely left: `mine_el_diente` (above), `mina_set_stopes_east` (still banded: 1.3 right, 1.2 up, z2 up, past
   wall_high's east end at 1.6 right), `mina_backdrop_cavern` (bands at 1.12 up), the east cut at x -205 at 1.1 (a0's side
   of the join: the Director's call), whatever round 4 shows of the new models in the game.
4. Then lint, `--peak --peakrules`, the sweeps (ZFIGHT 0, FLOAT 0 at the last generation), and the contact sheet of the
   final sets here.

Contact sheet of the last frames shot (round 3, before the rock skins): `LOOK_1209_r3.jpg` (this folder).
