# La Mina Vieja (a1): where the art passes stand

The quality pass and its method: `MINE_PASS.md` (this folder). Every scene passed at 9 at the FIXED camera on 11-20
(`MINE_AT_9.jpg`).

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

### Next

- Round 2 frames and review (after the fills and the three models).
- Makers still owed: `mine_cavern_wall_high` (the Director: its join with mid at game y 1 still level),
  `mina_set_stopes_east` (striped), then `mine_el_diente`, `mina_backdrop_cavern` if round 2 still holds them.
- The east cut at x -205 at 1.1 (a0's side of the join): for the Director / a0's thread.
