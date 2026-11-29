# The change pass's tracker (11-29)

The live state of the run of `CHANGE_PASS_1128.md`. Kept by the Second Director.

## The order of the day

1. Top Dog's grappling battery sweep runs first, on Parker's word (11-29: "Have it run first, then you go").
2. Until Top Dog says it's done, the run edits no .gd, .tscn or course JSON, and starts no Godot.

## Step 0: the sweeps (tools only)

- **`sweep_float`:** added to `tools/peak/sweeps.py` (FLOAT).
  - It flags a rope's or chain's top with nothing holding it, a swing's pivot with nothing holding it, a hanging deco with nothing at its top, and a deco that touches nothing.
  - The exceptions are in `FLOAT_OK`.
  - First count, a1 to a5: 44. It finds 215 (the tail chain), 221 (both censer pivots) and 168 (both west-pool chains).
- **ZFIGHT widened:**
  - two solids of *different* kinds are no longer skipped (153, 169);
  - the east and west ends of models and of solids are now compared;
  - `resolve` moves an end 1.2 cm into what it meets.
- **SEAM:** a new sweep for z-fights across the seam with the area before (158).
- **The four z-fights Parker reported are all named now** (a1's numbers in the JSON are 59 m west and 17 m lower than a1.py's):
  - **153:** a1 solids 162 (plank) and 163 (rock), the tops both at y 40.40;
  - **158:** a1 solid 213 (rock2) and 216 (wet), the undersides both at y 89.00, at x -237;
  - **169:** a2 solid 46 (stone) and the deco `aguas_flume_landing`, the east ends both at x -320.5;
  - **207:** the deco `templo_pier` and the four piston sockets, the west ends both at x -366.5, at y 414.5.

## Makers (Top Dog Kit; briefs `docs/CHANGE_PASS_1128_MAKERS.md`, reviewer `docs/CHANGE_PASS_1128_REVIEWER.md`)

| Note | What | State |
|---|---|---|
| 150 | the hoistway pulley and its lines | maker running |
| 154 | the Derrumbe shaft: stubs, lining | maker running |
| 155 | the chute: taller, rocks seen falling out | maker running |
| 163 | the pipe's elbow and spout | maker running |
| 167 | El Charco's flanks without the relieving arches | maker running |
| 168 | the west pool's gantry | maker running |
| 174 | the valve's ring on its spindle | maker running |
| 172 | the hot-hand sign (the hiss is the code thread's) | maker running |
| 173 | 2.10's stair string and treads | maker running |
| 175 | the catwalk's rotten and sound pieces | maker running |
| 206 | the gear teeth, both variants (plus a report on every turning model) | maker running |

Waiting, wave 2 and on: 166, 176 (a2); 181, 185, 187, 188 (a3); 189, 191, 192, 193, 198, 199 (a4); 200, 203, 205, 210, 214, 215, 216, 218, 219/220 (a5). Effects: 157, the sounds (172 hiss, 201 slams).

## Calls taken on the recommended side (none blocks; Parker may overturn any of them)

- **199:** the great cap becomes a real mushroom.
- **205:** the piston walls get pug heads.
- **214:** the fangs become rattles.
